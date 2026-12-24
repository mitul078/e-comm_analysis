-- Orders and Customers
select count(*) as record
from raw_olist.orders o
left join raw_olist.customers c 
on o.customer_id = c.customer_id
where c.customer_id is null;

-- Order Items and Orders
select count(*) as record
from raw_olist.order_items oi
left join raw_olist.orders o 
on oi.order_id = o.order_id
where o.order_id is null;

-- Order Items and Products
select count(*) as record
from raw_olist.order_items oi
left join raw_olist.products p 
on oi.product_id = p.product_id
where p.product_id is null;

-- Order Items and Sellers
select count(*) as record
from raw_olist.order_items oi
left join raw_olist.sellers s 
on oi.seller_id = s.seller_id
where s.seller_id is null;

-- Payments and Orders
select count(*) as record
from raw_olist.order_payments p
left join raw_olist.orders o 
on p.order_id = o.order_id
where o.order_id is null;

-- Reviews and Orders
select count(*) as unmatched_reviews
from raw_olist.order_reviews r
left join raw_olist.orders o 
on r.order_id = o.order_id
where o.order_id is null;
