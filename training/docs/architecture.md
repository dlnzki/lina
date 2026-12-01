# MedCare CRM - Legacy Architecture Notes

## Overview
MedCare CRM (`v5.7.2-legacy`) is a multi-tenant clinic management application originally built on **PHP 5.6** and **MySQL 5.7**.
Each clinic is isolated by a `tenant_id` stored in `$_SESSION['tenant_id']` at login.

## Entry Points (`public/`)
- `public/index.php` — Session login/logout and main menu.
- `public/patients.php` — Patient directory, search, and inline patient creation.
- `public/appointments.php` — Appointment listing and scheduling.
- `public/billing.php` — Invoice list, total preview, and payment recording.
- `public/reports.php` — Clinic revenue and doctor utilization report with CSV export.

## Core Layers
- `config/config.php` — Global constants (`TAX_RATE`, DB credentials, `APP_VERSION`).
- `config/db.php` — Procedural `mysql_*` wrapper using a global `$db_conn` resource.
- `includes/auth.php` — Session guard, `md5()` authentication, `current_tenant_id()`.
- `includes/helpers.php` — Input sanitization, regex validation (`ereg`/`eregi`), invoice math, `mcrypt` note encryption, file logging.
- `classes/PatientManager.php` — Patient search, lookup, and creation.
- `classes/BillingManager.php` — Invoice listing and payment recording.

## Critical Compliance & Security Boundaries
1. **Multi-Tenant Isolation**: Every query on `patients`, `appointments`, `invoices`, `payments`, and `audit_logs` MUST scope strictly to the authenticated `tenant_id`.
2. **PCI DSS & PII**: Patient `national_id`, DOB, clinical notes, and payment card details MUST NEVER be logged in plain text or pasted into external AI prompts, embeddings, or chat logs.
3. **Database Integrity**: Payment recording (`payments` insert + `invoices` update) must be atomic.
