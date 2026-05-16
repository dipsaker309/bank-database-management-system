import os
from pathlib import Path
from typing import Any, cast

import mysql.connector
from mysql.connector import Error
from dotenv import load_dotenv


BASE_DIR = Path(__file__).resolve().parent.parent
ENV_PATH = BASE_DIR / ".env"

load_dotenv(dotenv_path=ENV_PATH, override=True)


def get_connection():
    """
    Create and return a MySQL database connection.
    """
    try:
        connection = mysql.connector.connect(
            host=os.getenv("DB_HOST"),
            port=int(os.getenv("DB_PORT", "3306")),
            user=os.getenv("DB_USER"),
            password=os.getenv("DB_PASSWORD"),
            database=os.getenv("DB_NAME")
        )

        return connection

    except Error as error:
        print(f"Database connection failed: {error}")
        return None


def test_connection():
    """
    Test whether Python can connect to MySQL.
    """
    connection = get_connection()

    if connection is None:
        print("Connection failed.")
        return

    cursor = None

    try:
        cursor = connection.cursor()
        cursor.execute("SELECT DATABASE();")
        result = cursor.fetchone()

        if result is None:
            print("Connected, but no database information was returned.")
            return

        row = cast(tuple[Any, ...], result)
        current_database = row[0]

        print("Connected successfully.")
        print(f"Current database: {current_database}")

    except Error as error:
        print(f"Connection test failed: {error}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()