# Ticket MED-105 (Capstone): Modernise Patient Search & Billing Revenue Reporting for PHP 8.3

- **Type**: Capstone Feature & Migration Challenge (90 Minutes — Module 11)
- **Sponsor**: Product & Engineering Leads
- **Scope**: Patient Search (`public/patients.php`, `classes/PatientManager.php`) + Billing Revenue Reporting (`public/reports.php`, `classes/BillingManager.php`)

## Scenario
Clinic administrators need a unified, PHP 8.3–ready **Patient Search & Clinic Revenue Reporting** workflow that:
1. Fixes the cross-tenant isolation leak and `status='pending'` bug from `MED-101`.
2. Migrates database access for the selected module from `mysql_*` to **PDO** with prepared statements and explicit `tenant_id` scoping.
3. Extracts reporting/search business logic out of the monolithic PHP page into a namespaced, testable PHP 8.3 service class (`src/Service/...`) with strict types.
4. Resolves all PHP 8.3 incompatibilities (`each()`, `create_function()`, PHP 4 constructors, reversed `implode()`, `switch`/`continue`, dynamic properties, undefined array keys).
5. Ensures PII (`national_id`) and card numbers are never written to `logs/app.log`.

## Required Capstone Deliverables
1. Structured ticket analysis & clarification questions (using the 8-part AI Ticket Analysis Framework).
2. Code & dependency map for the touched files.
3. Proposed implementation plan & rationale (separating compatibility fixes from structural refactoring).
4. Focused PHP 8.3 migration / refactoring diff.
5. Automated PHPUnit tests with **actual CLI execution output**.
6. Pull-request summary including limitations, security/PCI checks, and review notes.
7. Deployment & rollback considerations for staging/production rollout.
