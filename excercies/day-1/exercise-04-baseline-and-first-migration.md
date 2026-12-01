# Exercise 04 — Establishing a Reliable Baseline & First PHP 8.x Migration (Module 4)

**Estimated Time:** 55 minutes  
**Legacy DB:** `medcare_legacy_XX` (`traineeXX`)  
**Target DB:** `medcare_php8_XX` (`traineeXX`)  
**Migration Workspace:** `migrated/`

---

## Goal
Reproduce `MED-101` on the legacy PHP 5.6 runtime, observe PHP 8.3 failure behaviour, build a PHPUnit baseline (characterisation + regression tests), and execute your **first AI-assisted migration** into `migrated/` verified against `medcare_php8_XX`.

---

## Tasks

### Task 1: Reproduce Legacy Behaviour & Target Failures
1. **Verify Legacy PHP 5.6 (`http://localhost:8056`)** pointed at your `medcare_legacy_XX` database:
   * Sign in as `admin_sunrise` / `password123`.
   * Open `patients.php?q=Chua` and record how many rows appear and which `tenant_id` values they belong to.
   * Open `patients.php?status=pending` and record what rows appear.
2. **Observe PHP 8.3 Target Failure (`http://localhost:8083` or CLI):**
   ```bash
   docker exec medcare_php83 php /var/www/html/public/patients.php
   ```
   Record the exact error message and line number.

---

### Task 2: Initialize Your `migrated/` Workspace
Copy the legacy source into `migrated/` so `legacy-project/training/` remains untouched as your PHP 5.6 reference:

```powershell
# From e:\training\php_claude
Copy-Item -Recurse -Force ".\legacy-project\training\*" ".\migrated\"
```

Update `migrated/composer.json` for PHP `^8.3` (removing `ext-mysql` and `ext-mcrypt`, adding `ext-pdo`, `ext-pdo_mysql`, and `"phpunit/phpunit": "^11.0"` in `require-dev`) and run `composer install`.

---

### Task 3: Generate Baseline Tests & Fixtures with Claude AI (Before Changing Logic)
Prompt Claude to create two PHPUnit test files in `migrated/tests/`:

> **Prompt:**
> Read `migrated/CLAUDE.md`, `migrated/includes/helpers.php`, `migrated/classes/PatientManager.php`, and `migrated/tickets/MED-101_bug_patient_search_tenant_leak.md`.
> Create:
> 1. `migrated/tests/BaselineInvoiceHelperTest.php` — characterisation tests capturing the current outputs of `calculate_invoice_total()` for sample subtotal, discount, and insurance amounts (`TAX_RATE = 0.09`).
> 2. `migrated/tests/PatientSearchRegressionTest.php` — regression tests connecting via `DB_HOST`, `DB_USER`, `DB_PASS`, `DB_NAME` env vars (`medcare_php8_XX`) to assert all acceptance criteria in `MED-101`:
>    - Searching `"Chua"` for `tenant_id = 1` returns only `MRN-1001` (not `MRN-2001`).
>    - Filtering `status = 'pending'` for `tenant_id = 1` returns only `MRN-1003`.
>    - Filtering `status = ''` and `status = '0'` returns all 4 Sunrise patients.

---

### Task 4: First Controlled PHP 8.3 Migration (`migrated/`)
Prompt Claude to migrate **only** these 3 files in `migrated/` for PHP 8.3 + `medcare_php8_XX`:
1. `migrated/config/db.php` — Replace `mysql_*` with **PDO** (`ERRMODE_EXCEPTION`, `ATTR_EMULATE_PREPARES => false`, `utf8mb4`).
2. `migrated/includes/helpers.php` — Fix all PHP 8.3 fatal/deprecated functions (`get_magic_quotes_gpc()`, `eregi()`, `ereg()`, `split()`, reversed `implode()`, optional-before-required parameter order, `mcrypt_encrypt()` → `openssl_encrypt()`), keeping `calculate_invoice_total()` math unchanged for now.
3. `migrated/classes/PatientManager.php` — Upgrade constructor to `__construct()`, declare properties explicitly, replace `each()` with `foreach`, use **PDO prepared statements**, fix `MED-101` cross-tenant `OR` parentheses and `$status` comparison, and redact `national_id` in logs.

---

### Task 5: Execute Real Tests & Record Actual Results
Run syntax checks and PHPUnit using **your** `traineeXX` credentials and `medcare_php8_XX` database:

```powershell
php -l migrated/config/db.php
php -l migrated/includes/helpers.php
php -l migrated/classes/PatientManager.php

$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "trainee01"
$env:DB_PASS = "Trainee01#Med"
$env:DB_NAME = "medcare_php8_01"
.\migrated\vendor\bin\phpunit --testdox .\migrated\tests
```

Record the exact pass/fail counts and any warnings printed by PHPUnit.

---

## Bonus Challenge (Expert Track)
Run PHP with `error_reporting=E_ALL` on `migrated/public/patients.php` and verify whether any `Undefined array key` warnings remain, then wrap integration tests in a rolled-back PDO transaction in `tearDown()` so test runs never leave dirty rows behind.
