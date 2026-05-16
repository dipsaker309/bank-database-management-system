from mysql.connector import Error

from db import get_connection
from utils import print_table, print_error


def run_select_query(query, params=None):
    """
    Run a SELECT query and print the result in table format.
    """
    connection = get_connection()

    if connection is None:
        return

    cursor = None

    try:
        cursor = connection.cursor()
        cursor.execute(query, params or ())
        rows = cursor.fetchall()

        if cursor.description is None:
            print("No result set returned.")
            return

        headers = [column[0] for column in cursor.description]
        print_table(rows, headers)

    except Error as error:
        print_error(f"Query failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


def show_customer_account_summary():
    query = """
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
    """
    run_select_query(query)


def show_branch_performance():
    query = """
        SELECT *
        FROM vw_branch_performance
        ORDER BY total_account_balance DESC;
    """
    run_select_query(query)


def show_transaction_report():
    query = """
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
        LIMIT 20;
    """
    run_select_query(query)


def show_fraud_alerts():
    query = """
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
        ORDER BY created_at DESC;
    """
    run_select_query(query)


def show_loan_summary():
    query = """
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
    """
    run_select_query(query)


def show_rbac_report():
    query = """
        SELECT
            username,
            user_status,
            role_name,
            permission_name
        FROM vw_user_role_permissions
        ORDER BY username, role_name, permission_name;
    """
    run_select_query(query)


def show_account_kyc_risk_report():
    query = """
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
    """
    run_select_query(query)