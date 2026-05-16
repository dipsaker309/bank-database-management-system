from mysql.connector import Error

from db import get_connection
from utils import print_success, print_error


def create_account():
    """
    Create a new account using sp_create_account.
    """
    connection = get_connection()

    if connection is None:
        return

    cursor = None

    try:
        print("\nCreate New Account")

        customer_id = int(input("Customer ID: "))
        branch_id = int(input("Branch ID: "))
        account_type_id = int(input("Account Type ID: "))
        account_number = input("Account number: ")
        opening_balance = float(input("Opening balance: "))
        created_by = int(input("Employee ID: "))

        args = [
            customer_id,
            branch_id,
            account_type_id,
            account_number,
            opening_balance,
            created_by
        ]

        cursor = connection.cursor()
        cursor.callproc("sp_create_account", args)

        for result in cursor.stored_results():
            rows = result.fetchall()

            if result.description is None:
                continue

            columns = [column[0] for column in result.description]

            for row in rows:
                print(dict(zip(columns, row)))

        connection.commit()
        print_success("Account created successfully.")

    except ValueError:
        print_error("Invalid numeric input.")

    except Error as error:
        connection.rollback()
        print_error(f"Account creation failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()