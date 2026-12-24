select 'customers' as table_name, count(*) as row_count from raw_olist.customers
union all select 'geolocations', count(*) from raw_olist.geolocations
union all select 'order_items', count(*) from raw_olist.order_items
union all select 'order_payments', count(*) from raw_olist.order_payments
union all select 'order_reviews', count(*) from raw_olist.order_reviews
union all select 'orders', count(*) from raw_olist.orders
union all select 'products', count(*) from raw_olist.products
union all select 'sellers', count(*) from raw_olist.sellers
order by table_name;

-- for customers
select customer_id, count(*) as duplicate_count
from raw_olist.customers
group by customer_id
having count(*) > 1;

select
    count(*) as total_records,
    count(*) filter (where customer_id is null or trim(customer_id) = '') as missing_customer_id,
    count(*) filter (where customer_unique_id is null or trim(customer_unique_id) = '') as missing_unique_id
from raw_olist.customers;


-- for orders
select order_id, count(*) as duplicate_count
from raw_olist.orders
group by order_id
having count(*) > 1;

select
    count(*) as total_orders,
    count(*) filter (where order_delivered_customer_date is null or trim(order_delivered_customer_date) = '') as missing_delivery_date
from raw_olist.orders;

-- for order_items
select order_id, order_item_id, count(*) as duplicate_count
from raw_olist.order_items
group by order_id, order_item_id
having count(*) > 1;

select
    count(*) filter (where order_id is null or trim(order_id) = '') as missing_order_id,
    count(*) filter (where product_id is null or trim(product_id) = '') as missing_product_id,
    count(*) filter (where seller_id is null or trim(seller_id) = '') as missing_seller_id,
    count(*) filter (where price is null or trim(price) = '') as missing_price,
    count(*) filter (where freight_value is null or trim(freight_value) = '') as missing_freight
from raw_olist.order_items;

-- for payments
select order_id, payment_sequential, count(*) as duplicate_count
from raw_olist.order_payments
group by order_id, payment_sequential
having count(*) > 1;

-- for reviews
select review_id, count(*) as duplicate_count
from raw_olist.order_reviews
group by review_id
having count(*) > 1;

select review_id, order_id, count(*) as duplicate_count
from raw_olist.order_reviews
group by review_id, order_id
having count(*) > 1;

-- for products
select product_id, count(*) as duplicate_count
from raw_olist.products
group by product_id
having count(*) > 1;

select
    count(*) as total_records,
    count(*) filter (where product_id is null or trim(product_id) = '') as missing_product_id,
    count(*) filter (where product_category_name is null or trim(product_category_name) = '') as missing_category,
    count(*) filter (where product_weight_g is null or trim(product_weight_g) = '') as missing_weight,
    count(*) filter (where product_length_cm is null or trim(product_length_cm) = '') as missing_length,
    count(*) filter (where product_height_cm is null or trim(product_height_cm) = '') as missing_height,
    count(*) filter (where product_width_cm is null or trim(product_width_cm) = '') as missing_width
from raw_olist.products;

-- for sellers
select seller_id, count(*) as duplicate_count
from raw_olist.sellers
group by seller_id
having count(*) > 1;

select count(*) as total_records, count(*) filter(where seller_id is null or trim(seller_id)='') as missing_seller_id
from raw_olist.sellers
