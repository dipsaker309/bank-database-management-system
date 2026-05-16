from mysql.connector import Error

from db import get_connection
from utils import print_success, print_error


def approve_loan():
    """
    Approve loan using sp_approve_loan.
    """
    connection = get_connection()

    if connection is None:
        return

    cursor = None

    try:
        loan_id = int(input("Enter loan ID: "))
        approved_by = int(input("Enter approver employee ID: "))

        cursor = connection.cursor()
        cursor.callproc("sp_approve_loan", [loan_id, approved_by])

        for result in cursor.stored_results():
            rows = result.fetchall()

            if result.description is None:
                continue

            columns = [column[0] for column in result.description]

            for row in rows:
                print(dict(zip(columns, row)))

        connection.commit()
        print_success("Loan approved successfully.")

    except ValueError:
        print_error("Invalid numeric input.")

    except Error as error:
        connection.rollback()
        print_error(f"Loan approval failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()