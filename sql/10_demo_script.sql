-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 10_demo_script.sql
-- Purpose: Final demo queries for viva/presentation
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- Demo 1: Show all created tables
-- =========================================================

SHOW TABLES;


-- =========================================================
-- Demo 2: Show all views
-- =========================================================

SHOW FULL TABLES
WHERE Table_type = 'VIEW';


-- =========================================================
-- Demo 3: Customer account summary
-- Shows customer, branch, KYC, and account information.
-- =========================================================

SELECT
    customer_code,
    full_name,
    gender,
    occupation,
    branch_name,
    phone,
    email,
    kyc_status,
    account_number,
    account_type,
    balance,
    account_status
FROM vw_customer_account_summary
ORDER BY customer_code;


-- =========================================================
-- Demo 4: Branch performance report
-- Shows branch-wise customers, employees, accounts, balance,
-- transactions, and outstanding loans.
-- =========================================================

SELECT *
FROM vw_branch_performance
ORDER BY total_account_balance DESC;


-- =========================================================
-- Demo 5: Role-based access control
-- Shows users, roles, and permissions.
-- =========================================================

SELECT
    username,
    user_status,
    role_name,
    permission_name
FROM vw_user_role_permissions
ORDER BY username, role_name, permission_name;


-- =========================================================
-- Demo 6: Current account balances before transfer
-- =========================================================

SELECT
    account_id,
    account_number,
    balance,
    account_status
FROM accounts
WHERE account_id IN (1, 2);


-- =========================================================
-- Demo 7: Successful fund transfer
-- This demonstrates stored procedure and transaction control.
-- =========================================================

CALL sp_transfer_funds(
    2,
    1,
    1000.00,
    3,
    'Demo transfer from account 2 to account 1'
);


-- =========================================================
-- Demo 8: Account balances after transfer
-- Account 2 should decrease by 1000.
-- Account 1 should increase by 1000.
-- =========================================================

SELECT
    account_id,
    account_number,
    balance,
    account_status
FROM accounts
WHERE account_id IN (1, 2);


-- =========================================================
-- Demo 9: Latest transaction report
-- Shows the transfer transaction created by procedure.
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
ORDER BY transaction_date DESC
LIMIT 5;


-- =========================================================
-- Demo 10: Failed transfer / rollback test
-- This should fail because the amount is too high.
-- After failure, balances should remain unchanged.
-- =========================================================

-- Uncomment this section during demo if you want to show rollback.
-- CALL sp_transfer_funds(
--     1,
--     2,
--     99999999.00,
--     3,
--     'Rollback test: insufficient balance'
-- );


-- =========================================================
-- Demo 11: High-value transaction trigger test
-- This deposit should automatically create a fraud alert.
-- =========================================================

CALL sp_deposit_money(
    2,
    150000.00,
    3,
    'Demo high-value deposit trigger test'
);


-- =========================================================
-- Demo 12: Fraud alert report
-- Shows trigger-generated fraud alert.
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
ORDER BY created_at DESC
LIMIT 10;


-- =========================================================
-- Demo 13: Audit log report
-- Shows trigger-generated audit log records.
-- =========================================================

SELECT
    audit_log_id,
    user_id,
    employee_id,
    action_type,
    table_name,
    record_id,
    new_value,
    action_time,
    ip_address
FROM audit_logs
ORDER BY audit_log_id DESC
LIMIT 10;


-- =========================================================
-- Demo 14: Account KYC risk report
-- Shows KYC/account risk classification.
-- =========================================================

SELECT
    account_number,
    customer_code,
    customer_name,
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
    END;


-- =========================================================
-- Demo 15: Loan summary report
-- =========================================================

SELECT
    loan_id,
    customer_code,
    customer_name,
    loan_type,
    principal_amount,
    total_paid,
    outstanding_amount,
    loan_status,
    approved_by
FROM vw_loan_summary
ORDER BY outstanding_amount DESC;


-- =========================================================
-- Demo 16: Index demonstration using EXPLAIN
-- Shows whether index can be used for transaction date filtering.
-- =========================================================

EXPLAIN
SELECT *
FROM transactions
WHERE transaction_date BETWEEN '2026-05-01' AND '2026-05-31';


-- =========================================================
-- Final message
-- =========================================================

SELECT 'Final demo script executed successfully' AS message;