from functools import wraps
from typing import Any, Callable

import bcrypt
from flask import Flask, flash, redirect, render_template, request, session, url_for

from web_helpers import call_procedure, execute_write, fetch_all, fetch_one


app = Flask(__name__)
app.secret_key = "secure_bank_demo_secret_key"


def get_count(table_name: str) -> int:
    allowed_tables = {
        "customers",
        "accounts",
        "transactions",
        "loans",
        "fraud_alerts",
    }

    if table_name not in allowed_tables:
        return 0

    row = fetch_one(f"SELECT COUNT(*) AS total FROM {table_name};")

    if row is None:
        return 0

    total = row["total"]

    if total is None:
        return 0

    return int(total)


def record_login_attempt(
    user_id: int | None,
    username_attempted: str,
    attempt_status: str
) -> None:
    ip_address = request.remote_addr or "127.0.0.1"

    execute_write(
        """
        INSERT INTO login_attempts (
            user_id,
            username_attempted,
            attempt_status,
            ip_address
        )
        VALUES (%s, %s, %s, %s);
        """,
        (user_id, username_attempted, attempt_status, ip_address)
    )


def get_user_by_username(username: str) -> dict[str, Any] | None:
    return fetch_one(
        """
        SELECT
            u.user_id,
            u.username,
            u.password_hash,
            u.user_status,
            e.employee_id,
            GROUP_CONCAT(r.role_name ORDER BY r.role_name SEPARATOR ',') AS roles
        FROM users u
        LEFT JOIN employees e
            ON u.user_id = e.user_id
        LEFT JOIN user_roles ur
            ON u.user_id = ur.user_id
        LEFT JOIN roles r
            ON ur.role_id = r.role_id
        WHERE u.username = %s
        GROUP BY
            u.user_id,
            u.username,
            u.password_hash,
            u.user_status,
            e.employee_id;
        """,
        (username,)
    )


def verify_password(plain_password: str, password_hash: str) -> bool:
    try:
        return bcrypt.checkpw(
            plain_password.encode("utf-8"),
            password_hash.encode("utf-8")
        )
    except Exception:
        return False


def login_required(route_function: Callable[..., Any]) -> Callable[..., Any]:
    @wraps(route_function)
    def wrapper(*args: Any, **kwargs: Any) -> Any:
        if "user_id" not in session:
            flash("Please log in first.", "danger")
            return redirect(url_for("login"))

        return route_function(*args, **kwargs)

    return wrapper


def role_required(*allowed_roles: str) -> Callable[[Callable[..., Any]], Callable[..., Any]]:
    def decorator(route_function: Callable[..., Any]) -> Callable[..., Any]:
        @wraps(route_function)
        def wrapper(*args: Any, **kwargs: Any) -> Any:
            user_roles = session.get("roles", [])

            if not any(role in user_roles for role in allowed_roles):
                flash("You do not have permission to access this page.", "danger")
                return redirect(url_for("dashboard"))

            return route_function(*args, **kwargs)

        return wrapper

    return decorator


@app.context_processor
def inject_user_data():
    return {
        "current_username": session.get("username"),
        "current_roles": session.get("roles", []),
    }


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        user = get_user_by_username(username)

        if user is None:
            record_login_attempt(None, username, "FAILED")
            flash("Invalid username or password.", "danger")
            return redirect(url_for("login"))

        user_id = int(user["user_id"])
        user_status = str(user["user_status"])
        password_hash = str(user["password_hash"])

        if user_status != "ACTIVE":
            record_login_attempt(user_id, username, "FAILED")
            flash("This user account is not active.", "danger")
            return redirect(url_for("login"))

        if not verify_password(password, password_hash):
            record_login_attempt(user_id, username, "FAILED")
            flash("Invalid username or password.", "danger")
            return redirect(url_for("login"))

        roles_text = user.get("roles") or ""
        roles = [role.strip() for role in roles_text.split(",") if role.strip()]

        session["user_id"] = user_id
        session["username"] = user["username"]
        session["employee_id"] = user.get("employee_id")
        session["roles"] = roles

        record_login_attempt(user_id, username, "SUCCESS")

        flash("Login successful.", "success")
        return redirect(url_for("dashboard"))

    return render_template("login.html")


@app.route("/logout")
def logout():
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("login"))


@app.route("/")
@login_required
def dashboard():
    summary: dict[str, int] = {
        "customers": get_count("customers"),
        "accounts": get_count("accounts"),
        "transactions": get_count("transactions"),
        "loans": get_count("loans"),
        "fraud_alerts": get_count("fraud_alerts"),
    }

    branches = fetch_all(
        """
        SELECT
            branch_name,
            city,
            total_customers,
            total_employees,
            total_accounts,
            total_account_balance,
            total_transactions,
            total_outstanding_loan
        FROM vw_branch_performance
        ORDER BY total_account_balance DESC;
        """
    )

    return render_template(
        "dashboard.html",
        summary=summary,
        branches=branches
    )


@app.route("/customers")
@login_required
def customers():
    rows = fetch_all(
        """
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
    )

    return render_template("customers.html", rows=rows)


@app.route("/transactions")
@login_required
def transactions():
    rows = fetch_all(
        """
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
        LIMIT 50;
        """
    )

    return render_template("transactions.html", rows=rows)


@app.route("/fraud-alerts")
@login_required
def fraud_alerts():
    rows = fetch_all(
        """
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
    )

    return render_template("fraud_alerts.html", rows=rows)


@app.route("/loans")
@login_required
def loans():
    rows = fetch_all(
        """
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
    )

    return render_template("loans.html", rows=rows)


@app.route("/account-risk")
@login_required
def account_risk():
    rows = fetch_all(
        """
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
    )

    return render_template("account_risk.html", rows=rows)


@app.route("/deposit", methods=["GET", "POST"])
@login_required
@role_required("Admin", "Branch Manager", "Teller")
def deposit():
    if request.method == "POST":
        try:
            account_id = int(request.form["account_id"])
            amount = float(request.form["amount"])
            employee_id = int(request.form["employee_id"])
            remarks = request.form.get("remarks", "")

            success, message = call_procedure(
                "sp_deposit_money",
                [account_id, amount, employee_id, remarks]
            )

            if success:
                flash("Deposit completed successfully.", "success")
            else:
                flash(f"Deposit failed: {message}", "danger")

        except ValueError:
            flash("Invalid input. Please enter valid numeric values.", "danger")

        return redirect(url_for("deposit"))

    return render_template("deposit.html")


@app.route("/withdraw", methods=["GET", "POST"])
@login_required
@role_required("Admin", "Branch Manager", "Teller")
def withdraw():
    if request.method == "POST":
        try:
            account_id = int(request.form["account_id"])
            amount = float(request.form["amount"])
            employee_id = int(request.form["employee_id"])
            remarks = request.form.get("remarks", "")

            success, message = call_procedure(
                "sp_withdraw_money",
                [account_id, amount, employee_id, remarks]
            )

            if success:
                flash("Withdrawal completed successfully.", "success")
            else:
                flash(f"Withdrawal failed: {message}", "danger")

        except ValueError:
            flash("Invalid input. Please enter valid numeric values.", "danger")

        return redirect(url_for("withdraw"))

    return render_template("withdraw.html")


@app.route("/transfer", methods=["GET", "POST"])
@login_required
@role_required("Admin", "Branch Manager", "Teller")
def transfer():
    if request.method == "POST":
        try:
            source_account_id = int(request.form["source_account_id"])
            destination_account_id = int(request.form["destination_account_id"])
            amount = float(request.form["amount"])
            employee_id = int(request.form["employee_id"])
            remarks = request.form.get("remarks", "")

            success, message = call_procedure(
                "sp_transfer_funds",
                [
                    source_account_id,
                    destination_account_id,
                    amount,
                    employee_id,
                    remarks,
                ]
            )

            if success:
                flash("Transfer completed successfully.", "success")
            else:
                flash(f"Transfer failed: {message}", "danger")

        except ValueError:
            flash("Invalid input. Please enter valid numeric values.", "danger")

        return redirect(url_for("transfer"))

    return render_template("transfer.html")


if __name__ == "__main__":
    app.run(debug=True)