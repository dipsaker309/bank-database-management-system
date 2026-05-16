# Normalization Explanation

## Project Name

Secure Bank Database Management System

## Purpose of Normalization

Normalization is used in this database to reduce duplicate data, improve data consistency, and make the database easier to maintain.

The database is divided into separate related tables instead of storing all information in one large table.

---

# First Normal Form

A table is in First Normal Form when:

1. Each column contains atomic values.
2. There are no repeating groups.
3. Each row is uniquely identifiable.

## Example from this project

Customer contact information is stored separately in the `customer_contacts` table.

Instead of storing data like this:

| customer_id | full_name | phone1 | phone2 | email1 | email2 |
|---|---|---|---|---|---|

The design uses:

| Table | Purpose |
|---|---|
| customers | Stores main customer details |
| customer_contacts | Stores customer phone, email, and address |

This keeps the data atomic and avoids repeating columns.

---

# Second Normal Form

A table is in Second Normal Form when:

1. It is already in First Normal Form.
2. Every non-key column depends on the whole primary key.

## Example from this project

The many-to-many relationship between users and roles is separated using `user_roles`.

Instead of storing roles directly like this:

| user_id | username | role1 | role2 |
|---|---|---|---|

The design uses:

| Table | Purpose |
|---|---|
| users | Stores user login information |
| roles | Stores role names |
| user_roles | Connects users and roles |

This allows one user to have many roles and one role to belong to many users.

---

# Third Normal Form

A table is in Third Normal Form when:

1. It is already in Second Normal Form.
2. Non-key columns do not depend on other non-key columns.

## Example from this project

Account type information is stored in `account_types`, not repeatedly inside `accounts`.

Instead of storing:

| account_number | account_type | minimum_balance | interest_rate |
|---|---|---|---|

The design uses:

| Table | Purpose |
|---|---|
| account_types | Stores account type, minimum balance, and interest rate |
| accounts | Stores account information and references account_type_id |

This prevents duplicate account type information.

---

# Normalized Table Examples

## Customer module

| Table | Reason |
|---|---|
| customers | Stores main customer details |
| customer_contacts | Separates contact details |
| customer_kyc | Separates identity verification details |
| nominees | Separates nominee information |

## Account module

| Table | Reason |
|---|---|
| account_types | Stores reusable account type definitions |
| accounts | Stores individual customer accounts |
| account_status_history | Tracks status changes separately |

## Transaction module

| Table | Reason |
|---|---|
| transaction_types | Stores reusable transaction categories |
| transactions | Stores actual transaction records |
| transaction_reversals | Stores reversal information separately |

## RBAC module

| Table | Reason |
|---|---|
| users | Stores login accounts |
| roles | Stores system roles |
| permissions | Stores system permissions |
| user_roles | Resolves many-to-many relationship between users and roles |
| role_permissions | Resolves many-to-many relationship between roles and permissions |

## Loan module

| Table | Reason |
|---|---|
| loan_types | Stores reusable loan categories |
| loans | Stores customer loan records |
| loan_payments | Stores repayment records |
| loan_guarantors | Stores guarantor records |

---

# Benefits of Normalization in This Project

1. Reduces duplicate data.
2. Improves data consistency.
3. Makes updates easier.
4. Prevents data anomalies.
5. Improves data integrity through foreign keys.
6. Makes reporting more organized.
7. Supports future expansion such as fraud detection, interest posting, and backend integration.

---

# Example of Avoided Redundancy

Without normalization, every account row might store:

```text
Savings, minimum balance 500, interest rate 4%
Savings, minimum balance 500, interest rate 4%
Savings, minimum balance 500, interest rate 4%