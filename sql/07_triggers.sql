-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 07_triggers.sql
-- Purpose: Create triggers for audit logs, fraud alerts,
--          account status tracking, and security monitoring
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- Drop existing triggers so this file can be rerun safely
-- =========================================================

DROP TRIGGER IF EXISTS trg_transaction_audit_log;
DROP TRIGGER IF EXISTS trg_high_value_transaction_alert;
DROP TRIGGER IF EXISTS trg_account_status_history;
DROP TRIGGER IF EXISTS trg_pending_kyc_account_alert;
DROP TRIGGER IF EXISTS trg_failed_login_audit_log;

DELIMITER //

-- =========================================================
-- 1. Transaction Audit Log Trigger
-- Purpose:
-- Whenever a new transaction is inserted, automatically
-- insert an audit log record.
-- =========================================================

CREATE TRIGGER trg_transaction_audit_log
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (
        user_id,
        employee_id,
        action_type,
        table_name,
        record_id,
        old_value,
        new_value,
        ip_address
    )
    VALUES (
        NULL,
        NEW.processed_by,
        'INSERT_TRANSACTION',
        'transactions',
        NEW.transaction_id,
        NULL,
        CONCAT(
            'Transaction inserted. Reference: ',
            NEW.transaction_reference,
            ', Amount: ',
            NEW.amount,
            ', Status: ',
            NEW.transaction_status
        ),
        '127.0.0.1'
    );
END //

-- =========================================================
-- 2. High Value Transaction Fraud Alert Trigger
-- Purpose:
-- If a transaction amount is greater than or equal to
-- 100,000, automatically create a fraud alert.
-- =========================================================

CREATE TRIGGER trg_high_value_transaction_alert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF NEW.amount >= 100000 THEN

        INSERT INTO fraud_alerts (
            transaction_id,
            account_id,
            alert_type,
            alert_message,
            risk_level,
            alert_status
        )
        VALUES (
            NEW.transaction_id,
            COALESCE(NEW.source_account_id, NEW.destination_account_id),
            'HIGH_VALUE_TRANSACTION',
            CONCAT(
                'Transaction amount ',
                NEW.amount,
                ' exceeded high-value monitoring threshold.'
            ),
            'HIGH',
            'OPEN'
        );

    END IF;
END //

-- =========================================================
-- 3. Account Status History Trigger
-- Purpose:
-- Whenever account_status changes, automatically record
-- the old and new status in account_status_history.
--
-- Optional session variables:
-- SET @current_employee_id = 2;
-- SET @status_change_reason = 'Suspicious activity detected';
-- =========================================================

CREATE TRIGGER trg_account_status_history
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.account_status <> NEW.account_status THEN

        INSERT INTO account_status_history (
            account_id,
            old_status,
            new_status,
            changed_by,
            reason
        )
        VALUES (
            NEW.account_id,
            OLD.account_status,
            NEW.account_status,
            @current_employee_id,
            COALESCE(@status_change_reason, 'Account status changed')
        );

    END IF;
END //

-- =========================================================
-- 4. Pending KYC Account Alert Trigger
-- Purpose:
-- If an account is created for a customer whose KYC is
-- PENDING or REJECTED, automatically create a fraud/risk alert.
-- =========================================================

CREATE TRIGGER trg_pending_kyc_account_alert
AFTER INSERT ON accounts
FOR EACH ROW
BEGIN
    DECLARE v_kyc_status VARCHAR(20);

    SELECT kyc_status
    INTO v_kyc_status
    FROM customer_kyc
    WHERE customer_id = NEW.customer_id
    LIMIT 1;

    IF v_kyc_status IN ('PENDING', 'REJECTED') THEN

        INSERT INTO fraud_alerts (
            transaction_id,
            account_id,
            alert_type,
            alert_message,
            risk_level,
            alert_status
        )
        VALUES (
            NULL,
            NEW.account_id,
            'KYC_RISK_ACCOUNT',
            CONCAT(
                'Account opened for customer with KYC status: ',
                v_kyc_status
            ),
            CASE
                WHEN v_kyc_status = 'REJECTED' THEN 'HIGH'
                ELSE 'MEDIUM'
            END,
            'OPEN'
        );

    END IF;
END //

-- =========================================================
-- 5. Failed Login Audit Log Trigger
-- Purpose:
-- Whenever a failed login attempt is inserted, automatically
-- create an audit log record.
-- =========================================================

CREATE TRIGGER trg_failed_login_audit_log
AFTER INSERT ON login_attempts
FOR EACH ROW
BEGIN
    IF NEW.attempt_status = 'FAILED' THEN

        INSERT INTO audit_logs (
            user_id,
            employee_id,
            action_type,
            table_name,
            record_id,
            old_value,
            new_value,
            ip_address
        )
        VALUES (
            NEW.user_id,
            NULL,
            'FAILED_LOGIN_ATTEMPT',
            'login_attempts',
            NEW.login_attempt_id,
            NULL,
            CONCAT(
                'Failed login attempt for username: ',
                NEW.username_attempted
            ),
            NEW.ip_address
        );

    END IF;
END //

DELIMITER ;

-- =========================================================
-- Confirm triggers
-- =========================================================

SHOW TRIGGERS FROM bank_db;