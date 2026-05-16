# Secure Bank Database Management System

## 1. Introduction

The Secure Bank Database Management System is a DBMS-based project designed to manage essential banking operations such as customer management, account management, employee records, transactions, loans, role-based access control, audit logs, and fraud alerts.

The main focus of this project is to demonstrate database design, normalization, constraints, relationships, SQL queries, transaction processing, stored procedures, triggers, views, indexing, and security-related database features.

---

## 2. Objectives

The main objectives of this project are:

1. To design a normalized relational database for a banking system.
2. To manage customers, accounts, branches, employees, and transactions.
3. To implement role-based access control using users, roles, and permissions.
4. To support loan management and loan repayment records.
5. To maintain audit logs for important system activities.
6. To identify suspicious transactions using fraud alert records.
7. To generate useful banking reports using SQL queries and views.
8. To prepare the database for future Python backend integration.

---

## 3. Tools and Technologies

| Tool/Technology | Purpose |
|---|---|
| MySQL | Main relational database management system |
| MySQL Workbench | Writing and executing SQL queries |
| VS Code | Project organization, backend/frontend development, documentation |
| SQL | Database creation, querying, constraints, joins, views, procedures, triggers |
| Python | Future backend development |
| Draw.io | ER diagram design |
| Git/GitHub | Version control and project portfolio |

---

## 4. Database Modules

The database is divided into the following modules:

| Module | Tables |
|---|---|
| Branch and Employee Module | branches, employees |
| Customer Module | customers, customer_contacts, customer_kyc, nominees |
| Authentication and RBAC Module | users, roles, permissions, user_roles, role_permissions, login_attempts |
| Account Module | account_types, accounts, account_status_history |
| Transaction Module | transaction_types, transactions, transaction_reversals, daily_transaction_limits |
| Loan Module | loan_types, loans, loan_payments, loan_guarantors |
| Security and Monitoring Module | fraud_alerts, audit_logs, employee_activity_logs, password_reset_requests |
| Interest and Charges Module | interest_rates, interest_postings, service_charges |

---

## 5. DBMS Concepts Demonstrated

| DBMS Area | How It Is Shown in This Project |
|---|---|
| ER Diagram | Customer, Account, Branch, Employee, Transaction, Loan, Role relationships |
| Normalization | Data is separated into multiple related tables to reduce duplication |
| Constraints | Primary keys, foreign keys, unique constraints, and check constraints |
| Transactions | Fund transfer will use START TRANSACTION, COMMIT, and ROLLBACK |
| Stored Procedures | Future procedures for account creation, deposit, withdrawal, and transfer |
| Triggers | Future triggers for audit logs, fraud alerts, and account status history |
| Views | Future views for customer summary, branch report, and employee dashboard |
| Indexing | Future indexes for account number, customer code, transaction date, and status |
| Security/RBAC | Users, roles, permissions, user_roles, and role_permissions |
| Audit Trail | audit_logs and employee_activity_logs track system activity |

---

## 6. Business Rules

Business rules are documented in `docs/business_rules.md`.

---

## 7. Normalization

Normalization explanation is documented in `docs/normalization.md`.

---

## 8. Table Dictionary

The table dictionary is documented in `docs/table_dictionary.md`.

---

## 9. Sample Data

Sample data was inserted into branches, employees, customers, accounts, transactions, loans, fraud alerts, audit logs, and other supporting tables.

---

## 10. Basic Test Queries

Basic test queries were created to verify customer-account relationships, branch summaries, user-role-permission mapping, transaction reports, loan reports, fraud alerts, and audit logs.


## SQL Views

SQL views were created to simplify reporting and improve data readability. Instead of repeatedly writing complex JOIN queries, views provide reusable virtual tables for customer profiles, account summaries, branch performance, transaction reports, loan summaries, fraud alerts, role-based permissions, account KYC risk, and employee activity.

The views demonstrate important SQL concepts such as JOIN, LEFT JOIN, GROUP BY, COUNT, SUM, AVG, CASE expressions, and data abstraction.

---

## 11. Future Work

The next phases of the project will include:

1. SQL views.
2. Stored procedures.
3. Triggers.
4. Indexing.
5. Python backend connection.
6. Simple dashboard.
7. Advanced fraud detection.
8. Docker/cloud deployment.

---

## 12. Conclusion

The Phase 1 database foundation successfully establishes a structured and normalized banking database. It includes core banking entities, relationships, constraints, sample data, and test queries. This foundation prepares the project for advanced SQL features such as stored procedures, triggers, views, indexing, and secure backend integration.