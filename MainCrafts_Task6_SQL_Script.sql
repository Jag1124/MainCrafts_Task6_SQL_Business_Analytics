-- MainCrafts Task 6: SQL for Business Analytics
-- Database: MainCrafts_Task6
-- PostgreSQL 17
-- Dataset: Superstore sales (sales only; no profit column available)

-- =========================================================
-- 1. TABLE DEFINITION
-- Run this only if the table does not already exist.
-- Existing imported data is not changed by this script.
-- =========================================================
CREATE TABLE IF NOT EXISTS public.superstore (
    row_id INTEGER,
    order_id VARCHAR(50),
    order_date VARCHAR(50),
    ship_date VARCHAR(50),
    ship_mode VARCHAR(50),
    customer_id VARCHAR(50),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(50),
    product_id VARCHAR(50),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name TEXT,
    sales NUMERIC(12,2)
);

-- =========================================================
-- 2. TOP 10 CUSTOMERS USING RANK()
-- =========================================================
SELECT
    customer_id,
    customer_name,
    SUM(sales) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS customer_rank
FROM public.superstore
GROUP BY customer_id, customer_name
ORDER BY total_sales DESC
LIMIT 10;

-- =========================================================
-- 3. TOP 3 CUSTOMERS PER REGION USING DENSE_RANK() + CTE
-- =========================================================
WITH CustomerSales AS (
    SELECT
        region,
        customer_id,
        customer_name,
        SUM(sales) AS total_sales
    FROM public.superstore
    GROUP BY region, customer_id, customer_name
),
RankedCustomers AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY region
            ORDER BY total_sales DESC
        ) AS customer_rank
    FROM CustomerSales
)
SELECT *
FROM RankedCustomers
WHERE customer_rank <= 3
ORDER BY region, customer_rank;

-- =========================================================
-- 4. MONTHLY SALES USING CTE
-- =========================================================
WITH MonthlySales AS (
    SELECT
        TO_DATE(order_date, 'DD-MM-YYYY') AS order_dt,
        SUM(sales) AS daily_sales
    FROM public.superstore
    GROUP BY TO_DATE(order_date, 'DD-MM-YYYY')
)
SELECT
    DATE_TRUNC('month', order_dt)::DATE AS month,
    SUM(daily_sales) AS total_sales
FROM MonthlySales
GROUP BY DATE_TRUNC('month', order_dt)
ORDER BY month;

-- =========================================================
-- 5. MONTH-OVER-MONTH GROWTH USING LAG()
-- =========================================================
WITH MonthlySales AS (
    SELECT
        DATE_TRUNC(
            'month',
            TO_DATE(order_date, 'DD-MM-YYYY')
        )::DATE AS month,
        SUM(sales) AS total_sales
    FROM public.superstore
    GROUP BY 1
),
MonthlyGrowth AS (
    SELECT
        month,
        total_sales,
        LAG(total_sales) OVER (ORDER BY month) AS previous_month_sales
    FROM MonthlySales
)
SELECT
    month,
    total_sales,
    previous_month_sales,
    ROUND(
        (
            (total_sales - previous_month_sales)
            / NULLIF(previous_month_sales, 0) * 100
        )::NUMERIC,
        2
    ) AS mom_growth_percentage
FROM MonthlyGrowth
ORDER BY month;

-- =========================================================
-- 6. REPORTING VIEWS
-- =========================================================
CREATE OR REPLACE VIEW public.vw_CustomerKPIs AS
SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales
FROM public.superstore
GROUP BY customer_id, customer_name;

CREATE OR REPLACE VIEW public.vw_MonthlyTrend AS
SELECT
    DATE_TRUNC('month', TO_DATE(order_date, 'DD-MM-YYYY'))::DATE AS month,
    SUM(sales) AS total_sales
FROM public.superstore
GROUP BY 1
ORDER BY 1;

CREATE OR REPLACE VIEW public.vw_ProductPerformance AS
SELECT
    product_id,
    product_name,
    category,
    sub_category,
    SUM(sales) AS total_sales,
    COUNT(DISTINCT order_id) AS total_orders
FROM public.superstore
GROUP BY product_id, product_name, category, sub_category;

CREATE OR REPLACE VIEW public.vw_RegionalSummary AS
SELECT
    region,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(sales) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales
FROM public.superstore
GROUP BY region;

-- =========================================================
-- 7. MONTHLY SUMMARY FUNCTION
-- Example: SELECT * FROM sp_MonthlySummary(2018, 11);
-- =========================================================
CREATE OR REPLACE FUNCTION public.sp_MonthlySummary(
    p_year INTEGER,
    p_month INTEGER
)
RETURNS TABLE (
    total_orders BIGINT,
    total_sales NUMERIC
)
LANGUAGE sql
AS $$
    SELECT
        COUNT(DISTINCT order_id),
        COALESCE(SUM(sales), 0)
    FROM public.superstore
    WHERE EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_year
      AND EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_month;
$$;

-- =========================================================
-- 8. MONTHLY SUMMARY STORED PROCEDURE
-- Example: CALL sp_MonthlySummary_Procedure(2018, 11);
-- Output is displayed as NOTICE messages in pgAdmin.
-- =========================================================
CREATE OR REPLACE PROCEDURE public.sp_MonthlySummary_Procedure(
    p_year INTEGER,
    p_month INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE NOTICE 'Monthly Summary: Year %, Month %', p_year, p_month;
    RAISE NOTICE 'Total Orders: %, Total Sales: %',
        (
            SELECT COUNT(DISTINCT order_id)
            FROM public.superstore
            WHERE EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_year
              AND EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_month
        ),
        (
            SELECT COALESCE(SUM(sales), 0)
            FROM public.superstore
            WHERE EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_year
              AND EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')) = p_month
        );
END;
$$;

-- =========================================================
-- 9. SAMPLE TESTS
-- =========================================================
SELECT * FROM public.vw_CustomerKPIs LIMIT 10;
SELECT * FROM public.vw_MonthlyTrend ORDER BY month;
SELECT * FROM public.vw_ProductPerformance LIMIT 10;
SELECT * FROM public.vw_RegionalSummary ORDER BY region;
SELECT * FROM public.sp_MonthlySummary(2018, 11);
CALL public.sp_MonthlySummary_Procedure(2018, 11);

-- =========================================================
-- 10. BASIC PERFORMANCE INDEXES
-- Optional indexes to support common filters/grouping.
-- =========================================================
CREATE INDEX IF NOT EXISTS idx_superstore_order_date
    ON public.superstore (order_date);
CREATE INDEX IF NOT EXISTS idx_superstore_customer_id
    ON public.superstore (customer_id);
CREATE INDEX IF NOT EXISTS idx_superstore_region
    ON public.superstore (region);
CREATE INDEX IF NOT EXISTS idx_superstore_product_id
    ON public.superstore (product_id);
