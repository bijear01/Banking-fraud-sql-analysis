--- CORE RISK ANALYSIS-----------------------------------------
 USE Banking_Fraud_db;

--1. Which fraud types cost the bank the most money?
SELECT
   fraud_type,
   count(*) AS total_fraud_cases,
   SUM(transaction_amount) AS total_loss,
   ROUND(AVG(transaction_amount),2) AS avg_loss_per_case
FROM dbo.transactions
WHERE is_fraud = 1 
GROUP BY fraud_type
ORDER BY total_loss DESC;


--2. Which payment methods and device types have the 
--   highest fraud rate?

SELECT
  payment_method,
  device_type,
  COUNT(*) AS total_transactions,
  SUM(CAST(is_fraud AS INT)) AS fraud_cases,
  ROUND(100.0 * SUM(CAST(is_fraud AS INT)) / COUNT(*), 2) AS fraud_rate_pct
FROM dbo.transactions
GROUP BY  payment_method,device_type
ORDER BY fraud_rate_pct DESC;


--3. Which merchant categories and transactions times
--   night vs day, weekend vs. weekday) are riskiest?

SELECT 
  merchant_category,
  is_night_transaction,
  COUNT(*) AS total_transactions,
  SUM(CAST(is_fraud AS INT)) AS fraud_cases, 
  CAST(ROUND(100.0 * SUM(CAST(is_fraud AS INT)) / COUNT(*), 2) AS DECIMAL (5,2)) AS fraud_rate_pct
  FROM dbo.transactions
GROUP BY merchant_category, is_night_transaction
ORDER BY fraud_rate_pct DESC;
 -- ROUND(100.0 * SUM(CAST(is_fraud AS INT)) / COUNT(*),2) AS fraud_rate_pct


--4. Jpoining transactions to customers, do customers
--    with lower credit scores or newer accounts experience
--    higher fraud rates?
-- Q4: Customer Risk Profile (INNER JOIN) - Do lower credit scores have higher fraud rates?
SELECT 
    CASE 
        WHEN c.credit_score < 580 THEN 'Poor (<580)'
        WHEN c.credit_score BETWEEN 580 AND 669 THEN 'Fair (580-669)'
        WHEN c.credit_score BETWEEN 670 AND 739 THEN 'Good (670-739)'
        ELSE 'Very Good / Excellent (740+)'
    END AS credit_score_band,
    COUNT(*) AS total_transactions,
    SUM(CAST(t.is_fraud AS INT)) AS fraud_cases,
  CAST(ROUND(100.0 * SUM(CAST(t.is_fraud AS INT)) / COUNT(*), 2) AS DECIMAL (5,2)) AS fraud_rate_pct
FROM dbo.transactions t
INNER JOIN dbo.customers c 
    ON t.customer_id = c.customer_id
GROUP BY 
    CASE 
        WHEN c.credit_score < 580 THEN 'Poor (<580)'
        WHEN c.credit_score BETWEEN 580 AND 669 THEN 'Fair (580-669)'
        WHEN c.credit_score BETWEEN 670 AND 739 THEN 'Good (670-739)'
        ELSE 'Very Good / Excellent (740+)'
    END
ORDER BY fraud_rate_pct DESC;

