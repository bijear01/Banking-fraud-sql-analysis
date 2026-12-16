-- =================================================================

-- Project: Banking & Transaction Fraud Risk Analysis (SQL Server / T-SQL)
-- FILE: 02_schema_and _Normalisation.sql
-- PURPOSE: Normalisation staging data into relational 'customers' and 'transactions'
--          tables, enforce Primary/Foreign Keys, and create performance indexes.

-- =====================================================================================
USE Banking_Fraud_db;

-- --------------------------------------------------------------------------------------
--1. Drop final tables if re-running scripts (drop child table due to FK)
DROP TABLE IF EXISTS dbo.transactions;
DROP TABLE IF EXISTS dbo.customers;

-- ------------------------------------------------------------------------------
--2. Create Normalised 'customers' Table (198,662 unique customers)
CREATE TABLE dbo.customers (
    customer_id              VARCHAR(30)         NOT NULL PRIMARY KEY,
    customer_age             INT                 NULL,
    credit_score             INT                 NULL,
    account_age_years        DECIMAL(5,2)        NULL,
    account_balance          DECIMAL(12,2)       NULL

    );

-- ----------------------------------------------------------------------------

--3. populate 'customer' using ROW_NUMBER() to grab each customer's latest snapshot
WITH LatestCustomerProfile AS (
  SELECT
    LTRIM(RTRIM(customer_id)) AS customer_id,
    TRY_CAST(customer_age AS INT) AS customer_age,
    TRY_CAST(credit_score AS INT) AS credit_score,
    TRY_CAST(account_age_years AS DECIMAL(5,2)) AS account_age_years,
    TRY_CAST(account_balance AS DECIMAL(12,2)) AS account_balance,
    ROW_NUMBER() OVER (
      PARTITION BY LTRIM(RTRIM(customer_id))
      ORDER BY 
         COALESCE(TRY_CONVERT(DATE, TRANSACTION_DATE,103), TRY_CAST(transaction_date AS DATE)) DESC,
         TRY_CAST(transaction_time AS TIME)DESC

         ) AS rn
    FROM dbo.raw_transactions_import
    WHERE customer_id IS NOT NULL
    )
    
INSERT INTO dbo.customers (
    customer_id,
    customer_age,
    credit_score,
    account_age_years,
    account_balance
)
SELECT 
    customer_id,
    customer_age,
    credit_score,
    account_age_years,
    account_balance
FROM LatestCustomerProfile
WHERE rn = 1;

-- ------------------------------------------------------------------------

--4. Create Normalised 'transaction' Table(1,000,000 transactions)
CREATE TABLE dbo.transactions (
  transaction_id                VARCHAR(30)         NOT NULL PRIMARY KEY,
  customer_id                   VARCHAR(30)         NOT NULL,
  trans_timestamp               DATETIME2(0)        NOT NULL,
  hour_of_day                   TINYINT             NULL,
  is_weekend                    BIT                 NULL,
  is_night_transaction          BIT                 NULL,
  country                       NVARCHAR(50)        NULL,
  city                          NVARCHAR(100)       NULL,
  merchant_category             NVARCHAR(100)       NULL,
  payment_method                NVARCHAR(50)        NULL,
  device_type                   NVARCHAR(50)        NULL,
  transaction_amount            DECIMAL(12,2)       NULL,
  num_prev_transactions         INT                 NULL,
  transaction_freq_monthly      INT                 NULL,
  distance_from_home_km         DECIMAL(8,2)        NULL,
    time_since_last_txn_hrs     DECIMAL(8,2)        NULL,
    is_international            BIT                 NULL,
    failed_attempts             TINYINT             NULL,
    pin_changed_recently        BIT                 NULL,
    is_fraud                    BIT                 NULL,
    fraud_type                  NVARCHAR(50)        NULL,
    CONSTRAINT FK_Transactions_Customers FOREIGN KEY (customer_id)
        REFERENCES dbo.customers(customer_id)
);

select * from dbo.customers;

---- --------------------------------------------------------------
--5. Populate 'transactions' (combining date + time into DATETIME2)
INSERT INTO dbo.transactions(
   transaction_id,
    customer_id,
    trans_timestamp,
    hour_of_day,
    is_weekend,
    is_night_transaction,
    country,
    city,
    merchant_category,
    payment_method,
    device_type,
    transaction_amount,
    num_prev_transactions,
    transaction_freq_monthly,
    distance_from_home_km,
    time_since_last_txn_hrs,
    is_international,
    failed_attempts,
    pin_changed_recently,
    is_fraud,
    fraud_type
)
SELECT
    LTRIM(RTRIM(transaction_id)),
    LTRIM(RTRIM(customer_id)),
    DATEADD(
        SECOND,
        DATEDIFF(SECOND, '00:00:00', TRY_CAST(transaction_time AS TIME)),
        CAST(COALESCE(TRY_CONVERT(DATE, transaction_date, 103), TRY_CAST(transaction_date AS DATE)) AS DATETIME2(0))
    ) AS trans_timestamp,
    TRY_CAST(hour_of_day AS TINYINT),
    TRY_CAST(is_weekend AS BIT),
    TRY_CAST(is_night_transaction AS BIT),
    LTRIM(RTRIM(country)),
    LTRIM(RTRIM(city)),
    LTRIM(RTRIM(merchant_category)),
    LTRIM(RTRIM(payment_method)),
    LTRIM(RTRIM(device_type)),
    TRY_CAST(transaction_amount AS DECIMAL(12,2)),
    TRY_CAST(num_prev_transactions AS INT),
    TRY_CAST(transaction_freq_monthly AS INT),
    TRY_CAST(distance_from_home_km AS DECIMAL(8,2)),
    TRY_CAST(time_since_last_txn_hrs AS DECIMAL(8,2)),
    TRY_CAST(is_international AS BIT),
    TRY_CAST(failed_attempts AS TINYINT),
    TRY_CAST(pin_changed_recently AS BIT),
    TRY_CAST(is_fraud AS BIT),
    COALESCE(NULLIF(LTRIM(RTRIM(fraud_type)), ''), 'None')
FROM dbo.raw_transactions_import
WHERE transaction_id IS NOT NULL;

select * from dbo.transactions;

-- -----------------------------------------------------------------
--6 - create Non-clustered Indexes for Fast Analytical Queries
CREATE NONCLUSTERED INDEX IX_Transactions_CustomerID ON dbo.transactions(customer_id);
CREATE NONCLUSTERED INDEX IX_Transactions_Timestamp  ON dbo.transactions(trans_timestamp);  
CREATE NONCLUSTERED INDEX IX_Transactions_IsFraud    ON dbo.transactions(is_Fraud) INCLUDE  (fraud_type,transaction_amount);
CREATE NONCLUSTERED INDEX IX_Transactions_Category   ON dbo.transactions(merchant_category);

-- -------------------------------------------------------------------
--7. Final verification checks(confirm exact row counts & referential integrity)
SELECT 
   (SELECT COUNT(*) FROM dbo.customers)     AS total_customers,
   (SELECT COUNT(*) FROM dbo.transactions)  AS total_transactions,
   (SELECT COUNT(*) FROM dbo.transactions WHERE is_fraud = 1) AS total_fraud_txns;







