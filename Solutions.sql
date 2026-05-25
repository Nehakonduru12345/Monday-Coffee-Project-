---Monday Coffee Data Analysis-
SELECT * FROM City;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Sales;


--Report & Data Analysis
 
--Q.1 Coffee Consumers Count
--How many people in each city are estimated to consume coffee,given that 25% of the population does?


SELECT city_name,
       ROUND(
       (population * 0.25)/1000000,
	   2) as Cofee_consumers,
	   city_rank
FROM City
ORDER BY 2 DESC;

--Q.2 Total Revenue From Cofee sale
--What is the total revenue generated from cofeee sale across all cities in the last quarter of 2023?

SElect 
ci.city_name,
SUM(s.total) AS total_revenue
FROM Sales AS s
JOIN Customers AS c
ON s.Customer_id = c.Customer_id
JOIN City AS ci
ON ci.city_id = c.city_id
WHERE
    EXTRACT(year From s.sale_date) = 2023
	AND
    EXTRACT(quarter From s.sale_date) = 4
	GROUP BY 1
	ORDER BY 2 DESC;

--Q.3
--Sales count for each account
--How many units of each Cofee product have been sold

SELECT 
      p.product_name,
	  COUNT(s.sale_id)as total_orders
FROM products AS P
LEFT JOIN Sales AS s
ON p.product_id = s.product_id
GROUP BY 1
ORDER BY 2 Desc;

--Q.4
--Average Sales Amount per City
--What is the Average sales amount per Customer in each city?

SElect 
ci.city_name,
    SUM(s.total) AS total_revenue,
	COUNT(DISTINCT s.Customer_id) as total_cx,
	ROUND(
	 SUM(s.total)::numeric/
	    COUNT(DISTINCT s.Customer_id)::numeric 
		,2)as avg_sale
FROM Sales AS s
JOIN Customers AS c
ON s.Customer_id = c.Customer_id
JOIN City AS ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 2 DESC;

--Q.5
--City population and coffee Consumers
--Provide a list of cities along with their populations and estimated cofee consumers.
--return city_name,total current cx,estimated coffee consumers(25%)
WITH city_table as
(
  SELECT 
        City_name,
		ROUND((population * 0.25)/1000000, 2) as coffee_consumers
		FROM city
),
Customers_table
AS
(    
      SELECT 
	       ci.city_name,
		   COUNT(DISTINCT c.customer_id) as unique_cx
		   From sales as s
		   JOIN customers as c
		   ON c.customer_id = s.customer_id
		   JOIN city as ci
		   ON ci.city_id = c.city_id
		   Group BY 1
)
SELECT 
     customers_table.city_name,
	 city_table.coffee_consumers AS coffee_consumers_in_million,
	 customers_table.unique_cx
FROM city_table 
JOIN 
customers_table 
ON city_table.city_name = customers_table.city_name


--Q.6
--Top selling Products by city
--What are the top 3 selling products in each city based on sales volume?
SELECT * FROM
(SELECT 
     ci.city_name,
	 p.product_name,
	 COUNT(s.sale_id)AS total_orders,
	 DENSE_RANK() OVER(PARTITION BY ci.city_name ORDER BY COUNT(s.sale_id)DESC) as rank
FROM sales as s
JOIN products as p
ON s.product_id = p.product_id
JOIN Customers as c
ON c.customer_id = s.customer_id
JOIN city as ci
ON ci.city_id = c.city_id
GROUP BY 1,2
--ORDER BY 1,3 DESC
) as t1
WHERE rank <= 3

---Q.7
--Customer segmentation by city
--How many unique customers are there in each city who have purchase coffee products?

SELECT 
     ci.city_name,
	 COUNT(DISTINCT c.customer_id) as unique_cx
FROM city AS ci
LEFT JOIN customers as c
ON c.city_id = ci.city_id
JOIN sales AS s
ON s.customer_id = c.customer_id
WHERE s.product_id IN (1,2,3,4,5,6,7,8,9,10,11,12,13,14)
GROUP BY 1

--Q . 8
---Average Sale VS Rent
--Find each city and their average sale per customer and avg rent per customer
WITH city_table
AS
(SELECT 
ci.city_name,
    SUM(s.total) AS total_revenue,
	COUNT(DISTINCT s.Customer_id) as total_cx,
	ROUND(
	 SUM(s.total)::numeric/
	    COUNT(DISTINCT s.Customer_id)::numeric 
		,2)as avg_sale
FROM Sales AS s
JOIN Customers AS c
ON s.Customer_id = c.Customer_id
JOIN City AS ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 2 DESC
),
city_rent
AS
(SELECT city_name,
       estimated_rent
FROM city
)

SELECT 
      cr.city_name,
	  cr.estimated_rent,
	  ct.total_cx,
	  ct.avg_sale,
	  ROUND(cr.estimated_rent::numeric/
	                                   ct.total_cx::numeric
	  ,2) as avg_rent_per_cx
	  
	  
FROM city_rent AS cr
JOIN city_table AS ct 
ON cr.city_name = ct.city_name
ORDER BY 4 DESC;

---Q.9
--Monthly sales growth
--sales growth rate:Calculate the percentage growth(or decline) i sales over different time periods(monthly)
--by each city
WITH monthly_sales
AS
(SELECT 
      ci.city_name,
	  EXTRACT (MONTH FROM sale_date)as month,
	  EXTRACT (YEAR FROM sale_date)as year,
	  SUM(s.total)as total_sale
FROM Sales as s
JOIN Customers as c
ON c.customer_id = s.customer_id
JOIN city as ci
ON ci.city_id = c.city_id
GROUP BY 1,2,3
ORDER BY 1,3,2 ASC
),
growth_ratio
AS
(
SELECT 
     city_name,
	 month,
	 year,
	 total_sale as cr_month_sale,
	 LAG(total_sale, 1) OVER(PARTITION BY city_name ORDER BY year,month) as last_month_sale
FROM monthly_sales
)
SELECT 
      city_name,
	  month,
	  year,
	  cr_month_sale,
	  last_month_sale,
	  ROUND(
	  (cr_month_sale - last_month_sale)::numeric/last_month_sale::numeric * 100 
	  ,2
	  ) as growth_ratio
FROM growth_ratio
WHERE 
     last_month_sale IS NOT NULL;

--Q . 10
--Market Potential Analysis
--Identify top 3 city based on Highest sales,return city name, total sale,total rent,total customers,estimated coffee consumer 
WITH city_table
AS
(SELECT 
ci.city_name,
    SUM(s.total) AS total_revenue,
	COUNT(DISTINCT s.Customer_id) as total_cx,
	ROUND(
	 SUM(s.total)::numeric/
	    COUNT(DISTINCT s.Customer_id)::numeric 
		,2)as avg_sale
FROM Sales AS s
JOIN Customers AS c
ON s.Customer_id = c.Customer_id
JOIN City AS ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 2 DESC
),
city_rent
AS
(SELECT city_name,
       estimated_rent,
	   ROUND((population * 0.25)/1000000,3) as estimated_coffee_consumer_in_millions
FROM city
)

SELECT 
      cr.city_name,
	  total_revenue,
	  cr.estimated_rent as total_rent,
	  ct.total_cx,
	  estimated_coffee_consumer_in_millions,
	  ct.avg_sale,
	  ROUND(cr.estimated_rent::numeric/
	                                   ct.total_cx::numeric
	  ,2) as avg_rent_per_cx
	  
	  
FROM city_rent AS cr
JOIN city_table AS ct 
ON cr.city_name = ct.city_name
ORDER BY 2 DESC;

---Recomandations
--City 1: Pune
1.Avg rent per cx is very less,
2.highest total revenue,
3.avg_sale per cx is also high

City 2. Delhi
   1.Highest estimated coffee consumer which is 7.7M
   2.Highest total cx which is 68
   3.avg rent per cx 330(still under 500)
City 3. Jaipur
    1.Highest cx no which is 69
	2.avg rent per cx is very less 156
	3.avg sale per cx is better which at 11.6k