-- INTERMEDIATE  FRAUD CHECKS 
-- -------------------------Security Red Flags -------------------------------------------

--Q5. How much do failed PIN attemps and international transaction increase fraud risk?
SELECT 
   failed_attempts,
   is_international,
   COUNT(*) AS total_transactions,
   SUM(CAST(is_fraud AS INT)) AS fraud_cases,
   CAST(ROUND(100.0 * SUM(CAST(is_fraud AS INT)) / COUNT(*),2) AS DECIMAL(5,2)) AS fraud_rate_pct
   FROM dbo.transactions
   GROUP BY failed_attempts, is_international
   ORDER BY fraud_rate_pct DESC;



-- Unusual Spend Spikes ------------------------------------------------------------------------
--6. How many fraud cases were more than 3X larger than aaaa customer's normal average  spend?
WITH CustomerNormalSpend AS(
  SELECT 
       customer_id,
       AVG(transaction_amount) AS avg_customer_spend
  FROM  dbo.transactions
  GROUP BY customer_id
)
SELECT
  t.fraud_type,
  COUNT(*) AS high_spike_fraud_cases,
  CAST(ROUND(AVG(t.transaction_amount),2) AS DECIMAL (10,2)) AS avg_fraud_amount,
  CAST(ROUND(AVG(c.avg_customer_spend), 2) AS DECIMAL (10,2)) AS avg_normal_spend
FROM dbo.transactions t
INNER JOIN CustomerNormalSpend c
    ON t.customer_id = c.customer_id
WHERE t.is_fraud = 1
  AND t.transaction_amount >(c.avg_customer_spend *3)
  GROUP BY t.fraud_type
  ORDER BY high_spike_fraud_cases DESC;

-- --------------------------- QUESTION 6 EXPLANATION -------------------------------
--  used a CTE called CustomerNormalSpend to calculate each customer's average
--   transaction size, then joined it back to transactions to count how many fraud
--   cases exceeded 3 times the customer's normal spending baseline."