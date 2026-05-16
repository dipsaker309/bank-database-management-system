-- =========================================================
-- DANGER ZONE
-- This script permanently removes the bank_db database.
-- Use only during development/testing.
-- Do not run this after final project data is prepared.
-- =========================================================

-- =========================================================
-- Project: Secure Bank Database Management System
-- File: 99_drop_reset.sql
-- Purpose: Drop/reset the full project database during development
-- DBMS: MySQL
-- WARNING: This script deletes the entire bank_db database.
-- =========================================================

DROP DATABASE IF EXISTS bank_db;

SELECT 'bank_db database has been dropped successfully' AS message;