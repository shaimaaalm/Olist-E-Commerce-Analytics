/*
==========================================================================
load tables 
==========================================================================
*/

bulk insert dbo.olist_order_items
from 'C:\Users\Lenovo\Pictures\olist_order_items_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)

==========================================================================
  
bulk insert dbo.olist_product
from 'C:\Users\Lenovo\Pictures\olist_products_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)
==========================================================================

bulk insert dbo.olist_sellers
from 'C:\Users\Lenovo\Pictures\olist_sellers_dataset.csv'
with (
format = 'csv',
firstrow= 2,
fieldterminator = ',',
rowterminator = '0x0a'
)
==========================================================================

bulk insert dbo.olist_customers
from 'C:\Users\Lenovo\Pictures\olist_customers_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)
==========================================================================

bulk insert dbo.olist_orders
from 'C:\Users\Lenovo\Pictures\olist_orders_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)
==========================================================================

 bulk insert dbo.reviews_row
 from 'C:\Users\Lenovo\Pictures\olist_order_reviews_dataset.csv'
 with (
 format = 'csv',
 firstrow = 2,
 fieldterminator = ',',
 rowterminator = '0x0d0a'
 )
==========================================================================

insert into olist_reviews
select 
review_id,
order_id,
review_score,
review_comment_title,
review_comment_message,
review_creation_date,
review_answer_timestamp
from reviews_row
select *
from olist_reviews
==========================================================================

bulk insert dbo.olist_geolocation
from 'C:\Users\Lenovo\Pictures\Camera Roll\olist_geolocation_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)
==========================================================================

bulk insert dbo.olist_payments
from 'C:\Users\Lenovo\Pictures\olist_order_payments_dataset.csv'
with (
format = 'csv',
firstrow = 2,
fieldterminator = ',',
rowterminator = '0x0a'
)





