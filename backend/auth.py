from reports import run_select_query


def show_users_and_roles():
    """
    Show users, roles, and permissions.
    """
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