from mysql.connector import Error

from db import get_connection
from utils import print_success, print_error


def call_procedure(procedure_name, args):
    """
    Call a stored procedure and print returned result sets.
    """
    connection = get_connection()

    if connection is None:
        return

    cursor = None

    try:
        cursor = connection.cursor()
        cursor.callproc(procedure_name, args)

        for result in cursor.stored_results():
            rows = result.fetchall()

            if result.description is None:
                continue

            columns = [column[0] for column in result.description]

            for row in rows:
                print(dict(zip(columns, row)))

        connection.commit()
        print_success(f"{procedure_name} executed successfully.")

    except Error as error:
        connection.rollback()
        print_error(f"{procedure_name} failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


def deposit_money():
    try:
        account_id = int(input("Enter account ID: "))
        amount = float(input("Enter deposit amount: "))
        processed_by = int(input("Enter employee ID: "))
        remarks = input("Enter remarks: ")

        call_procedure(
            "sp_deposit_money",
            [account_id, amount, processed_by, remarks]
        )

    except ValueError:
        print_error("Invalid input. Please enter numeric values correctly.")


def withdraw_money():
    try:
        account_id = int(input("Enter account ID: "))
        amount = float(input("Enter withdrawal amount: "))
        processed_by = int(input("Enter employee ID: "))
        remarks = input("Enter remarks: ")

        call_procedure(
            "sp_withdraw_money",
            [account_id, amount, processed_by, remarks]
        )

    except ValueError:
        print_error("Invalid input. Please enter numeric values correctly.")


def transfer_funds():
    try:
        source_account_id = int(input("Enter source account ID: "))
        destination_account_id = int(input("Enter destination account ID: "))
        amount = float(input("Enter transfer amount: "))
        processed_by = int(input("Enter employee ID: "))
        remarks = input("Enter remarks: ")

        call_procedure(
            "sp_transfer_funds",
            [
                source_account_id,
                destination_account_id,
                amount,
                processed_by,
                remarks
            ]
        )

    except ValueError:
        print_error("Invalid input. Please enter numeric values correctly.")


def reverse_transaction():
    try:
        original_transaction_id = int(input("Enter original transaction ID: "))
        reversed_by = int(input("Enter employee ID: "))
        reason = input("Enter reversal reason: ")

        call_procedure(
            "sp_reverse_transaction",
            [
                original_transaction_id,
                reversed_by,
                reason
            ]
        )

    except ValueError:
        print_error("Invalid input. Please enter numeric values correctly.")