use bigbasket_data;

-- 1) Discount Amount
alter table bigbasket
add column discount_amount int;

update bigbasket
set 
discount_amount = COALESCE(market_price,0) - COALESCE(sale_price,0);

-- 2) Discount Percentage
alter table bigbasket
add column discount_percent decimal(10,2);

update bigbasket
set
discount_percent = ((COALESCE(market_price,0) - COALESCE(sale_price,0)) / nullif(market_price,0)) * 100;

-- 3) Rating Bucket
-- 0–2 → Low
-- 2–3.5 → Average
-- 3.5–4.5 → Good
-- 4.5+ → Excellent
alter table bigbasket
add column rating_bucket varchar(10);

update bigbasket
set 
rating_bucket =  case 
when rating >= 0 and rating < 2 then 'Low'
when rating >= 2 and rating < 3.5 then 'Average'
when rating >= 3.5 and rating < 4.5 then 'Good'
else 'Excellent'
end;
 
-- 4) Price Segment
-- Budget
-- Mid-range
-- Expensive
-- Premium
alter table bigbasket
add column price_segment varchar(10);

update bigbasket
set
price_segment = case 
when sale_price <= 1000 then 'Budget'
when sale_price > 1000 and sale_price <= 2500 then 'Mid-Range'
when sale_price > 2500 and sale_price <= 4500 then 'Expensive'
else 'Premium'
end;

select * from bigbasket;