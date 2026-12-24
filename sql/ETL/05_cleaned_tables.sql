create table analytics_olist.customers (
    customer_id text primary key,
    customer_unique_id text,
    customer_zip_code_prefix text,
    customer_city text,
    customer_state text,
    latitude numeric(10,6),
    longitude numeric(10,6)
);
create table analytics_olist.products (
    product_id text primary key,
    product_category_name text,
    product_name_length int,
    product_description_length int,
    product_photos_qty int,
    product_weight_g numeric(12,2),
    product_length_cm numeric(10,2),
    product_height_cm numeric(10,2),
    product_width_cm numeric(10,2)
);
create table analytics_olist.sellers (
    seller_id text primary key,
    seller_zip_code_prefix text,
    seller_city text,
    seller_state text,
    latitude numeric(10,6),
    longitude numeric(10,6)
);
create table analytics_olist.orders (
    order_id text primary key,
    customer_id text references analytics_olist.customers(customer_id),
    order_status text,
    order_purchase_timestamp timestamp,
    order_approved_at timestamp,
    order_delivered_carrier_date timestamp,
    order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp
);
create table analytics_olist.order_items (
    order_id text references analytics_olist.orders(order_id),
    order_item_id int primary key,
    product_id text references analytics_olist.products(product_id),
    seller_id text references analytics_olist.sellers(seller_id),
    shipping_limit_date timestamp,
    price numeric(12,2),
    freight_value numeric(12,2)
);
create table analytics_olist.payments (
    order_id text references analytics_olist.orders(order_id),
    payment_sequential int primary key,
    payment_type text,
    payment_installments int,
    payment_value numeric(12,2)
);
create table analytics_olist.reviews (
    review_id text primary key,
    order_id text references analytics_olist.orders(order_id),
    review_score int,
    review_comment_title text,
    review_comment_message text,
    review_creation_date timestamp,
    review_answer_timestamp timestamp
);
