USE bank_loan_analytics;

SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bank_loan_analytics'
AND TABLE_NAME = 'loan_data'
ORDER BY ORDINAL_POSITION;

USE bank_loan_analytics;


-- KPI 1: Total Loan Amount Funded

SELECT
    ROUND(SUM(funded_amount), 2) AS Total_Loan_Amount_Funded
FROM loan_data;


-- KPI 2: Total Loans

SELECT
    COUNT(DISTINCT account_id) AS Total_Loans
FROM loan_data;


-- KPI 3: Total Collection

SELECT
    ROUND(SUM(total_payment), 2) AS Total_Collection
FROM loan_data;


-- KPI 4: Total Interest

SELECT
    ROUND(SUM(interest_recovered), 2) AS Total_Interest
FROM loan_data;


-- KPI 5: Branch-Wise Performance
-- Interest, Fees and Total Revenue

SELECT
    branch_name,
    ROUND(SUM(interest_recovered), 2) AS Total_Interest,
    ROUND(SUM(total_payment) - SUM(funded_amount)
          - SUM(interest_recovered), 2) AS Other_Revenue,
    ROUND(SUM(total_payment) - SUM(funded_amount), 2) AS Total_Revenue
FROM loan_data
GROUP BY branch_name
ORDER BY Total_Revenue DESC;


-- KPI 6: State-Wise Loan Distribution

SELECT
    state_abbr_loan,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY state_abbr_loan
ORDER BY Total_Loans DESC;


-- KPI 7: Religion-Wise Loan Distribution

SELECT
    religion,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY religion
ORDER BY Total_Loans DESC;


-- KPI 8: Product Group-Wise Loan Distribution

SELECT
    product_id,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY product_id
ORDER BY Total_Loans DESC;


-- KPI 9: Loan Disbursement Trend (Year/Month)

SELECT
    DATE_FORMAT(
        STR_TO_DATE(disbursement_date, '%Y-%m-%d'),
        '%Y-%m'
    ) AS Disbursement_Month,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
WHERE disbursement_date IS NOT NULL
  AND disbursement_date <> ''
GROUP BY Disbursement_Month
ORDER BY Disbursement_Month;


-- KPI 10: Grade-Wise Loan Distribution

SELECT
    grade,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY grade
ORDER BY Total_Loans DESC;


-- KPI 11: Default Loan Count

SELECT
    COUNT(DISTINCT account_id) AS Default_Loan_Count
FROM loan_data
WHERE UPPER(TRIM(is_default_loan)) = 'Y';


-- KPI 12: Delinquent Client Count

SELECT
    COUNT(DISTINCT client_id) AS Delinquent_Client_Count
FROM loan_data
WHERE UPPER(TRIM(is_delinquent_loan)) = 'Y';


-- KPI 13: Delinquent Loan Rate

SELECT
    COUNT(DISTINCT CASE
        WHEN UPPER(TRIM(is_delinquent_loan)) = 'Y'
        THEN account_id
    END) AS Delinquent_Loan_Count,

    COUNT(DISTINCT account_id) AS Total_Loans,

    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN UPPER(TRIM(is_delinquent_loan)) = 'Y'
            THEN account_id
        END)
        / NULLIF(COUNT(DISTINCT account_id), 0),
        2
    ) AS Delinquent_Loan_Rate_Percentage
FROM loan_data;


-- KPI 14: Default Loan Rate

SELECT
    COUNT(DISTINCT CASE
        WHEN UPPER(TRIM(is_default_loan)) = 'Y'
        THEN account_id
    END) AS Default_Loan_Count,

    COUNT(DISTINCT account_id) AS Total_Loans,

    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN UPPER(TRIM(is_default_loan)) = 'Y'
            THEN account_id
        END)
        / NULLIF(COUNT(DISTINCT account_id), 0),
        2
    ) AS Default_Loan_Rate_Percentage
FROM loan_data;


-- KPI 15: Loan Status-Wise Distribution

SELECT
    loan_status,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY loan_status
ORDER BY Total_Loans DESC;


-- KPI 16: Age Group-Wise Loan Distribution

SELECT
    age_group,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount
FROM loan_data
GROUP BY age_group
ORDER BY Total_Loans DESC;


-- KPI 17: No Verified Loans

SELECT
    COUNT(DISTINCT account_id) AS No_Verified_Loans
FROM loan_data
WHERE LOWER(TRIM(verification_status)) IN
      ('not verified', 'unverified', 'not verified');


-- KPI 18: Loan Maturity / Repayment Timeline

SELECT
    term,
    COUNT(DISTINCT account_id) AS Total_Loans,
    ROUND(SUM(funded_amount), 2) AS Total_Funded_Amount,
    MIN(STR_TO_DATE(disbursement_date, '%Y-%m-%d'))
        AS First_Disbursement_Date,
    MAX(
        DATE_ADD(
            STR_TO_DATE(disbursement_date, '%Y-%m-%d'),
            INTERVAL CAST(
                REGEXP_SUBSTR(term, '[0-9]+') AS UNSIGNED
            ) MONTH
        )
    ) AS Expected_Maturity_Date
FROM loan_data
WHERE disbursement_date IS NOT NULL
  AND disbursement_date <> ''
GROUP BY term
ORDER BY term;
