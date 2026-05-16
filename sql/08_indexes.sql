-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 08_indexes.sql
-- Purpose: Create indexes to improve query performance
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- Note:
-- Primary keys and unique constraints already create indexes.
--
-- Examples:
-- customers.customer_code is already indexed because it is UNIQUE.
-- accounts.account_number is already indexed because it is UNIQUE.
-- users.username is already indexed because it is UNIQUE.
-- transactions.transaction_reference is already indexed because it is UNIQUE.
--
-- This file adds additional indexes for common searches, reports,
-- filters, joins, and monitoring queries.
-- =========================================================


-- =========================================================
-- Helper procedure:
-- MySQL does not always support CREATE INDEX IF NOT EXISTS.
-- This helper creates an index only if it does not already exist.
-- =========================================================

DROP PROCEDURE IF EXISTS sp_create_index_if_not_exists;

DELIMITER //

CREATE PROCEDURE sp_create_index_if_not_exists (
    IN p_table_name VARCHAR(64),
    IN p_index_name VARCHAR(64),
    IN p_index_columns TEXT
)
BEGIN
    DECLARE v_index_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_index_count
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = p_table_name
      AND index_name = p_index_name;

    IF v_index_count = 0 THEN
        SET @sql_text = CONCAT(
            'CREATE INDEX ',
            p_index_name,
            ' ON ',
            p_table_name,
            ' ',
            p_index_columns
        );

        PREPARE stmt FROM @sql_text;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END //

DELIMITER ;


-- =========================================================
-- 1. Customer-related indexes
-- =========================================================

-- Used for filtering active/inactive/blocked customers
CALL sp_create_index_if_not_exists(
    'customers',
    'idx_customers_status',
    '(customer_status)'
);

-- Used for branch-wise customer reports
CALL sp_create_index_if_not_exists(
    'customers',
    'idx_customers_branch_status',
    '(branch_id, customer_status)'
);

-- Used for searching customer names
CALL sp_create_index_if_not_exists(
    'customers',
    'idx_customers_full_name',
    '(full_name)'
);


-- =========================================================
-- 2. KYC-related indexes
-- =========================================================

-- Used for finding pending/rejected KYC customers
CALL sp_create_index_if_not_exists(
    'customer_kyc',
    'idx_customer_kyc_status',
    '(kyc_status)'
);

-- Used for KYC verification reports
CALL sp_create_index_if_not_exists(
    'customer_kyc',
    'idx_customer_kyc_verified_by',
    '(verified_by, kyc_status)'
);


-- =========================================================
-- 3. Account-related indexes
-- =========================================================

-- Used for filtering ACTIVE, FROZEN, CLOSED, DORMANT accounts
CALL sp_create_index_if_not_exists(
    'accounts',
    'idx_accounts_status',
    '(account_status)'
);

-- Used for customer account summary reports
CALL sp_create_index_if_not_exists(
    'accounts',
    'idx_accounts_customer_status',
    '(customer_id, account_status)'
);

-- Used for branch-wise account and balance reports
CALL sp_create_index_if_not_exists(
    'accounts',
    'idx_accounts_branch_status',
    '(branch_id, account_status)'
);

-- Used for top customers/accounts by balance reports
CALL sp_create_index_if_not_exists(
    'accounts',
    'idx_accounts_balance',
    '(balance)'
);


-- =========================================================
-- 4. Transaction-related indexes
-- =========================================================

-- Used for date-wise transaction reports
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_date',
    '(transaction_date)'
);

-- Used for filtering successful/failed/reversed transactions by date
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_status_date',
    '(transaction_status, transaction_date)'
);

-- Used for transaction type reports, e.g., deposit/withdrawal/transfer
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_type_date',
    '(transaction_type_id, transaction_date)'
);

-- Used for account statement/report where account is source
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_source_date',
    '(source_account_id, transaction_date)'
);

-- Used for account statement/report where account is destination
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_destination_date',
    '(destination_account_id, transaction_date)'
);

-- Used for high-value transaction reports
CALL sp_create_index_if_not_exists(
    'transactions',
    'idx_transactions_amount',
    '(amount)'
);


-- =========================================================
-- 5. Loan-related indexes
-- =========================================================

-- Used for filtering APPLIED, APPROVED, ACTIVE, CLOSED, DEFAULTED loans
CALL sp_create_index_if_not_exists(
    'loans',
    'idx_loans_status',
    '(loan_status)'
);

-- Used for customer-wise loan summary
CALL sp_create_index_if_not_exists(
    'loans',
    'idx_loans_customer_status',
    '(customer_id, loan_status)'
);

-- Used for manager/employee approval reports
CALL sp_create_index_if_not_exists(
    'loans',
    'idx_loans_approved_by_status',
    '(approved_by, loan_status)'
);

-- Used for outstanding loan reports
CALL sp_create_index_if_not_exists(
    'loans',
    'idx_loans_outstanding_amount',
    '(outstanding_amount)'
);


-- =========================================================
-- 6. Fraud alert indexes
-- =========================================================

-- Used for fraud monitoring dashboard
CALL sp_create_index_if_not_exists(
    'fraud_alerts',
    'idx_fraud_alerts_risk_status',
    '(risk_level, alert_status)'
);

-- Used for recent fraud alert reports
CALL sp_create_index_if_not_exists(
    'fraud_alerts',
    'idx_fraud_alerts_created_at',
    '(created_at)'
);

-- Used for account-wise fraud checking
CALL sp_create_index_if_not_exists(
    'fraud_alerts',
    'idx_fraud_alerts_account_status',
    '(account_id, alert_status)'
);


-- =========================================================
-- 7. Login/security indexes
-- =========================================================

-- Used for failed login monitoring
CALL sp_create_index_if_not_exists(
    'login_attempts',
    'idx_login_attempts_username_status',
    '(username_attempted, attempt_status)'
);

-- Used for recent login activity
CALL sp_create_index_if_not_exists(
    'login_attempts',
    'idx_login_attempts_time',
    '(attempt_time)'
);

-- Used for user-wise login history
CALL sp_create_index_if_not_exists(
    'login_attempts',
    'idx_login_attempts_user_status',
    '(user_id, attempt_status)'
);


-- =========================================================
-- 8. Audit and employee activity indexes
-- =========================================================

-- Used for audit log filtering by action type
CALL sp_create_index_if_not_exists(
    'audit_logs',
    'idx_audit_logs_action_time',
    '(action_type, action_time)'
);

-- Used for employee-wise audit history
CALL sp_create_index_if_not_exists(
    'audit_logs',
    'idx_audit_logs_employee_time',
    '(employee_id, action_time)'
);

-- Used for user-wise audit history
CALL sp_create_index_if_not_exists(
    'audit_logs',
    'idx_audit_logs_user_time',
    '(user_id, action_time)'
);

-- Used for employee activity reports
CALL sp_create_index_if_not_exists(
    'employee_activity_logs',
    'idx_employee_activity_employee_time',
    '(employee_id, activity_time)'
);

-- Used for module-wise employee activity reports
CALL sp_create_index_if_not_exists(
    'employee_activity_logs',
    'idx_employee_activity_module_time',
    '(module_name, activity_time)'
);


-- =========================================================
-- 9. Interest and service charge indexes
-- =========================================================

-- Used for active interest rate lookup
CALL sp_create_index_if_not_exists(
    'interest_rates',
    'idx_interest_rates_account_type_status',
    '(account_type_id, rate_status, effective_from)'
);

-- Used for account-wise interest posting reports
CALL sp_create_index_if_not_exists(
    'interest_postings',
    'idx_interest_postings_account_period',
    '(account_id, period_start, period_end)'
);

-- Used for active service charge lookup
CALL sp_create_index_if_not_exists(
    'service_charges',
    'idx_service_charges_account_type_status',
    '(account_type_id, charge_status)'
);


-- =========================================================
-- 10. Daily transaction limit indexes
-- =========================================================

-- Used for checking active transaction limit rules
CALL sp_create_index_if_not_exists(
    'daily_transaction_limits',
    'idx_daily_limits_type_status',
    '(account_type_id, transaction_type_id, limit_status, effective_from)'
);


-- =========================================================
-- Drop helper procedure after index creation
-- =========================================================

DROP PROCEDURE IF EXISTS sp_create_index_if_not_exists;


-- =========================================================
-- Confirmation Queries
-- =========================================================

SELECT 'Indexes created successfully' AS message;

SHOW INDEX FROM customers;
SHOW INDEX FROM accounts;
SHOW INDEX FROM transactions;
SHOW INDEX FROM loans;
SHOW INDEX FROM fraud_alerts;
SHOW INDEX FROM login_attempts;