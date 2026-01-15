-- ============================================
-- DATA CLEANING
-- Identify records with NULL values
-- ============================================

SELECT *
FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

   
-- ============================================
-- DATA EXPLORATION
-- Understanding the dataset
-- ============================================

-- Total number of records
SELECT COUNT(*) AS total_sales
FROM retail_sales;

-- Total number of unique customers
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM retail_sales;

-- List of unique product categories
SELECT DISTINCT category AS categories
FROM retail_sales;
-- ============================================
-- DATA ANALYSIS & BUSINESS QUESTIONS
-- ============================================

-- Q1: Retrieve all sales made on '2022-11-05'
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';


-- Q2: Transactions where category is 'Clothing',
-- quantity sold is more than 4 in Nov-2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND DATE_FORMAT(sale_date, '%Y-%m') = '2022-11';


-- Q3: Total sales and total orders for each category
SELECT
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category;


-- Q4: Average age of customers by category
SELECT
    category,
    ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
GROUP BY category;


-- Q5: Transactions where total sale value is greater than 1000
SELECT *
FROM retail_sales
WHERE total_sale > 1000;


-- Q6: Total number of transactions by gender in each category
SELECT
    category,
    gender,
    COUNT(*) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category;


-- Q7: Best-selling month (highest average sale) for each year
SELECT
    sale_year,
    sale_month,
    avg_sale_month
FROM (
    SELECT
        YEAR(sale_date) AS sale_year,
        MONTH(sale_date) AS sale_month,
        AVG(total_sale) AS avg_sale_month,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS sale_rank
    FROM retail_sales
    GROUP BY sale_year, sale_month
) AS ranked_sales
WHERE sale_rank = 1;


-- Q8: Top 5 customers based on highest total sales
SELECT
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC
LIMIT 5;


-- Q9: Number of unique customers per category
SELECT
    category,
    COUNT(DISTINCT customer_id) AS total_customers
FROM retail_sales
GROUP BY category;


-- Q10: Shift-wise sales count
-- Morning  : < 12
-- Afternoon: 12 - 17
-- Evening  : > 17
WITH hourly_sales AS (
    SELECT *,
        CASE
            WHEN HOUR(sale_time) < 12 THEN 'Morning'
            WHEN HOUR(sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT
    shift,
    COUNT(*) AS total_orders
FROM hourly_sales
GROUP BY shift;
