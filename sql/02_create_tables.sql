-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 02_create_tables.sql
-- Purpose: Create all database tables with primary keys,
--          foreign keys, constraints, and relationships
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- 1. Branches
-- =========================================================

CREATE TABLE IF NOT EXISTS branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    branch_code VARCHAR(20) NOT NULL UNIQUE,
    address VARCHAR(255),
    city VARCHAR(100),
    phone VARCHAR(20),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 2. Roles
-- =========================================================

CREATE TABLE IF NOT EXISTS roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 3. Permissions
-- =========================================================

CREATE TABLE IF NOT EXISTS permissions (
    permission_id INT AUTO_INCREMENT PRIMARY KEY,
    permission_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- =========================================================
-- 4. Users
-- =========================================================

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    user_status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    CHECK (user_status IN ('ACTIVE', 'LOCKED', 'DISABLED'))
);

-- =========================================================
-- 5. Employees
-- =========================================================

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    user_id INT UNIQUE,
    employee_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    designation VARCHAR(100),
    hire_date DATE,
    employee_status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),

    CHECK (employee_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'))
);

-- =========================================================
-- 6. User Roles
-- =========================================================

CREATE TABLE IF NOT EXISTS user_roles (
    user_role_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (role_id) REFERENCES roles(role_id),

    UNIQUE (user_id, role_id)
);

-- =========================================================
-- 7. Role Permissions
-- =========================================================

CREATE TABLE IF NOT EXISTS role_permissions (
    role_permission_id INT AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL,
    permission_id INT NOT NULL,

    FOREIGN KEY (role_id) REFERENCES roles(role_id),
    FOREIGN KEY (permission_id) REFERENCES permissions(permission_id),

    UNIQUE (role_id, permission_id)
);

-- =========================================================
-- 8. Customers
-- =========================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    customer_code VARCHAR(30) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(20),
    occupation VARCHAR(100),
    customer_status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),

    CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),
    CHECK (customer_status IN ('ACTIVE', 'INACTIVE', 'BLOCKED'))
);

-- =========================================================
-- 9. Customer Contacts
-- =========================================================

CREATE TABLE IF NOT EXISTS customer_contacts (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    present_address VARCHAR(255),
    permanent_address VARCHAR(255),

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- =========================================================
-- 10. Customer KYC
-- =========================================================

CREATE TABLE IF NOT EXISTS customer_kyc (
    kyc_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    nid_number VARCHAR(30) UNIQUE,
    passport_number VARCHAR(30) UNIQUE,
    tin_number VARCHAR(30) UNIQUE,
    kyc_status VARCHAR(20) DEFAULT 'PENDING',
    verified_by INT,
    verified_at DATETIME,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (verified_by) REFERENCES employees(employee_id),

    CHECK (kyc_status IN ('PENDING', 'VERIFIED', 'REJECTED'))
);

-- =========================================================
-- 11. Nominees
-- =========================================================

CREATE TABLE IF NOT EXISTS nominees (
    nominee_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    nominee_name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50),
    phone VARCHAR(20),
    nid_number VARCHAR(30),
    percentage_share DECIMAL(5,2),

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),

    CHECK (percentage_share >= 0 AND percentage_share <= 100)
);

-- =========================================================
-- 12. Account Types
-- =========================================================

CREATE TABLE IF NOT EXISTS account_types (
    account_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    minimum_balance DECIMAL(15,2) DEFAULT 0.00,
    interest_rate DECIMAL(5,2) DEFAULT 0.00,
    description VARCHAR(255)
);

-- =========================================================
-- 13. Accounts
-- =========================================================

CREATE TABLE IF NOT EXISTS accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type_id INT NOT NULL,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    balance DECIMAL(15,2) DEFAULT 0.00,
    account_status VARCHAR(20) DEFAULT 'ACTIVE',
    opened_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    closed_at DATETIME,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    FOREIGN KEY (account_type_id) REFERENCES account_types(account_type_id),

    CHECK (balance >= 0),
    CHECK (account_status IN ('ACTIVE', 'FROZEN', 'CLOSED', 'DORMANT'))
);

-- =========================================================
-- 14. Account Status History
-- =========================================================

CREATE TABLE IF NOT EXISTS account_status_history (
    status_history_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_by INT,
    reason VARCHAR(255),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (changed_by) REFERENCES employees(employee_id)
);

-- =========================================================
-- 15. Transaction Types
-- =========================================================

CREATE TABLE IF NOT EXISTS transaction_types (
    transaction_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- =========================================================
-- 16. Transactions
-- =========================================================

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_reference VARCHAR(50) NOT NULL UNIQUE,
    transaction_type_id INT NOT NULL,
    source_account_id INT,
    destination_account_id INT,
    amount DECIMAL(15,2) NOT NULL,
    transaction_status VARCHAR(20) DEFAULT 'PENDING',
    processed_by INT,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    remarks VARCHAR(255),

    FOREIGN KEY (transaction_type_id) REFERENCES transaction_types(transaction_type_id),
    FOREIGN KEY (source_account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (destination_account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (processed_by) REFERENCES employees(employee_id),

    CHECK (amount > 0),
    CHECK (transaction_status IN ('PENDING', 'SUCCESS', 'FAILED', 'REVERSED'))
);

-- =========================================================
-- 17. Loan Types
-- =========================================================

CREATE TABLE IF NOT EXISTS loan_types (
    loan_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    interest_rate DECIMAL(5,2) NOT NULL,
    max_duration_months INT,
    description VARCHAR(255)
);

-- =========================================================
-- 18. Loans
-- =========================================================

CREATE TABLE IF NOT EXISTS loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    loan_type_id INT NOT NULL,
    approved_by INT,
    principal_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    duration_months INT NOT NULL,
    outstanding_amount DECIMAL(15,2) NOT NULL,
    loan_status VARCHAR(20) DEFAULT 'APPLIED',
    applied_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    approved_at DATETIME,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (loan_type_id) REFERENCES loan_types(loan_type_id),
    FOREIGN KEY (approved_by) REFERENCES employees(employee_id),

    CHECK (principal_amount > 0),
    CHECK (duration_months > 0),
    CHECK (outstanding_amount >= 0),
    CHECK (loan_status IN ('APPLIED', 'UNDER_REVIEW', 'APPROVED', 'REJECTED', 'ACTIVE', 'CLOSED', 'DEFAULTED'))
);

-- =========================================================
-- 19. Loan Payments
-- =========================================================

CREATE TABLE IF NOT EXISTS loan_payments (
    loan_payment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    transaction_id INT,
    payment_amount DECIMAL(15,2) NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    remaining_balance DECIMAL(15,2) NOT NULL,

    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id),

    CHECK (payment_amount > 0),
    CHECK (remaining_balance >= 0)
);

-- =========================================================
-- 20. Fraud Alerts
-- =========================================================

CREATE TABLE IF NOT EXISTS fraud_alerts (
    fraud_alert_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT,
    account_id INT,
    alert_type VARCHAR(100) NOT NULL,
    alert_message VARCHAR(255),
    risk_level VARCHAR(20) DEFAULT 'LOW',
    alert_status VARCHAR(20) DEFAULT 'OPEN',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_by INT,
    resolved_at DATETIME,

    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (resolved_by) REFERENCES employees(employee_id),

    CHECK (risk_level IN ('LOW', 'MEDIUM', 'HIGH')),
    CHECK (alert_status IN ('OPEN', 'UNDER_REVIEW', 'RESOLVED', 'DISMISSED'))
);

-- =========================================================
-- 21. Audit Logs
-- =========================================================

CREATE TABLE IF NOT EXISTS audit_logs (
    audit_log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    employee_id INT,
    action_type VARCHAR(50) NOT NULL,
    table_name VARCHAR(100),
    record_id INT,
    old_value TEXT,
    new_value TEXT,
    action_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(50),

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- =========================================================
-- 22. Login Attempts
-- =========================================================

CREATE TABLE IF NOT EXISTS login_attempts (
    login_attempt_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    username_attempted VARCHAR(50),
    attempt_status VARCHAR(20) NOT NULL,
    attempt_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(50),

    FOREIGN KEY (user_id) REFERENCES users(user_id),

    CHECK (attempt_status IN ('SUCCESS', 'FAILED'))
);

-- =========================================================
-- 23. Transaction Reversals
-- =========================================================

CREATE TABLE IF NOT EXISTS transaction_reversals (
    reversal_id INT AUTO_INCREMENT PRIMARY KEY,
    original_transaction_id INT NOT NULL,
    reversal_transaction_id INT,
    reversed_by INT NOT NULL,
    reversal_reason VARCHAR(255) NOT NULL,
    reversal_status VARCHAR(20) DEFAULT 'PENDING',
    reversed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (original_transaction_id) REFERENCES transactions(transaction_id),
    FOREIGN KEY (reversal_transaction_id) REFERENCES transactions(transaction_id),
    FOREIGN KEY (reversed_by) REFERENCES employees(employee_id),

    CHECK (reversal_status IN ('PENDING', 'APPROVED', 'COMPLETED', 'REJECTED'))
);

-- =========================================================
-- 24. Daily Transaction Limits
-- =========================================================

CREATE TABLE IF NOT EXISTS daily_transaction_limits (
    limit_id INT AUTO_INCREMENT PRIMARY KEY,
    account_type_id INT NOT NULL,
    transaction_type_id INT NOT NULL,
    daily_count_limit INT,
    daily_amount_limit DECIMAL(15,2),
    effective_from DATE NOT NULL,
    effective_to DATE,
    limit_status VARCHAR(20) DEFAULT 'ACTIVE',

    FOREIGN KEY (account_type_id) REFERENCES account_types(account_type_id),
    FOREIGN KEY (transaction_type_id) REFERENCES transaction_types(transaction_type_id),

    UNIQUE (account_type_id, transaction_type_id, effective_from),

    CHECK (daily_count_limit IS NULL OR daily_count_limit > 0),
    CHECK (daily_amount_limit IS NULL OR daily_amount_limit > 0),
    CHECK (limit_status IN ('ACTIVE', 'INACTIVE'))
);

-- =========================================================
-- 25. Interest Rates
-- =========================================================

CREATE TABLE IF NOT EXISTS interest_rates (
    interest_rate_id INT AUTO_INCREMENT PRIMARY KEY,
    account_type_id INT NOT NULL,
    annual_rate DECIMAL(5,2) NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    rate_status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (account_type_id) REFERENCES account_types(account_type_id),

    CHECK (annual_rate >= 0),
    CHECK (rate_status IN ('ACTIVE', 'INACTIVE'))
);

-- =========================================================
-- 26. Interest Postings
-- =========================================================

CREATE TABLE IF NOT EXISTS interest_postings (
    interest_posting_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    interest_rate_id INT NOT NULL,
    transaction_id INT,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    average_balance DECIMAL(15,2) NOT NULL,
    interest_amount DECIMAL(15,2) NOT NULL,
    posted_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (interest_rate_id) REFERENCES interest_rates(interest_rate_id),
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id),

    CHECK (average_balance >= 0),
    CHECK (interest_amount >= 0),
    CHECK (period_end >= period_start)
);

-- =========================================================
-- 27. Service Charges
-- =========================================================

CREATE TABLE IF NOT EXISTS service_charges (
    service_charge_id INT AUTO_INCREMENT PRIMARY KEY,
    account_type_id INT NOT NULL,
    charge_name VARCHAR(100) NOT NULL,
    charge_amount DECIMAL(15,2) DEFAULT 0.00,
    charge_percentage DECIMAL(5,2) DEFAULT 0.00,
    charge_frequency VARCHAR(20) DEFAULT 'ONE_TIME',
    charge_status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (account_type_id) REFERENCES account_types(account_type_id),

    CHECK (charge_amount >= 0),
    CHECK (charge_percentage >= 0),
    CHECK (charge_frequency IN ('ONE_TIME', 'DAILY', 'MONTHLY', 'YEARLY')),
    CHECK (charge_status IN ('ACTIVE', 'INACTIVE'))
);

-- =========================================================
-- 28. Employee Activity Logs
-- =========================================================

CREATE TABLE IF NOT EXISTS employee_activity_logs (
    employee_activity_log_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    user_id INT,
    activity_type VARCHAR(100) NOT NULL,
    module_name VARCHAR(100),
    activity_description VARCHAR(255),
    activity_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(50),

    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- =========================================================
-- 29. Password Reset Requests
-- =========================================================

CREATE TABLE IF NOT EXISTS password_reset_requests (
    password_reset_request_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    reset_token_hash VARCHAR(255) NOT NULL UNIQUE,
    request_status VARCHAR(20) DEFAULT 'PENDING',
    requested_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME NOT NULL,
    used_at DATETIME,

    FOREIGN KEY (user_id) REFERENCES users(user_id),

    CHECK (request_status IN ('PENDING', 'USED', 'EXPIRED', 'CANCELLED'))
);

-- =========================================================
-- 30. Loan Guarantors
-- =========================================================

CREATE TABLE IF NOT EXISTS loan_guarantors (
    loan_guarantor_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    customer_id INT,
    guarantor_name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50),
    phone VARCHAR(20),
    email VARCHAR(100),
    nid_number VARCHAR(30),
    address VARCHAR(255),
    monthly_income DECIMAL(15,2),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),

    CHECK (monthly_income IS NULL OR monthly_income >= 0)
);

-- =========================================================
-- Confirm Tables
-- =========================================================

SHOW TABLES;