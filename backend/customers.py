from mysql.connector import Error

from db import get_connection
from utils import print_success, print_error


def create_customer():
    """
    Create a new customer using sp_create_customer.
    """
    connection = get_connection()

    if connection is None:
        return

    cursor = None

    try:
        print("\nCreate New Customer")

        branch_id = int(input("Branch ID: "))
        customer_code = input("Customer code: ")
        full_name = input("Full name: ")
        date_of_birth = input("Date of birth (YYYY-MM-DD): ")
        gender = input("Gender (MALE/FEMALE/OTHER): ").upper()
        occupation = input("Occupation: ")
        phone = input("Phone: ")
        email = input("Email: ")
        present_address = input("Present address: ")
        permanent_address = input("Permanent address: ")
        nid_number = input("NID number: ")
        passport_number = input("Passport number, press Enter if none: ") or None
        tin_number = input("TIN number, press Enter if none: ") or None

        args = [
            branch_id,
            customer_code,
            full_name,
            date_of_birth,
            gender,
            occupation,
            phone,
            email,
            present_address,
            permanent_address,
            nid_number,
            passport_number,
            tin_number
        ]

        cursor = connection.cursor()
        cursor.callproc("sp_create_customer", args)

        for result in cursor.stored_results():
            rows = result.fetchall()

            if result.description is None:
                continue

            columns = [column[0] for column in result.description]

            for row in rows:
                print(dict(zip(columns, row)))

        connection.commit()
        print_success("Customer created successfully.")

    except ValueError:
        print_error("Invalid numeric input.")

    except Error as error:
        connection.rollback()
        print_error(f"Customer creation failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()