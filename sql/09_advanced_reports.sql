-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 09_advanced_reports.sql
-- Purpose: Advanced report queries for final demonstration
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- Report 1: Branch Performance Report
-- Purpose:
-- Shows branch-wise customers, employees, accounts,
-- total balance, transactions, and outstanding loans.
-- =========================================================

SELECT
    branch_id,
    branch_name,
    branch_code,
    city,
    total_customers,
    total_employees,
    total_accounts,
    total_account_balance,
    total_transactions,
    total_outstanding_loan
FROM vw_branch_performance
ORDER BY total_account_balance DESC;


-- =========================================================
-- Report 2: Customer Full Profile Report
-- Purpose:
-- Shows customer identity, branch, contact, KYC, account,
-- account type, balance, and account status.
-- =========================================================

SELECT
    customer_id,
    customer_code,
    full_name,
    gender,
    occupation,
    customer_status,
    branch_name,
    branch_city,
    phone,
    email,
    kyc_status,
    account_number,
    account_type,
    balance,
    account_status
FROM vw_customer_account_summary
ORDER BY customer_id, account_number;


-- =========================================================
-- Report 3: Top Customers by Total Balance
-- Purpose:
-- Identifies the highest-value customers by total account balance.
-- =========================================================

SELECT
    c.customer_id,
    c.customer_code,
    c.full_name,
    b.branch_name,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM customers c
JOIN branches b
    ON c.branch_id = b.branch_id
JOIN accounts a
    ON c.customer_id = a.customer_id
GROUP BY
    c.customer_id,
    c.customer_code,
    c.full_name,
    b.branch_name
ORDER BY total_balance DESC
LIMIT 10;


-- =========================================================
-- Report 4: Account KYC Risk Report
-- Purpose:
-- Shows accounts with KYC and account risk status.
-- Useful for compliance monitoring.
-- =========================================================

SELECT
    account_id,
    account_number,
    customer_code,
    customer_name,
    customer_status,
    account_type,
    balance,
    account_status,
    kyc_status,
    account_risk_level
FROM vw_account_kyc_risk_summary
ORDER BY
    CASE account_risk_level
        WHEN 'HIGH' THEN 1
        WHEN 'MEDIUM' THEN 2
        ELSE 3
    END,
    balance DESC;


-- =========================================================
-- Report 5: Pending or Rejected KYC Accounts
-- Purpose:
-- Lists accounts that need KYC/compliance attention.
-- =========================================================

SELECT
    account_id,
    account_number,
    customer_code,
    customer_name,
    kyc_status,
    account_status,
    balance,
    account_risk_level
FROM vw_account_kyc_risk_summary
WHERE kyc_status <> 'VERIFIED'
   OR kyc_status IS NULL
ORDER BY account_risk_level DESC, balance DESC;


-- =========================================================
-- Report 6: Daily Transaction Summary
-- Purpose:
-- Shows date-wise and type-wise transaction volume.
-- =========================================================

SELECT
    transaction_day,
    transaction_type,
    transaction_status,
    total_transactions,
    total_amount,
    average_transaction_amount
FROM vw_daily_transaction_summary
ORDER BY transaction_day DESC, transaction_type;


-- =========================================================
-- Report 7: High-Value Transaction Report
-- Purpose:
-- Identifies transactions equal to or above 100,000.
-- Useful for suspicious transaction monitoring.
-- =========================================================

SELECT
    transaction_id,
    transaction_reference,
    transaction_type,
    source_account_number,
    destination_account_number,
    source_customer_name,
    destination_customer_name,
    amount,
    transaction_status,
    processed_by,
    transaction_date,
    remarks
FROM vw_transaction_report
WHERE amount >= 100000
ORDER BY amount DESC, transaction_date DESC;


-- =========================================================
-- Report 8: Account Statement Report
-- Purpose:
-- Shows all transactions for a specific account number.
-- Change the account number as needed.
-- Example account_number: 1000000002
-- =========================================================

SELECT
    transaction_reference,
    transaction_type,
    source_account_number,
    destination_account_number,
    amount,
    transaction_status,
    processed_by,
    transaction_date,
    remarks
FROM vw_transaction_report
WHERE source_account_number = '1000000002'
   OR destination_account_number = '1000000002'
ORDER BY transaction_date DESC;


-- =========================================================
-- Report 9: Fraud Alert Monitoring Report
-- Purpose:
-- Shows fraud alerts by risk level and status.
-- =========================================================

SELECT
    fraud_alert_id,
    alert_type,
    alert_message,
    risk_level,
    alert_status,
    account_number,
    customer_name,
    transaction_reference,
    transaction_amount,
    transaction_date,
    resolved_by,
    created_at,
    resolved_at
FROM vw_fraud_alert_report
ORDER BY
    CASE risk_level
        WHEN 'HIGH' THEN 1
        WHEN 'MEDIUM' THEN 2
        ELSE 3
    END,
    created_at DESC;


-- =========================================================
-- Report 10: Open High-Risk Fraud Alerts
-- Purpose:
-- Shows unresolved high-risk alerts only.
-- =========================================================

SELECT
    fraud_alert_id,
    alert_type,
    alert_message,
    risk_level,
    alert_status,
    account_number,
    customer_name,
    transaction_reference,
    transaction_amount,
    created_at
FROM vw_fraud_alert_report
WHERE risk_level = 'HIGH'
  AND alert_status IN ('OPEN', 'UNDER_REVIEW')
ORDER BY created_at DESC;


-- =========================================================
-- Report 11: Loan Outstanding Report
-- Purpose:
-- Shows active/approved loans with outstanding balances.
-- =========================================================

SELECT
    loan_id,
    customer_code,
    customer_name,
    loan_type,
    principal_amount,
    interest_rate,
    duration_months,
    total_paid,
    outstanding_amount,
    loan_status,
    approved_by,
    applied_at,
    approved_at
FROM vw_loan_summary
WHERE loan_status IN ('APPROVED', 'ACTIVE', 'UNDER_REVIEW')
ORDER BY outstanding_amount DESC;


-- =========================================================
-- Report 12: Loan Payment History Report
-- Purpose:
-- Shows loan repayments with transaction references.
-- =========================================================

SELECT
    lp.loan_payment_id,
    l.loan_id,
    c.customer_code,
    c.full_name AS customer_name,
    lt.type_name AS loan_type,
    lp.payment_amount,
    lp.remaining_balance,
    lp.payment_date,
    t.transaction_reference,
    t.transaction_status
FROM loan_payments lp
JOIN loans l
    ON lp.loan_id = l.loan_id
JOIN customers c
    ON l.customer_id = c.customer_id
JOIN loan_types lt
    ON l.loan_type_id = lt.loan_type_id
LEFT JOIN transactions t
    ON lp.transaction_id = t.transaction_id
ORDER BY lp.payment_date DESC;


-- =========================================================
-- Report 13: Failed Login Monitoring Report
-- Purpose:
-- Shows failed login attempts by username.
-- Useful for security monitoring.
-- =========================================================

SELECT
    username_attempted,
    COUNT(*) AS failed_attempts,
    MAX(attempt_time) AS last_failed_attempt,
    MIN(attempt_time) AS first_failed_attempt
FROM login_attempts
WHERE attempt_status = 'FAILED'
GROUP BY username_attempted
ORDER BY failed_attempts DESC, last_failed_attempt DESC;


-- =========================================================
-- Report 14: User Role and Permission Report
-- Purpose:
-- Shows role-based access control details.
-- =========================================================

SELECT
    username,
    user_status,
    role_name,
    permission_name,
    permission_description
FROM vw_user_role_permissions
ORDER BY username, role_name, permission_name;


-- =========================================================
-- Report 15: Employee Activity Report
-- Purpose:
-- Shows employee activities with user and branch information.
-- =========================================================

SELECT
    employee_id,
    employee_name,
    designation,
    employee_status,
    branch_name,
    username,
    activity_type,
    module_name,
    activity_description,
    activity_time,
    ip_address
FROM vw_employee_activity_summary
ORDER BY activity_time DESC;


-- =========================================================
-- Report 16: Transaction Reversal Report
-- Purpose:
-- Shows original and reversal transaction records.
-- =========================================================

SELECT
    tr.reversal_id,
    original_t.transaction_reference AS original_transaction_reference,
    reversal_t.transaction_reference AS reversal_transaction_reference,
    e.employee_name AS reversed_by,
    tr.reversal_reason,
    tr.reversal_status,
    tr.reversed_at
FROM transaction_reversals tr
JOIN transactions original_t
    ON tr.original_transaction_id = original_t.transaction_id
LEFT JOIN transactions reversal_t
    ON tr.reversal_transaction_id = reversal_t.transaction_id
JOIN employees e
    ON tr.reversed_by = e.employee_id
ORDER BY tr.reversed_at DESC;


-- =========================================================
-- Report 17: Account Status History Report
-- Purpose:
-- Shows account freeze/unfreeze/close history.
-- =========================================================

SELECT
    ash.status_history_id,
    a.account_number,
    c.full_name AS customer_name,
    ash.old_status,
    ash.new_status,
    e.employee_name AS changed_by,
    ash.reason,
    ash.changed_at
FROM account_status_history ash
JOIN accounts a
    ON ash.account_id = a.account_id
JOIN customers c
    ON a.customer_id = c.customer_id
LEFT JOIN employees e
    ON ash.changed_by = e.employee_id
ORDER BY ash.changed_at DESC;


-- =========================================================
-- Report 18: Monthly Transaction Summary
-- Purpose:
-- Shows month-wise transaction volume and amount.
-- =========================================================

SELECT
    DATE_FORMAT(t.transaction_date, '%Y-%m') AS transaction_month,
    tt.type_name AS transaction_type,
    t.transaction_status,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_amount
FROM transactions t
JOIN transaction_types tt
    ON t.transaction_type_id = tt.transaction_type_id
GROUP BY
    DATE_FORMAT(t.transaction_date, '%Y-%m'),
    tt.type_name,
    t.transaction_status
ORDER BY transaction_month DESC, transaction_type;


-- =========================================================
-- Report 19: Service Charge Rules Report
-- Purpose:
-- Shows active/inactive service charges by account type.
-- =========================================================

SELECT
    at.type_name AS account_type,
    sc.charge_name,
    sc.charge_amount,
    sc.charge_percentage,
    sc.charge_frequency,
    sc.charge_status
FROM service_charges sc
JOIN account_types at
    ON sc.account_type_id = at.account_type_id
ORDER BY at.type_name, sc.charge_name;


-- =========================================================
-- Report 20: Interest Posting Report
-- Purpose:
-- Shows interest credited to accounts.
-- =========================================================

SELECT
    ip.interest_posting_id,
    a.account_number,
    c.full_name AS customer_name,
    at.type_name AS account_type,
    ir.annual_rate,
    ip.period_start,
    ip.period_end,
    ip.average_balance,
    ip.interest_amount,
    t.transaction_reference,
    ip.posted_at
FROM interest_postings ip
JOIN accounts a
    ON ip.account_id = a.account_id
JOIN customers c
    ON a.customer_id = c.customer_id
JOIN account_types at
    ON a.account_type_id = at.account_type_id
JOIN interest_rates ir
    ON ip.interest_rate_id = ir.interest_rate_id
LEFT JOIN transactions t
    ON ip.transaction_id = t.transaction_id
ORDER BY ip.posted_at DESC;


-- =========================================================
-- Final Success Message
-- =========================================================

SELECT 'Advanced reports executed successfully' AS message;