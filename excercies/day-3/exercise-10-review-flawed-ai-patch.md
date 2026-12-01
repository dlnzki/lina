# Exercise 10 — Testing and Reviewing AI-Generated Changes (Module 10)

**Estimated Time:** 75 minutes  
**Review Artifact:** `legacy-project/training/patches/flawed_ai_patch_MED-101.diff`  
**Target Workspace:** `migrated/`

---

## Goal
Critically review a real-looking **AI-generated patch** (`patches/flawed_ai_patch_MED-101.diff`) **before** trusting it, hunt down every planted bug, hallucination, and security regression, generate acceptance tests, and verify your clean fix using CI quality gates.

---

## Tasks

### Task 1: Blind Code Review of `patches/flawed_ai_patch_MED-101.diff`
Open `legacy-project/training/patches/flawed_ai_patch_MED-101.diff` alongside:
* `legacy-project/training/classes/PatientManager.php`
* `legacy-project/training/database/schema_legacy_tables.sql`
* `legacy-project/training/tickets/MED-101_bug_patient_search_tenant_leak.md`

**Challenge:** There are **multiple deliberate defects** hidden inside this AI-generated diff (spanning schema correctness, security/data isolation, SQL injection, missing acceptance criteria, unintended behaviour changes, and incomplete PHP 8.3 compatibility).  
**Do NOT apply the diff blindly.** Inspect every `+` and `-` line and fill out the findings table below *before* asking Claude for a second opinion:

| Diff Line(s) | Defect Category (Hallucination / Security / Logic / PHP 8.3) | What Is Wrong? | What Would Break in Production? |
| --- | --- | --- | --- |
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |

---

### Task 2: Use Claude as a Second-Opinion Reviewer (Optional Cross-Check)
After completing your own table, prompt Claude:
> Review `legacy-project/training/patches/flawed_ai_patch_MED-101.diff` against `database/schema_legacy_tables.sql`, `classes/PatientManager.php`, and `tickets/MED-101_bug_patient_search_tenant_leak.md`. List every hallucinated symbol, security flaw, unintended behaviour change, and remaining PHP 8.3 incompatibility.

Did you catch anything Claude missed, or vice versa?

---

### Task 3: Generate Acceptance Tests & Verify Your Clean Fix in `migrated/`
Create `migrated/tests/Integration/Med101AcceptanceTest.php` derived strictly from `MED-101` acceptance criteria:
1. Searching `"Chua"` as `tenant_id = 1` returns **only** `MRN-1001` (never `MRN-2001`).
2. Filtering `status = 'pending'` as `tenant_id = 1` returns **only** `MRN-1003`.
3. Filtering `status = '0'` or `''` returns all 4 Sunrise patients sorted alphabetically (`last_name ASC, first_name ASC`).
4. Passing a SQL injection string such as `"' OR '1'='1"` returns 0 rows without error.

Ensure your `migrated/src/Repository/PdoPatientRepository.php` and `migrated/src/Service/PatientSearchService.php` pass all tests.

---

### Task 4: Run Automated CI Quality Gates
Install PHPStan (if not already installed) and run all 4 gates in `migrated/`:

```powershell
cd e:\training\php_claude\migrated
composer require --dev phpstan/phpstan
composer validate --strict
composer audit

Get-ChildItem -Recurse -Filter *.php src,public,tests | ForEach-Object { php -l $_.FullName }
.\vendor\bin\phpstan analyse src --level=6

$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "trainee01"
$env:DB_PASS = "Trainee01#Med"
$env:DB_NAME = "medcare_php8_01"
.\vendor\bin\phpunit --testdox tests
```

---

### Task 5: AI Evaluation & Audit Scorecard
Define a 4-metric **AI Quality Scorecard** you would use to compare two models or prompts before trusting them on production tickets (Hallucination Rate, Security Preservation, Acceptance Test Pass Rate, Scope Discipline).

---

## Bonus Challenge (Expert Track)
Create `.github/workflows/ci.yml` inside `migrated/` that automatically runs `php -l`, `composer validate --strict`, `phpstan analyse src --level=6`, and `phpunit` against a MariaDB/MySQL service container on every pull request.
