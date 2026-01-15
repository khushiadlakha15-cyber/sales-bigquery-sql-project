SELECT  *
FROM `inspired-bebop-445811-e7.sales.sales_data`
where Region = 'East';
# total orders
select count(*)
from `inspired-bebop-445811-e7.sales.sales_data`;
# distict sales channel
SELECT DISTINCT(SalesChannel)
from `inspired-bebop-445811-e7.sales.sales_data`;
#total sales amount
SELECT round(sum(Sales), 2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`;
# average discount given
SELECT AVG(Discount) AS AVERAGE_DISCOUNT
from `inspired-bebop-445811-e7.sales.sales_data`
WHERE Discount IS NOT NULL;
# total quantity sold
SELECT SUM(Quantity) as quantity_sold
from `inspired-bebop-445811-e7.sales.sales_data`;
#returned orders
SELECT * 
FROM `inspired-bebop-445811-e7.sales.sales_data`
WHERE Return = 1;
# total sales by region and product category
SELECT Region, ProductCategory, round(sum(sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
WHERE lower(Region) != 'nan'
group by Region, ProductCategory
order by Region;
# avg satisfaction score per region
SELECT Region, round(avg(SatisfactionScore),2) as avg_satisfaction_score
from `inspired-bebop-445811-e7.sales.sales_data`
group by Region;
# number of orders per sales channel
SELECT SalesChannel, count(*) as total_orders
from `inspired-bebop-445811-e7.sales.sales_data`
group by SalesChannel;
# total sales per payment method
SELECT PaymentMethod, round(Sum(Sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by PaymentMethod;
# region with highest total sales
SELECT Region, round(sum(sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
WHERE lower(Region) != 'nan'
group by Region
order by total_sales DESC
LIMIT 1;
# COUNT RETURNED ORDERS PER PRODUCT CATEGORY
SELECT ProductCategory, count(*) as orders_returned
from `inspired-bebop-445811-e7.sales.sales_data`
where return = 1
group by ProductCategory
order by ProductCategory;
# monthly sales trend
select EXTRACT(MONTH FROM Date) as month,FORMAT_TIMESTAMP('%B', Date) as month_name, round(sum(Sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by month, month_name
order by month, month_name;
# year wise total sales
SELECT EXTRACT(YEAR FROM Date) as year, round(sum(Sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by year
order by year;
# number of orders per weekday
SELECT EXTRACT(DAYOFWEEK FROM Date) as day_of_week, round(sum(Sales),2) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by day_of_week
order by day_of_week;
# first and last orderdate
SELECT min(Date)as first_order_date, max(Date)as last_order_date
from `inspired-bebop-445811-e7.sales.sales_data`;
# total sales in last 30 days
select Sum(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
where EXTRACT(DATE from Date) between '2024-09-01' AND '2024-09-30';
# REGION WITH TOTAL SALES > 50000
SELECT Region, SUM(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by Region
having total_sales > 50000.00;
#PROD CATEG WITH AVG DISCOUNT > 0.2
select ProductCategory, AVG(Discount) as avg_discount
from `inspired-bebop-445811-e7.sales.sales_data`
group by ProductCategory
having Avg_discount > 0.2;
#CUSTOMERS WHO PLACED MORE THAN 5 ORDERS
select DISTINCT(CustomerID) AS customers, count(*) as number_of_orders
from `inspired-bebop-445811-e7.sales.sales_data`
group by customers
having number_of_orders >5;
#SALES CHANNELS HAVING MORE THAN 1000 ORDERS.
SELECT SalesChannel, count(*) as orders
from `inspired-bebop-445811-e7.sales.sales_data`
group by SalesChannel
having orders > 1000;

#CUSTOMERS WITH TOTAL SALES > OVERALL AVG SALES
select CustomerID, Sum(Sales) AS total_Sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by CustomerID
having total_Sales > (select avg(Sales) from `inspired-bebop-445811-e7.sales.sales_data`);
#REGION WITH MAX AVG SATISFACTION SCORE
SELECT Region, AVG(SatisfactionScore) as avg_satisfaction_score
from `inspired-bebop-445811-e7.sales.sales_data`
group by Region
order by avg_satisfaction_score DESC
limit 1;
#PRODUCTS WITH SALES HIGHER THAN AVG SALES OF THEIR CATEGORY
SELECT p.ProductID,p.ProductCategory,p.Sales
from `inspired-bebop-445811-e7.sales.sales_data` p 
JOIN (Select ProductCategory, Avg(Sales) as Avg_Sales from `inspired-bebop-445811-e7.sales.sales_data`
group by ProductCategory) AS ca on p.ProductCategory = ca.ProductCategory
where p.Sales > ca.Avg_Sales;
# CUSTOMERS WHO NEVER RETURNED A PRODUCT
SELECT (CustomerID)
from  `inspired-bebop-445811-e7.sales.sales_data`
group by CustomerID
having SUM(Return) = 0;
#rank regions by total sales
select Region, Sum(Sales) as total_sales, RAnk()over(order by sum(Sales) DESC) as rank
from `inspired-bebop-445811-e7.sales.sales_data`
where Region != 'nan'
group by Region;
# running total of sales. by date
with daily_sales as (select EXTRACT(DATE FROM Date) as date, sum(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by date)
select date, total_sales, sum(total_sales) over(order by date) as running_total
from daily_sales;
# top 3 customers by total sales
with sales_cust as (select CustomerID, sum(Sales) as total_sales 
from `inspired-bebop-445811-e7.sales.sales_data`
group by CustomerID)
select CustomerID,total_sales
from sales_cust
order by total_sales DESC 
limit 3;
#highest sale per product category
with product_sales as (select ProductCategory,ProductID, Sum(sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by ProductCategory,ProductID),
ranked as(select *, Rank()over(PARTITION BY ProductCategory order by total_sales DESC) as rank_product
from product_sales)
SELECT ProductCategory,ProductID, ranked.total_sales
from ranked
where rank_product = 1; 

# rank customers within each region by sales
with customer_region as (select Region,CustomerID, Sum(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
where Region !='nan' AND Sales IS NOT NULL
group by Region, CustomerID),
Ranked as (Select *, dense_rank()over(PARTITION BY Region order by total_sales Desc) as rnk from customer_region)
select * from ranked
order by Region,rnk;
# find 2nd highest sale per region
with region_sales as(
  select Region, Sum(Sales) as total_Sales
  from `inspired-bebop-445811-e7.sales.sales_data`
  where Region !='nan'
  group by Region),
  ranked as(SELECT *, DENSE_Rank()over( order by total_sales DESC) as rnk from region_sales)
  select * from ranked
  where rnk=2;
#which region has highest return rate?
select Region, Avg(Return) as return_rate
from `inspired-bebop-445811-e7.sales.sales_data`
where Region !='nan'
group by Region
order by return_rate Desc;
#does higher discount leads to higher sales
select Max(Discount), MAX(Sales)
from `inspired-bebop-445811-e7.sales.sales_data`;
#which payment method generates higher revenue?
select PaymentMethod, sum(Quantity) as total_quantity, Sum(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by PaymentMethod
order by total_sales Desc;
#which customer type is most profitable?
Select CustomerType, Sum(Sales) as total_sales
from `inspired-bebop-445811-e7.sales.sales_data`
group by CustomerType
order by total_sales DESC;
# identify low satisfaction product categories avg score < 3
select ProductCategory, AVG(SatisfactionScore) as avg_satisfaction_score
from `inspired-bebop-445811-e7.sales.sales_data`
group by ProductCategory
having avg_satisfaction_score <3;
