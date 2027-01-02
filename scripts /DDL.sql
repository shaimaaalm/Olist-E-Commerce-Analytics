/*
==========================================================================
DDL script: create tables
==========================================================================
script puropse:
this script create tables in the 'olisrdata', dropping existing tables 
if they already exist.
run this script to redefine the DDL strcture of tables
==========================================================================
*/

create table olist_order_items (
order_id varchar(100) not null,
order_item_id tinyint not null,
product_id varchar(100) not null,
seller_id varchar(100) not null,
shipping_limit_date date,
price decimal (10,2) ,
freight_value decimal (10,2) ,
constraint pk_order_item primary key (order_id, order_item_id),
constraint fk_product foreign key (product_id) references olist_product(product_id),
constraint fk_seller foreign key (seller_id) references olist_sellers (seller_id)
)

GO
  
create table olist_product (
product_id varchar (100) not null,
product_category_name varchar (100) not null,
product_name_lenght int,
product_description_lenght int,
product_photos_qty int,
product_weight_g int,
product_length_cm int,
product_height_cm int,
product_width_cm int,
constraint pk_product primary key(product_id)
)
alter table olist_product
alter column product_category_name varchar (100) 

GO

create table olist_sellers (
seller_id varchar(100) not null,
seller_zip_code_prefix int,
seller_city varchar(50),
seller_state varchar(50),
constraint pk_sellers primary key(seller_id) 
)
alter table olist_sellers with nocheck
add constraint fk_zip_code_seller foreign key(seller_zip_code_prefix) references olist_geolocation(geolocation_zip_code_prefix)

GO

 create table olist_customers (
 customer_id varchar(100) not null,
 customer_unique_id varchar(100) not null,
 customer_zip_code_prefix int,
 customer_city varchar(50),
 customer_state varchar(10),
 constraint pk_customer primary key(customer_id)
 )
 alter table olist_customers with nocheck
 add constraint fk_zip_code foreign key(customer_zip_code_prefix) references olist_geolocation(geolocation_zip_code_prefix)

GO

create table olist_orders (
order_id varchar (100) not null,
customer_id varchar(100) not null,
order_status varchar (50),
order_purchase_timestamp date,
order_approved_at date,
order_delivered_carrier_date date,
order_delivered_customer_date date,
order_estimated_delivery_date date,
constraint pk_order primary key(order_id),
constraint fk_customer foreign key(customer_id) references olist_customers (customer_id)
)

GO

create table reviews_row (
review_id varchar(100) not null,
order_id varchar(100) not null,
review_score tinyint,
review_comment_title varchar(100),
review_comment_message varchar(8000),
review_creation_date datetime,
review_answer_timestamp datetime
)

GO

create table olist_reviews (
review_key int primary key identity,
review_id varchar(100) not null,
order_id varchar(100) not null,
review_score tinyint,
review_comment_title varchar(100),
review_comment_message varchar(8000),
review_creation_date datetime,
review_answer_timestamp datetime ,
constraint fk_order foreign key(order_id) references olist_orders(order_id) 
)

GO


create table olist_geolocation (
geolocation_zip_code_prefix int,
geolocation_lat float,
geolocation_lng float,
geolocation_city varchar(50),
geolocation_state varchar(10),
constraint pk_zip_code primary key(geolocation_zip_code_prefix)
)

GO

create table olist_payments (
order_id varchar(100) not null,
payment_sequential tinyint not null,
payment_type varchar(50),
payment_installments tinyint,
payment_value float,
constraint pk_payment_order primary key(order_id, payment_sequential),
constraint fk_order_payment foreign key (order_id) references olist_orders(order_id)
)



