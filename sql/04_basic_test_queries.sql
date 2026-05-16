-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 04_basic_test_queries.sql
-- Purpose: Test basic data retrieval, relationships, joins,
--          RBAC, transactions, loans, fraud alerts, and logs
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- 1. Check all tables
-- =========================================================

SHOW TABLES;

-- =========================================================
-- 2. Count records from major tables
-- =========================================================

SELECT 'branches' AS table_name, COUNT(*) AS total_records FROM branches
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'loans', COUNT(*) FROM loans
UNION ALL
SELECT 'fraud_alerts', COUNT(*) FROM fraud_alerts
UNION ALL
SELECT 'audit_logs', COUNT(*) FROM audit_logs;

-- =========================================================
-- 3. View all branches
-- =========================================================

SELECT 
    branch_id,
    branch_name,
    branch_code,
    city,
    phone
FROM branches;

-- =========================================================
-- 4. View all customers with branch name
-- =========================================================

SELECT 
    c.customer_id,
    c.customer_code,
    c.full_name,
    c.gender,
    c.occupation,
    c.customer_status,
    b.branch_name,
    b.city
FROM customers c
JOIN branches b 
    ON c.branch_id = b.branch_id
ORDER BY c.customer_id;

-- =========================================================
-- 5. View customer contact and KYC status
-- =========================================================

SELECT 
    c.customer_code,
    c.full_name,
    cc.phone,
    cc.email,
    k.nid_number,
    k.kyc_status
FROM customers c
JOIN customer_contacts cc 
    ON c.customer_id = cc.customer_id
LEFT JOIN customer_kyc k 
    ON c.customer_id = k.customer_id
ORDER BY c.customer_id;

-- =========================================================
-- 6. View nominees of customers
-- =========================================================

SELECT 
    c.full_name AS customer_name,
    n.nominee_name,
    n.relationship,
    n.phone,
    n.percentage_share
FROM nominees n
JOIN customers c 
    ON n.customer_id = c.customer_id
ORDER BY c.full_name;

-- =========================================================
-- 7. View all accounts with customer and account type
-- =========================================================

SELECT 
    a.account_id,
    a.account_number,
    c.full_name AS customer_name,
    at.type_name AS account_type,
    b.branch_name,
    a.balance,
    a.account_status,
    a.opened_at
FROM accounts a
JOIN customers c 
    ON a.customer_id = c.customer_id
JOIN account_types at 
    ON a.account_type_id = at.account_type_id
JOIN branches b 
    ON a.branch_id = b.branch_id
ORDER BY a.account_id;

-- =========================================================
-- 8. View total balance by branch
-- =========================================================

SELECT 
    b.branch_name,
    b.city,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM branches b
LEFT JOIN accounts a 
    ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY total_balance DESC;

-- =========================================================
-- 9. View total balance by account type
-- =========================================================

SELECT 
    at.type_name AS account_type,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance,
    AVG(a.balance) AS average_balance
FROM account_types at
LEFT JOIN accounts a 
    ON at.account_type_id = a.account_type_id
GROUP BY at.account_type_id, at.type_name
ORDER BY total_balance DESC;

-- =========================================================
-- 10. View user roles
-- =========================================================

SELECT 
    u.username,
    u.user_status,
    r.role_name
FROM users u
JOIN user_roles ur 
    ON u.user_id = ur.user_id
JOIN roles r 
    ON ur.role_id = r.role_id
ORDER BY u.user_id;

-- =========================================================
-- 11. View role permissions
-- =========================================================

SELECT 
    r.role_name,
    p.permission_name,
    p.description
FROM role_permissions rp
JOIN roles r 
    ON rp.role_id = r.role_id
JOIN permissions p 
    ON rp.permission_id = p.permission_id
ORDER BY r.role_name, p.permission_name;

-- =========================================================
-- 12. Check permissions of a specific user
-- Example: teller_dhaka
-- =========================================================

SELECT 
    u.username,
    r.role_name,
    p.permission_name
FROM users u
JOIN user_roles ur 
    ON u.user_id = ur.user_id
JOIN roles r 
    ON ur.role_id = r.role_id
JOIN role_permissions rp 
    ON r.role_id = rp.role_id
JOIN permissions p 
    ON rp.permission_id = p.permission_id
WHERE u.username = 'teller_dhaka'
ORDER BY p.permission_name;

-- =========================================================
-- 13. View all transactions with account details
-- =========================================================

SELECT 
    t.transaction_reference,
    tt.type_name AS transaction_type,
    sa.account_number AS source_account,
    da.account_number AS destination_account,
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
LEFT JOIN employees e 
    ON t.processed_by = e.employee_id
ORDER BY t.transaction_date;

-- =========================================================
-- 14. View transactions for one account
-- Example account number: 1000000002
-- =========================================================

SELECT 
    t.transaction_reference,
    tt.type_name AS transaction_type,
    t.amount,
    t.transaction_status,
    t.transaction_date,
    t.remarks
FROM transactions t
JOIN transaction_types tt 
    ON t.transaction_type_id = tt.transaction_type_id
LEFT JOIN accounts sa 
    ON t.source_account_id = sa.account_id
LEFT JOIN accounts da 
    ON t.destination_account_id = da.account_id
WHERE sa.account_number = '1000000002'
   OR da.account_number = '1000000002'
ORDER BY t.transaction_date;

-- =========================================================
-- 15. Daily transaction summary
-- =========================================================

SELECT 
    DATE(t.transaction_date) AS transaction_day,
    tt.type_name AS transaction_type,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_amount
FROM transactions t
JOIN transaction_types tt 
    ON t.transaction_type_id = tt.transaction_type_id
GROUP BY DATE(t.transaction_date), tt.type_name
ORDER BY transaction_day, transaction_type;

-- =========================================================
-- 16. High-value transactions
-- =========================================================

SELECT 
    t.transaction_reference,
    tt.type_name AS transaction_type,
    t.amount,
    t.transaction_status,
    t.transaction_date,
    e.employee_name AS processed_by
FROM transactions t
JOIN transaction_types tt 
    ON t.transaction_type_id = tt.transaction_type_id
LEFT JOIN employees e 
    ON t.processed_by = e.employee_id
WHERE t.amount >= 100000
ORDER BY t.amount DESC;

-- =========================================================
-- 17. View loan details with customer and loan type
-- =========================================================

SELECT 
    l.loan_id,
    c.full_name AS customer_name,
    lt.type_name AS loan_type,
    l.principal_amount,
    l.interest_rate,
    l.duration_months,
    l.outstanding_amount,
    l.loan_status,
    e.employee_name AS approved_by,
    l.applied_at,
    l.approved_at
FROM loans l
JOIN customers c 
    ON l.customer_id = c.customer_id
JOIN loan_types lt 
    ON l.loan_type_id = lt.loan_type_id
LEFT JOIN employees e 
    ON l.approved_by = e.employee_id
ORDER BY l.loan_id;

-- =========================================================
-- 18. View loan payments
-- =========================================================

SELECT 
    lp.loan_payment_id,
    c.full_name AS customer_name,
    lt.type_name AS loan_type,
    lp.payment_amount,
    lp.remaining_balance,
    lp.payment_date,
    t.transaction_reference
FROM loan_payments lp
JOIN loans l 
    ON lp.loan_id = l.loan_id
JOIN customers c 
    ON l.customer_id = c.customer_id
JOIN loan_types lt 
    ON l.loan_type_id = lt.loan_type_id
LEFT JOIN transactions t 
    ON lp.transaction_id = t.transaction_id
ORDER BY lp.payment_date;

-- =========================================================
-- 19. View loan guarantors
-- =========================================================

SELECT 
    lg.loan_guarantor_id,
    l.loan_id,
    borrower.full_name AS borrower_name,
    lg.guarantor_name,
    linked_customer.full_name AS linked_customer_name,
    lg.relationship,
    lg.phone,
    lg.monthly_income
FROM loan_guarantors lg
JOIN loans l 
    ON lg.loan_id = l.loan_id
JOIN customers borrower 
    ON l.customer_id = borrower.customer_id
LEFT JOIN customers linked_customer 
    ON lg.customer_id = linked_customer.customer_id
ORDER BY lg.loan_guarantor_id;

-- =========================================================
-- 20. View fraud alerts
-- =========================================================

SELECT 
    fa.fraud_alert_id,
    fa.alert_type,
    fa.alert_message,
    fa.risk_level,
    fa.alert_status,
    a.account_number,
    t.transaction_reference,
    fa.created_at
FROM fraud_alerts fa
LEFT JOIN accounts a 
    ON fa.account_id = a.account_id
LEFT JOIN transactions t 
    ON fa.transaction_id = t.transaction_id
ORDER BY fa.created_at DESC;

-- =========================================================
-- 21. Open/high-risk fraud alerts only
-- =========================================================

SELECT 
    fa.fraud_alert_id,
    fa.alert_type,
    fa.risk_level,
    fa.alert_status,
    a.account_number,
    fa.alert_message
FROM fraud_alerts fa
LEFT JOIN accounts a 
    ON fa.account_id = a.account_id
WHERE fa.alert_status IN ('OPEN', 'UNDER_REVIEW')
   OR fa.risk_level = 'HIGH'
ORDER BY fa.risk_level DESC;

-- =========================================================
-- 22. View audit logs
-- =========================================================

SELECT 
    al.audit_log_id,
    u.username,
    e.employee_name,
    al.action_type,
    al.table_name,
    al.record_id,
    al.old_value,
    al.new_value,
    al.action_time,
    al.ip_address
FROM audit_logs al
LEFT JOIN users u 
    ON al.user_id = u.user_id
LEFT JOIN employees e 
    ON al.employee_id = e.employee_id
ORDER BY al.action_time DESC;

-- =========================================================
-- 23. View login attempts
-- =========================================================

SELECT 
    la.login_attempt_id,
    la.username_attempted,
    u.username AS matched_user,
    la.attempt_status,
    la.attempt_time,
    la.ip_address
FROM login_attempts la
LEFT JOIN users u 
    ON la.user_id = u.user_id
ORDER BY la.attempt_time DESC;

-- =========================================================
-- 24. Failed login attempts
-- =========================================================

SELECT 
    username_attempted,
    COUNT(*) AS failed_attempts,
    MAX(attempt_time) AS last_failed_attempt
FROM login_attempts
WHERE attempt_status = 'FAILED'
GROUP BY username_attempted
ORDER BY failed_attempts DESC;

-- =========================================================
-- 25. Employee activity logs
-- =========================================================

SELECT 
    e.employee_name,
    u.username,
    eal.activity_type,
    eal.module_name,
    eal.activity_description,
    eal.activity_time,
    eal.ip_address
FROM employee_activity_logs eal
LEFT JOIN employees e 
    ON eal.employee_id = e.employee_id
LEFT JOIN users u 
    ON eal.user_id = u.user_id
ORDER BY eal.activity_time DESC;

-- =========================================================
-- 26. Account status history
-- =========================================================

SELECT 
    a.account_number,
    ash.old_status,
    ash.new_status,
    e.employee_name AS changed_by,
    ash.reason,
    ash.changed_at
FROM account_status_history ash
JOIN accounts a 
    ON ash.account_id = a.account_id
LEFT JOIN employees e 
    ON ash.changed_by = e.employee_id
ORDER BY ash.changed_at DESC;

-- =========================================================
-- 27. Daily transaction limits
-- =========================================================

SELECT 
    at.type_name AS account_type,
    tt.type_name AS transaction_type,
    dtl.daily_count_limit,
    dtl.daily_amount_limit,
    dtl.effective_from,
    dtl.effective_to,
    dtl.limit_status
FROM daily_transaction_limits dtl
JOIN account_types at 
    ON dtl.account_type_id = at.account_type_id
JOIN transaction_types tt 
    ON dtl.transaction_type_id = tt.transaction_type_id
ORDER BY at.type_name, tt.type_name;

-- =========================================================
-- 28. Interest rates and postings
-- =========================================================

SELECT 
    a.account_number,
    at.type_name AS account_type,
    ir.annual_rate,
    ip.period_start,
    ip.period_end,
    ip.average_balance,
    ip.interest_amount,
    t.transaction_reference
FROM interest_postings ip
JOIN accounts a 
    ON ip.account_id = a.account_id
JOIN account_types at 
    ON a.account_type_id = at.account_type_id
JOIN interest_rates ir 
    ON ip.interest_rate_id = ir.interest_rate_id
LEFT JOIN transactions t 
    ON ip.transaction_id = t.transaction_id
ORDER BY ip.posted_at DESC;

-- =========================================================
-- 29. Service charges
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
-- 30. Transaction reversals
-- =========================================================

SELECT 
    tr.reversal_id,
    original_t.transaction_reference AS original_transaction,
    reversal_t.transaction_reference AS reversal_transaction,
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
-- 31. Customer full profile summary
-- =========================================================

SELECT 
    c.customer_code,
    c.full_name,
    c.gender,
    c.occupation,
    b.branch_name,
    cc.phone,
    cc.email,
    k.kyc_status,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COALESCE(SUM(a.balance), 0) AS total_balance,
    COUNT(DISTINCT l.loan_id) AS total_loans
FROM customers c
JOIN branches b 
    ON c.branch_id = b.branch_id
LEFT JOIN customer_contacts cc 
    ON c.customer_id = cc.customer_id
LEFT JOIN customer_kyc k 
    ON c.customer_id = k.customer_id
LEFT JOIN accounts a 
    ON c.customer_id = a.customer_id
LEFT JOIN loans l 
    ON c.customer_id = l.customer_id
GROUP BY 
    c.customer_id,
    c.customer_code,
    c.full_name,
    c.gender,
    c.occupation,
    b.branch_name,
    cc.phone,
    cc.email,
    k.kyc_status
ORDER BY c.customer_id;

-- =========================================================
-- 32. Branch performance summary
-- =========================================================

SELECT 
    b.branch_name,
    b.city,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT e.employee_id) AS total_employees,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COALESCE(SUM(a.balance), 0) AS total_deposit_balance,
    COUNT(DISTINCT l.loan_id) AS total_loans,
    COALESCE(SUM(l.outstanding_amount), 0) AS total_outstanding_loan
FROM branches b
LEFT JOIN customers c 
    ON b.branch_id = c.branch_id
LEFT JOIN employees e 
    ON b.branch_id = e.branch_id
LEFT JOIN accounts a 
    ON b.branch_id = a.branch_id
LEFT JOIN loans l 
    ON c.customer_id = l.customer_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY total_deposit_balance DESC;

-- =========================================================
-- 33. Accounts with pending KYC customers
-- =========================================================

SELECT 
    c.customer_code,
    c.full_name,
    k.kyc_status,
    a.account_number,
    a.balance,
    a.account_status
FROM customers c
JOIN customer_kyc k 
    ON c.customer_id = k.customer_id
JOIN accounts a 
    ON c.customer_id = a.customer_id
WHERE k.kyc_status <> 'VERIFIED'
ORDER BY c.customer_id;

-- =========================================================
-- 34. Top customers by balance
-- =========================================================

SELECT 
    c.customer_code,
    c.full_name,
    SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a 
    ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.customer_code, c.full_name
ORDER BY total_balance DESC
LIMIT 5;

-- =========================================================
-- 35. Final success message
-- =========================================================

SELECT 'Basic test queries executed successfully' AS message;