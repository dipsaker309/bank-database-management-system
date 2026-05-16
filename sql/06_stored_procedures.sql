-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 06_stored_procedures.sql
-- Purpose: Create stored procedures for banking operations
-- DBMS: MySQL
-- =========================================================

USE bank_db;

-- =========================================================
-- Drop existing procedures so this file can be rerun safely
-- =========================================================

DROP PROCEDURE IF EXISTS sp_create_customer;
DROP PROCEDURE IF EXISTS sp_create_account;
DROP PROCEDURE IF EXISTS sp_deposit_money;
DROP PROCEDURE IF EXISTS sp_withdraw_money;
DROP PROCEDURE IF EXISTS sp_transfer_funds;
DROP PROCEDURE IF EXISTS sp_approve_loan;
DROP PROCEDURE IF EXISTS sp_reverse_transaction;

DELIMITER //

-- =========================================================
-- 1. Create Customer
-- =========================================================

CREATE PROCEDURE sp_create_customer (
    IN p_branch_id INT,
    IN p_customer_code VARCHAR(30),
    IN p_full_name VARCHAR(100),
    IN p_date_of_birth DATE,
    IN p_gender VARCHAR(20),
    IN p_occupation VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_email VARCHAR(100),
    IN p_present_address VARCHAR(255),
    IN p_permanent_address VARCHAR(255),
    IN p_nid_number VARCHAR(30),
    IN p_passport_number VARCHAR(30),
    IN p_tin_number VARCHAR(30)
)
BEGIN
    DECLARE v_branch_count INT DEFAULT 0;
    DECLARE v_customer_count INT DEFAULT 0;
    DECLARE v_customer_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_branch_count
    FROM branches
    WHERE branch_id = p_branch_id;

    IF v_branch_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid branch_id. Branch does not exist.';
    END IF;

    SELECT COUNT(*)
    INTO v_customer_count
    FROM customers
    WHERE customer_code = p_customer_code;

    IF v_customer_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer code already exists.';
    END IF;

    IF p_gender IS NOT NULL AND p_gender NOT IN ('MALE', 'FEMALE', 'OTHER') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid gender value.';
    END IF;

    INSERT INTO customers (
        branch_id,
        customer_code,
        full_name,
        date_of_birth,
        gender,
        occupation,
        customer_status
    )
    VALUES (
        p_branch_id,
        p_customer_code,
        p_full_name,
        p_date_of_birth,
        p_gender,
        p_occupation,
        'ACTIVE'
    );

    SET v_customer_id = LAST_INSERT_ID();

    INSERT INTO customer_contacts (
        customer_id,
        phone,
        email,
        present_address,
        permanent_address
    )
    VALUES (
        v_customer_id,
        p_phone,
        p_email,
        p_present_address,
        p_permanent_address
    );

    INSERT INTO customer_kyc (
        customer_id,
        nid_number,
        passport_number,
        tin_number,
        kyc_status
    )
    VALUES (
        v_customer_id,
        p_nid_number,
        p_passport_number,
        p_tin_number,
        'PENDING'
    );

    COMMIT;

    SELECT 
        'Customer created successfully' AS message,
        v_customer_id AS new_customer_id;
END //

-- =========================================================
-- 2. Create Account
-- =========================================================

CREATE PROCEDURE sp_create_account (
    IN p_customer_id INT,
    IN p_branch_id INT,
    IN p_account_type_id INT,
    IN p_account_number VARCHAR(30),
    IN p_opening_balance DECIMAL(15,2),
    IN p_created_by INT
)
BEGIN
    DECLARE v_customer_count INT DEFAULT 0;
    DECLARE v_branch_count INT DEFAULT 0;
    DECLARE v_account_type_count INT DEFAULT 0;
    DECLARE v_account_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_minimum_balance DECIMAL(15,2);
    DECLARE v_account_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_opening_balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Opening balance cannot be negative.';
    END IF;

    SELECT COUNT(*)
    INTO v_customer_count
    FROM customers
    WHERE customer_id = p_customer_id;

    IF v_customer_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid customer_id. Customer does not exist.';
    END IF;

    SELECT COUNT(*)
    INTO v_branch_count
    FROM branches
    WHERE branch_id = p_branch_id;

    IF v_branch_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid branch_id. Branch does not exist.';
    END IF;

    SELECT COUNT(*), COALESCE(MAX(minimum_balance), 0)
    INTO v_account_type_count, v_minimum_balance
    FROM account_types
    WHERE account_type_id = p_account_type_id;

    IF v_account_type_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid account_type_id. Account type does not exist.';
    END IF;

    IF p_opening_balance < v_minimum_balance THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Opening balance is below the required minimum balance.';
    END IF;

    SELECT COUNT(*)
    INTO v_account_count
    FROM accounts
    WHERE account_number = p_account_number;

    IF v_account_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account number already exists.';
    END IF;

    IF p_created_by IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_employee_count
        FROM employees
        WHERE employee_id = p_created_by;

        IF v_employee_count = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid employee_id. Creator employee does not exist.';
        END IF;
    END IF;

    INSERT INTO accounts (
        customer_id,
        branch_id,
        account_type_id,
        account_number,
        balance,
        account_status
    )
    VALUES (
        p_customer_id,
        p_branch_id,
        p_account_type_id,
        p_account_number,
        p_opening_balance,
        'ACTIVE'
    );

    SET v_account_id = LAST_INSERT_ID();

    INSERT INTO account_status_history (
        account_id,
        old_status,
        new_status,
        changed_by,
        reason
    )
    VALUES (
        v_account_id,
        NULL,
        'ACTIVE',
        p_created_by,
        'New account opened'
    );

    COMMIT;

    SELECT 
        'Account created successfully' AS message,
        v_account_id AS new_account_id,
        p_account_number AS account_number;
END //

-- =========================================================
-- 3. Deposit Money
-- =========================================================

CREATE PROCEDURE sp_deposit_money (
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2),
    IN p_processed_by INT,
    IN p_remarks VARCHAR(255)
)
BEGIN
    DECLARE v_account_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_account_status VARCHAR(20);
    DECLARE v_transaction_type_id INT;
    DECLARE v_transaction_id INT;
    DECLARE v_transaction_reference VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deposit amount must be greater than zero.';
    END IF;

    SELECT COUNT(*)
    INTO v_account_count
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_account_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid account_id. Account does not exist.';
    END IF;

    SELECT account_status
    INTO v_account_status
    FROM accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_account_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deposit failed. Account is not active.';
    END IF;

    IF p_processed_by IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_employee_count
        FROM employees
        WHERE employee_id = p_processed_by;

        IF v_employee_count = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid processed_by employee.';
        END IF;
    END IF;

    SELECT transaction_type_id
    INTO v_transaction_type_id
    FROM transaction_types
    WHERE type_name = 'DEPOSIT';

    SET v_transaction_reference = CONCAT('TXN-', REPLACE(UUID(), '-', ''));

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions (
        transaction_reference,
        transaction_type_id,
        source_account_id,
        destination_account_id,
        amount,
        transaction_status,
        processed_by,
        remarks
    )
    VALUES (
        v_transaction_reference,
        v_transaction_type_id,
        NULL,
        p_account_id,
        p_amount,
        'SUCCESS',
        p_processed_by,
        p_remarks
    );

    SET v_transaction_id = LAST_INSERT_ID();

    COMMIT;

    SELECT 
        'Deposit completed successfully' AS message,
        v_transaction_id AS transaction_id,
        v_transaction_reference AS transaction_reference;
END //

-- =========================================================
-- 4. Withdraw Money
-- =========================================================

CREATE PROCEDURE sp_withdraw_money (
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2),
    IN p_processed_by INT,
    IN p_remarks VARCHAR(255)
)
BEGIN
    DECLARE v_account_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_account_status VARCHAR(20);
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_minimum_balance DECIMAL(15,2);
    DECLARE v_account_type_id INT;
    DECLARE v_transaction_type_id INT;
    DECLARE v_transaction_id INT;
    DECLARE v_transaction_reference VARCHAR(50);
    DECLARE v_daily_limit DECIMAL(15,2);
    DECLARE v_today_total DECIMAL(15,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Withdrawal amount must be greater than zero.';
    END IF;

    SELECT COUNT(*)
    INTO v_account_count
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_account_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid account_id. Account does not exist.';
    END IF;

    SELECT 
        a.account_status,
        a.balance,
        a.account_type_id,
        at.minimum_balance
    INTO 
        v_account_status,
        v_balance,
        v_account_type_id,
        v_minimum_balance
    FROM accounts a
    JOIN account_types at
        ON a.account_type_id = at.account_type_id
    WHERE a.account_id = p_account_id
    FOR UPDATE;

    IF v_account_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Withdrawal failed. Account is not active.';
    END IF;

    IF v_balance - p_amount < v_minimum_balance THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Withdrawal failed. Insufficient available balance after minimum balance rule.';
    END IF;

    IF p_processed_by IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_employee_count
        FROM employees
        WHERE employee_id = p_processed_by;

        IF v_employee_count = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid processed_by employee.';
        END IF;
    END IF;

    SELECT transaction_type_id
    INTO v_transaction_type_id
    FROM transaction_types
    WHERE type_name = 'WITHDRAWAL';

    SELECT
        (
            SELECT daily_amount_limit
            FROM daily_transaction_limits
            WHERE account_type_id = v_account_type_id
              AND transaction_type_id = v_transaction_type_id
              AND limit_status = 'ACTIVE'
              AND effective_from <= CURDATE()
              AND (effective_to IS NULL OR effective_to >= CURDATE())
            ORDER BY effective_from DESC
            LIMIT 1
        )
    INTO v_daily_limit;

    SELECT COALESCE(SUM(amount), 0)
    INTO v_today_total
    FROM transactions
    WHERE source_account_id = p_account_id
      AND transaction_type_id = v_transaction_type_id
      AND transaction_status = 'SUCCESS'
      AND DATE(transaction_date) = CURDATE();

    IF v_daily_limit IS NOT NULL AND v_today_total + p_amount > v_daily_limit THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Withdrawal failed. Daily withdrawal limit exceeded.';
    END IF;

    SET v_transaction_reference = CONCAT('TXN-', REPLACE(UUID(), '-', ''));

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions (
        transaction_reference,
        transaction_type_id,
        source_account_id,
        destination_account_id,
        amount,
        transaction_status,
        processed_by,
        remarks
    )
    VALUES (
        v_transaction_reference,
        v_transaction_type_id,
        p_account_id,
        NULL,
        p_amount,
        'SUCCESS',
        p_processed_by,
        p_remarks
    );

    SET v_transaction_id = LAST_INSERT_ID();

    COMMIT;

    SELECT 
        'Withdrawal completed successfully' AS message,
        v_transaction_id AS transaction_id,
        v_transaction_reference AS transaction_reference;
END //

-- =========================================================
-- 5. Transfer Funds
-- Most important procedure for DBMS transaction control.
-- =========================================================

CREATE PROCEDURE sp_transfer_funds (
    IN p_source_account_id INT,
    IN p_destination_account_id INT,
    IN p_amount DECIMAL(15,2),
    IN p_processed_by INT,
    IN p_remarks VARCHAR(255)
)
BEGIN
    DECLARE v_source_count INT DEFAULT 0;
    DECLARE v_destination_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;

    DECLARE v_source_status VARCHAR(20);
    DECLARE v_destination_status VARCHAR(20);

    DECLARE v_source_balance DECIMAL(15,2);
    DECLARE v_source_minimum_balance DECIMAL(15,2);
    DECLARE v_source_account_type_id INT;

    DECLARE v_transaction_type_id INT;
    DECLARE v_transaction_id INT;
    DECLARE v_transaction_reference VARCHAR(50);

    DECLARE v_daily_limit DECIMAL(15,2);
    DECLARE v_today_total DECIMAL(15,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer amount must be greater than zero.';
    END IF;

    IF p_source_account_id = p_destination_account_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Source and destination account cannot be the same.';
    END IF;

    SELECT COUNT(*)
    INTO v_source_count
    FROM accounts
    WHERE account_id = p_source_account_id;

    IF v_source_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid source account.';
    END IF;

    SELECT COUNT(*)
    INTO v_destination_count
    FROM accounts
    WHERE account_id = p_destination_account_id;

    IF v_destination_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid destination account.';
    END IF;

    IF p_processed_by IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_employee_count
        FROM employees
        WHERE employee_id = p_processed_by;

        IF v_employee_count = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid processed_by employee.';
        END IF;
    END IF;

    SELECT 
        a.account_status,
        a.balance,
        a.account_type_id,
        at.minimum_balance
    INTO 
        v_source_status,
        v_source_balance,
        v_source_account_type_id,
        v_source_minimum_balance
    FROM accounts a
    JOIN account_types at
        ON a.account_type_id = at.account_type_id
    WHERE a.account_id = p_source_account_id
    FOR UPDATE;

    SELECT account_status
    INTO v_destination_status
    FROM accounts
    WHERE account_id = p_destination_account_id
    FOR UPDATE;

    IF v_source_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer failed. Source account is not active.';
    END IF;

    IF v_destination_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer failed. Destination account is not active.';
    END IF;

    IF v_source_balance - p_amount < v_source_minimum_balance THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer failed. Insufficient available balance after minimum balance rule.';
    END IF;

    SELECT transaction_type_id
    INTO v_transaction_type_id
    FROM transaction_types
    WHERE type_name = 'TRANSFER';

    SELECT
        (
            SELECT daily_amount_limit
            FROM daily_transaction_limits
            WHERE account_type_id = v_source_account_type_id
              AND transaction_type_id = v_transaction_type_id
              AND limit_status = 'ACTIVE'
              AND effective_from <= CURDATE()
              AND (effective_to IS NULL OR effective_to >= CURDATE())
            ORDER BY effective_from DESC
            LIMIT 1
        )
    INTO v_daily_limit;

    SELECT COALESCE(SUM(amount), 0)
    INTO v_today_total
    FROM transactions
    WHERE source_account_id = p_source_account_id
      AND transaction_type_id = v_transaction_type_id
      AND transaction_status = 'SUCCESS'
      AND DATE(transaction_date) = CURDATE();

    IF v_daily_limit IS NOT NULL AND v_today_total + p_amount > v_daily_limit THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer failed. Daily transfer limit exceeded.';
    END IF;

    SET v_transaction_reference = CONCAT('TXN-', REPLACE(UUID(), '-', ''));

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_source_account_id;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_destination_account_id;

    INSERT INTO transactions (
        transaction_reference,
        transaction_type_id,
        source_account_id,
        destination_account_id,
        amount,
        transaction_status,
        processed_by,
        remarks
    )
    VALUES (
        v_transaction_reference,
        v_transaction_type_id,
        p_source_account_id,
        p_destination_account_id,
        p_amount,
        'SUCCESS',
        p_processed_by,
        p_remarks
    );

    SET v_transaction_id = LAST_INSERT_ID();

    COMMIT;

    SELECT 
        'Transfer completed successfully' AS message,
        v_transaction_id AS transaction_id,
        v_transaction_reference AS transaction_reference;
END //

-- =========================================================
-- 6. Approve Loan
-- =========================================================

CREATE PROCEDURE sp_approve_loan (
    IN p_loan_id INT,
    IN p_approved_by INT
)
BEGIN
    DECLARE v_loan_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_loan_status VARCHAR(20);
    DECLARE v_user_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_loan_count
    FROM loans
    WHERE loan_id = p_loan_id;

    IF v_loan_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid loan_id. Loan does not exist.';
    END IF;

    SELECT loan_status
    INTO v_loan_status
    FROM loans
    WHERE loan_id = p_loan_id
    FOR UPDATE;

    IF v_loan_status NOT IN ('APPLIED', 'UNDER_REVIEW') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only APPLIED or UNDER_REVIEW loans can be approved.';
    END IF;

    SELECT COUNT(*)
    INTO v_employee_count
    FROM employees
    WHERE employee_id = p_approved_by;

    IF v_employee_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid approved_by employee.';
    END IF;

    SELECT user_id
    INTO v_user_id
    FROM employees
    WHERE employee_id = p_approved_by;

    UPDATE loans
    SET 
        loan_status = 'APPROVED',
        approved_by = p_approved_by,
        approved_at = NOW()
    WHERE loan_id = p_loan_id;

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
        v_user_id,
        p_approved_by,
        'APPROVE_LOAN',
        'loans',
        p_loan_id,
        v_loan_status,
        'APPROVED',
        '127.0.0.1'
    );

    COMMIT;

    SELECT 
        'Loan approved successfully' AS message,
        p_loan_id AS loan_id;
END //

-- =========================================================
-- 7. Reverse Transaction
-- This reverses deposit, withdrawal, transfer, interest credit,
-- and service charge transactions.
-- =========================================================

CREATE PROCEDURE sp_reverse_transaction (
    IN p_original_transaction_id INT,
    IN p_reversed_by INT,
    IN p_reversal_reason VARCHAR(255)
)
BEGIN
    DECLARE v_transaction_count INT DEFAULT 0;
    DECLARE v_reversal_count INT DEFAULT 0;
    DECLARE v_employee_count INT DEFAULT 0;

    DECLARE v_type_name VARCHAR(50);
    DECLARE v_source_account_id INT;
    DECLARE v_destination_account_id INT;
    DECLARE v_amount DECIMAL(15,2);
    DECLARE v_transaction_status VARCHAR(20);

    DECLARE v_reversal_type_id INT;
    DECLARE v_reversal_transaction_id INT;
    DECLARE v_reversal_reference VARCHAR(50);

    DECLARE v_destination_balance DECIMAL(15,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_transaction_count
    FROM transactions
    WHERE transaction_id = p_original_transaction_id;

    IF v_transaction_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid original transaction.';
    END IF;

    SELECT COUNT(*)
    INTO v_employee_count
    FROM employees
    WHERE employee_id = p_reversed_by;

    IF v_employee_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid reversed_by employee.';
    END IF;

    SELECT COUNT(*)
    INTO v_reversal_count
    FROM transaction_reversals
    WHERE original_transaction_id = p_original_transaction_id
      AND reversal_status = 'COMPLETED';

    IF v_reversal_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This transaction has already been reversed.';
    END IF;

    SELECT
        tt.type_name,
        t.source_account_id,
        t.destination_account_id,
        t.amount,
        t.transaction_status
    INTO
        v_type_name,
        v_source_account_id,
        v_destination_account_id,
        v_amount,
        v_transaction_status
    FROM transactions t
    JOIN transaction_types tt
        ON t.transaction_type_id = tt.transaction_type_id
    WHERE t.transaction_id = p_original_transaction_id
    FOR UPDATE;

    IF v_transaction_status <> 'SUCCESS' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only SUCCESS transactions can be reversed.';
    END IF;

    IF v_type_name = 'REVERSAL' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A reversal transaction cannot be reversed again.';
    END IF;

    IF v_type_name = 'LOAN_PAYMENT' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loan payment reversal requires loan balance adjustment and is not supported by this procedure.';
    END IF;

    SELECT transaction_type_id
    INTO v_reversal_type_id
    FROM transaction_types
    WHERE type_name = 'REVERSAL';

    SET v_reversal_reference = CONCAT('TXN-', REPLACE(UUID(), '-', ''));

    IF v_type_name IN ('DEPOSIT', 'INTEREST_CREDIT') THEN

        SELECT balance
        INTO v_destination_balance
        FROM accounts
        WHERE account_id = v_destination_account_id
        FOR UPDATE;

        IF v_destination_balance < v_amount THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reversal failed. Destination account does not have enough balance to reverse.';
        END IF;

        UPDATE accounts
        SET balance = balance - v_amount
        WHERE account_id = v_destination_account_id;

        INSERT INTO transactions (
            transaction_reference,
            transaction_type_id,
            source_account_id,
            destination_account_id,
            amount,
            transaction_status,
            processed_by,
            remarks
        )
        VALUES (
            v_reversal_reference,
            v_reversal_type_id,
            v_destination_account_id,
            NULL,
            v_amount,
            'SUCCESS',
            p_reversed_by,
            p_reversal_reason
        );

    ELSEIF v_type_name IN ('WITHDRAWAL', 'SERVICE_CHARGE') THEN

        UPDATE accounts
        SET balance = balance + v_amount
        WHERE account_id = v_source_account_id;

        INSERT INTO transactions (
            transaction_reference,
            transaction_type_id,
            source_account_id,
            destination_account_id,
            amount,
            transaction_status,
            processed_by,
            remarks
        )
        VALUES (
            v_reversal_reference,
            v_reversal_type_id,
            NULL,
            v_source_account_id,
            v_amount,
            'SUCCESS',
            p_reversed_by,
            p_reversal_reason
        );

    ELSEIF v_type_name = 'TRANSFER' THEN

        SELECT balance
        INTO v_destination_balance
        FROM accounts
        WHERE account_id = v_destination_account_id
        FOR UPDATE;

        IF v_destination_balance < v_amount THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reversal failed. Receiver account does not have enough balance to reverse transfer.';
        END IF;

        UPDATE accounts
        SET balance = balance + v_amount
        WHERE account_id = v_source_account_id;

        UPDATE accounts
        SET balance = balance - v_amount
        WHERE account_id = v_destination_account_id;

        INSERT INTO transactions (
            transaction_reference,
            transaction_type_id,
            source_account_id,
            destination_account_id,
            amount,
            transaction_status,
            processed_by,
            remarks
        )
        VALUES (
            v_reversal_reference,
            v_reversal_type_id,
            v_destination_account_id,
            v_source_account_id,
            v_amount,
            'SUCCESS',
            p_reversed_by,
            p_reversal_reason
        );

    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This transaction type is not supported for reversal.';
    END IF;

    SET v_reversal_transaction_id = LAST_INSERT_ID();

    UPDATE transactions
    SET transaction_status = 'REVERSED'
    WHERE transaction_id = p_original_transaction_id;

    INSERT INTO transaction_reversals (
        original_transaction_id,
        reversal_transaction_id,
        reversed_by,
        reversal_reason,
        reversal_status
    )
    VALUES (
        p_original_transaction_id,
        v_reversal_transaction_id,
        p_reversed_by,
        p_reversal_reason,
        'COMPLETED'
    );

    COMMIT;

    SELECT
        'Transaction reversed successfully' AS message,
        p_original_transaction_id AS original_transaction_id,
        v_reversal_transaction_id AS reversal_transaction_id,
        v_reversal_reference AS reversal_transaction_reference;
END //

DELIMITER ;

-- =========================================================
-- Confirm Procedures
-- =========================================================

SHOW PROCEDURE STATUS
WHERE Db = 'bank_db';