##PART B – Debit & Credit Analytics (12 KPIs)



-- KPI 1: Total Debit Amount

SELECT
    COUNT(*) AS Total_Debit_Transactions,
    ROUND(SUM(amount), 2) AS Total_Debit_Amount
FROM debit_credit_data_clean
WHERE UPPER(TRIM(transaction_type)) = 'DEBIT';

-- KPI 2: Total Credit Amount

SELECT
    COUNT(*) AS Total_Credit_Transactions,
    ROUND(SUM(amount), 2) AS Total_Credit_Amount
FROM debit_credit_data_clean
WHERE UPPER(TRIM(transaction_type)) = 'CREDIT';

-- KPI 3: Average Transaction Amount

SELECT
    ROUND(AVG(amount), 2) AS Average_Transaction_Amount
FROM debit_credit_data_clean;

-- KPI 4: Branch-Wise Transaction Analysis

SELECT
    branch,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(amount), 2) AS Total_Transaction_Amount
FROM debit_credit_data_clean
GROUP BY branch
ORDER BY Total_Transaction_Amount DESC;

-- KPI 5: Transaction Method Analysis

SELECT
    transaction_method,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(amount), 2) AS Total_Transaction_Amount
FROM debit_credit_data_clean
GROUP BY transaction_method
ORDER BY Total_Transactions DESC;

-- KPI 6: Branch Transaction Growth

WITH Branch_Monthly AS (
    SELECT
        branch,
        DATE_FORMAT(transaction_date, '%Y-%m-01') AS Transaction_Month,
        SUM(amount) AS Monthly_Transaction_Amount
    FROM debit_credit_data_clean
    GROUP BY
        branch,
        DATE_FORMAT(transaction_date, '%Y-%m-01')
),

Branch_Growth AS (
    SELECT
        branch,
        Transaction_Month,
        Monthly_Transaction_Amount,

        LAG(Monthly_Transaction_Amount) OVER (
            PARTITION BY branch
            ORDER BY Transaction_Month
        ) AS Previous_Month_Amount

    FROM Branch_Monthly
)

SELECT
    branch,
    Transaction_Month,
    ROUND(Monthly_Transaction_Amount, 2) AS Current_Month_Amount,
    ROUND(Previous_Month_Amount, 2) AS Previous_Month_Amount,

    ROUND(
        100 * (Monthly_Transaction_Amount - Previous_Month_Amount)
        / NULLIF(Previous_Month_Amount, 0),
        2
    ) AS Growth_Percentage

FROM Branch_Growth
ORDER BY branch, Transaction_Month;



DESCRIBE debit_credit_data_clean;

-- KPI-7 CREDIT TO DEBIT RATIO

SELECT
    ROUND(SUM(CASE
        WHEN UPPER(TRIM(transaction_type)) = 'CREDIT'
        THEN amount ELSE 0
    END), 2) AS total_credit_amount,

    ROUND(SUM(CASE
        WHEN UPPER(TRIM(transaction_type)) = 'DEBIT'
        THEN amount ELSE 0
    END), 2) AS total_debit_amount,

    ROUND(
        SUM(CASE
            WHEN UPPER(TRIM(transaction_type)) = 'CREDIT'
            THEN amount ELSE 0
        END)
        /
        NULLIF(SUM(CASE
            WHEN UPPER(TRIM(transaction_type)) = 'DEBIT'
            THEN amount ELSE 0
        END), 0),
    4) AS credit_to_debit_ratio

FROM debit_credit_data_clean;

-- B4. NET TRANSACTION AMOUNT

SELECT
    ROUND(
        SUM(CASE
            WHEN UPPER(TRIM(transaction_type)) = 'CREDIT'
                THEN amount
            WHEN UPPER(TRIM(transaction_type)) = 'DEBIT'
                THEN -amount
            ELSE 0
        END),
    2) AS net_transaction_amount
FROM debit_credit_data_clean;
--  KPI-7. ACCOUNT ACTIVITY RATIO

WITH ranked_transactions AS (
    SELECT
        account_number,
        transaction_date,
        balance,
        COUNT(*) OVER (
            PARTITION BY account_number
        ) AS transaction_count,
        ROW_NUMBER() OVER (
            PARTITION BY account_number
            ORDER BY transaction_date DESC
        ) AS rn
    FROM debit_credit_data_clean
),
account_activity AS (
    SELECT
        account_number,
        transaction_count,
        balance AS latest_balance,
        transaction_count / NULLIF(balance, 0)
            AS account_activity_ratio
    FROM ranked_transactions
    WHERE rn = 1
)
SELECT
    COUNT(*) AS accounts_analysed,
    ROUND(AVG(account_activity_ratio), 6)
        AS average_account_activity_ratio
FROM account_activity;
-- ** TRANSACTIONS PER DAY

SELECT
    transaction_date,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS transaction_amount
FROM debit_credit_data_clean
GROUP BY transaction_date
ORDER BY transaction_date;

--  KPI-8 TRANSACTIONS PER WEEK

SELECT
    YEAR(transaction_date) AS transaction_year,
    WEEK(transaction_date, 3) AS transaction_week,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS transaction_amount
FROM debit_credit_data_clean
GROUP BY
    YEAR(transaction_date),
    WEEK(transaction_date, 3)
ORDER BY
    transaction_year,
    transaction_week;
    -- B6.3 TRANSACTIONS PER MONTH

SELECT
    DATE_FORMAT(transaction_date, '%Y-%m') AS transaction_month,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS transaction_amount
FROM debit_credit_data_clean
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY transaction_month;
-- B8. TRANSACTION VOLUME BY BANK

SELECT
    bank_name,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_transaction_amount
FROM debit_credit_data_clean
GROUP BY bank_name
ORDER BY total_transaction_amount DESC;

--  KPI-9. TRANSACTION METHOD DISTRIBUTION

SELECT
    transaction_method,
    COUNT(*) AS transaction_count,

    ROUND(
        100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM debit_credit_data_clean),
        2
    ) AS transaction_percentage,

    ROUND(SUM(amount), 2) AS total_transaction_amount

FROM debit_credit_data_clean
GROUP BY transaction_method
ORDER BY transaction_count DESC;

--  KPI-10. BRANCH TRANSACTION GROWTH

WITH Branch_Monthly AS (
    SELECT
        branch,
        DATE_FORMAT(transaction_date, '%Y-%m-01') AS transaction_month,
        SUM(amount) AS monthly_transaction_amount
    FROM debit_credit_data_clean
    GROUP BY
        branch,
        DATE_FORMAT(transaction_date, '%Y-%m-01')
),
Branch_Growth AS (
    SELECT
        branch,
        transaction_month,
        monthly_transaction_amount,
        LAG(monthly_transaction_amount) OVER (
            PARTITION BY branch
            ORDER BY transaction_month
        ) AS previous_month_amount
    FROM Branch_Monthly
)
SELECT
    branch,
    transaction_month,
    ROUND(monthly_transaction_amount, 2) AS current_month_amount,
    ROUND(previous_month_amount, 2) AS previous_month_amount,
    ROUND(
        100 * (monthly_transaction_amount - previous_month_amount)
        / NULLIF(previous_month_amount, 0),
        2
    ) AS growth_percentage
FROM Branch_Growth
ORDER BY branch, transaction_month;
-- CHECK TRANSACTION AMOUNT DISTRIBUTION

SELECT
    COUNT(*) AS total_transactions,
    MIN(amount) AS minimum_amount,
    ROUND(AVG(amount), 2) AS average_amount,
    MAX(amount) AS maximum_amount
FROM debit_credit_data_clean;
-- B11 SUPPORTING ANALYSIS: TRANSACTION AMOUNT PERCENTILES

WITH amount_percentiles AS (
    SELECT
        amount,
        CUME_DIST() OVER (ORDER BY amount) AS amount_percentile
    FROM debit_credit_data_clean
)
SELECT
    MIN(CASE
        WHEN amount_percentile >= 0.95
        THEN amount
    END) AS percentile_95,

    MIN(CASE
        WHEN amount_percentile >= 0.99
        THEN amount
    END) AS percentile_99

FROM amount_percentiles;

--  KPI 11. HIGH-RISK TRANSACTION FLAG

SET @high_risk_amount_threshold := 4760.81;

SELECT
    customer_id,
    customer_name,
    account_number,
    transaction_date,
    transaction_type,
    amount,
    balance,
    branch,
    bank_name,
    CASE
        WHEN amount >= @high_risk_amount_threshold
        THEN 'REVIEW FLAG'
        ELSE 'NOT FLAGGED'
    END AS high_risk_transaction_flag
FROM debit_credit_data_clean
WHERE amount >= @high_risk_amount_threshold
ORDER BY amount DESC;
SELECT @high_risk_amount_threshold;
SET @high_risk_amount_threshold := 4760.81;

SELECT
    customer_id,
    customer_name,
    account_number,
    transaction_date,
    transaction_type,
    amount,
    balance,
    branch,
    bank_name,
    'REVIEW FLAG' AS high_risk_transaction_flag
FROM debit_credit_data_clean
WHERE amount >= 4760.81
ORDER BY amount DESC;
-- KPI 12. SUSPICIOUS TRANSACTION FREQUENCY

SELECT
    DATE_FORMAT(transaction_date, '%Y-%m')
        AS transaction_month,

    COUNT(*) AS flagged_transaction_frequency,

    ROUND(SUM(amount), 2)
        AS flagged_transaction_amount

FROM debit_credit_data_clean

WHERE amount >= 4760.81

GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')

ORDER BY transaction_month;