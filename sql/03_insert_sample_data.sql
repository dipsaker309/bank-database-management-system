-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 03_insert_sample_data.sql
-- Purpose: Insert realistic sample data for testing
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- 1. Branches
-- =========================================================

INSERT IGNORE INTO branches 
(branch_id, branch_name, branch_code, address, city, phone)
VALUES
(1, 'Dhaka Main Branch', 'DHK001', 'Motijheel Commercial Area, Dhaka', 'Dhaka', '01700000001'),
(2, 'Chattogram Branch', 'CTG001', 'Agrabad Commercial Area, Chattogram', 'Chattogram', '01700000002'),
(3, 'Sylhet Branch', 'SYL001', 'Zindabazar, Sylhet', 'Sylhet', '01700000003');

-- =========================================================
-- 2. Roles
-- =========================================================

INSERT IGNORE INTO roles 
(role_id, role_name, description)
VALUES
(1, 'Admin', 'Full system access'),
(2, 'Branch Manager', 'Manages branch operations and approvals'),
(3, 'Teller', 'Processes deposits, withdrawals, and transfers'),
(4, 'Loan Officer', 'Handles loan applications and loan records'),
(5, 'Auditor', 'Views reports, logs, and system activities'),
(6, 'Customer Support', 'Views customer information and assists customers');

-- =========================================================
-- 3. Permissions
-- =========================================================

INSERT IGNORE INTO permissions 
(permission_id, permission_name, description)
VALUES
(1, 'CREATE_CUSTOMER', 'Can create customer records'),
(2, 'UPDATE_CUSTOMER', 'Can update customer information'),
(3, 'CREATE_ACCOUNT', 'Can open customer accounts'),
(4, 'PROCESS_TRANSACTION', 'Can process deposit, withdrawal, and transfer'),
(5, 'APPROVE_LOAN', 'Can approve loan applications'),
(6, 'VIEW_REPORTS', 'Can view system reports'),
(7, 'REVERSE_TRANSACTION', 'Can reverse completed transactions'),
(8, 'MANAGE_USERS', 'Can create and manage system users'),
(9, 'VIEW_AUDIT_LOGS', 'Can view audit logs'),
(10, 'FREEZE_ACCOUNT', 'Can freeze or unfreeze accounts');

-- =========================================================
-- 4. Users
-- Note: password_hash values are dummy sample hashes.
-- Real passwords should be hashed from the Python backend.
-- =========================================================

INSERT IGNORE INTO users
(user_id, username, password_hash, user_status)
VALUES
(1, 'admin_user', 'HASHED_ADMIN_PASSWORD', 'ACTIVE'),
(2, 'manager_dhaka', 'HASHED_MANAGER_PASSWORD', 'ACTIVE'),
(3, 'teller_dhaka', 'HASHED_TELLER_PASSWORD', 'ACTIVE'),
(4, 'loan_officer_dhaka', 'HASHED_LOAN_PASSWORD', 'ACTIVE'),
(5, 'auditor_user', 'HASHED_AUDITOR_PASSWORD', 'ACTIVE'),
(6, 'support_user', 'HASHED_SUPPORT_PASSWORD', 'ACTIVE');

-- =========================================================
-- 5. Employees
-- =========================================================

INSERT IGNORE INTO employees
(employee_id, branch_id, user_id, employee_name, email, phone, designation, hire_date, employee_status)
VALUES
(1, 1, 1, 'Admin Employee', 'admin@securebank.com', '01800000001', 'System Administrator', '2024-01-01', 'ACTIVE'),
(2, 1, 2, 'Farhana Rahman', 'farhana.manager@securebank.com', '01800000002', 'Branch Manager', '2024-02-01', 'ACTIVE'),
(3, 1, 3, 'Tanvir Hasan', 'tanvir.teller@securebank.com', '01800000003', 'Teller', '2024-03-01', 'ACTIVE'),
(4, 1, 4, 'Nabila Ahmed', 'nabila.loan@securebank.com', '01800000004', 'Loan Officer', '2024-04-01', 'ACTIVE'),
(5, 2, 5, 'Mahmudul Islam', 'mahmud.auditor@securebank.com', '01800000005', 'Internal Auditor', '2024-05-01', 'ACTIVE'),
(6, 3, 6, 'Sadia Akter', 'sadia.support@securebank.com', '01800000006', 'Customer Support Officer', '2024-06-01', 'ACTIVE');

-- =========================================================
-- 6. User Roles
-- =========================================================

INSERT IGNORE INTO user_roles
(user_role_id, user_id, role_id)
VALUES
(1, 1, 1),
(2, 2, 2),
(3, 3, 3),
(4, 4, 4),
(5, 5, 5),
(6, 6, 6);

-- =========================================================
-- 7. Role Permissions
-- =========================================================

INSERT IGNORE INTO role_permissions
(role_permission_id, role_id, permission_id)
VALUES
-- Admin permissions
(1, 1, 1),
(2, 1, 2),
(3, 1, 3),
(4, 1, 4),
(5, 1, 5),
(6, 1, 6),
(7, 1, 7),
(8, 1, 8),
(9, 1, 9),
(10, 1, 10),

-- Branch Manager permissions
(11, 2, 1),
(12, 2, 2),
(13, 2, 3),
(14, 2, 5),
(15, 2, 6),
(16, 2, 7),
(17, 2, 10),

-- Teller permissions
(18, 3, 1),
(19, 3, 3),
(20, 3, 4),

-- Loan Officer permissions
(21, 4, 1),
(22, 4, 5),
(23, 4, 6),

-- Auditor permissions
(24, 5, 6),
(25, 5, 9),

-- Customer Support permissions
(26, 6, 1),
(27, 6, 2);

-- =========================================================
-- 8. Account Types
-- =========================================================

INSERT IGNORE INTO account_types
(account_type_id, type_name, minimum_balance, interest_rate, description)
VALUES
(1, 'Savings', 500.00, 4.00, 'Basic savings account for general customers'),
(2, 'Current', 1000.00, 0.00, 'Current account for business customers'),
(3, 'Student', 100.00, 3.00, 'Low-minimum-balance account for students'),
(4, 'Salary', 0.00, 3.50, 'Salary account for employees'),
(5, 'Fixed Deposit', 5000.00, 6.50, 'Fixed deposit account with higher interest'),
(6, 'Loan Account', 0.00, 0.00, 'Linked account type for loan-related records');

-- =========================================================
-- 9. Transaction Types
-- =========================================================

INSERT IGNORE INTO transaction_types
(transaction_type_id, type_name, description)
VALUES
(1, 'DEPOSIT', 'Cash or bank deposit into an account'),
(2, 'WITHDRAWAL', 'Cash withdrawal from an account'),
(3, 'TRANSFER', 'Fund transfer between two accounts'),
(4, 'LOAN_PAYMENT', 'Loan installment or repayment'),
(5, 'INTEREST_CREDIT', 'Interest credited to customer account'),
(6, 'SERVICE_CHARGE', 'Bank service charge deducted from account'),
(7, 'REVERSAL', 'Transaction reversal entry');

-- =========================================================
-- 10. Loan Types
-- =========================================================

INSERT IGNORE INTO loan_types
(loan_type_id, type_name, interest_rate, max_duration_months, description)
VALUES
(1, 'Personal Loan', 9.50, 60, 'Loan for personal financial needs'),
(2, 'Education Loan', 7.50, 72, 'Loan for education expenses'),
(3, 'Business Loan', 11.00, 84, 'Loan for business expansion'),
(4, 'Home Loan', 8.75, 240, 'Loan for purchasing or building a house');

-- =========================================================
-- 11. Customers
-- =========================================================

INSERT IGNORE INTO customers
(customer_id, branch_id, customer_code, full_name, date_of_birth, gender, occupation, customer_status)
VALUES
(1, 1, 'CUST1001', 'Rahim Uddin', '1998-05-10', 'MALE', 'Student', 'ACTIVE'),
(2, 1, 'CUST1002', 'Nusrat Jahan', '1995-08-15', 'FEMALE', 'Teacher', 'ACTIVE'),
(3, 2, 'CUST1003', 'Karim Ahmed', '1990-11-20', 'MALE', 'Businessperson', 'ACTIVE'),
(4, 1, 'CUST1004', 'Ayesha Siddika', '1997-03-12', 'FEMALE', 'Software Engineer', 'ACTIVE'),
(5, 3, 'CUST1005', 'Rafiq Hasan', '1988-01-25', 'MALE', 'Shop Owner', 'ACTIVE'),
(6, 2, 'CUST1006', 'Mim Akter', '2002-09-05', 'FEMALE', 'Student', 'ACTIVE');

-- =========================================================
-- 12. Customer Contacts
-- =========================================================

INSERT IGNORE INTO customer_contacts
(contact_id, customer_id, phone, email, present_address, permanent_address)
VALUES
(1, 1, '01900000001', 'rahim@example.com', 'Mirpur, Dhaka', 'Cumilla'),
(2, 2, '01900000002', 'nusrat@example.com', 'Dhanmondi, Dhaka', 'Dhaka'),
(3, 3, '01900000003', 'karim@example.com', 'Agrabad, Chattogram', 'Chattogram'),
(4, 4, '01900000004', 'ayesha@example.com', 'Bashundhara, Dhaka', 'Barishal'),
(5, 5, '01900000005', 'rafiq@example.com', 'Zindabazar, Sylhet', 'Sylhet'),
(6, 6, '01900000006', 'mim@example.com', 'Halishahar, Chattogram', 'Feni');

-- =========================================================
-- 13. Customer KYC
-- =========================================================

INSERT IGNORE INTO customer_kyc
(kyc_id, customer_id, nid_number, passport_number, tin_number, kyc_status, verified_by, verified_at)
VALUES
(1, 1, '1234567890', NULL, NULL, 'VERIFIED', 3, NOW()),
(2, 2, '1234567891', NULL, 'TIN10002', 'VERIFIED', 3, NOW()),
(3, 3, '1234567892', NULL, 'TIN10003', 'VERIFIED', 5, NOW()),
(4, 4, '1234567893', 'P10000004', NULL, 'VERIFIED', 2, NOW()),
(5, 5, '1234567894', NULL, 'TIN10005', 'PENDING', NULL, NULL),
(6, 6, '1234567895', NULL, NULL, 'PENDING', NULL, NULL);

-- =========================================================
-- 14. Nominees
-- =========================================================

INSERT IGNORE INTO nominees
(nominee_id, customer_id, nominee_name, relationship, phone, nid_number, percentage_share)
VALUES
(1, 1, 'Abdul Karim', 'Father', '01811111111', '9876543210', 100.00),
(2, 2, 'Mst. Ayesha Begum', 'Mother', '01822222222', '9876543211', 100.00),
(3, 3, 'Salma Ahmed', 'Spouse', '01833333333', '9876543212', 100.00),
(4, 4, 'Md. Hossain', 'Father', '01844444444', '9876543213', 60.00),
(5, 4, 'Rokeya Begum', 'Mother', '01855555555', '9876543214', 40.00),
(6, 5, 'Hasina Begum', 'Spouse', '01866666666', '9876543215', 100.00);

-- =========================================================
-- 15. Accounts
-- =========================================================

INSERT IGNORE INTO accounts
(account_id, customer_id, branch_id, account_type_id, account_number, balance, account_status)
VALUES
(1, 1, 1, 3, '1000000001', 15000.00, 'ACTIVE'),
(2, 2, 1, 1, '1000000002', 45000.00, 'ACTIVE'),
(3, 3, 2, 2, '2000000001', 250000.00, 'ACTIVE'),
(4, 4, 1, 1, '1000000003', 120000.00, 'ACTIVE'),
(5, 5, 3, 2, '3000000001', 80000.00, 'ACTIVE'),
(6, 6, 2, 3, '2000000002', 9000.00, 'ACTIVE');

-- =========================================================
-- 16. Account Status History
-- =========================================================

INSERT IGNORE INTO account_status_history
(status_history_id, account_id, old_status, new_status, changed_by, reason)
VALUES
(1, 1, NULL, 'ACTIVE', 3, 'New account opened'),
(2, 2, NULL, 'ACTIVE', 3, 'New account opened'),
(3, 3, NULL, 'ACTIVE', 5, 'New account opened'),
(4, 4, NULL, 'ACTIVE', 2, 'New account opened'),
(5, 5, NULL, 'ACTIVE', 6, 'New account opened'),
(6, 6, NULL, 'ACTIVE', 5, 'New account opened');

-- =========================================================
-- 17. Transactions
-- =========================================================

INSERT IGNORE INTO transactions
(transaction_id, transaction_reference, transaction_type_id, source_account_id, destination_account_id, amount, transaction_status, processed_by, transaction_date, remarks)
VALUES
(1, 'TXN202600001', 1, NULL, 1, 10000.00, 'SUCCESS', 3, '2026-05-01 10:00:00', 'Initial deposit'),
(2, 'TXN202600002', 1, NULL, 2, 20000.00, 'SUCCESS', 3, '2026-05-01 10:30:00', 'Cash deposit'),
(3, 'TXN202600003', 3, 2, 1, 5000.00, 'SUCCESS', 3, '2026-05-02 11:00:00', 'Fund transfer from Nusrat to Rahim'),
(4, 'TXN202600004', 2, 1, NULL, 2000.00, 'SUCCESS', 3, '2026-05-03 12:00:00', 'Cash withdrawal'),
(5, 'TXN202600005', 3, 3, 4, 150000.00, 'SUCCESS', 5, '2026-05-04 13:00:00', 'High-value business transfer'),
(6, 'TXN202600006', 4, 4, NULL, 10000.00, 'SUCCESS', 4, '2026-05-05 14:00:00', 'Loan repayment'),
(7, 'TXN202600007', 5, NULL, 2, 250.00, 'SUCCESS', 1, '2026-05-06 09:00:00', 'Monthly interest credit'),
(8, 'TXN202600008', 6, 2, NULL, 100.00, 'SUCCESS', 1, '2026-05-06 09:30:00', 'Monthly service charge'),
(9, 'TXN202600009', 7, NULL, 3, 1000.00, 'SUCCESS', 2, '2026-05-07 15:00:00', 'Reversal adjustment');

-- =========================================================
-- 18. Loans
-- =========================================================

INSERT IGNORE INTO loans
(loan_id, customer_id, loan_type_id, approved_by, principal_amount, interest_rate, duration_months, outstanding_amount, loan_status, applied_at, approved_at)
VALUES
(1, 4, 1, 2, 200000.00, 9.50, 36, 190000.00, 'ACTIVE', '2026-04-10 10:00:00', '2026-04-15 11:00:00'),
(2, 3, 3, 2, 500000.00, 11.00, 60, 500000.00, 'APPROVED', '2026-04-18 10:00:00', '2026-04-22 11:30:00'),
(3, 6, 2, NULL, 100000.00, 7.50, 48, 100000.00, 'UNDER_REVIEW', '2026-05-01 09:00:00', NULL);

-- =========================================================
-- 19. Loan Payments
-- =========================================================

INSERT IGNORE INTO loan_payments
(loan_payment_id, loan_id, transaction_id, payment_amount, payment_date, remaining_balance)
VALUES
(1, 1, 6, 10000.00, '2026-05-05 14:00:00', 190000.00);

-- =========================================================
-- 20. Fraud Alerts
-- =========================================================

INSERT IGNORE INTO fraud_alerts
(fraud_alert_id, transaction_id, account_id, alert_type, alert_message, risk_level, alert_status, resolved_by, resolved_at)
VALUES
(1, 5, 3, 'HIGH_VALUE_TRANSFER', 'Transaction amount exceeded high-value threshold.', 'HIGH', 'OPEN', NULL, NULL),
(2, NULL, 6, 'KYC_PENDING_ACCOUNT', 'Customer account has pending KYC status.', 'MEDIUM', 'UNDER_REVIEW', NULL, NULL);

-- =========================================================
-- 21. Audit Logs
-- =========================================================

INSERT IGNORE INTO audit_logs
(audit_log_id, user_id, employee_id, action_type, table_name, record_id, old_value, new_value, ip_address)
VALUES
(1, 1, 1, 'CREATE_DATABASE_RECORDS', 'multiple_tables', NULL, NULL, 'Initial sample data inserted', '127.0.0.1'),
(2, 3, 3, 'CREATE_CUSTOMER', 'customers', 1, NULL, 'Created customer CUST1001', '127.0.0.1'),
(3, 3, 3, 'CREATE_ACCOUNT', 'accounts', 1, NULL, 'Created account 1000000001', '127.0.0.1'),
(4, 2, 2, 'APPROVE_LOAN', 'loans', 1, 'APPLIED', 'ACTIVE', '127.0.0.1'),
(5, 5, 5, 'VIEW_AUDIT_LOGS', 'audit_logs', NULL, NULL, 'Auditor viewed audit logs', '127.0.0.1');

-- =========================================================
-- 22. Login Attempts
-- =========================================================

INSERT IGNORE INTO login_attempts
(login_attempt_id, user_id, username_attempted, attempt_status, ip_address)
VALUES
(1, 1, 'admin_user', 'SUCCESS', '127.0.0.1'),
(2, 3, 'teller_dhaka', 'SUCCESS', '127.0.0.1'),
(3, NULL, 'unknown_user', 'FAILED', '127.0.0.1'),
(4, 2, 'manager_dhaka', 'FAILED', '127.0.0.1'),
(5, 2, 'manager_dhaka', 'SUCCESS', '127.0.0.1');

-- =========================================================
-- 23. Transaction Reversals
-- =========================================================

INSERT IGNORE INTO transaction_reversals
(reversal_id, original_transaction_id, reversal_transaction_id, reversed_by, reversal_reason, reversal_status)
VALUES
(1, 8, 9, 2, 'Incorrect monthly service charge applied.', 'COMPLETED');

-- =========================================================
-- 24. Daily Transaction Limits
-- =========================================================

INSERT IGNORE INTO daily_transaction_limits
(limit_id, account_type_id, transaction_type_id, daily_count_limit, daily_amount_limit, effective_from, effective_to, limit_status)
VALUES
(1, 1, 2, 5, 50000.00, '2026-01-01', NULL, 'ACTIVE'),
(2, 1, 3, 10, 200000.00, '2026-01-01', NULL, 'ACTIVE'),
(3, 2, 3, 20, 1000000.00, '2026-01-01', NULL, 'ACTIVE'),
(4, 3, 2, 3, 20000.00, '2026-01-01', NULL, 'ACTIVE'),
(5, 3, 3, 5, 50000.00, '2026-01-01', NULL, 'ACTIVE');

-- =========================================================
-- 25. Interest Rates
-- =========================================================

INSERT IGNORE INTO interest_rates
(interest_rate_id, account_type_id, annual_rate, effective_from, effective_to, rate_status)
VALUES
(1, 1, 4.00, '2026-01-01', NULL, 'ACTIVE'),
(2, 3, 3.00, '2026-01-01', NULL, 'ACTIVE'),
(3, 4, 3.50, '2026-01-01', NULL, 'ACTIVE'),
(4, 5, 6.50, '2026-01-01', NULL, 'ACTIVE');

-- =========================================================
-- 26. Interest Postings
-- =========================================================

INSERT IGNORE INTO interest_postings
(interest_posting_id, account_id, interest_rate_id, transaction_id, period_start, period_end, average_balance, interest_amount)
VALUES
(1, 2, 1, 7, '2026-04-01', '2026-04-30', 75000.00, 250.00);

-- =========================================================
-- 27. Service Charges
-- =========================================================

INSERT IGNORE INTO service_charges
(service_charge_id, account_type_id, charge_name, charge_amount, charge_percentage, charge_frequency, charge_status)
VALUES
(1, 1, 'Monthly Maintenance Fee', 100.00, 0.00, 'MONTHLY', 'ACTIVE'),
(2, 2, 'Business Account Maintenance Fee', 250.00, 0.00, 'MONTHLY', 'ACTIVE'),
(3, 3, 'Student Account Fee', 0.00, 0.00, 'MONTHLY', 'ACTIVE'),
(4, 1, 'ATM Withdrawal Charge', 15.00, 0.00, 'ONE_TIME', 'ACTIVE');

-- =========================================================
-- 28. Employee Activity Logs
-- =========================================================

INSERT IGNORE INTO employee_activity_logs
(employee_activity_log_id, employee_id, user_id, activity_type, module_name, activity_description, ip_address)
VALUES
(1, 1, 1, 'LOGIN', 'Authentication', 'Admin logged into the system', '127.0.0.1'),
(2, 3, 3, 'PROCESS_TRANSACTION', 'Transaction', 'Teller processed cash withdrawal', '127.0.0.1'),
(3, 2, 2, 'APPROVE_LOAN', 'Loan', 'Manager approved personal loan', '127.0.0.1'),
(4, 5, 5, 'VIEW_REPORT', 'Audit', 'Auditor viewed transaction report', '127.0.0.1');

-- =========================================================
-- 29. Password Reset Requests
-- =========================================================

INSERT IGNORE INTO password_reset_requests
(password_reset_request_id, user_id, reset_token_hash, request_status, requested_at, expires_at, used_at)
VALUES
(1, 3, 'HASHED_RESET_TOKEN_001', 'EXPIRED', '2026-05-01 08:00:00', '2026-05-01 08:30:00', NULL),
(2, 6, 'HASHED_RESET_TOKEN_002', 'PENDING', '2026-05-10 09:00:00', '2026-05-10 09:30:00', NULL);

-- =========================================================
-- 30. Loan Guarantors
-- =========================================================

INSERT IGNORE INTO loan_guarantors
(loan_guarantor_id, loan_id, customer_id, guarantor_name, relationship, phone, email, nid_number, address, monthly_income)
VALUES
(1, 1, 2, 'Nusrat Jahan', 'Friend', '01900000002', 'nusrat@example.com', '1234567891', 'Dhanmondi, Dhaka', 60000.00),
(2, 2, NULL, 'Abdul Mannan', 'Business Partner', '01877777777', 'mannan@example.com', '1111222233', 'Agrabad, Chattogram', 120000.00),
(3, 3, 1, 'Rahim Uddin', 'Brother', '01900000001', 'rahim@example.com', '1234567890', 'Mirpur, Dhaka', 25000.00);

-- =========================================================
-- Final Confirmation Queries
-- =========================================================

SELECT 'Sample data inserted successfully' AS message;

SELECT COUNT(*) AS total_branches FROM branches;
SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_accounts FROM accounts;
SELECT COUNT(*) AS total_transactions FROM transactions;
SELECT COUNT(*) AS total_loans FROM loans;
SELECT COUNT(*) AS total_fraud_alerts FROM fraud_alerts;