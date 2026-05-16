import bcrypt

from db import get_connection


DEMO_USERS = {
    "admin_user": "admin123",
    "manager_dhaka": "manager123",
    "teller_dhaka": "teller123",
    "loan_officer_dhaka": "loan123",
    "auditor_user": "auditor123",
    "support_user": "support123",
}


def hash_password(password: str) -> str:
    password_bytes = password.encode("utf-8")
    salt = bcrypt.gensalt()
    hashed_password = bcrypt.hashpw(password_bytes, salt)
    return hashed_password.decode("utf-8")


def update_demo_passwords() -> None:
    connection = get_connection()

    if connection is None:
        print("Database connection failed.")
        return

    cursor = None

    try:
        cursor = connection.cursor()

        for username, plain_password in DEMO_USERS.items():
            password_hash = hash_password(plain_password)

            cursor.execute(
                """
                UPDATE users
                SET password_hash = %s,
                    user_status = 'ACTIVE'
                WHERE username = %s;
                """,
                (password_hash, username)
            )

            print(f"Updated password for {username}")

        connection.commit()
        print("\nDemo user passwords updated successfully.")

    except Exception as error:
        connection.rollback()
        print(f"Failed to update demo passwords: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


if __name__ == "__main__":
    update_demo_passwords()