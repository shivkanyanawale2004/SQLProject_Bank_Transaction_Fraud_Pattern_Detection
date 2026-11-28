CREATE DATABASE Bank_Transaction_Fraud_Pattern_Detection;

USE Bank_Transaction_Fraud_Pattern_Detection;

select *from bank_transaction;

select *from accounts;

DESCRIBE bank_transaction;

DESCRIBE accounts;

-- Set AccountID as Primary Key
ALTER TABLE accounts
MODIFY AccountID VARCHAR(50) NOT NULL;

ALTER TABLE accounts
ADD PRIMARY KEY (AccountID);

-- Set TransactionID as Primary Key
ALTER TABLE bank_transaction
MODIFY TransactionID VARCHAR(50) NOT NULL;

ALTER TABLE bank_transaction
ADD PRIMARY KEY (TransactionID);

-- Change AccountID to VARCHAR
ALTER TABLE bank_transaction
MODIFY AccountID VARCHAR(50) NOT NULL;

-- Create relationship between two tables
ALTER TABLE bank_transaction
ADD CONSTRAINT fk_account_transaction
FOREIGN KEY (AccountID)
REFERENCES accounts(AccountID);

DESCRIBE accounts;

DESCRIBE bank_transaction;

SHOW CREATE TABLE bank_transaction;

SELECT COUNT(*) AS unmatched_transactions
FROM bank_transaction t
LEFT JOIN accounts a
ON t.AccountID = a.AccountID
WHERE a.AccountID IS NULL;

SELECT 
    a.AccountID,
    a.TotalTransactions,
    t.TransactionID,
    t.TransactionAmount
FROM accounts a
JOIN bank_transaction t
ON a.AccountID = t.AccountID
LIMIT 10;

-- Display all transaction records
SELECT *
FROM bank_transaction;

-- Display all accounts records
SELECT *
FROM accounts;

-- Display first 10 transactions
SELECT *
FROM bank_transaction
LIMIT 10;

-- Display important transaction information
SELECT 
    TransactionID,
    AccountID,
    TransactionAmount,
    TransactionType,
    Channel
FROM bank_transaction
LIMIT 10;

-- Find transactions where amount is greater than 500
SELECT *
FROM bank_transaction
WHERE TransactionAmount > 500;

-- Find high-value transactions
SELECT 
    TransactionID,
    AccountID,
    TransactionAmount
FROM bank_transaction
WHERE TransactionAmount > 1000;

-- Display unique transaction types
SELECT DISTINCT TransactionType
FROM bank_transaction;

-- Display unique transaction channels
SELECT DISTINCT Channel
FROM bank_transaction;

-- Display transactions from highest to lowest amount
SELECT 
    TransactionID,
    AccountID,
    TransactionAmount
FROM bank_transaction
ORDER BY TransactionAmount DESC
LIMIT 10;

-- Count total transactions
SELECT COUNT(*) AS TotalTransactions
FROM bank_transaction;

-- Calculate total transaction amount
SELECT SUM(TransactionAmount) AS TotalAmount
FROM bank_transaction;

-- Calculate average transaction amount
SELECT AVG(TransactionAmount) AS AverageAmount
FROM bank_transaction;

-- Find minimum and maximum transaction amount
SELECT 
    MIN(TransactionAmount) AS MinimumAmount,
    MAX(TransactionAmount) AS MaximumAmount
FROM bank_transaction;

-- Count transactions for each account
SELECT 
    AccountID,
    COUNT(*) AS TotalTransactions
FROM bank_transaction
GROUP BY AccountID;

-- Calculate total transaction amount for each account
SELECT 
    AccountID,
    SUM(TransactionAmount) AS TotalAmount
FROM bank_transaction
GROUP BY AccountID;

-- Find accounts having more than 5 transactions
SELECT 
    AccountID,
    COUNT(*) AS TotalTransactions
FROM bank_transaction
GROUP BY AccountID
HAVING COUNT(*) > 5;

-- Display account and transaction details
SELECT
    a.AccountID,
    a.TotalTransactions,
    t.TransactionID,
    t.TransactionAmount,
    t.TransactionType
FROM accounts a
INNER JOIN bank_transaction t
ON a.AccountID = t.AccountID;

-- Display first 10 joined records
SELECT
    a.AccountID,
    a.TotalTransactions,
    t.TransactionID,
    t.TransactionAmount
FROM accounts a
INNER JOIN bank_transaction t
ON a.AccountID = t.AccountID
LIMIT 10;

-- Display all accounts and their transactions
SELECT
    a.AccountID,
    a.CurrentAccountBalance,
    t.TransactionID,
    t.TransactionAmount
FROM accounts a
LEFT JOIN bank_transaction t
ON a.AccountID = t.AccountID
LIMIT 10;

-- Find accounts that have no transaction
SELECT
    a.AccountID
FROM accounts a
LEFT JOIN bank_transaction t
ON a.AccountID = t.AccountID
WHERE t.TransactionID IS NULL;

-- Display all transactions and matching account details
SELECT
    a.AccountID,
    a.CurrentAccountBalance,
    t.TransactionID,
    t.TransactionAmount
FROM accounts a
RIGHT JOIN bank_transaction t
ON a.AccountID = t.AccountID;

-- Calculate transaction count for each account
SELECT
    a.AccountID,
    COUNT(t.TransactionID) AS TransactionCount,
    SUM(t.TransactionAmount) AS TotalAmount
FROM accounts a
INNER JOIN bank_transaction t
ON a.AccountID = t.AccountID
GROUP BY a.AccountID;

-- Find accounts having more than 5 transactions
SELECT
    a.AccountID,
    COUNT(t.TransactionID) AS TransactionCount,
    SUM(t.TransactionAmount) AS TotalAmount
FROM accounts a
INNER JOIN bank_transaction t
ON a.AccountID = t.AccountID
GROUP BY a.AccountID
HAVING COUNT(t.TransactionID) > 5;

-- Subquery
-- Find transactions above the average transaction amount
-- Single Row Subquery
SELECT
    TransactionID,
    AccountID,
    TransactionAmount
FROM bank_transaction
WHERE TransactionAmount >
      (SELECT AVG(TransactionAmount)
       FROM bank_transaction);

-- Multiple Row Subquery
SELECT
    TransactionID,
    AccountID,
    TransactionAmount
FROM bank_transaction
WHERE AccountID IN
(
    SELECT AccountID
    FROM bank_transaction
    GROUP BY AccountID
    HAVING COUNT(*) > 10
);

-- Correlated Subquery
SELECT
    t.TransactionID,
    t.AccountID,
    t.TransactionAmount
FROM bank_transaction t
WHERE t.TransactionAmount >
(
    SELECT AVG(t2.TransactionAmount)
    FROM bank_transaction t2
    WHERE t2.AccountID = t.AccountID
);

-- Find transactions that are higher than the account's own average
SELECT
    t.TransactionID,
    t.AccountID,
    t.TransactionAmount
FROM bank_transaction t
WHERE t.TransactionAmount >
(
    SELECT AVG(t2.TransactionAmount)
    FROM bank_transaction t2
    WHERE t2.AccountID = t.AccountID
);

-- Find accounts having more transactions than the average account
SELECT
    AccountID,
    COUNT(*) AS TotalTransactions
FROM bank_transaction
GROUP BY AccountID
HAVING COUNT(*) >
(
    SELECT AVG(TransactionCount)
    FROM
    (
        SELECT COUNT(*) AS TransactionCount
        FROM bank_transaction
        GROUP BY AccountID
    ) AS AccountSummary
);

-- Find accounts whose total transaction amount is greater than the average account total
SELECT
    AccountID,
    SUM(TransactionAmount) AS TotalAmount
FROM bank_transaction
GROUP BY AccountID
HAVING SUM(TransactionAmount) >
(
    SELECT AVG(TotalAmount)
    FROM
    (
        SELECT
            AccountID,
            SUM(TransactionAmount) AS TotalAmount
        FROM bank_transaction
        GROUP BY AccountID
    ) AS AccountTotals
);

-- CTE
-- Calculate transaction count and total amount for each account
WITH AccountSummary AS
(
    SELECT
        AccountID,
        COUNT(*) AS TotalTransactions,
        SUM(TransactionAmount) AS TotalAmount,
        AVG(TransactionAmount) AS AverageAmount
    FROM bank_transaction
    GROUP BY AccountID
)
SELECT *
FROM AccountSummary;

-- Find accounts with high transaction activity
WITH AccountSummary AS
(
    SELECT
        AccountID,
        COUNT(*) AS TotalTransactions,
        SUM(TransactionAmount) AS TotalAmount
    FROM bank_transaction
    GROUP BY AccountID
)
SELECT *
FROM AccountSummary
WHERE TotalTransactions > 5;

-- Create a temporary result containing high-value transactions
WITH HighValueTransactions AS
(
    SELECT
        TransactionID,
        AccountID,
        TransactionAmount,
        TransactionType
    FROM bank_transaction
    WHERE TransactionAmount > 500
)
SELECT *
FROM HighValueTransactions;

-- Calculate transaction statistics and join with account information
WITH AccountSummary AS
(
    SELECT
        AccountID,
        COUNT(*) AS TransactionCount,
        SUM(TransactionAmount) AS TotalAmount
    FROM bank_transaction
    GROUP BY AccountID
)
SELECT
    a.AccountID,
    a.CurrentAccountBalance,
    s.TransactionCount,
    s.TotalAmount
FROM accounts a
JOIN AccountSummary s
ON a.AccountID = s.AccountID;

-- Window Function
-- Number transactions for each account
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    ROW_NUMBER() OVER (
        PARTITION BY AccountID
        ORDER BY TransactionAmount DESC
    ) AS TransactionRank
FROM bank_transaction;

-- Rank transactions by amount for each account
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    RANK() OVER (
        PARTITION BY AccountID
        ORDER BY TransactionAmount DESC
    ) AS AmountRank
FROM bank_transaction;

-- Dense rank transactions by amount
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    DENSE_RANK() OVER (
        PARTITION BY AccountID
        ORDER BY TransactionAmount DESC
    ) AS AmountRank
FROM bank_transaction;


-- Calculate account-wise average without grouping rows
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    AVG(TransactionAmount) OVER (
        PARTITION BY AccountID
    ) AS AccountAverage
FROM bank_transaction; 

-- Calculate total transaction amount for each account
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    SUM(TransactionAmount) OVER (
        PARTITION BY AccountID
    ) AS AccountTotalAmount
FROM bank_transaction;

-- Compare current transaction with previous transaction
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    LAG(TransactionAmount) OVER (
        PARTITION BY AccountID
        ORDER BY TransactionID
    ) AS PreviousAmount
FROM bank_transaction;

-- Display the next transaction amount
SELECT
    AccountID,
    TransactionID,
    TransactionAmount,
    LEAD(TransactionAmount) OVER (
        PARTITION BY AccountID
        ORDER BY TransactionID
    ) AS NextAmount
FROM bank_transaction;

-- LAG()
SELECT 
    TransactionID,
    TransactionAmount,
    LAG(TransactionAmount)
    OVER(ORDER BY TransactionAmount DESC) AS PreviousAmount
FROM bank_transaction;

-- LEAD()
SELECT 
    TransactionID,
    TransactionAmount,
    LEAD(TransactionAmount)
    OVER(ORDER BY TransactionAmount DESC) AS NextAmount
FROM bank_transaction;