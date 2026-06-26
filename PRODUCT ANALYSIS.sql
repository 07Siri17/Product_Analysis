create database Product_Analysis;
use Product_Analysis;
show databases;
show tables;
select * from funnel_data;
-- Total no.of users
select count(distinct(user_id)) as total_users from funnel_data;
-- New Users Count
select count(distinct(user_id)) as Total_new_users from funnel_data where user_type = "New";
-- Returning Users Count
select count(distinct(user_id)) as Total_Returning_users from funnel_data where user_type = "Returning";
-- Total Product Views
SELECT Count(viewed_product) AS total_product_views
FROM funnel_data where viewed_product = "Yes";
-- Conversion Rate
SELECT 
    (COUNT(CASE WHEN purchase_completed = "Yes" THEN 1 END) * 100.0 / COUNT(*)) AS conversion_rate
FROM funnel_data;
-- Added to Cart rate
SELECT 
    (COUNT(CASE WHEN added_to_cart = "Yes" THEN 1 END) * 100.0 / COUNT(*)) AS add_to_cart_rate
FROM funnel_data;
-- Total users visited website
select count(distinct(user_id)) as total_users_visited from funnel_data where visited_website = "Yes";
-- Total users viewed product
select count(distinct(user_id)) as total_users_viewed from funnel_data where viewed_product = "Yes";
-- Total users added to cart
select count(distinct(user_id)) as total_users_added_cart from funnel_data where added_to_cart = "Yes";
-- Total checkouts
select count(distinct(user_id)) as total_checkouts from funnel_data where checkout_started = "Yes";
-- Total purchases
select count(distinct(user_id)) as total_purchases from funnel_data where purchase_completed = "Yes";
-- Conversion rate according to device
SELECT 
    device,
    COUNT(DISTINCT session_id) AS total_visits,
    COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS conversions,
    (CAST(COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS FLOAT) 
     / NULLIF(COUNT(DISTINCT session_id), 0)) * 100 AS conversion_rate
FROM funnel_data
GROUP BY device;
-- Regional analysis
SELECT 
    region,
    COUNT(DISTINCT session_id) AS total_visits,
    COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS conversions,
    (CAST(COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS FLOAT) 
     / NULLIF(COUNT(DISTINCT session_id), 0)) * 100 AS conversion_rate
FROM funnel_data
GROUP BY region;
-- Channel analysis
SELECT 
    channel,
    COUNT(DISTINCT session_id) AS total_visits,
    COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS conversions,
    (CAST(COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS FLOAT) 
     / NULLIF(COUNT(DISTINCT session_id), 0)) * 100 AS conversion_rate
FROM funnel_data
GROUP BY channel;
-- Top 10% with highest Order Value
SELECT user_id, order_value
FROM (
    SELECT 
        user_id,  
        order_value,
        PERCENT_RANK() OVER (ORDER BY order_value DESC) AS pct_rank
    FROM funnel_data
) AS ranked_users
WHERE pct_rank <= 0.10;
-- Top 10% revenue generators
SELECT user_id, revenue
FROM (
    SELECT 
        user_id,  
        revenue,
        PERCENT_RANK() OVER (ORDER BY revenue DESC) AS pct_rank
    FROM funnel_data
) AS ranked_users
WHERE pct_rank <= 0.10 limit 10;
-- One time Users
SELECT user_id
FROM funnel_data
GROUP BY user_id
HAVING COUNT(session_id) = 1;



-- Which channel generates the highest revenue?
select 
channel, sum(revenue) as revenue 
from funnel_data 
group by channel order by revenue desc;

-- Which device converts best?
SELECT 
    device,
    COUNT(DISTINCT session_id) AS total_visits,
    COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS conversions,
    (CAST(COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS FLOAT) 
     / NULLIF(COUNT(DISTINCT session_id), 0)) * 100 AS conversion_rate
FROM funnel_data
GROUP BY device;

-- Which region converts best?
SELECT 
    region,
    COUNT(DISTINCT session_id) AS total_visits,
    COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS conversions,
    (CAST(COUNT(DISTINCT CASE WHEN purchase_completed = "Yes" THEN session_id END) AS FLOAT) 
     / NULLIF(COUNT(DISTINCT session_id), 0)) * 100 AS conversion_rate
FROM funnel_data
GROUP BY region;

-- What is the drop-off rate from product view to cart?
SELECT 
    (COUNT(CASE WHEN viewed_product = 'Yes' AND added_to_cart = 'No' THEN 1 END) * 100.0) 
    / COUNT(CASE WHEN viewed_product = 'Yes' THEN 1 END) AS drop_off_rate
FROM funnel_data;

--  What is the drop-off rate from cart to checkout?
SELECT 
    (COUNT(CASE WHEN added_to_cart = 'Yes' AND checkout_started = 'No' THEN 1 END) * 100.0) 
    / COUNT(CASE WHEN added_to_cart = 'Yes' THEN 1 END) AS drop_off_rate
FROM funnel_data;

-- What is the drop-off rate from checkout to purchase?
SELECT 
    (COUNT(CASE WHEN checkout_started = 'Yes' AND purchase_completed = 'No' THEN 1 END) * 100.0) 
    / COUNT(CASE WHEN checkout_started = 'Yes' THEN 1 END) AS drop_off_rate
FROM funnel_data;

-- What is the average revenue per user?
select
	avg(revenue) as avg_revenue_per_user 
from funnel_data;

-- How does revenue trend over time?
select
	date,sum(revenue) as revenue
from funnel_data
group by date
order by date;

-- Which users generate the most revenue?
SELECT user_id, SUM(revenue) AS total_revenue
FROM funnel_data
GROUP BY user_id
ORDER BY total_revenue DESC
LIMIT 10;

-- How many users visited only once?
SELECT COUNT(user_id) AS one_time_users
FROM (
    SELECT user_id
    FROM funnel_data
    GROUP BY user_id
    HAVING COUNT(session_id)=1
) t;
