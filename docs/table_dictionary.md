# Table Dictionary

## Project Name

Secure Bank Database Management System

## Purpose

This table dictionary describes the main tables, columns, data types, keys, and purposes used in the database.

---

# 1. branches

Stores bank branch information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| branch_id | INT | PK | Unique branch ID |
| branch_name | VARCHAR(100) |  | Name of the branch |
| branch_code | VARCHAR(20) | UNIQUE | Unique branch code |
| address | VARCHAR(255) |  | Branch address |
| city | VARCHAR(100) |  | City of the branch |
| phone | VARCHAR(20) |  | Branch phone number |
| created_at | DATETIME |  | Record creation timestamp |

---

# 2. customers

Stores main customer profile information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| customer_id | INT | PK | Unique customer ID |
| branch_id | INT | FK | References branches(branch_id) |
| customer_code | VARCHAR(30) | UNIQUE | Unique customer code |
| full_name | VARCHAR(100) |  | Customer full name |
| date_of_birth | DATE |  | Customer date of birth |
| gender | VARCHAR(20) |  | MALE, FEMALE, or OTHER |
| occupation | VARCHAR(100) |  | Customer occupation |
| customer_status | VARCHAR(20) |  | ACTIVE, INACTIVE, or BLOCKED |
| created_at | DATETIME |  | Record creation timestamp |

---

# 3. customer_contacts

Stores customer contact information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| contact_id | INT | PK | Unique contact ID |
| customer_id | INT | FK | References customers(customer_id) |
| phone | VARCHAR(20) |  | Customer phone number |
| email | VARCHAR(100) |  | Customer email |
| present_address | VARCHAR(255) |  | Current address |
| permanent_address | VARCHAR(255) |  | Permanent address |

---

# 4. customer_kyc

Stores customer KYC verification details.

| Column | Data Type | Key | Description |
|---|---|---|---|
| kyc_id | INT | PK | Unique KYC ID |
| customer_id | INT | FK, UNIQUE | References customers(customer_id) |
| nid_number | VARCHAR(30) | UNIQUE | National ID number |
| passport_number | VARCHAR(30) | UNIQUE | Passport number |
| tin_number | VARCHAR(30) | UNIQUE | Tax identification number |
| kyc_status | VARCHAR(20) |  | PENDING, VERIFIED, or REJECTED |
| verified_by | INT | FK | References employees(employee_id) |
| verified_at | DATETIME |  | KYC verification time |

---

# 5. nominees

Stores customer nominee information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| nominee_id | INT | PK | Unique nominee ID |
| customer_id | INT | FK | References customers(customer_id) |
| nominee_name | VARCHAR(100) |  | Nominee full name |
| relationship | VARCHAR(50) |  | Relationship with customer |
| phone | VARCHAR(20) |  | Nominee phone number |
| nid_number | VARCHAR(30) |  | Nominee NID |
| percentage_share | DECIMAL(5,2) |  | Share percentage from 0 to 100 |

---

# 6. account_types

Stores account category information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| account_type_id | INT | PK | Unique account type ID |
| type_name | VARCHAR(50) | UNIQUE | Savings, Current, Student, etc. |
| minimum_balance | DECIMAL(15,2) |  | Required minimum balance |
| interest_rate | DECIMAL(5,2) |  | Basic interest rate |
| description | VARCHAR(255) |  | Account type description |

---

# 7. accounts

Stores customer bank accounts.

| Column | Data Type | Key | Description |
|---|---|---|---|
| account_id | INT | PK | Unique account ID |
| customer_id | INT | FK | References customers(customer_id) |
| branch_id | INT | FK | References branches(branch_id) |
| account_type_id | INT | FK | References account_types(account_type_id) |
| account_number | VARCHAR(30) | UNIQUE | Unique bank account number |
| balance | DECIMAL(15,2) |  | Current account balance |
| account_status | VARCHAR(20) |  | ACTIVE, FROZEN, CLOSED, or DORMANT |
| opened_at | DATETIME |  | Account opening timestamp |
| closed_at | DATETIME |  | Account closing timestamp |

---

# 8. transaction_types

Stores transaction categories.

| Column | Data Type | Key | Description |
|---|---|---|---|
| transaction_type_id | INT | PK | Unique transaction type ID |
| type_name | VARCHAR(50) | UNIQUE | DEPOSIT, WITHDRAWAL, TRANSFER, etc. |
| description | VARCHAR(255) |  | Transaction type description |

---

# 9. transactions

Stores banking transaction records.

| Column | Data Type | Key | Description |
|---|---|---|---|
| transaction_id | INT | PK | Unique transaction ID |
| transaction_reference | VARCHAR(50) | UNIQUE | Public transaction reference |
| transaction_type_id | INT | FK | References transaction_types(transaction_type_id) |
| source_account_id | INT | FK | Account where money comes from |
| destination_account_id | INT | FK | Account where money goes |
| amount | DECIMAL(15,2) |  | Transaction amount |
| transaction_status | VARCHAR(20) |  | PENDING, SUCCESS, FAILED, or REVERSED |
| processed_by | INT | FK | References employees(employee_id) |
| transaction_date | DATETIME |  | Transaction date and time |
| remarks | VARCHAR(255) |  | Transaction note |

---

# 10. users

Stores system login users.

| Column | Data Type | Key | Description |
|---|---|---|---|
| user_id | INT | PK | Unique user ID |
| username | VARCHAR(50) | UNIQUE | Login username |
| password_hash | VARCHAR(255) |  | Hashed password |
| user_status | VARCHAR(20) |  | ACTIVE, LOCKED, or DISABLED |
| created_at | DATETIME |  | User creation timestamp |

---

# 11. roles

Stores system roles.

| Column | Data Type | Key | Description |
|---|---|---|---|
| role_id | INT | PK | Unique role ID |
| role_name | VARCHAR(50) | UNIQUE | Admin, Teller, Manager, etc. |
| description | VARCHAR(255) |  | Role description |
| created_at | DATETIME |  | Record creation timestamp |

---

# 12. permissions

Stores allowed system actions.

| Column | Data Type | Key | Description |
|---|---|---|---|
| permission_id | INT | PK | Unique permission ID |
| permission_name | VARCHAR(100) | UNIQUE | CREATE_CUSTOMER, PROCESS_TRANSACTION, etc. |
| description | VARCHAR(255) |  | Permission description |

---

# 13. user_roles

Connects users with roles.

| Column | Data Type | Key | Description |
|---|---|---|---|
| user_role_id | INT | PK | Unique user-role ID |
| user_id | INT | FK | References users(user_id) |
| role_id | INT | FK | References roles(role_id) |
| assigned_at | DATETIME |  | Role assignment timestamp |

---

# 14. role_permissions

Connects roles with permissions.

| Column | Data Type | Key | Description |
|---|---|---|---|
| role_permission_id | INT | PK | Unique role-permission ID |
| role_id | INT | FK | References roles(role_id) |
| permission_id | INT | FK | References permissions(permission_id) |

---

# 15. employees

Stores bank employee information.

| Column | Data Type | Key | Description |
|---|---|---|---|
| employee_id | INT | PK | Unique employee ID |
| branch_id | INT | FK | References branches(branch_id) |
| user_id | INT | FK, UNIQUE | References users(user_id) |
| employee_name | VARCHAR(100) |  | Employee full name |
| email | VARCHAR(100) | UNIQUE | Employee email |
| phone | VARCHAR(20) |  | Employee phone |
| designation | VARCHAR(100) |  | Job designation |
| hire_date | DATE |  | Employee hire date |
| employee_status | VARCHAR(20) |  | ACTIVE, INACTIVE, or SUSPENDED |
| created_at | DATETIME |  | Record creation timestamp |

---

# 16. loans

Stores customer loan records.

| Column | Data Type | Key | Description |
|---|---|---|---|
| loan_id | INT | PK | Unique loan ID |
| customer_id | INT | FK | References customers(customer_id) |
| loan_type_id | INT | FK | References loan_types(loan_type_id) |
| approved_by | INT | FK | References employees(employee_id) |
| principal_amount | DECIMAL(15,2) |  | Original loan amount |
| interest_rate | DECIMAL(5,2) |  | Applied loan interest rate |
| duration_months | INT |  | Loan duration in months |
| outstanding_amount | DECIMAL(15,2) |  | Remaining payable amount |
| loan_status | VARCHAR(20) |  | APPLIED, APPROVED, ACTIVE, etc. |
| applied_at | DATETIME |  | Loan application time |
| approved_at | DATETIME |  | Loan approval time |

---

# 17. fraud_alerts

Stores suspicious activity alerts.

| Column | Data Type | Key | Description |
|---|---|---|---|
| fraud_alert_id | INT | PK | Unique fraud alert ID |
| transaction_id | INT | FK | References transactions(transaction_id) |
| account_id | INT | FK | References accounts(account_id) |
| alert_type | VARCHAR(100) |  | Type of fraud alert |
| alert_message | VARCHAR(255) |  | Alert description |
| risk_level | VARCHAR(20) |  | LOW, MEDIUM, or HIGH |
| alert_status | VARCHAR(20) |  | OPEN, UNDER_REVIEW, RESOLVED, DISMISSED |
| created_at | DATETIME |  | Alert creation time |
| resolved_by | INT | FK | References employees(employee_id) |
| resolved_at | DATETIME |  | Alert resolution time |

---

# 18. audit_logs

Stores important system actions.

| Column | Data Type | Key | Description |
|---|---|---|---|
| audit_log_id | INT | PK | Unique audit log ID |
| user_id | INT | FK | References users(user_id) |
| employee_id | INT | FK | References employees(employee_id) |
| action_type | VARCHAR(50) |  | Type of action |
| table_name | VARCHAR(100) |  | Table affected |
| record_id | INT |  | Affected record ID |
| old_value | TEXT |  | Previous value |
| new_value | TEXT |  | New value |
| action_time | DATETIME |  | Action timestamp |
| ip_address | VARCHAR(50) |  | IP address |

---

# Remaining Tables

The remaining tables are used for advanced features:

| Table | Purpose |
|---|---|
| account_status_history | Tracks account status changes |
| loan_types | Stores loan categories |
| loan_payments | Stores loan repayment records |
| login_attempts | Tracks login attempts |
| transaction_reversals | Stores transaction reversal records |
| daily_transaction_limits | Stores daily transaction limits |
| interest_rates | Stores interest rate history |
| interest_postings | Stores posted interest records |
| service_charges | Stores banking service charges |
| employee_activity_logs | Stores employee activity records |
| password_reset_requests | Stores password reset request records |
| loan_guarantors | Stores loan guarantor information |