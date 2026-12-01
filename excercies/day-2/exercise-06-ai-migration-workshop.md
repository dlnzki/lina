# Exercise 06 — AI-Assisted Migration Workshop (Module 6)

**Estimated Time:** 75 minutes  
**Workspace:** `migrated/` (PHP 8.3 + `medcare_php8_XX` with `traineeXX`)  
**Target Ticket:** `tickets/MED-104_maintenance_reports_export.md`

---

## Goal
Use small, reviewable Claude prompts to migrate `migrated/includes/auth.php` and `migrated/public/reports.php` (`MED-104`) to PHP 8.3, verify behaviour with automated tests and static checks, and design an **AI concurrency scaling strategy**.

---

## Tasks

### Task 1: Create a Feature Branch
```bash
cd e:\training\php_claude\migrated
git checkout -b feat/module6-reports-php83
```

---

### Task 2: Migrate `migrated/includes/auth.php` for PHP 8.3 & `medcare_php8_XX`
Note that `medcare_php8_XX` stores **bcrypt** password hashes (`password_hash(..., PASSWORD_BCRYPT)`) in `users.password_hash`, unlike `medcare_legacy_XX` (MD5).

> **Prompt (Small, Single-Concern Commit):**
> Update `migrated/includes/auth.php` for PHP 8.3 and `medcare_php8_XX`:
> - Replace `mysql_*` calls with PDO prepared statements via `migrated/config/db.php`.
> - Replace `md5($password)` lookup with fetching the active user by `username` and verifying with `password_verify($password, $user['password_hash'])`.
> - Guard `session_start()` with `if (session_status() === PHP_SESSION_NONE)`.
> - Keep all existing function signatures intact for callers.

Run `php -l migrated/includes/auth.php` and verify login works with `admin_sunrise` / `password123`.

---

### Task 3: Migrate `migrated/public/reports.php` (`MED-104`)
Using your checklist from Exercise 05, prompt Claude to apply **only** minimal PHP 8.3 compatibility and bug fixes to `migrated/public/reports.php` (keep HTML/procedural layout intact until Exercise 07):
* Fix undefined `$_GET` keys.
* Migrate SQL query to PDO prepared statements scoped to `tenant_id`.
* Fix all removed PHP 7/8 functions, control-flow warnings, sorting callbacks, and string formatting errors.
* Ensure voided invoices (`status = 'void'`) are excluded from totals and doctor summaries, and verify CSV export works cleanly.

---

### Task 4: Write & Run Regression Tests on PHP 8.3
Create `migrated/tests/ReportsSmokeTest.php` covering:
1. `authenticate_user('admin_sunrise', 'password123')` succeeds against `medcare_php8_XX`.
2. Voided invoices are excluded from `grand_total` and doctor rows.
3. Doctor revenue sorting handles fractional cents (e.g., `$56.68` vs. `$56.20`) accurately in descending order.
4. CSV formatting produces valid `; `-delimited invoice lists without `TypeError`.

Run syntax and test checks:
```powershell
php -l migrated/includes/auth.php
php -l migrated/public/reports.php

$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "trainee01"
$env:DB_PASS = "Trainee01#Med"
$env:DB_NAME = "medcare_php8_01"
.\migrated\vendor\bin\phpunit --testdox .\migrated\tests
```

---

### Task 5: AI Service Scaling Design Worksheet
Imagine MedCare CRM adds an AI clinical-summary endpoint serving 500 clinics concurrently. Document how you would implement each of the 4 controls below in PHP 8.3:

| Scaling Control | Why Needed for MedCare AI | Your Design Choice (Tools / Patterns / Keying) |
| --- | --- | --- |
| **1. Queuing** | | |
| **2. Streaming** | | |
| **3. Timeouts & Fallbacks** | | |
| **4. Tenant-Scoped Caching** | | |

---

## Bonus Challenge (Expert Track)
Install PHPStan (`composer require --dev phpstan/phpstan`) inside `migrated/` and run `.\vendor\bin\phpstan analyse includes classes --level=5`, resolving any type or undefined-symbol errors reported.
