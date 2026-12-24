-- customers
insert into analytics_olist.customers (
    customer_id, customer_unique_id, customer_zip_code_prefix,
    customer_city, customer_state, latitude, longitude
)
with geo as (
    select
        geolocation_zip_code_prefix,
        avg(nullif(trim(geolocation_lat), '')::numeric) as latitude,
        avg(nullif(trim(geolocation_lng), '')::numeric) as longitude
    from raw_olist.geolocations
    group by geolocation_zip_code_prefix
)
select
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    g.latitude,
    g.longitude
from raw_olist.customers c
left join geo g
    on c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;

-- sellers
insert into analytics_olist.sellers (
    seller_id, seller_zip_code_prefix, seller_city, seller_state,
    latitude, longitude
)
with geo as (
    select
        geolocation_zip_code_prefix,
        avg(nullif(trim(geolocation_lat), '')::numeric) as latitude,
        avg(nullif(trim(geolocation_lng), '')::numeric) as longitude
    from raw_olist.geolocations
    group by geolocation_zip_code_prefix
)
select
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city,
    s.seller_state,
    g.latitude,
    g.longitude
from raw_olist.sellers s
left join geo g
    on s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;

-- products
insert into analytics_olist.products (
    product_id, product_category_name, product_name_length,
    product_description_length, product_photos_qty, product_weight_g,
    product_length_cm, product_height_cm, product_width_cm
)
select
    product_id,
    coalesce(nullif(trim(product_category_name), ''), 'unknown'),
    nullif(trim(product_name_lenght), '')::integer,
    nullif(trim(product_description_lenght), '')::integer,
    nullif(trim(product_photos_qty), '')::integer,
    case
        when nullif(trim(product_weight_g), '') is null or trim(product_weight_g) = '0' then null
        else trim(product_weight_g)::numeric
    end,
    nullif(trim(product_length_cm), '')::numeric,
    nullif(trim(product_height_cm), '')::numeric,
    nullif(trim(product_width_cm), '')::numeric
from raw_olist.products;

-- orders
insert into analytics_olist.orders (
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date
)
select
    order_id,
    customer_id,
    lower(trim(order_status)),
    nullif(trim(order_purchase_timestamp), '')::timestamp,
    nullif(trim(order_approved_at), '')::timestamp,
    nullif(trim(order_delivered_carrier_date), '')::timestamp,
    nullif(trim(order_delivered_customer_date), '')::timestamp,
    nullif(trim(order_estimated_delivery_date), '')::timestamp
from raw_olist.orders;

-- order items
insert into analytics_olist.order_items (
    order_id, order_item_id, product_id, seller_id,
    shipping_limit_date, price, freight_value
)
select
    order_id,
    nullif(trim(order_item_id), '')::integer,
    product_id,
    seller_id,
    nullif(trim(shipping_limit_date), '')::timestamp,
    nullif(trim(price), '')::numeric,
    nullif(trim(freight_value), '')::numeric
from raw_olist.order_items;

-- payments
insert into analytics_olist.payments (
    order_id, payment_sequential, payment_type,
    payment_installments, payment_value
)
select
    order_id,
    nullif(trim(payment_sequential), '')::integer,
    case
        when lower(trim(payment_type)) = 'not_defined' or nullif(trim(payment_type), '') is null
        then 'unknown'
        else lower(trim(payment_type))
    end,
    nullif(trim(payment_installments), '')::integer,
    nullif(trim(payment_value), '')::numeric
from raw_olist.order_payments;

-- reviews
insert into analytics_olist.reviews (
    review_id, order_id, review_score, review_comment_title,
    review_comment_message, review_creation_date, review_answer_timestamp
)
select
    review_id,
    order_id,
    nullif(trim(review_score), '')::integer,
    nullif(trim(review_comment_title), ''),
    nullif(trim(review_comment_message), ''),
    nullif(trim(review_creation_date), '')::timestamp,
    nullif(trim(review_answer_timestamp), '')::timestamp
from raw_olist.order_reviews;
