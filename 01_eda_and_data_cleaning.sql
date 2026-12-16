USE Banking_Fraud_db;

-- ----------------------------------------------------------
-- 1. VOLUME, DUPLICATES & COMPLETENESS CHECKS
-- ----------------------------------------------------------

-- Check total rowa, unique transactions, and unique customers

SELECT 
    COUNT(*)                        as total_rows,
    COUNT(distinct transaction_id)  as unique_transactions,
    COUNT(distinct customer_id)     as unique_customers
FROM [dbo].[raw_transactions_import];

-- =======================================================================================

-- QUERY2: FRAUD FLAG VS. FRAUD CONTRADICTION AUDIT(Critical!)
-- Earlier we spotted rows where is_fraud=0 had 'Friend Fraud' and is_fraud=1 had 'None'.

-- ========================================================================================

SELECT
   is_fraud,
   fraud_type,
   COUNT(*) as row_count
FROM [dbo].[raw_transactions_import]
GROUP BY is_fraud, fraud_type
ORDER BY 1,3 DESC ;

-- ==========================================================================

-- QUERY 3: CITY & COUNTRY ENCODING / SPELLING AUDIT
-- checking for UTF-8 glitches like ''SÃ£o Paulo' and country / city structure.

-- =============================================================================
SELECT
   country,
   city,
   COUNT(*) as txn_count
   FROM [dbo].[raw_transactions_import]
   GROUP BY country, city
   ORDER BY 1,2;

-- ===============================================================================

-- QUERY 4: CUSTOMER-LEVEL ATTRIBUTE CONSISTENCY CHECK
-- Does a customer keep the same age/country across transactions, or do they change?

-- ==================================================================================
SELECT 
  COUNT(*) as total_customers,
  SUM(CASE WHEN country_cnt> 1 THEN 1 ELSE 0 END) AS customers_multiple_countries,
  SUM(CASE WHEN age_cnt>1 THEN 1 ELSE 0 END) AS customers_multiple_ages
  FROM (
    SELECT
       customer_id,
       COUNT(DISTINCT country)  as country_cnt,
       COUNT(DISTINCT customer_age) as age_cnt
     FROM [dbo].[raw_transactions_import]
     GROUP BY customer_id

     )sub;

-- CHECK5: check numeric min/max ranges for outliers or negative values
SELECT
    MIN(TRY_CAST(transaction_amount AS DECIMAL(12,2))) AS min_amount,
    MAX(TRY_CAST(transaction_amount AS DECIMAL(12,2))) AS max_amount,
    MIN(TRY_CAST(customer_age AS INT))                 AS min_age,
    MAX(TRY_CAST(customer_age AS INT))                 AS max_age,
    MIN(TRY_CAST(credit_score AS INT))                 AS min_credit_score,
    MAX(TRY_CAST(credit_score AS INT))                 AS max_credit_score,
    MIN(TRY_CAST(account_balance AS DECIMAL(12,2)))    AS min_balance
FROM [dbo].[raw_transactions_import];

--  Run a quick 1-line check on city to confirm whether São Paulo 
-- needs a spelling fix 

SELECT DISTINCT city, COUNT(*) as txn_count
FROM [dbo].[raw_transactions_import]
GROUP BY city
ORDER BY 1;



