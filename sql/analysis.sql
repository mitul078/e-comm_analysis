select * from analytics_olist.orders limit 2
select * from analytics_olist.order_items limit 2
select * from analytics_olist.customers limit 2
select * from analytics_olist.products limit 2
select * from analytics_olist.payments limit 2
select * from analytics_olist.reviews limit 2

-- Monthly Revenue
select 
	date_trunc('month',o.order_purchase_timestamp)::date as purchase_month,
	sum(oi.price)  as total_sales
from analytics_olist.order_items oi
inner join analytics_olist.orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by purchase_month
order by purchase_month

-- Monthly Growth
with monthly_sales as (
	select 
		date_trunc('month', o.order_purchase_timestamp)::date as purchase_month,
		sum(oi.price) as total_sales
	from analytics_olist.order_items oi
	inner join analytics_olist.orders o
	on oi.order_id = o.order_id
	where o.order_status='delivered'
	group by purchase_month
	order by purchase_month
	
),prev_sales as (
    select purchase_month,total_sales,lag(total_sales) over (order by purchase_month) as prev_month_sales
    from monthly_sales
)
select 
	purchase_month,
	total_sales,
	prev_month_sales,
	round(((total_sales - prev_month_sales)/nullif(prev_month_sales,0))::numeric * 100,2) as mom_growth_pct
from prev_sales
order by purchase_month

-- Top 5 Customers
with customer_sales as (
	select c.customer_unique_id, count(distinct o.order_id) as total_orders, sum(oi.price) as total_sales
	from analytics_olist.customers c
	inner join analytics_olist.orders o
	on c.customer_id = o.customer_id
	inner join analytics_olist.order_items oi
	on o.order_id= oi.order_id
	where o.order_status = 'delivered'
	group by c.customer_unique_id
	order by total_sales desc limit 5
)select * from customer_sales

-- Repeat Customer Rate
with customer_orders as (
	select c.customer_unique_id,count(distinct o.order_id) as total_orders
	from analytics_olist.customers c
	inner join analytics_olist.orders o
	on c.customer_id = o.customer_id
	where o.order_status = 'delivered'
	group by c.customer_unique_id
),
customer_type as (
	select customer_unique_id,total_orders,
		case 
			when total_orders > 1 then 'Repeat Customer'
			else 'One-Time Customer'
		end as customer_type
	from customer_orders
)
select
	count(*) filter (where  customer_type = 'Repeat Customer') as repeat_customers,
	count(*) filter (where customer_type = 'One-Time Customer') as one_time_customers,
	count(*) as total_customers,

	round(count(*) filter(where customer_type = 'Repeat Customer')::numeric / nullif(count(*),0) * 100,2) as repeat_customer_rate
from customer_type


-- Top 5 Product Category
select p.product_category_name , sum(oi.price) as total_sales
from analytics_olist.order_items oi
inner join analytics_olist.products p
on oi.product_id = p.product_id
inner join analytics_olist.orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by p.product_category_name
order by total_sales desc limit 5

-- Monthly Orders by Status
select 
	date_trunc('month', order_purchase_timestamp)::date as purchase_month,
	count(order_id) as total_orders,
	count(order_id) filter (where order_status = 'delivered') as delivered_orders,
	count(order_id) filter (where order_status = 'canceled') as canceled_orders,
	count(order_id) filter (where order_status = 'shipped') as shipped_orders,

	round(count(order_id) filter (where order_status = 'delivered')::numeric / nullif(count(order_id),0) * 100,2) as success_delivered_rate
from analytics_olist.orders
group by purchase_month
order by purchase_month

-- AOV by Payment Type
select 
	p.payment_type,count(distinct o.order_id) as total_orders, sum(p.payment_value) as total_payments, round(sum(p.payment_value)::numeric / nullif(count(distinct o.order_id),0),2) as aov
from analytics_olist.payments p
inner join analytics_olist.orders o
on p.order_id = o.order_id
where o.order_status = 'delivered'
group by p.payment_type
order by aov desc

-- Average Delivery Time by Month
select 
	date_trunc('month', order_purchase_timestamp)::date as order_month,
	count(distinct order_id) as total_orders,
	round(avg(extract(EPOCH from (order_delivered_customer_date - order_purchase_timestamp))/86400.0)::numeric,2) as avg_delivery_days
from analytics_olist.orders
where order_status = 'delivered'
group by order_month
order by order_month


-- Late Delivery
select 
	date_trunc('month', order_purchase_timestamp)::date as order_month,
	count(distinct order_id) as total_delivered_orders,
	count(order_id) filter(where order_delivered_customer_date > order_estimated_delivery_date) as late_orders,
	count(order_id) filter(where order_delivered_customer_date <= order_estimated_delivery_date) as on_time_orders,
	round(count(order_id) filter(where order_delivered_customer_date > order_estimated_delivery_date)::numeric / nullif(count(distinct order_id),0) * 100,2) as late_orders_rate
from analytics_olist.orders 
where order_status = 'delivered'
group by order_month
order by order_month

-- Top 5 Sellers by Revenue
select 
	s.seller_id,count(distinct o.order_id) as total_orders,count(oi.order_item_id) as products_sold , sum(oi.price) as total_sales
from analytics_olist.sellers s
inner join analytics_olist.order_items oi
on s.seller_id = oi.seller_id
inner join analytics_olist.orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by s.seller_id
order by total_sales desc limit 5

-- Top 10 Customers
select c.customer_unique_id, count(distinct o.order_id) as total_orders, sum(oi.price) as total_sales, round(sum(oi.price)::numeric/nullif(count(distinct o.order_id),0),2) as aov
from analytics_olist.order_items oi
inner join analytics_olist.orders o
on oi.order_id = o.order_id
inner join analytics_olist.customers c
on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_sales desc limit 10

-- Top 10 Products
select p.product_id, p.product_category_name,count(oi.order_item_id) as unit_sold, count(distinct o.order_id) as total_orders,sum(oi.price) as revenue, round(sum(oi.price)::numeric/nullif(count(oi.order_item_id),0),2) as avg_price
from analytics_olist.products p
inner join analytics_olist.order_items oi
on p.product_id = oi.product_id
inner join analytics_olist.orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by p.product_id,p.product_category_name
order by revenue desc limit 10

-- Product Category Performance
select p.product_category_name,count(oi.order_item_id) as unit_sold, count(distinct o.order_id) as total_orders,sum(oi.price) as revenue, round(sum(oi.price)::numeric/nullif(count(oi.order_item_id),0),2) as avg_price
from analytics_olist.products p
inner join analytics_olist.order_items oi
on p.product_id = oi.product_id
inner join analytics_olist.orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by p.product_category_name
order by revenue desc limit 10

-- Payment Method Analysis
select p.payment_type,count(p.payment_sequential) as transactions,count(distinct o.order_id) as orders, sum(p.payment_value) as payment_value, round(sum(p.payment_value)::numeric/nullif(count(distinct p.payment_sequential),0),2) as avg_payment
from analytics_olist.payments p
inner join analytics_olist.orders o
on p.order_id  = o.order_id
where o.order_status = 'delivered'
group by p.payment_type
order by payment_value desc

-- Review Score Analysis
with order_category as (
	select distinct oi.order_id, p.product_category_name
	from analytics_olist.order_items oi
	inner join analytics_olist.products p
	on oi.product_id = p.product_id
)
select oc.product_category_name, count(*) as total_reviews, round(avg(r.review_score)::numeric,2) as avg_review, count(*) filter(where r.review_score in (4,5)) as positive_review, count(*) filter(where r.review_score in (1,2)) as negative_review
from order_category oc
inner join analytics_olist.reviews r
on oc.order_id= r.order_id
inner join analytics_olist.orders o
on r.order_id = o.order_id
where o.order_status = 'delivered'
group by oc.product_category_name
order by avg_review desc limit 10

-- Payment Type Revenue
select p.payment_type, sum(p.payment_value) as total_payment, round(sum(p.payment_value)::numeric/nullif(sum(sum(p.payment_value)) over(),0) * 100,2) as revenue_pct  
from analytics_olist.payments p
inner join analytics_olist.orders o
on p.order_id = o.order_id
where o.order_status = 'delivered'
group by p.payment_type
order by total_payment desc 

-- Running Monthly Revenue
with monthly_revenue as (
	select 
		date_trunc('month',o.order_purchase_timestamp)::date as order_month,
		sum(oi.price) as revenue
	from analytics_olist.order_items oi
	inner join analytics_olist.orders o
	on oi.order_id = o.order_id
	where o.order_status ='delivered'
	group by order_month	
)
select 
	order_month,
	revenue,
	sum(revenue) over (
		order by order_month
		rows between unbounded preceding and current row
	) as running_total
from monthly_revenue
order by order_month

-- Top 3 Products in each Category
with product_revenue as (
	select 
		p.product_id,
		p.product_category_name,
		sum(oi.price) as total_sales 
	from analytics_olist.order_items oi
	inner join analytics_olist.products p
	on oi.product_id = p.product_id
	inner join analytics_olist.orders o
	on oi.order_id = o.order_id
	where o.order_status ='delivered'
	group by p.product_id,p.product_category_name
),rank_products as (
	select product_id,product_category_name,total_sales,row_number() over(partition by product_category_name order by total_sales desc) as product_rank
	from product_revenue
)
select * from rank_products
where product_rank <=3
order by product_category_name,product_rank


-- Find Customers who never placed Order
select c.customer_unique_id,c.customer_id
from analytics_olist.customers c
left join analytics_olist.orders o
on c.customer_id = o.customer_id
where o.order_id is null

-- Customer Spending above Average
with customer_revenue as (
	select c.customer_unique_id, sum(oi.price) as total_sales
	from analytics_olist.order_items oi
	inner join analytics_olist.orders o
	on oi.order_id = o.order_id
	inner join analytics_olist.customers c
	on o.customer_id = c.customer_id
	where o.order_status = 'delivered'
	group by c.customer_unique_id
),average_sales as (
	select avg(total_sales) as avg_sales
	from customer_revenue
)
select * from customer_revenue
cross join average_sales 
where total_sales > avg_sales
order by total_sales desc

-- Customer's First and Latest 
select 
	c.customer_unique_id, count(distinct o.order_id) as total_orders, min(o.order_purchase_timestamp)::date as first_order_date, max(o.order_purchase_timestamp)::date as latest_order_date,  max(o.order_purchase_timestamp)::date - min(o.order_purchase_timestamp)::date as days_between
from analytics_olist.orders o
inner join analytics_olist.customers c
on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_orders desc

-- Revenue by Order Status
select  o.order_status, count(distinct o.order_id) as total_orders, sum(oi.price) as total_revenue, round(sum(oi.price)::numeric/nullif(count(distinct o.order_id),0),2) as aov
from analytics_olist.order_items oi
inner join analytics_olist.orders o
on oi.order_id = o.order_id
group by o.order_status
order by total_revenue desc

-- Optimization
CREATE INDEX idx_orders_status
ON analytics_olist.orders(order_status);

EXPLAIN ANALYZE
SELECT *
FROM analytics_olist.orders
WHERE order_status = 'delivered';

EXPLAIN ANALYZE
SELECT
    order_id,
    order_status
FROM analytics_olist.orders
WHERE order_status = 'delivered';

EXPLAIN ANALYZE
SELECT *
FROM analytics_olist.orders
WHERE order_status = 'canceled';

-- Monthly Top 3 Product Category
with monthly_revenue as (
	select date_trunc('month', o.order_purchase_timestamp)::date as order_month,p.product_category_name,count(distinct o.order_id) as total_orders,count(oi.order_item_id) as units, sum(oi.price) as revenue
	from analytics_olist.order_items oi
	inner join analytics_olist.orders o
	on oi.order_id = o.order_id
	inner join analytics_olist.products p
	on oi.product_id = p.product_id
	where o.order_status = 'delivered'
	group by order_month, p.product_category_name
),
ranked_category as (
	select order_month, product_category_name,total_orders,units, revenue,dense_rank() over(partition by order_month order by revenue desc) as category_rank
	from monthly_revenue
)
select * from ranked_category
where category_rank <=3
order by order_month, category_rank