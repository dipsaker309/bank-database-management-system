# Secure Bank Database Management System

## Project Overview

Secure Bank Database Management System is a DBMS final project designed to manage customers, bank accounts, branches, employees, transactions, loans, role-based access control, audit logs, fraud alerts, and advanced banking operations.

The project focuses on relational database design, SQL implementation, stored procedures, triggers, views, indexing, reporting, and Python backend integration.

## Main Features

- Customer management
- Account management
- Deposit, withdrawal, and fund transfer
- SQL transaction control with COMMIT and ROLLBACK
- Role-based access control
- Loan management
- Fraud alert system
- Audit logging
- Account freeze/unfreeze tracking
- Daily transaction limits
- Interest and service charge modules
- Advanced SQL reports
- Python CLI backend

## Tech Stack

| Layer | Technology |
|---|---|
| Database | MySQL |
| SQL Client | MySQL Workbench |
| Backend | Python |
| Editor | VS Code |
| Documentation | Markdown |
| Version Control | Git/GitHub |

## Database Modules

| Module | Tables |
|---|---|
| Customer Module | customers, customer_contacts, customer_kyc, nominees |
| Branch & Employee Module | branches, employees |
| Authentication & RBAC | users, roles, permissions, user_roles, role_permissions |
| Account Module | account_types, accounts, account_status_history |
| Transaction Module | transaction_types, transactions, transaction_reversals, daily_transaction_limits |
| Loan Module | loan_types, loans, loan_payments, loan_guarantors |
| Security & Audit Module | fraud_alerts, audit_logs, login_attempts, employee_activity_logs, password_reset_requests |
| Interest & Charges Module | interest_rates, interest_postings, service_charges |

## DBMS Concepts Demonstrated

| DBMS Concept | Implementation |
|---|---|
| ER Diagram | Core, loan/security, and advanced control diagrams |
| Normalization | Separate tables for customers, contacts, KYC, account types, transaction types, roles, and permissions |
| Constraints | Primary keys, foreign keys, unique constraints, check constraints |
| Transactions | Fund transfer with START TRANSACTION, COMMIT, and ROLLBACK |
| Stored Procedures | Deposit, withdrawal, transfer, create customer, create account, approve loan, reverse transaction |
| Triggers | Fraud alert, audit log, account status history, pending KYC alert |
| Views | Customer summary, branch performance, transaction report, loan summary, fraud report |
| Indexing | Indexes on transaction date, account status, loan status, fraud risk, login attempts |
| RBAC | Users, roles, permissions, user_roles, role_permissions |
| Audit Trail | audit_logs and employee_activity_logs |

## SQL Execution Order

Run these files in MySQL Workbench:

```sql
01_create_database.sql
02_create_tables.sql
03_insert_sample_data.sql
05_views.sql
06_stored_procedures.sql
07_triggers.sql
08_indexes.sql
09_advanced_reports.sql
10_demo_script.sql