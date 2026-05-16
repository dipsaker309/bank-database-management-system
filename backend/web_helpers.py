from typing import Any, Optional, Sequence, cast

from db import get_connection


def fetch_all(
    query: str,
    params: Optional[Sequence[Any]] = None
) -> list[dict[str, Any]]:
    connection = get_connection()

    if connection is None:
        return []

    cursor: Any = None

    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(query, tuple(params) if params is not None else ())
        rows = cursor.fetchall()
        return cast(list[dict[str, Any]], rows)

    except Exception as error:
        print(f"Query failed: {error}")
        return []

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


def fetch_one(
    query: str,
    params: Optional[Sequence[Any]] = None
) -> Optional[dict[str, Any]]:
    connection = get_connection()

    if connection is None:
        return None

    cursor: Any = None

    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(query, tuple(params) if params is not None else ())
        row = cursor.fetchone()

        if row is None:
            return None

        return cast(dict[str, Any], row)

    except Exception as error:
        print(f"Query failed: {error}")
        return None

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


def execute_write(
    query: str,
    params: Optional[Sequence[Any]] = None
) -> tuple[bool, str]:
    connection = get_connection()

    if connection is None:
        return False, "Database connection failed."

    cursor: Any = None

    try:
        cursor = connection.cursor()
        cursor.execute(query, tuple(params) if params is not None else ())
        connection.commit()
        return True, "Write operation completed successfully."

    except Exception as error:
        connection.rollback()
        return False, str(error)

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()


def call_procedure(
    procedure_name: str,
    args: Sequence[Any]
) -> tuple[bool, Any]:
    connection = get_connection()

    if connection is None:
        return False, "Database connection failed."

    cursor: Any = None

    try:
        cursor = connection.cursor()
        cursor.callproc(procedure_name, list(args))

        result_data: list[dict[str, Any]] = []

        for result in cursor.stored_results():
            rows = result.fetchall()

            if result.description is None:
                continue

            columns = [column[0] for column in result.description]

            for row in rows:
                result_data.append(dict(zip(columns, row)))

        connection.commit()

        if result_data:
            return True, result_data

        return True, f"{procedure_name} executed successfully."

    except Exception as error:
        connection.rollback()
        return False, str(error)

    finally:
        if cursor is not None:
            cursor.close()

        if connection.is_connected():
            connection.close()