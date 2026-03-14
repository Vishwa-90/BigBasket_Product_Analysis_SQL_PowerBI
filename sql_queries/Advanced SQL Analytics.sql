use bigbasket_data;
-- 1) Window Functions
-- Rank brands within each category
select brand,category,count(*) as product_count,
rank() over(partition by category order by count(*) desc) as product_rank
from bigbasket
group by  brand,category
order by category,product_rank;

-- Dense rank products by discount %
select product,
category,
discount_percent,
dense_rank() over(partition by category order by discount_percent desc) as rank_by_discount_percent
from bigbasket
order by category,rank_by_discount_percent;

-- Top 5 products per category
with ranked_product as(
select product,category,rating,
row_number() over(partition by category order by rating desc) as rank_by_rating
from bigbasket)
select * from ranked_product
where rank_by_rating <= 5
order by category,rank_by_rating;

-- Moving average of ratings by price
select product,
sale_price,
rating,
avg(rating) over(order by sale_price rows between 2 preceding and current row) as rolling_avg_rating
from bigbasket
order by sale_price;

-- 2) Category Concentration Analysis
-- Market share of top 3 brands per category
-- Step 1: Calculate total sales for each brand within each category
with brand_sales as (
select brand,category,
sum(sale_price) as brand_revenue
from bigbasket
group by brand,category),
-- Step 2: Calculate total sales for the entire category
category_total as (
select category,
sum(sale_price) as category_revenue
from bigbasket
group by category),
-- Step 3: Calculate % Market Share and Rank brands within each category
market_share as (
select 
b.category,
b.brand,
b.brand_revenue,
(b.brand_revenue * 100.0 / c.category_revenue) as market_share_percent,
row_number() over(partition by b.category order by b.brand_revenue desc) as brand_rank
from brand_sales b
join category_total c
on b.category = c.category
) 
-- Step 4: Aggregate the Top 3 Brands to find the CR3 Concentration Index
select 
category,
round(sum(market_share_percent), 2) as cr3_concentration_index,
    GROUP_CONCAT(brand, ', ') as top_3_brands
from market_share
where brand_rank <= 3
group by category
order by cr3_concentration_index desc;

-- 3) Product Portfolio Optimization
-- Identify:
-- Low rating + High price products (Drop candidates)
select product,rating,sale_price
from bigbasket
where rating < 2.5
and sale_price >= 3500 ;

-- High rating + Low discount (Under-discounted products)
select product,sale_price,discount_amount
from bigbasket
where rating_bucket ='Excellent'
and discount_percent <= 5;

-- High discount + Low rating (Quality risk)
select product,sale_price,discount_amount,rating
from bigbasket
where rating < 2
and discount_percent >= 75;