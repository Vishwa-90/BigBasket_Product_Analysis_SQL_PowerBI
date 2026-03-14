use bigbasket_data;

-- Exploratory Data Analysis (EDA)

-- 1) Univariate Analysis
-- Distribution of products by category and sub-category
select category, sub_category, count(*) as product_count,
round(count(*)*100/sum(count(*))over(partition by category),2) as percent_within_category
from bigbasket
group by category, sub_category
order by category, percent_within_category;

-- Price distribution (sale_price & market_price)
select
    category,
    sub_category,
    case
        when sale_price < 1000 then 'Low Cost(Below 1000)'
        when sale_price between 1000 and 3000 then 'Average Cost(1000–3000)'
        when sale_price between 3001 and 6000 then 'High Cost(3001–6000)'
        else 'Expensive(600+)'
    end as sale_price_bucket,
    count(*) as product_count
from bigbasket
group by category, sub_category, sale_price_bucket
order by category, sub_category, product_count desc;

-- Rating frequency distribution
select category,sub_category,
min(rating),
max(rating),
round(avg(rating),2) as avg_rating
from bigbasket
group by category,sub_category
order by category;

select category, sub_category,
case
when rating < 2 then 'Poor'
when rating between 2 and 3  then 'Average'
else 'Good'
end as rating_category,
count(*) as product_count
from bigbasket
group by category,sub_category,rating_category
order by category,sub_category,product_count;

-- Brand-wise product count
select brand, product, count(*) as brand_by_product_count
from bigbasket
group by brand, product
order by brand;


-- 2) Bivariate Analysis
-- Average rating by category
select category, round(avg(rating),2) as avg_rating
from bigbasket
group by category
order by round(avg(rating),2) desc;

-- Price comparison across categories
select
    category,
    round(avg(sale_price), 2) as avg_sale_price,
    round(
        avg(sale_price) - avg(avg(sale_price)) over (),
        2
    ) as diff_from_overall_avg,
    rank() over (order by avg(sale_price) desc) as price_rank
from bigbasket
group by category;

-- Brand vs average discount
select
    brand,
    round(avg(market_price - sale_price), 2) as avg_discount_amount
from bigbasket
group by brand
order by avg_discount_amount desc;

-- Sub-category vs product count
select product, sub_category, count(*) as product_count
from bigbasket
group by product,sub_category;


-- 3) Multivariate Analysis
-- Category + brand vs average rating
select brand, category, round(avg(rating)) as avg_rating
from bigbasket
group by brand,category
order by round(avg(rating)) desc;

-- Category + price range vs demand
select category,
min(sale_price) as min_sale_price,
max(sale_price)as max_sale_price,
avg(sale_price)as avg_sale_price
from bigbasket
group by category
order by avg(sale_price) desc;

-- High discount & high rating product segments
select product,rating,
round((market_price - sale_price)/market_price*100,2) as discount_percent
from bigbasket
where round((market_price - sale_price)/market_price*100,2) >= 70 and
rating >= 4
order by round((market_price - sale_price)/market_price*100,2) desc;