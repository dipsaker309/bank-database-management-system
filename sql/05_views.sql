-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 05_views.sql
-- Purpose: Create SQL views for reporting and simplified access
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- 1. Customer Profile View
-- Purpose:
-- Shows customer identity, branch, contact, and KYC information.
-- Useful for customer service and customer verification.
-- =========================================================

CREATE OR REPLACE VIEW vw_customer_profile AS
SELECT
    c.customer_id,
    c.customer_code,
    c.full_name,
    c.date_of_birth,
    c.gender,
    c.occupation,
    c.customer_status,

    b.branch_id,
    b.branch_name,
    b.city AS branch_city,

    cc.phone,
    cc.email,
    cc.present_address,
    cc.permanent_address,

    k.nid_number,
    k.passport_number,
    k.tin_number,
    k.kyc_status,
    e.employee_name AS kyc_verified_by,
    k.verified_at

FROM customers c
JOIN branches b
    ON c.branch_id = b.branch_id
LEFT JOIN customer_contacts cc
    ON c.customer_id = cc.customer_id
LEFT JOIN customer_kyc k
    ON c.customer_id = k.customer_id
LEFT JOIN employees e
    ON k.verified_by = e.employee_id;


-- =========================================================
-- 2. Customer Account Summary View
-- Purpose:
-- Shows each customer with branch, contact, KYC, and account details.
-- Useful for account management and customer account overview.
-- =========================================================

CREATE OR REPLACE VIEW vw_customer_account_summary AS
SELECT
    c.customer_id,
    c.customer_code,
    c.full_name,
    c.gender,
    c.occupation,
    c.customer_status,

    b.branch_name,
    b.city AS branch_city,

    cc.phone,
    cc.email,

    a.account_id,
    a.account_number,
    at.type_name AS account_type,
    a.balance,
    a.account_status,
    a.opened_at,

    k.kyc_status

FROM customers c
JOIN branches b
    ON c.branch_id = b.branch_id
LEFT JOIN customer_contacts cc
    ON c.customer_id = cc.customer_id
LEFT JOIN accounts a
    ON c.customer_id = a.customer_id
LEFT JOIN account_types at
    ON a.account_type_id = at.account_type_id
LEFT JOIN customer_kyc k
    ON c.customer_id = k.customer_id;


-- =========================================================
-- 3. Branch Performance View
-- Purpose:
-- Shows branch-wise customers, employees, accounts, balance,
-- transactions, and outstanding loan amount.
--
-- Note:
-- Subqueries are used to avoid duplicate counting caused by
-- joining multiple one-to-many tables together.
-- =========================================================

CREATE OR REPLACE VIEW vw_branch_performance AS
SELECT
    b.branch_id,
    b.branch_name,
    b.branch_code,
    b.city,

    (
        SELECT COUNT(*)
        FROM customers c
        WHERE c.branch_id = b.branch_id
    ) AS total_customers,

    (
        SELECT COUNT(*)
        FROM employees e
        WHERE e.branch_id = b.branch_id
    ) AS total_employees,

    (
        SELECT COUNT(*)
        FROM accounts a
        WHERE a.branch_id = b.branch_id
    ) AS total_accounts,

    (
        SELECT COALESCE(SUM(a.balance), 0)
        FROM accounts a
        WHERE a.branch_id = b.branch_id
    ) AS total_account_balance,

    (
        SELECT COUNT(DISTINCT t.transaction_id)
        FROM transactions t
        JOIN accounts a
            ON t.source_account_id = a.account_id
            OR t.destination_account_id = a.account_id
        WHERE a.branch_id = b.branch_id
    ) AS total_transactions,

    (
        SELECT COALESCE(SUM(l.outstanding_amount), 0)
        FROM loans l
        JOIN customers c
            ON l.customer_id = c.customer_id
        WHERE c.branch_id = b.branch_id
    ) AS total_outstanding_loan

FROM branches b;


-- =========================================================
-- 4. Transaction Report View
-- Purpose:
-- Shows all transactions with transaction type, source account,
-- destination account, employee, status, and remarks.
-- Useful for transaction monitoring and reporting.
-- =========================================================

CREATE OR REPLACE VIEW vw_transaction_report AS
SELECT
    t.transaction_id,
    t.transaction_reference,
    tt.type_name AS transaction_type,

    sa.account_number AS source_account_number,
    da.account_number AS destination_account_number,

    source_customer.full_name AS source_customer_name,
    destination_customer.full_name AS destination_customer_name,

    t.amount,
    t.transaction_status,

    e.employee_name AS processed_by,
    t.transaction_date,
    t.remarks

FROM transactions t
JOIN transaction_types tt
    ON t.transaction_type_id = tt.transaction_type_id
LEFT JOIN accounts sa
    ON t.source_account_id = sa.account_id
LEFT JOIN accounts da
    ON t.destination_account_id = da.account_id
LEFT JOIN customers source_customer
    ON sa.customer_id = source_customer.customer_id
LEFT JOIN customers destination_customer
    ON da.customer_id = destination_customer.customer_id
LEFT JOIN employees e
    ON t.processed_by = e.employee_id;


-- =========================================================
-- 5. Daily Transaction Summary View
-- Purpose:
-- Shows day-wise transaction count and amount by transaction type.
-- Useful for daily banking report.
-- =========================================================

CREATE OR REPLACE VIEW vw_daily_transaction_summary AS
SELECT
    DATE(t.transaction_date) AS transaction_day,
    tt.type_name AS transaction_type,
    t.transaction_status,
    COUNT(t.transaction_id) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_amount,
    COALESCE(AVG(t.amount), 0) AS average_transaction_amount

FROM transactions t
JOIN transaction_types tt
    ON t.transaction_type_id = tt.transaction_type_id

GROUP BY
    DATE(t.transaction_date),
    tt.type_name,
    t.transaction_status;


-- =========================================================
-- 6. Loan Summary View
-- Purpose:
-- Shows customer loan details, loan type, approval employee,
-- outstanding amount, and payment summary.
-- Useful for loan management.
-- =========================================================

CREATE OR REPLACE VIEW vw_loan_summary AS
SELECT
    l.loan_id,

    c.customer_id,
    c.customer_code,
    c.full_name AS customer_name,

    lt.type_name AS loan_type,
    l.principal_amount,
    l.interest_rate,
    l.duration_months,
    l.outstanding_amount,
    l.loan_status,

    e.employee_name AS approved_by,

    l.applied_at,
    l.approved_at,

    COUNT(lp.loan_payment_id) AS total_payments,
    COALESCE(SUM(lp.payment_amount), 0) AS total_paid

FROM loans l
JOIN customers c
    ON l.customer_id = c.customer_id
JOIN loan_types lt
    ON l.loan_type_id = lt.loan_type_id
LEFT JOIN employees e
    ON l.approved_by = e.employee_id
LEFT JOIN loan_payments lp
    ON l.loan_id = lp.loan_id

GROUP BY
    l.loan_id,
    c.customer_id,
    c.customer_code,
    c.full_name,
    lt.type_name,
    l.principal_amount,
    l.interest_rate,
    l.duration_months,
    l.outstanding_amount,
    l.loan_status,
    e.employee_name,
    l.applied_at,
    l.approved_at;


-- =========================================================
-- 7. Fraud Alert Report View
-- Purpose:
-- Shows fraud alerts with account, customer, transaction,
-- risk level, alert status, and resolving employee.
-- Useful for fraud monitoring.
-- =========================================================

CREATE OR REPLACE VIEW vw_fraud_alert_report AS
SELECT
    fa.fraud_alert_id,
    fa.alert_type,
    fa.alert_message,
    fa.risk_level,
    fa.alert_status,

    a.account_number,
    c.full_name AS customer_name,

    t.transaction_reference,
    t.amount AS transaction_amount,
    t.transaction_date,

    resolver.employee_name AS resolved_by,
    fa.created_at,
    fa.resolved_at

FROM fraud_alerts fa
LEFT JOIN accounts a
    ON fa.account_id = a.account_id
LEFT JOIN customers c
    ON a.customer_id = c.customer_id
LEFT JOIN transactions t
    ON fa.transaction_id = t.transaction_id
LEFT JOIN employees resolver
    ON fa.resolved_by = resolver.employee_id;


-- =========================================================
-- 8. User Role Permission View
-- Purpose:
-- Shows which user has which role and permission.
-- Useful for RBAC demonstration.
-- =========================================================

CREATE OR REPLACE VIEW vw_user_role_permissions AS
SELECT
    u.user_id,
    u.username,
    u.user_status,

    r.role_id,
    r.role_name,

    p.permission_id,
    p.permission_name,
    p.description AS permission_description

FROM users u
JOIN user_roles ur
    ON u.user_id = ur.user_id
JOIN roles r
    ON ur.role_id = r.role_id
JOIN role_permissions rp
    ON r.role_id = rp.role_id
JOIN permissions p
    ON rp.permission_id = p.permission_id;


-- =========================================================
-- 9. Account KYC Risk Summary View
-- Purpose:
-- Shows account status and KYC status together.
-- Useful for identifying accounts that need attention.
-- =========================================================

CREATE OR REPLACE VIEW vw_account_kyc_risk_summary AS
SELECT
    a.account_id,
    a.account_number,
    a.balance,
    a.account_status,

    at.type_name AS account_type,

    c.customer_id,
    c.customer_code,
    c.full_name AS customer_name,
    c.customer_status,

    k.kyc_status,

    CASE
        WHEN a.account_status = 'FROZEN' THEN 'HIGH'
        WHEN c.customer_status = 'BLOCKED' THEN 'HIGH'
        WHEN k.kyc_status = 'REJECTED' THEN 'HIGH'
        WHEN k.kyc_status = 'PENDING' THEN 'MEDIUM'
        WHEN k.kyc_status IS NULL THEN 'MEDIUM'
        ELSE 'LOW'
    END AS account_risk_level

FROM accounts a
JOIN customers c
    ON a.customer_id = c.customer_id
JOIN account_types at
    ON a.account_type_id = at.account_type_id
LEFT JOIN customer_kyc k
    ON c.customer_id = k.customer_id;


-- =========================================================
-- 10. Employee Activity Summary View
-- Purpose:
-- Shows employee information, user account, branch,
-- and activity records.
-- Useful for monitoring employee activity.
-- =========================================================

CREATE OR REPLACE VIEW vw_employee_activity_summary AS
SELECT
    e.employee_id,
    e.employee_name,
    e.designation,
    e.employee_status,

    b.branch_name,
    b.city AS branch_city,

    u.username,
    u.user_status,

    eal.activity_type,
    eal.module_name,
    eal.activity_description,
    eal.activity_time,
    eal.ip_address

FROM employees e
JOIN branches b
    ON e.branch_id = b.branch_id
LEFT JOIN users u
    ON e.user_id = u.user_id
LEFT JOIN employee_activity_logs eal
    ON e.employee_id = eal.employee_id;


-- =========================================================
-- Final Confirmation
-- =========================================================

SHOW FULL TABLES
WHERE Table_type = 'VIEW';