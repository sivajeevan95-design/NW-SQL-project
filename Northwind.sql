### Part 1 — Data Familiarization (5 questions) ~1.5 hours

/*1. List all tables in the Northwind database and briefly describe what each represents.
 
### Data Model

Tables used:

- customers

- employees

- orders

- order_details

- products

- categories

- shippers

- suppliers


2. Show the first 10 rows of the orders table.

3.Find all distinct countries where customers are located.

4. Get all customers from Germany and their contact names, ordered by company name.

5. List the top 10 most expensive products by unit price. */

-- 1

SELECT * FROM northwind_customers;

-- In customers we get sensitive Personal information about customers which include Companyname, Contactname, Address and the Location.


SELECT * FROM northwind_employees;

-- We get all relevant informations about the Sales employees including name , title location and photos. 

SELECT * FROM northwind_orders;
-- All needed shipping information the order dates, required date and shipped date also the locations 
SELECT * FROM northwind_order_details;
-- We got the order_id , unit prices so all order details 
SELECT * FROM northwind_products;
-- We see the Stock and also the quntity per unit 

SELECT * FROM northwind_categories;
--We see the different categories the description of the products and photos 

SELECT * FROM northwind_shippers
-- 3 shipping companys and their phone numbers

SELECT * FROM northwind_suppliers
-- We got the information of all suppliers and the contacts their are also some nulls 

--2 Show the first 10 rows of the orders table.
SELECT * FROM northwind_orders
LIMIT 10

--3 Find all distinct countries where customers are located. 

SELECT DISTINCT country
FROM northwind_customers

--4 Get all customers from Germany and their contact names, ordered by company name.

SELECT country, contact_name, company_name, country
FROM northwind_customers
WHERE country = 'Germany'
ORDER BY company_name 

-- 5. List the top 10 most expensive products by unit price. */

SELECT product_name, unit_price
FROM northwind_products
ORDER BY unit_price DESC
LIMIT 10;

/*### Part 2 — Aggregation & Summaries (5 questions) ~1.5–2 hours

6. Count how many customers are in each country (descending order).

7. Calculate the total number of orders placed per year.

8. Find the average freight cost per shipping country.

9. Show each category’s average product price and total number of products.

10. Compute the total sales (revenue) per customer using the formula:
    `unitPrice * quantity * (1 - discount)` */

--6. Count how many customers are in each country (descending order).
SELECT count(contact_name), country
FROM northwind_customers
GROUP BY country
ORDER BY count(contact_name)
--7. Calculate the total number of orders placed per year.

SELECT EXTRACT(YEAR FROM to_date(order_date, 'YYYY-MM-DD')) AS order_year,
	   count(*) AS total_orders_per_year
FROM northwind_orders
GROUP BY order_year 
ORDER BY order_year;

--8. Find the average freight cost per shipping country.

SELECT avg(freight), ship_country
FROM northwind_orders no2
GROUP BY no2.ship_country 
ORDER BY avg(freight)

-- 9. Show each category’s average product price and total number of products.

SELECT avg(unit_price) AS avg, count(*) AS total_products, category_id
FROM northwind_products np
GROUP BY category_id 
ORDER BY avg, count(*)

--10. Compute the total sales (revenue) per customer using the formula:
--    `unitPrice * quantity * (1 - discount)` 

SELECT order_id, sum(unit_price * quantity * (1 - discount)) AS total
FROM northwind_order_details 
GROUP BY order_id 
ORDER BY total

SELECT 
		northwind_customers.company_name,
		sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_revenue
		FROM northwind_order_details
		JOIN northwind_orders
		ON northwind_orders.order_id = northwind_order_details.order_id
		JOIN northwind_customers
		ON northwind_customers.customer_id = northwind_orders.customer_id 
		GROUP BY northwind_customers.company_name 
		ORDER BY total_revenue DESC;

/*### Part 3 — Joins & Relationships (5 questions) ~2 hours

11. List all orders with customer name, employee name, and ship country.




12. Find the total sales value per employee.

13. Find customers who have never placed an order.

14. Show the top 10 best-selling products by total revenue.

15. For each category, show the most expensive product. */


--11. List all orders with customer name, employee name, and ship country.

SELECT nc.company_name, nc.contact_name, CONCAT(ne.first_name, ' ', ne.last_name) AS employee_name, t.ship_country
FROM northwind_customers nc  
JOIN northwind_orders t ON nc.customer_id = t.customer_id 
JOIN northwind_employees ne ON t.employee_id  = ne.employee_id
GROUP BY nc.company_name,nc.contact_name, ne.first_name , ne.last_name, t.ship_country 
ORDER BY nc.contact_name 
-- 12. Find the total sales value per employee.

SELECT CONCAT(northwind_employees.first_name, ' ', northwind_employees.last_name) AS employee_name,
sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_sales
FROM northwind_order_details
JOIN northwind_orders ON ne.employee_id = northwind_orders.order_id 
JOIN northwind_order_details ON northwind_orders.order_id = northwind_order_details.order_id  
GROUP BY employee_name
ORDER BY total_sales; 

SELECT 
		CONCAT(northwind_employees.first_name, ' ', northwind_employees.last_name) AS employee_name,
		sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_sales
		FROM northwind_order_details
		JOIN northwind_orders
		ON northwind_orders.order_id = northwind_order_details.order_id
		JOIN northwind_employees
		ON northwind_employees.employee_id = northwind_orders.employee_id 
		GROUP BY employee_name
		ORDER BY total_sales DESC;


SELECT CONCAT(ne.first_name, ' ', ne.last_name) AS employee_name,
	   sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_sales
FROM northwind_employees ne
JOIN northwind_orders t ON ne.employee_id = t.employee_id
JOIN northwind_order_details nod ON t.order_id = nod.order_id
GROUP BY employee_name
ORDER BY total_sales desc;

-- 13. Find customers who have never placed an order.


SELECT nc.company_name, no2.customer_id 
FROM northwind_customers nc
LEFT JOIN northwind_orders no2
ON nc.customer_id = no2.customer_id
WHERE no2.order_id IS NULL 
ORDER BY nc.company_name

--14. Show the top 10 best-selling products by total revenue.

SELECT np.product_name, sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total
FROM northwind_order_details nod 
JOIN northwind_products np 
ON np.product_id = nod.product_d
GROUP BY np.product_name 
ORDER BY total DESC
LIMIT 10;
-- 15. For each category, show the most expensive product. */

SELECT nc.category_name, Max(np.unit_price) AS expensive, np.product_name 
FROM northwind_products np 
JOIN northwind_categories nc 
ON np.category_id = nc.category_id 
GROUP BY  nc.category_name, np.product_name 
ORDER BY expensive DESC

SELECT 
		northwind_categories.category_name,
		northwind_products.product_name,
		northwind_products.unit_price
FROM northwind_products
JOIN northwind_categories
ON northwind_products.category_id = northwind_categories.category_id 
WHERE northwind_products.unit_price = (
		SELECT MAX(p2.unit_price)
		FROM northwind_products as p2
		WHERE p2.category_id = northwind_products.category_id 
)
--group BY northwind_categories.category_name, northwind_products.product_name
ORDER BY northwind_categories.category_name;


/*### Part 4 — Analytical Queries (6 questions) ~2 hours

16. Find the top 3 countries by total sales value.

17. Show for each of those top countries the best-selling category.

18. Find the month with the highest total sales overall.

19. Compare average order value for domestic vs international shipments (relative to the company’s country — assume “UK”).

20. Identify the top 5 customers by number of orders and their total revenue.

21. Determine which employees generate the most revenue on average per order. */

--16. Find the top 3 countries by total sales value.

SELECT sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total, northwind_customers.country 
FROM northwind_order_details nod 
JOIN northwind_orders ON northwind_orders.order_id = nod.order_id
JOIN northwind_customers ON northwind_customers.customer_id = northwind_orders.customer_id 
GROUP BY northwind_customers.country 
ORDER BY total DESC
LIMIT 3

SELECT 
		northwind_orders.ship_country,
		sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_revenue
		FROM northwind_order_details
		JOIN northwind_orders
		ON northwind_orders.order_id = northwind_order_details.order_id
		GROUP BY northwind_orders.ship_country 
		ORDER BY total_revenue DESC
		LIMIT 3
		
--17. Show for each of those top countries the best-selling category.


SELECT nc.country,
	   nwc.category_name,
	   p.product_name,
	   sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_sales
FROM northwind_order_details nod
JOIN northwind_orders t ON nod.order_id = t.order_id
JOIN northwind_customers nc ON nc.customer_id = t.customer_id
JOIN northwind_products p ON nod.product_d = p.product_id
JOIN northwind_categories nwc ON nwc.category_id = p.category_id
GROUP BY nc.country, nwc.category_name, p.product_name
ORDER BY total_sales DESC
LIMIT 3;


--- Params solution 

WITH country_sales AS (
  SELECT     o.ship_country,    
  c.category_name,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_sales
  FROM orders o
  JOIN order_details od ON o.order_id = od.order_id
  JOIN products p ON od.productID = p.productID
  JOIN categories c ON p.categoryID = c.categoryID
  WHERE o.ship_country
 IN ('USA', 'Germany', 'Austria')
  GROUP BY o.ship_country, c.category_name
)
SELECT cs.ship_country, cs.category_name, cs.total_sales
FROM country_sales cs
JOIN (
  SELECT ship_country, MAX(total_sales) AS max_sales
  FROM country_sales
  GROUP BY ship_country
) mx
 ON cs.ship_country = mx.ship_country
  AND cs.total_sales = mx.max_sales
ORDER BY cs.ship_country
;

WITH country_sales AS (
  SELECT     t.ship_country,
  nc.category_name,
    SUM(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_sales
  FROM northwind_orders t
  JOIN northwind_order_details nod ON t.order_id = nod.order_id
  JOIN northwind_products p ON nod.product_d = p.product_id
  JOIN northwind_categories nc ON p.category_id = nc.category_id
  WHERE t.ship_country
  IN ('USA', 'Germany', 'Austria')
  GROUP BY t.ship_country, nc.category_name
)
SELECT cs.ship_country, cs.category_name, cs.total_sales
FROM country_sales cs
JOIN (
  SELECT ship_country, MAX(total_sales) AS max_sales
  FROM country_sales
  GROUP BY ship_country
) mx
 ON cs.ship_country = mx.ship_country
  AND cs.total_sales = mx.max_sales
ORDER BY cs.ship_country
;
-- 18. Find the month with the highest total sales overall.

SELECT 
        sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total,
		TO_Char(to_date(northwind_orders.order_date, 'YYYY-MM-DD') AS order_month
FROM northwind_orders
JOIN northwind_order_details
ON northwind_order_details.order_id = northwind_orders.order_id
GROUP BY order_month
ORDER BY total DESC


SELECT sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_sales,
	   to_char(to_date(t.order_date, 'YYYY-MM-DD'), 'YYYY-MM') AS order_month
FROM northwind_orders t
JOIN northwind_order_details nod
ON t.order_id = nod.order_id 
GROUP BY order_month 
ORDER BY total_sales DESC
LIMIT 1;

-- 19. Compare average order value for domestic vs international shipments (relative to the company’s country — assume “UK”).

-- option 1

SELECT 'domestic' AS shipment_type,
		avg(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS avg_order_value
FROM northwind_orders
JOIN northwind_order_details ON northwind_orders.order_id = northwind_order_details.order_id
WHERE northwind_orders.ship_country = 'UK'
UNION ALL 
SELECT 'international' AS shipment_type,
avg(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS avg_order_value 
FROM northwind_orders
JOIN northwind_order_details ON northwind_orders.order_id = northwind_order_details.order_id
WHERE northwind_orders.ship_country <> 'UK'
;

--option 2

SELECT 
	CASE 
		WHEN northwind_orders.ship_country = 'UK' THEN 'Domestic'
	    ELSE 'International'
	END AS shipment_type,
	AVG(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS avg_order_value
FROM northwind_orders
JOIN northwind_order_details
ON northwind_orders.order_id = northwind_order_details.order_id 
GROUP BY shipment_type;


--20. Identify the top 5 customers by number of orders and their total revenue.

SELECT northwind_customers.company_name,
		sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_revenue, count(northwind_orders.order_id ) AS no_of_o
FROM northwind_order_details
JOIN northwind_customers
ON northwind_order_details.order_id = northwind_order_details.order_id 
JOIN northwind_



SELECT 
		northwind_customers.company_name,
		count(northwind_orders.order_id ) AS total_orders,
		sum(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS total_revenue
FROM northwind_order_details
JOIN northwind_orders
ON northwind_orders.order_id = northwind_order_details.order_id
JOIN northwind_customers
ON northwind_customers.customer_id = northwind_orders.customer_id 
GROUP BY northwind_customers.company_name 
ORDER BY total_revenue DESC, total_orders desc;

-- 21. Determine which employees generate the most revenue on average per order.

SELECT CONCAT(ne.first_name, ' ', ne.last_name) AS employee_name,
	   sum(nod.unit_price * nod.quantity * (1 - nod.discount)) / count(distinct t.order_id  ) AS average_per_order
FROM northwind_employees ne
JOIN northwind_orders t ON ne.employee_id = t.employee_id
JOIN northwind_order_details nod ON t.order_id = nod.order_id
GROUP BY employee_name
ORDER BY average_per_order  desc;

SELECT * FROM northwind_order_details nod 


/*### Part 5 — Business Insights & Reporting (4 questions) ~2.5 hours + presentation/write-up

22. Customer Profitability: What percentage of total sales comes from your top 10 customers?

23. Discount Effectiveness: Do discounted orders have a higher or lower average total value?

24. Product Mix: Which categories contribute most to total revenue? Are there any underperforming ones?

25. Employee Performance: Rank employees by total revenue generated and average order size. Which employees should be recognized? */

-- 22



WITH customer_revenue AS (
     SELECT nc.company_name,
	        sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS individual_revenue
     FROM northwind_order_details nod
     JOIN northwind_orders no ON no.order_id = nod.order_id
     JOIN northwind_customers nc ON nc.customer_id = no.customer_id 
     GROUP BY nc.company_name
),

total_sales AS (
	 SELECT sum(individual_revenue) AS total_revenue
	 FROM customer_revenue 
), 

top_10_revenue AS (
    SELECT 
        SUM(individual_revenue) AS sum_of_top_10_revenue
    FROM (
         SELECT 
            individual_revenue
        FROM 
            customer_revenue
        ORDER BY 
            individual_revenue DESC
        LIMIT 10
    ) AS top_customers 
)
SELECT 
    (t10.sum_of_top_10_revenue * 100.0 / ts.total_revenue) AS percentage_from_top_10
FROM 
    top_10_revenue t10
CROSS JOIN 
    total_sales ts;
--option 2
SELECT 
  SUM(total_sales) * 100.0 / 
  (SELECT SUM(total_sales) 
   FROM (
     SELECT 
       c.company_name,
       SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_sales
     FROM northwind_orders o
     JOIN northwind_order_details od ON o.order_id = od.order_id
     JOIN northwind_customers c ON o.customer_id = c.customer_id
     GROUP BY c.company_name
   ) AS all_customers
  ) AS top_10_percent
FROM (
  SELECT 
    c.company_name,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_sales
  FROM northwind_orders o
  JOIN northwind_order_details od ON o.order_id = od.order_id
  JOIN northwind_customers c ON o.customer_id = c.customer_id
  GROUP BY c.company_name
  ORDER BY total_sales DESC
  LIMIT 10
) AS top_customers;
 
--23. Discount Effectiveness: Do discounted orders have a higher or lower average total value?

SELECT 
	CASE 
		WHEN northwind_order_details.discount > 0  THEN 'with_discount'
	    ELSE 'without_discount'
	END AS discount_type,
	AVG(northwind_order_details.unit_price * northwind_order_details.quantity * (1 - northwind_order_details.discount)) AS avg_order_value
FROM northwind_order_details
JOIN northwind_orders
ON northwind_orders.order_id = northwind_order_details.order_id 
GROUP BY discount_type;

SELECT * FROM northwind_order_details
WHERE discount > 0

-- 24 Product Mix: Which categories contribute most to total revenue? Are there any underperforming ones?

SELECT
		sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_revenue, nod.quantity, 
		northwind_categories.category_name 
FROM northwind_order_details nod 
JOIN northwind_products ON northwind_products.product_id = nod.product_d
JOIN northwind_categories  ON northwind_categories.category_id  = northwind_products.category_id 
GROUP BY northwind_categories.category_name, nod.quantity 
ORDER BY total_revenue  DESC, nod.quantity DESC;


SELECT
		sum(nod.unit_price * nod.quantity ) AS total_revenue,
		northwind_categories.category_name 
FROM northwind_order_details nod 
JOIN northwind_products ON northwind_products.product_id = nod.product_d
JOIN northwind_categories  ON northwind_categories.category_id  = northwind_products.category_id 
GROUP BY northwind_categories.category_name, nod.quantity 
ORDER BY total_revenue  DESC


SELECT
		sum(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_revenue,
		northwind_categories.category_name 
FROM northwind_order_details nod 
JOIN northwind_products ON northwind_products.product_id = nod.product_d
JOIN northwind_categories  ON northwind_categories.category_id  = northwind_products.category_id 
GROUP BY northwind_categories.category_name
ORDER BY total_revenue  DESC

--25. Employee Performance: Rank employees by total revenue generated and average order size. Which employees should be recognized? 

SELECT CONCAT(ne.first_name, ' ', ne.last_name) AS employee_name,
	   avg(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_sales
FROM northwind_employees ne
JOIN northwind_orders t ON ne.employee_id = t.employee_id
JOIN northwind_order_details nod ON t.order_id = nod.order_id
GROUP BY employee_name
ORDER BY total_sales desc;


WITH employee_sales_metrics AS (
    SELECT 
        CONCAT(ne.first_name, ' ', ne.last_name) AS employee_name,
        SUM(nod.unit_price * nod.quantity * (1 - nod.discount)) AS total_revenue,
        COUNT(DISTINCT t.order_id) AS total_orders
    FROM 
        northwind_employees ne
    JOIN 
        northwind_orders t ON ne.employee_id = t.employee_id
    JOIN 
        northwind_order_details nod ON t.order_id = nod.order_id
    GROUP BY 
        employee_name
)
SELECT
    employee_name,
    total_revenue,
    (total_revenue / total_orders) AS average_order_size,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM 
    employee_sales_metrics
ORDER BY 
    revenue_rank ASC, average_order_size DESC;
		