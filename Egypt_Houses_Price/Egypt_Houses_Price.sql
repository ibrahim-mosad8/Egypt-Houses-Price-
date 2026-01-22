create table Egypt_Houses_Price (
Type varchar(50),
Price int,
Bedrooms int,
Bathrooms int,
Area int,
Furnished varchar(50),
Level varchar(50),
Compound varchar(50),
Payment_Option varchar(50),
Delivery_Date varchar(50),
Delivery_Term varchar(50),
City varchar(50)
)


drop table if exists Egypt_Houses_Price;

create table Egypt_Houses_Price (
    Type varchar(50),
    Price varchar(50),
    Bedrooms varchar(50),
    Bathrooms varchar(50),
    Area varchar(50),
    Furnished varchar(50),
    Level varchar(50),
    Compound varchar(50),
    Payment_Option varchar(50),
    Delivery_Date varchar(50),
    Delivery_Term varchar(50),
    City varchar(50)
);
bulk insert Egypt_Houses_Price from 'C:\Users\2bo3isha\Desktop\datasetes\Egypt_Houses_Price.csv'
with(
format = 'CSV',
firstrow = 2,
fieldterminator = ',',
rowterminator = '\n',
tablock
);

update Egypt_Houses_Price 
set Price = NULL
where Price = 'Unknown';

alter table Egypt_Houses_Price
alter column Price bigint;

update e
set e.Price = a.AvgPrice
from Egypt_Houses_Price e
join (
    select Type, avg(Price) as AvgPrice
    from Egypt_Houses_Price
    where Price is not null
    group by Type
) a
on e.Type = a.Type
where e.Price is null;

select * from Egypt_Houses_Price
where Price is null

select Type, count(*) as NullCount
from Egypt_Houses_Price
where Price is null
group by Type;

select * 
from Egypt_Houses_Price;

update Egypt_Houses_Price
set Price = (select avg(try_cast(Price as decimal(18,2))) from Egypt_Houses_Price where Price is not null)
where Price is null;

select distinct Compound from Egypt_Houses_Price

select * 
from Egypt_Houses_Price
where City = '(View phone number)'

update Egypt_Houses_Price
set City = 'Unknown'
where City = '(View phone number)'

select * 
from Egypt_Houses_Price
where Bedrooms is null

with cityBedroomMode as (
select City, Bedrooms, COUNT(*) as freq, ROW_NUMBER() over(partition by City order by count(*) desc) rn
from Egypt_Houses_Price where Bedrooms is not null
group by City, Bedrooms
)

update r
set Bedrooms = cmb.Bedrooms
from Egypt_Houses_Price r 
join cityBedroomMode cmb 
on r.City = cmb.City
where r.Bedrooms is null and cmb.rn = 1;

select City, Bedrooms, COUNT(*) as num
from Egypt_Houses_Price 
group by City, Bedrooms
order by City, num desc;
--Analysis

--Average price per city and prooerty type
select City, Type, AVG(Price) avg_price
from Egypt_Houses_Price
group by City, Type;

--Cities with high average price
select City, AVG(Price) avg_price
from Egypt_Houses_Price
group by City
having AVG(Price) > 3000000;

--Price ranking within each city
select City, Type, Price,
RANK() Over (partition by City order by Price desc) Price_rank
from Egypt_Houses_Price;

use Egypt_Houses_Price

--Most expensive property in each city 
with rankedPrices AS (
select *, ROW_NUMBER() over (partition by City order by Price desc) as rn 
from Egypt_Houses_Price
)
select * 
from rankedPrices
where rn = 1;

--average price by number of bedrooms
select Bedrooms, AVG(Price) avg_price
from Egypt_Houses_Price
group by Bedrooms
order by Bedrooms;

--Price difference from city average 
select City, Price, Price - AVG(price) over(partition by city) as diff_from_city_avg
from Egypt_Houses_Price;

--Cities with high property supply
select City, COUNT(*) as total_units
from Egypt_Houses_Price
group by City 
having COUNT(*) > 50

--price comparison within the same property type
select type, Price, avg(price) over(partition by type) as avg_type_price
, price - avg(price) over(partition by type) as diff
from Egypt_Houses_Price;

--most common compound per city
with compoundcount as (
select city, compound, count(*) as total_units,
ROW_NUMBER() over(partition by city order by count(*) desc) as rn
from Egypt_Houses_Price
group by City, compound 
)
select *
from compoundcount
where rn = 1

--price analysis by payment option
select payment_option,
min(price) min_price,
max(price) max_price,
avg(price) avg_price
from Egypt_Houses_Price
group by Payment_Option;

--above average priced properties 
SELECT *
FROM Egypt_Houses_Price r
WHERE Price > (
    SELECT AVG(Price)
    FROM Egypt_Houses_Price
    WHERE City = r.City
);

--price categorization 
select city, price, 
case 
when price < 2000000 then 'low'
when price between 2000000 and 4000000 then 'mediun'
else 'high'
end as price_category
from Egypt_Houses_Price

--top 3 most expensive properties per city 
WITH Price_Ranking AS (
    SELECT *, 
           DENSE_RANK() OVER(PARTITION BY City ORDER BY Price DESC) AS rn
    FROM Egypt_Houses_Price
)
SELECT *
FROM Price_Ranking
WHERE rn = 1;
