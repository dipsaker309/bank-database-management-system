# Business Rules

## Project Name

Secure Bank Database Management System

## Purpose

This database system is designed to manage customers, bank accounts, employees, transactions, loans, role-based access control, audit logs, and fraud alerts in a structured and secure way.

---

## Customer Rules

1. Each customer must belong to one branch.
2. Each customer must have a unique customer code.
3. A customer can have one or more contact records.
4. A customer can have one KYC record.
5. A customer can have one or more nominees.
6. A customer status can be ACTIVE, INACTIVE, or BLOCKED.
7. Customers with pending KYC can exist in the system, but high-risk operations should be restricted in later phases.
8. A customer can own multiple bank accounts.

---

## Branch Rules

1. Each branch must have a unique branch code.
2. One branch can have many customers.
3. One branch can have many employees.
4. One branch can have many accounts.
5. Branch-wise reports should show customers, employees, accounts, and total balance.

---

## Employee and User Rules

1. Each employee must belong to one branch.
2. An employee may have one system user account.
3. Each system user must have a unique username.
4. Passwords should be stored as hashes, not plain text.
5. User status can be ACTIVE, LOCKED, or DISABLED.
6. Employee status can be ACTIVE, INACTIVE, or SUSPENDED.
7. Employee activities should be recorded for monitoring and accountability.

---

## Role-Based Access Control Rules

1. A user can have one or more roles.
2. A role can have one or more permissions.
3. A user receives permissions through assigned roles.
4. Admin users can manage the full system.
5. Branch managers can approve loans, view reports, reverse transactions, and freeze accounts.
6. Tellers can create customers, create accounts, and process basic transactions.
7. Loan officers can manage loan-related records.
8. Auditors can view reports and audit logs.
9. Customer support users can view and update limited customer information.

---

## Account Rules

1. Each account must belong to one customer.
2. Each account must belong to one branch.
3. Each account must have one account type.
4. Each account must have a unique account number.
5. Account balance cannot be negative.
6. Account status can be ACTIVE, FROZEN, CLOSED, or DORMANT.
7. Frozen accounts should not be allowed to perform transactions in later stored procedures.
8. Closed accounts should not be used for new transactions.
9. Account status changes should be recorded in account_status_history.

---

## Account Type Rules

1. Each account type must have a unique type name.
2. Each account type may have a minimum balance requirement.
3. Each account type may have an interest rate.
4. Account types include Savings, Current, Student, Salary, Fixed Deposit, and Loan Account.

---

## Transaction Rules

1. Every transaction must have a unique transaction reference.
2. Every transaction must have a transaction type.
3. Transaction amount must be greater than zero.
4. Transaction status can be PENDING, SUCCESS, FAILED, or REVERSED.
5. Deposit transactions should have a destination account.
6. Withdrawal transactions should have a source account.
7. Transfer transactions should have both source and destination accounts.
8. A successful transfer should deduct money from the source account and add money to the destination account.
9. If any part of a transfer fails, the whole transaction should be rolled back.
10. Financial transactions should not be deleted; incorrect transactions should be reversed.

---

## Loan Rules

1. Each loan must belong to one customer.
2. Each loan must have one loan type.
3. Loan principal amount must be greater than zero.
4. Loan duration must be greater than zero.
5. Loan outstanding amount cannot be negative.
6. Loan status can be APPLIED, UNDER_REVIEW, APPROVED, REJECTED, ACTIVE, CLOSED, or DEFAULTED.
7. A loan can have multiple repayment records.
8. A loan can have one or more guarantors.
9. A guarantor may be an existing customer or an external person.

---

## Fraud Alert Rules

1. Fraud alerts should be generated for suspicious activities.
2. High-value transactions should be marked for review.
3. Accounts with pending KYC may be flagged.
4. Fraud risk level can be LOW, MEDIUM, or HIGH.
5. Fraud alert status can be OPEN, UNDER_REVIEW, RESOLVED, or DISMISSED.
6. Fraud alerts should be linked to related transactions or accounts when possible.

---

## Audit Rules

1. Important system actions should be recorded in audit_logs.
2. Audit logs should track the user, employee, action type, table name, record ID, old value, new value, time, and IP address.
3. Audit logs help identify who performed an action and when.
4. Audit logs should not be deleted during normal operation.

---

## Login and Security Rules

1. Every login attempt should be recorded.
2. Failed login attempts should be monitored.
3. Repeated failed login attempts may lead to account locking in later backend implementation.
4. Password reset tokens should be stored as hashes, not plain text.
5. Password reset requests should have expiry times.

---

## Interest and Service Charge Rules

1. Interest rates may change over time.
2. Interest postings should record the period, average balance, rate, and interest amount.
3. Service charges can be one-time, daily, monthly, or yearly.
4. Service charge deduction should be stored as a transaction.

---

## Daily Transaction Limit Rules

1. Different account types can have different daily transaction limits.
2. Daily limits may be based on transaction count or transaction amount.
3. Daily limits should be checked before withdrawal or transfer operations.
4. Limit records should have effective dates.