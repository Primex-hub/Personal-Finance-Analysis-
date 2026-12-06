-- Personal Finance Analysis - SQL queries
-- Dataset: data/raw/personal_finance.csv (75,000 synthetic transactions, 5,000 users,
-- dates 2021-01-01 to 2024-01-01). Author: Primex-hub | License: MIT
--
-- How to run:
--   1) Create the database/table below.
--   2) Set LOAD DATA INFILE to the absolute path of data/raw/personal_finance.csv.
--   3) Run the queries top to bottom.
--
-- NOTE: data is synthetic (see data/README.md); results demonstrate method only.
CREATE DATABASE personal_finance_db;
USE personal_finance_db;
CREATE TABLE transactions (
    transaction_id VARCHAR(50),
    user_id VARCHAR(50),
    transaction_date DATE,
    month VARCHAR(20),
    year INT,
    transaction_type VARCHAR(20),
    category VARCHAR(100),
    amount_ngn DECIMAL(15,2),
    description VARCHAR(255),
    payment_method VARCHAR(50),
    bank VARCHAR(100),
    savings_goal_met VARCHAR(10),
    budget_category VARCHAR(100),
    notes VARCHAR(255)
);
LOAD DATA INFILE '/absolute/path/to/data/raw/personal_finance.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ','
IGNORE 1 ROWS;
-- Total Income vs Total Expense Per User (Net Position)
SELECT
    user_id,
    SUM(CASE
            WHEN transaction_type = 'Income'
            THEN amount_ngn
            ELSE 0
        END) AS total_income,

    SUM(CASE
            WHEN transaction_type = 'Expense'
            THEN amount_ngn
            ELSE 0
        END) AS total_expense,

    SUM(CASE
            WHEN transaction_type = 'Income'
            THEN amount_ngn
            ELSE -amount_ngn
        END) AS net_position
FROM transactions
GROUP BY user_id
ORDER BY net_position DESC;
-- Average Monthly Spending By Category
SELECT
    year,
    month,
    category,
    AVG(amount_ngn) AS avg_monthly_spending
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY year, month, category
ORDER BY year, month;
-- Users With Savings Rate Above 20%       Savings Rate = Savings ÷ Income
SELECT
    user_id,

    SUM(CASE
            WHEN category = 'Savings'
            THEN amount_ngn
            ELSE 0
        END) AS total_savings,

    SUM(CASE
            WHEN transaction_type = 'Income'
            THEN amount_ngn
            ELSE 0
        END) AS total_income,

    ROUND(
        SUM(CASE WHEN category='Savings'
                 THEN amount_ngn ELSE 0 END)
        /
        SUM(CASE WHEN transaction_type='Income'
                 THEN amount_ngn ELSE 0 END)
        * 100,
        2
    ) AS savings_rate_pct

FROM transactions
GROUP BY user_id
HAVING savings_rate_pct > 20;
-- Top Spending Category Per Month (Window Function)
WITH category_spending AS (
    SELECT
        year,
        month,
        category,
        SUM(amount_ngn) AS total_spent
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY year, month, category
),

ranked_categories AS (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY year, month
               ORDER BY total_spent DESC
           ) AS rn
    FROM category_spending
)

SELECT
    year,
    month,
    category,
    total_spent
FROM ranked_categories
WHERE rn = 1
ORDER BY year, month;
-- Bank Popularity  ( Transaction count and volume by bank)
SELECT
    bank,
    COUNT(*) AS transaction_count,
    SUM(amount_ngn) AS total_volume
FROM transactions
GROUP BY bank
ORDER BY total_volume DESC;
-- Monthly Net Savings Rend
SELECT
    year,
    month,

    SUM(CASE
            WHEN transaction_type = 'Income'
            THEN amount_ngn
            ELSE -amount_ngn
        END) AS net_savings

FROM transactions
GROUP BY year, month
ORDER BY year, month;
-- Users Who have Never Saved
SELECT user_id
FROM transactions
GROUP BY user_id
HAVING SUM(
        CASE
            WHEN category='Savings'
            THEN 1
            ELSE 0
        END
    ) = 0;
-- Cumulative Spending Per User
SELECT
    user_id,
    transaction_date,
    amount_ngn,

    SUM(amount_ngn) OVER(
        PARTITION BY user_id
        ORDER BY transaction_date
    ) AS cumulative_spending

FROM transactions
WHERE transaction_type = 'Expense'
ORDER BY user_id, transaction_date;
-- Month With Highest Average Expense Per User
SELECT
    year,
    month,
    AVG(amount_ngn) AS avg_expense
FROM transactions
WHERE transaction_type = 'Expense'
GROUP BY year, month
ORDER BY avg_expense DESC
LIMIT 1;
-- CTE: Top 10% Of Spenders
WITH user_spending AS (
    SELECT
        user_id,
        SUM(amount_ngn) AS total_spent
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY user_id
),

ranked_users AS (
    SELECT
        user_id,
        total_spent,
        NTILE(10) OVER (
            ORDER BY total_spent DESC
        ) AS spending_decile
    FROM user_spending
)

SELECT
    user_id,
    total_spent
FROM ranked_users
WHERE spending_decile = 1
ORDER BY total_spent DESC;


SELECT COUNT(DISTINCT transaction_id)
FROM transactions;
SELECT COUNT(*) FROM transactions;

-- Net savings rate per user = (income - expenses) / income * 100
-- Note: this dataset records a "Savings" EXPENSE category too; that category is
-- treated as spending here, so use this net measure as the canonical savings rate.
SELECT
    user_id,
    SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END) AS total_expense,
    ROUND(
        100.0 * SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE -amount_ngn END)
        / NULLIF(SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END), 0),
        2
    ) AS net_savings_rate_pct
FROM transactions
GROUP BY user_id
ORDER BY net_savings_rate_pct DESC;