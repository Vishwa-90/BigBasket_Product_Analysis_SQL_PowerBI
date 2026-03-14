use bigbasket_data;

-- 1) Data Quality Checks

-- Detect duplicate product records
select id, count(*) as dup_count
from bigbasket
group by id
having count(*) > 1; 
-- NO DUPLICATES FOUND

-- Identify null or missing values in pricing and rating columns
select * from bigbasket
where id is null or
sale_price is null or
market_price is null or
rating is null;
-- NO NULL VALUES FOUND

-- Validate negative or zero prices
select id, sale_price, market_price
from bigbasket
where sale_price > market_price or
sale_price <= 0 or
market_price <= 0;


-- 2) Cleaning Tasks

-- Standardize text columns (category, brand, type)
update bigbasket
set id = trim(id),
product = trim(product),
category = trim(category),
sub_category = trim(sub_category),
brand = trim(brand),
sale_price = trim(sale_price),
market_price = trim(market_price),
`type` = trim(`type`),
rating = trim(rating);

-- Remove or flag products where sale_price > market_price
select id, sale_price, market_price
from bigbasket
where sale_price > market_price;

-- 3) Data Type Validation
describe bigbasket;

-- Check rating scale consistency (1–5)
select distinct(rating) from bigbasket;
-- NO INCONSISTENCYS
