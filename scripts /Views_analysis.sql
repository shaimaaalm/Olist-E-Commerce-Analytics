/*
===============================================================================
File:        05_views.sql
Purpose:     Analytical SQL Views for BI & Reporting
Description: Creates reusable SQL Views that encapsulate complex joins,
             data transformations, and core KPI calculations to deliver clean,
             consistent, dashboard-ready datasets for downstream BI tools.
===============================================================================
*/

USE [olistdata]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create view [dbo].[vw_sales] as

with sales_table as (
select
o.order_id,
o.order_item_id,
o.product_id,
o.seller_id,
o.shipping_limit_date,
o.price,
o.freight_value,
p.product_category_name,
p.product_name_lenght,
p.product_description_lenght,
p.product_photos_qty,
p.product_weight_g,
p.product_length_cm,
p.product_height_cm,
p.product_width_cm
from olist_order_items as o
left join olist_product as p
on o.product_id = p.product_id)

, missing_value as(
select
*,
ROW_NUMBER() over (partition by order_id order by shipping_limit_date desc) as rn,
ROW_NUMBER() over (partition by product_id order by shipping_limit_date desc) as rn2,
ROW_NUMBER() over (partition by seller_id order by shipping_limit_date desc) as rn3,

coalesce(nullif(product_category_name, ''), 'uncategorized') as product_category_name1,
coalesce(product_name_lenght, 52) as product_name_lenghth,
coalesce(product_description_lenght, 603) as product_description_lenghts,
coalesce(product_photos_qty, 2) as product_photos_qty1
from sales_table)
, aggregation_table as (

select
rn,
rn2,
 rn3,
order_id,
product_id,
seller_id,
shipping_limit_date,
year(shipping_limit_date) as year,
 datepart(quarter, shipping_limit_date) as quarter,
product_category_name1,
product_name_lenghth,
product_description_lenghts,
product_photos_qty1,
product_weight_g,
product_length_cm,
product_height_cm,
product_width_cm,
price,
freight_value,
count(order_id) over () as total_sold_items,
round(sum(price) over (), 2) as total_sales,
round(sum(freight_value) over (), 2)as total_freight_value
from missing_value)

, analysis_table as (
select
rn,
rn2,
 rn3,
order_id,
product_id,
seller_id,
product_category_name1,
price,
freight_value,
 total_sold_items,
 total_sales,
total_freight_value,
 round( sum(price) over (partition by product_category_name1 ), 2) as dep_revenue,
  round(sum(freight_value) over (partition by product_category_name1 ), 2) as dep_shipping_value,
  count(order_id) over (partition by product_category_name1) as dep_item_sold,
  round( sum(price) over (partition by year ), 2) as year_revenue,
   round(sum(freight_value) over (partition by year ), 2) as year_shipping_value,
       count(order_id) over (partition by year) as dep_item_sold_by_year,
         round( round(sum(price) over (), 0) /  count(order_id) over (), 0) as AOV,
   round(round(sum(freight_value) over (), 0) /  count(order_id) over (), 0) as avg_shipping_value,
    round( sum(price) over (partition by product_category_name1 ), 2) * 100.0 / total_sales as percentage_dep_revenue,
      round(sum(freight_value) over (partition by product_category_name1 ), 2)*100.0 / total_freight_value as percentage_dep_shipping,
        count(order_id) over (partition by product_category_name1) * 100.0 / total_sold_items percentage_dep_sold_item,
        round( sum(price) over (partition by year ), 2) * 100.0 /  total_sales as percentage_year_revenue,
            round(sum(freight_value) over (partition by year ), 2)* 100.0 / total_freight_value as percentage_year_shipping,
                   count(order_id) over (partition by year) *100.0 / total_sold_items as percentage_year_sold_item,
                   sum(case when rn = 1 then 1 else 0 end) over () as actaul_orders,
                   sum(case when rn2 = 1 then 1 else 0 end) over () as total_products,
                   sum(case when rn3 = 1 then 1 else 0 end) over () as total_sellers,

shipping_limit_date,
year,
 quarter
from aggregation_table)

select
order_id,
product_id,
seller_id,
product_category_name1,
price,
freight_value,
 total_sold_items,
 total_sales,
total_freight_value,
  dep_revenue,
    DENSE_RANK() over (order by dep_revenue desc) as ranking_dep_revenue,

 dep_shipping_value,
   DENSE_RANK() over (order by dep_shipping_value desc) as ranking_dep_shipping,

 dep_item_sold,
 DENSE_RANK() over (order by dep_item_sold desc) as ranking_dep_item_Sold,
 year_revenue,
   year_shipping_value,
    dep_item_sold_by_year,
    AOV,
 avg_shipping_value,
  percentage_dep_revenue,
  percentage_dep_shipping,
     percentage_dep_sold_item,
 percentage_year_revenue,
        percentage_year_shipping,
 percentage_year_sold_item,
    actaul_orders,
       total_products,
       total_sellers,
 shipping_limit_date,
 year
 quarter
  from analysis_table ;
GO
===============================================================================

USE [olistdata]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



create view [dbo].[vw_customers] as
 with customer_table as (
 select 
 c.customer_id,
 o.order_id,
  c.customer_unique_id,
 o.order_status,
 i.price,
 i.freight_value,
 o.order_purchase_timestamp,
 o.order_approved_at,
 o.order_delivered_carrier_date,
 o.order_delivered_customer_date,
 o.order_estimated_delivery_date,
 c.customer_zip_code_prefix,
 c.customer_city,
 c.customer_state
from olist_customers as c
left join olist_orders as o
on c.customer_id = o.customer_id
left join olist_order_items as i
on o.order_id = i.order_id)
, missing_table as (
select
ROW_NUMBER() over (partition by customer_id order by order_purchase_timestamp) as rn,
*,
coalesce(price, 0) as price1,
coalesce(freight_value, 0) as freight_value1
from customer_table)
, aggregation_table as (

select 
sum(price1) as total_price,
sum(freight_value1) as total_freight,
customer_id,
count(customer_id) as total_customers,
 order_id,
 count(order_id) as total_orders,
 customer_unique_id,
 count(customer_unique_id) as total_unique_customer,
 order_status,
  customer_state,
 order_purchase_timestamp,
 order_approved_at,
 order_delivered_carrier_date,
 order_delivered_customer_date,
 order_estimated_delivery_date,
 customer_zip_code_prefix,
 customer_city
 from missing_table
 group by
 customer_id,
 order_id,
 customer_unique_id,
 order_status,
   customer_state,
 order_purchase_timestamp,
 order_approved_at,
 order_delivered_carrier_date,
 order_delivered_customer_date,
 order_estimated_delivery_date,
 customer_zip_code_prefix,
 customer_city)
 , analysis_table as (
 select
 total_price,
 round(sum(total_price) over (), 0) as total_revenue,
  round(sum(total_price) over (partition by customer_City), 0) as revenue_by_city,
    round(sum(total_price) over (partition by customer_state), 0) as revenue_by_state,
        round(sum(total_price) over (partition by order_status), 0) as revenue_by_status,


 total_freight,
 round(sum(total_freight) over (), 0) as total_shipping,
  round(sum(total_freight) over (partition by customer_city), 0) as shipping_by_city,
    round(sum(total_freight) over (partition by customer_state), 0) as shipping_by_state,
        round(sum(total_freight) over (partition by order_status), 0) as shipping_by_status,

customer_id,
 count(customer_id) over () as total_company_customers,
 order_id,
 count(order_id) over () as total_company_orders,
 customer_unique_id,
    count(customer_unique_id) over () as total_unique_customer,    
 count(customer_id) over (partition by customer_city ) as customers_by_city,
  count(customer_id) over (partition by customer_state ) as customers_by_state,
    count(order_id) over (partition by customer_city) as orders_by_city,
     count(order_id) over (partition by customer_state) as orders_by_state,

 order_status,
      count(order_id) over (partition by order_status) as nr_of_orders_status,

  customer_state,
 order_purchase_timestamp,
 order_approved_at,
 order_delivered_carrier_date,
 order_delivered_customer_date,
 year(order_delivered_customer_date) as year,
 datepart(quarter, order_delivered_customer_date) as quarter,
 order_estimated_delivery_date,
 customer_zip_code_prefix,
 customer_city
 from aggregation_table)
, ranking_table as (
 select
 customer_id,
  order_id,
   customer_unique_id,
  total_price,
 total_revenue,
  revenue_by_city,
    revenue_by_state,
 total_freight,
 total_shipping,
 shipping_by_city,

  shipping_by_state,
 total_company_customers,
   customers_by_city,
 customers_by_state,
 total_company_orders,
  orders_by_city,
orders_by_state,
     total_unique_customer,    
 order_status,
 revenue_by_status,
 shipping_by_status,
 nr_of_orders_status,
   round(nr_of_orders_status * 100.0  / total_company_orders, 0) as percentage_orders_status ,
   customer_zip_code_prefix,
 customer_city,
 customer_state,
 order_purchase_timestamp,
 order_approved_at,
 order_delivered_carrier_date,
 coalesce(datediff(day,order_purchase_timestamp, order_approved_at), 0)  as approval_time, 
 coalesce(datediff( day, order_purchase_timestamp, order_delivered_carrier_date), 0) as handling_time,
 coalesce(datediff(day, order_purchase_timestamp,order_delivered_customer_date ),0) as delivery_time,
 coalesce(datediff(day,order_delivered_carrier_date, order_delivered_customer_date),0) as estimated_delivery,
     DATEDIFF( day, order_approved_at,  order_delivered_carrier_date) AS processing_days,
        DATEDIFF(day,order_delivered_carrier_date,order_delivered_customer_date)  AS shipping_days,
 order_delivered_customer_date,
year,
sum(total_price) over (partition by year order by year desc) as sales_by_year,
count(order_id) over (partition by year order by year desc) as orders_by_year,
count(customer_id) over (partition by year order by year desc) as customers_by_year,
sum(total_freight) over (partition by year order by year desc) as shipping_by_year,
 quarter,
 order_estimated_delivery_date
 from analysis_table)

 select 
  customer_id,
  order_id,
   customer_unique_id,
  total_price,
 total_revenue,
  revenue_by_city,
    DENSE_RANK() over (order by revenue_by_city desc) as ranking_revnue_city,
    
    revenue_by_state,
    DENSE_RANK() over (order by revenue_by_state desc) as ranking_revenue_state,
    round(revenue_by_state * 100.0 / total_revenue, 2) as percentage_revnue_state,

 total_freight,
 total_shipping,
 shipping_by_city,

  shipping_by_state,
 round( shipping_by_state * 100.0 / total_shipping, 2) as percentage_shipping_state,
 total_company_customers,
   customers_by_city,
 customers_by_state,
 round(customers_by_state * 100.0 / total_company_customers, 2) as percentage_customer_state,
 total_company_orders,
  orders_by_city,
orders_by_state,
round(orders_by_state * 100.0 / total_company_orders, 2) as percentage_orders_state,
     total_unique_customer,    
 order_status,
 revenue_by_status,
 round(revenue_by_status * 100.0 / total_revenue, 2) as percentage_revenue_status,
 shipping_by_status,
 round(shipping_by_status * 100.0 / total_shipping, 2) as percentage_shipping_status,
 nr_of_orders_status,
   percentage_orders_status ,
   customer_zip_code_prefix,
 customer_city,
 customer_state,
 order_purchase_timestamp,
  order_approved_at,
  avg(approval_time) over () as avg_approval_rime,
 order_delivered_carrier_date,
 avg(handling_time) over () as avg_handling_time,
 year,
 quarter,
 order_delivered_customer_date,
 avg(delivery_time) over () as avg_delivery_time,
 order_estimated_delivery_date,
 avg(estimated_delivery) over () as avg_estimated_delivery,
  avg(delivery_time) over () -  avg(estimated_delivery) over () as delivery_delay,
 avg( processing_days) over () as avg_processing_days,
   avg(shipping_days ) over () as avg_shipping_days,
   sales_by_year,
   orders_by_year,
    customers_by_year,
 shipping_by_year
 from ranking_table
GO
===============================================================================

USE [olistdata]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create view [dbo].[vw_payments] as
 with payment_table as (
 select 
 p.order_id,
 p.payment_sequential,
 p.payment_type,
 p.payment_installments,
 p.payment_value,
 o.order_status
 from olist_payments as p
 left join olist_orders as o
 on p.order_id = o.order_id)

 select
 *,
 sum(payment_value) over () as total_payments,
  sum(payment_value) over (partition by payment_type) as payment_by_type,
    sum(payment_value) over (partition by order_status) as payment_by_status,
    round(avg(payment_value) over (), 2) as avg_payment_value,

    count(order_id) over () as total_paid_orders,
        count(order_id) over (partition by payment_type) as nr_orders_by_payments
           
 from payment_table
GO
===============================================================================

USE [olistdata]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

create view [dbo].[vw_reviews] as
 with review_table as (
select 
r.review_key,
r.review_id,
r.order_id,
o.customer_id,
o.order_status,
r.review_score,
r.review_comment_title,
r.review_comment_message,
o.order_purchase_timestamp,
o.order_approved_at,
o.order_delivered_carrier_date,
o.order_delivered_customer_date,
o.order_estimated_delivery_date,
r.review_creation_date,
r.review_answer_timestamp
from olist_reviews as r
left join olist_orders as o
on r.order_id = o.order_id)
, missing_value as (
select
*,
coalesce(review_comment_title, 'no review') as review_comment_title1 ,
coalesce(review_comment_message, 'no review comment') as review_comment_message1
from review_table)
, aggregation_table as (
select
review_key,
review_id,
count(review_id) over () as total_reviews,
order_id,
count(order_id) over () as total_orders_reviewed,
customer_id,
count(customer_id) over () as total_customer_reviews,
order_status,
review_score,
avg(review_score) over () as avg_review_score,
count(review_key) over (partition by order_status) as reviews_by_order_status,
review_comment_title1,
sum(case when review_comment_title1 = 'no review' then 1 else 0 end ) over () as no_reviews_comment,
count(review_id) over () - sum(case when review_comment_title1 = 'no review' then 1 else 0 end ) over () as actual_reviews_comment,
sum(case when  review_score <= 2 then 1 else 0 end ) over ()   as negitive_review,
sum(case when review_score in (3,4) then 1 else 0 end)  over () as good_review,
sum(case when review_score = 5 then 1 else 0 end) over () as top_Rated,
review_comment_message1,
review_creation_date,
year(review_creation_date) as year,
month(review_creation_date) as month,
review_answer_timestamp,
order_delivered_customer_date,
avg(DATEDIFF(day,review_creation_date,order_delivered_customer_date )) over () as avg_days_to_review,
avg(datediff(day,review_creation_date,review_answer_timestamp)) over () as avg_response_time_days
from missing_value)

select
review_key,
review_id,
  total_reviews,
order_id,
 total_orders_reviewed,
customer_id,
 total_customer_reviews,
order_status,
review_score,
 avg_review_score, 
 reviews_by_order_status,
review_comment_title1,
 no_reviews_comment,
round( no_reviews_comment * 100.0 / total_reviews, 2) as percentage_of_no_reviews,
 actual_reviews_comment,
 round( actual_reviews_comment * 100.0 / total_reviews, 2) as percentage_of_actaual_review,

 negitive_review,
 round(negitive_review * 100.0 / total_reviews, 2) as percent_negative_review,
 good_review,
  round(good_review* 100.0 / total_reviews, 2) as percent_good_review,
 top_Rated,
 round(top_Rated* 100.0 / total_reviews, 2) as percent_top_rated_review, 
review_comment_message1,
review_creation_date,
 year,
 month,
 count(review_key) over (partition by year order by year desc) as year_reviews,
  round(count(review_key) over (partition by year order by year desc) * 100.0 / total_orders_reviewed, 2) as percentage_year_review,
 avg(review_score) over (partition by year order by year) as avg_year_score,
review_answer_timestamp,
order_delivered_customer_date,
avg_days_to_review,
avg_response_time_days
from aggregation_table
GO
===============================================================================

USE [olistdata]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


create view [dbo].[vw_sellers] as

 with sellers_table as (
 select 
 *,
 count(seller_id) over () as total_sellers,
  count(seller_id) over (partition by seller_city) as seller_by_city,
    count(seller_id) over (partition by seller_state) as seller_by_state
 from olist_sellers)

 select
 *,
 DENSE_RANK() over (order by seller_by_city desc) as ranking_city,
 round(seller_by_city * 100.0 / total_sellers, 2) as percentage_seller_city
 from sellers_table
GO
