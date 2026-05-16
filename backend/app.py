from db import test_connection
from utils import pause

from reports import (
    show_customer_account_summary,
    show_branch_performance,
    show_transaction_report,
    show_fraud_alerts,
    show_loan_summary,
    show_rbac_report,
    show_account_kyc_risk_report
)

from transactions import (
    deposit_money,
    withdraw_money,
    transfer_funds,
    reverse_transaction
)

from customers import create_customer
from accounts import create_account
from loans import approve_loan


def show_menu():
    print("\n======================================")
    print(" Secure Bank Database Management System")
    print("======================================")
    print("1. Test database connection")
    print("2. View customer account summary")
    print("3. View branch performance")
    print("4. View transaction report")
    print("5. View fraud alerts")
    print("6. View loan summary")
    print("7. View RBAC report")
    print("8. View account KYC risk report")
    print("9. Create customer")
    print("10. Create account")
    print("11. Deposit money")
    print("12. Withdraw money")
    print("13. Transfer funds")
    print("14. Approve loan")
    print("15. Reverse transaction")
    print("0. Exit")


def main():
    while True:
        show_menu()

        choice = input("\nEnter your choice: ")

        if choice == "1":
            test_connection()

        elif choice == "2":
            show_customer_account_summary()

        elif choice == "3":
            show_branch_performance()

        elif choice == "4":
            show_transaction_report()

        elif choice == "5":
            show_fraud_alerts()

        elif choice == "6":
            show_loan_summary()

        elif choice == "7":
            show_rbac_report()

        elif choice == "8":
            show_account_kyc_risk_report()

        elif choice == "9":
            create_customer()

        elif choice == "10":
            create_account()

        elif choice == "11":
            deposit_money()

        elif choice == "12":
            withdraw_money()

        elif choice == "13":
            transfer_funds()

        elif choice == "14":
            approve_loan()

        elif choice == "15":
            reverse_transaction()

        elif choice == "0":
            print("Exiting system.")
            break

        else:
            print("Invalid choice. Please try again.")

        pause()


if __name__ == "__main__":
    main()