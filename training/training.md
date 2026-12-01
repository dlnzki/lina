# MedCare CRM — PHP 5.x to PHP 8.x Migration & Modernisation with Claude AI

## Step-by-Step 3-Day Practical Training Guide

> **Course Alignment**: Designed directly around the *PHP 8 Migration and Software Modernisation with Claude AI (3-Day Course Outline)*.  
> **Legacy Application**: **MedCare CRM** (`v5.7.2-legacy`) — Multi-tenant Medical Clinic CRM built on **PHP 5.6** and **MySQL 5.7**.  
> **Target Runtime**: **PHP 8.3** (supported PHP 8.x branch) with **PDO** and **PHPUnit**.  
> **Data Safety**: All patients, national IDs, emails, and card references in `database/seed.sql` and `logs/app.log` are **100% synthetic/anonymised**.

---

## 0. Pre-Course Setup & Version Clarification

### Important Version Clarification
- **PHP never had a 5.7 release.** The final PHP 5 branch was **PHP 5.6** (EOL), followed by PHP 7.0.
- In this project, `config/config.php` defines `APP_VERSION = '5.7.2-legacy'` (the **product** version) and `docker-compose.yml` uses **MySQL 5.7** — demonstrating why **Module 1** always starts by verifying the exact **PHP CLI/web version**, **database version**, and **product version**.
- If your production roadmap also includes **MySQL 5.7 → MySQL 8.0**, track it as a **separate database workstream** (note the legacy `utf8`, `MyISAM` on `audit_logs`, and `'0000-00-00'` default date in `database/schema.sql`).

### Repository Map (`legacy-project/training/`)
| Path | Purpose |
| --- | --- |
| `config/config.php` | App constants (`TAX_RATE`, `APP_VERSION`), legacy `error_reporting` |
| `config/db.php` | Obsolete `mysql_*` database wrapper (removed in PHP 7.0) |
| `includes/auth.php` | Session auth, legacy `md5()` passwords, `current_tenant_id()` |
| `includes/helpers.php` | `ereg()`, `eregi()`, `split()`, reversed `implode()`, `get_magic_quotes_gpc()`, `mcrypt_encrypt()`, `calculate_invoice_total()`, raw `log_crm_event()` |
| `classes/PatientManager.php` | PHP 4 constructor, `each()`, dynamic property, **MED-101** cross-tenant leak & loose comparison (`$status != 0`) |
| `classes/BillingManager.php` | PHP 4 constructor, `create_function()`, `count(null)`, **MED-103** missing DB transaction & PCI log hazard |
| `public/index.php` | Login & dashboard entry point |
| `public/patients.php` | Monolithic patient search & inline creation page (Module 2, 3, 4, 7) |
| `public/appointments.php` | Appointment scheduling & list (Module 3 — `MED-102`) |
| `public/billing.php` | Invoice list, preview & payment recording (Module 4, 8 — `MED-103`) |
| `public/reports.php` | Clinic revenue & doctor utilization report + CSV export (Module 5, 6, 9, 11) |
| `database/schema.sql` & `seed.sql` | Single-DB MySQL 5.7 schema & synthetic multi-tenant data (2 clinics) |
| `database/provision_20_trainees.ps1` / `.sh` | Docker script creating 20 non-root users (`trainee01`..`20`), 20 legacy DBs (`medcare_legacy_01`..`20`), and 20 PHP 8.x DBs (`medcare_php8_01`..`20`) |
| `database/schema_legacy_tables.sql` & `seed_tables.sql` | Legacy PHP 5.6 compatible schema & MD5 seed data for the 20 legacy DBs |
| `database/schema_php8_tables.sql` & `seed_php8_tables.sql` | PHP 8.x / MariaDB 12 strict-mode schema (`utf8mb4`, `InnoDB`, `NULL` DOB, `bcrypt` hashes) for the 20 migration DBs |
| `logs/app.log` & `php_errors.log` | Sample production & staging PHP 8.3 smoke-test logs |
| `tickets/MED-101..105.md` | 5 sanitised maintenance, bug, change request & capstone tickets |
| `patches/flawed_ai_patch_MED-101.diff` | Deliberately flawed AI-generated patch for Module 10 review |
| `docs/architecture.md` & `coding-standards.md` | Reference docs to supply to Claude |
| `docker-compose.yml` & `docker/` | Isolated PHP 5.6 (`:8056`), PHP 8.3 (`:8083`), and MySQL 5.7 (`:3307`) |

### Multi-Trainee Provisioning on Existing MariaDB 12.x Docker Container (20 Users, 40 DBs)
To isolate 20 trainees without sharing `root`, run the provisioning script against your running MariaDB container:
```powershell
cd e:\training\php_claude\legacy-project\training
.\database\provision_20_trainees.ps1 -Container 1088629632fe -RootPassword 'wordpressR0ck$'
```
This creates:
- **20 non-root users**: `trainee01` .. `trainee20` (password `Trainee01#Med` .. `Trainee20#Med`, using `mysql_native_password` so PHP 5.6 `mysql_connect()` works against MariaDB 12.0.2).
- **20 Legacy DBs**: `medcare_legacy_01` .. `medcare_legacy_20` (compatible with the current PHP 5.6 code: `utf8`, `MyISAM` on `audit_logs`, `'0000-00-00'` default DOB, MD5 user passwords).
- **20 PHP 8.x Migration DBs**: `medcare_php8_01` .. `medcare_php8_20` (strict-mode compatible for Day 2/3 migration: `utf8mb4`, `InnoDB` everywhere, `dob DATE DEFAULT NULL`, `bcrypt` user passwords).
- **Credentials Export**: `database/trainees_credentials.csv`.
- **PHP 5.6 Handshake Note**: `provision_20_users_and_dbs.sql` sets `GLOBAL collation_server = 'utf8mb4_general_ci'` (ID 45) so PHP 5.6 `mysqlnd` does not reject MariaDB 12's default `utf8mb4_uca1400_ai_ci` collation ID. Point each trainee's app via `DB_HOST`, `DB_USER`, `DB_PASS`, `DB_NAME`.

### Booting the Isolated Environments (Optional Docker Lab)
```bash
cd e:\training\php_claude\legacy-project\training
docker compose up -d --build
```
- **Legacy PHP 5.6 App**: `http://localhost:8056`
- **Target PHP 8.3 App**: `http://localhost:8083`
- **MySQL 5.7**: `127.0.0.1:3307` (`root` / `root`, database `medcare_crm`)
- **Demo Logins** (password: `password123`):
  - Tenant 1 (*Sunrise Family Clinic*): `admin_sunrise`, `dr_lim`, `rec_maya`
  - Tenant 2 (*Harborview Medical Centre*): `admin_harbor`, `dr_patel`

---

# DAY 1 — Legacy Products and Claude Fundamentals

## Module 1: Product Discovery and Migration Readiness (9:00–10:30 am)

### Objectives
- Verify PHP, MySQL, extension, and dependency versions.
- Map entry points, workflows, and **multi-tenant data isolation** requirements.
- Produce a **Product Inventory** and initial **Migration Risk Register**.

### Step-by-Step Practical Exercise
1. **Verify versions & dependencies**:
   - Inspect `composer.json`, `config/config.php`, `docker/Dockerfile.php56`, and `database/schema.sql`.
   - Run `php -v` and `php -m` inside the legacy container (`docker exec medcare_php56 php -v`) and target container (`docker exec medcare_php83 php -v`).
   - Record the distinction between **PHP 5.6**, **MySQL 5.7**, and **MedCare CRM v5.7.2-legacy**.
2. **Map entry points & workflows**:
   - List all files in `public/` and trace which classes (`classes/`) and helpers (`includes/`) each depends on.
3. **Establish Multi-Tenant Data Isolation Rules**:
   - Inspect `tenants`, `users`, `patients`, `appointments`, `invoices`, `payments`, and `audit_logs` in `database/schema.sql`.
   - Document the rule: *Every query and any AI-assisted retrieval must strictly filter by the authenticated user's `tenant_id` and role permissions.*
4. **Deliverable — Product Inventory & Initial Risk Register**:
   - Create a markdown table listing:
     - **High Risk / Blockers**: `ext-mysql` (`config/db.php`), `ext-mcrypt` (`includes/helpers.php`), cross-tenant leak (`classes/PatientManager.php`), unencrypted/unredacted PII & card numbers in `logs/app.log`.
     - **Medium Risk**: PHP 4 constructors, `ereg`/`eregi`/`split`/`each`/`create_function`, missing transactions in `BillingManager::recordPayment()`.
     - **Low Risk**: Undefined `$_GET` keys, `MyISAM` on `audit_logs`, `'0000-00-00'` default DOB.

---

## Module 2: Claude for PHP Code Understanding (10:45 am–1:00 pm)

### Objectives
- Use **Claude Chat** for targeted explanations and **Claude Code** for repository-wide investigation.
- Author a project `CLAUDE.md` instruction file.
- Enforce **PCI DSS & PII data handling** (never paste real credit card numbers or patient PII into prompts, embeddings, or logs).
- Trace a request end-to-end with verified code citations.

### Step-by-Step Practical Exercise
1. **Audit PII / PCI DSS Exposure First**:
   - Open `includes/helpers.php` (`log_crm_event()`), `classes/PatientManager.php` (`createPatient()`), `classes/BillingManager.php` (`recordPayment()`), and `logs/app.log`.
   - Identify where synthetic `national_id` (`S7000003C`) and `card_input` (`TEST-4111-XXXX-XXXX-4242`) are logged in plain text.
   - Establish team rule: redact all PII/PAN fields before sharing logs with Claude or writing to disk.
2. **Create `CLAUDE.md` in the project root**:
   - Combine `docs/architecture.md` and `docs/coding-standards.md` into a concise `CLAUDE.md` containing:
     - Runtime baseline (`PHP 5.6` / `MySQL 5.7`) and target (`PHP 8.3`).
     - Multi-tenant isolation invariant (`tenant_id` required on every query).
     - PCI DSS / PII redaction rule.
     - Evidence rule: *Always cite exact file paths and line numbers; distinguish verified observations from hypotheses; never claim tests passed without running them.*
3. **Trace One Full Request with Claude**:
   - **Prompt**:
     > Trace `GET /public/patients.php?q=Chua&status=pending` from entry point through authentication, business logic, SQL generation, and HTML rendering. Cite exact file paths and line numbers. Separate confirmed observations from hypotheses. Do not modify any files.
   - Verify Claude's trace manually against `public/patients.php`, `includes/auth.php`, `classes/PatientManager.php`, and `config/db.php`.

---

## Module 3: AI-Assisted Ticket Analysis (2:00–3:30 pm)

### Objectives
- Apply the **8-Part AI Ticket Analysis Framework** to one bug ticket (`MED-101`) and one change request (`MED-102`).
- Separate **confirmed findings** from **hypotheses** and **missing requirements**.

### Step-by-Step Practical Exercise
1. **Read the Tickets**:
   - Bug Ticket: `tickets/MED-101_bug_patient_search_tenant_leak.md`
   - Change Request: `tickets/MED-102_change_request_appointment_reminder.md`
2. **Run the Structured Analysis Prompt on `MED-101`**:
   > Analyse `tickets/MED-101_bug_patient_search_tenant_leak.md` using the repository, `logs/app.log`, and `docs/architecture.md`. Produce the 8-part analysis: (1) Ticket summary, (2) Evidence with file/line citations, (3) Missing information, (4) Root cause hypotheses vs. verified findings, (5) Solution options (minimal fix vs. modernisation), (6) Impact assessment, (7) Test plan, and (8) Recommendation. Do not invent business rules or modify code.
3. **Verify Claude Found Both Root Causes in `classes/PatientManager.php`**:
   - **Root Cause A (Cross-Tenant Leak)**: Line 31 — `WHERE tenant_id = 1 AND first_name LIKE ... OR last_name LIKE ...` lacks parentheses around the `OR` clauses.
   - **Root Cause B (PHP 5.6 vs PHP 8.0 Trap)**: Line 38 — `if ($status != '' && $status != 0)` evaluates `'pending' != 0` as **`false` in PHP 5.6** (skipping the filter!) and **`true` in PHP 8.0**.
4. **Repeat for Change Request `MED-102`**:
   - Ensure Claude surfaces the **missing requirements** (e.g., whether `cancelled`/`no_show` appointments count in projected fees, role visibility rules, and cross-tenant validation on `patient_id` & `doctor_id`).

---

## Module 4: Establishing a Reliable Baseline (3:45–5:00 pm)

### Objectives
- Run the legacy app on PHP 5.6 and observe failures on PHP 8.3.
- Reproduce a defect (`MED-101` or `MED-103`) and write **characterisation / regression tests** *before* changing any production code.

### Step-by-Step Practical Exercise
1. **Reproduce `MED-101` on PHP 5.6 (`http://localhost:8056`)**:
   - Log in as `admin_sunrise` / `password123` (`tenant_id = 1`).
   - Open `patients.php?q=Chua` → confirm **2 rows** appear (`MRN-1001` Tenant 1 **and** `MRN-2001` Tenant 2).
   - Open `patients.php?status=pending` → confirm all 4 Sunrise patients appear instead of only `MRN-1003`.
2. **Compare Against PHP 8.3 (`http://localhost:8083`)**:
   - Open `http://localhost:8083` → observe the immediate `Call to undefined function mysql_connect()` fatal error (matching `logs/php_errors.log`).
3. **Capture Baseline Behaviour with Tests**:
   - Create a `tests/` directory and write initial characterisation tests covering:
     - `calculate_invoice_total()` current outputs (to detect unintended billing math drift).
     - `PatientManager::searchPatients()` expected acceptance criteria for `MED-101` (initially failing on the bug, serving as our red-to-green regression test).

> **Day 1 Outputs**: Product inventory, initial risk register, `CLAUDE.md`, structured analyses for `MED-101` & `MED-102`, and baseline tests.

---

# DAY 2 — PHP Migration and Targeted Modernisation

## Module 5: Compatibility Changes and Migration Strategy (9:00–10:30 am)

### Objectives
- Catalogue breaking changes across PHP 5.6 → 7.x → 8.3.
- Separate **mandatory compatibility fixes** from **optional structural redesign**.

### Step-by-Step Practical Exercise: Build a Migration Checklist
Inspect `public/reports.php`, `includes/helpers.php`, `classes/PatientManager.php`, `classes/BillingManager.php`, and `config/db.php`. Use Claude to cross-check your manual audit against this master checklist:

| Category | Legacy Pattern in Codebase | File(s) | PHP 7/8 Impact | Mandatory Fix |
| --- | --- | --- | --- | --- |
| Removed DB API | `mysql_connect`, `mysql_query`, `mysql_fetch_assoc` | `config/db.php`, `includes/auth.php`, `classes/*` | Fatal Error (PHP 7.0) | Migrate to **PDO** |
| Removed Regex/String | `ereg()`, `eregi()`, `split()` | `includes/helpers.php` | Fatal Error (PHP 7.0) | Replace with `preg_match()` / `explode()` |
| Removed Crypto | `mcrypt_encrypt()` | `includes/helpers.php` | Fatal Error (PHP 7.2) | Replace with `openssl_encrypt()` / Sodium |
| Removed Iterators/Lambdas | `each()`, `create_function()` | `classes/PatientManager.php`, `classes/BillingManager.php`, `public/reports.php` | Fatal Error (PHP 8.0) | Replace with `foreach` / anonymous closures `function ($a, $b)` |
| Constructors | `function PatientManager()` / `BillingManager()` | `classes/*.php` | Fatal / Ignored (PHP 8.0) | Rename to `public function __construct()` |
| Parameter Order | `calculate_invoice_total($discount = 0, $subtotal)` | `includes/helpers.php` | Deprecation (PHP 8.0) | Reorder required params before optional |
| Function Signatures | `implode($array, '; ')` | `includes/helpers.php`, `public/reports.php` | TypeError (PHP 8.0) | Use `implode('; ', $array)` |
| Magic Quotes | `get_magic_quotes_gpc()` | `includes/helpers.php` | Fatal Error (PHP 8.0) | Remove check |
| Loose Comparisons | `$status != 0` vs `'pending'` | `classes/PatientManager.php` | Behaviour Change (PHP 8.0) | Explicit strict comparison `$status !== '' && $status !== '0'` |
| `switch` / `continue` | `case 'void': continue;` | `public/reports.php` | Warning (PHP 7.3+) | Use `continue 2;` or `if` guard |
| Countable / Undefined Keys | `count(null)`, `$_GET['q']` | `classes/BillingManager.php`, `public/patients.php`, `public/reports.php` | TypeError / Warning (PHP 8.0) | Null coalescing `$_GET['q'] ?? ''`, `is_array()` guard |
| Dynamic Properties | `$this->last_query = $sql;` | `classes/PatientManager.php` | Deprecation (PHP 8.2) | Declare `private ?string $lastQuery = null;` |

---

## Module 6: AI-Assisted Migration Workshop (10:45 am–1:00 pm)

### Objectives
- Prompt Claude for **small, reviewable, single-purpose diffs**.
- Migrate `includes/helpers.php` and `public/reports.php` to PHP 8.3 and run regression checks.
- Discuss **scaling AI services** under high concurrency (queuing, streaming, timeouts, caching).

### Step-by-Step Practical Exercise
1. **Create a Git feature branch**: `git checkout -b migrate/php83-helpers-and-reports`.
2. **Migrate `includes/helpers.php` in one focused commit**:
   - Prompt Claude to fix only PHP 8.3 compatibility issues in `includes/helpers.php` (without changing `calculate_invoice_total()` business rules yet).
   - Run `php -l includes/helpers.php` on PHP 8.3 (`docker exec medcare_php83 php -l /var/www/html/includes/helpers.php`).
3. **Migrate `public/reports.php` (`MED-104`)**:
   - Replace `each()` with `foreach`, `create_function()` with a closure using `<=>`, `continue` inside `switch` with `continue 2;`, reversed `implode()`, and `$_GET['from'] ?? ''`.
   - Verify on `http://localhost:8083/reports.php` (after PDO shim/adapter is in place) and test CSV export.
4. **Architecture Discussion (AI Scaling)**:
   - Suppose MedCare CRM embeds an AI triage/ticket assistant for 500 concurrent clinics. Design how to protect the PHP backend using **async job queues**, **response streaming**, **strict HTTP timeouts**, and **tenant-scoped response caching**.

---

## Module 7: Modernising Application Structure (2:00–3:30 pm)

### Objectives
- Separate **presentation (HTML)**, **business logic (Services)**, and **persistence (Repositories)**.
- Introduce **PSR-4 namespaces**, **Composer autoloading**, **dependency injection**, and **incremental PHP 8 type declarations**.

### Step-by-Step Practical Exercise
1. **Update `composer.json` for PHP 8.3 & PSR-4**:
   - Update `"php": "^8.3"`, remove `ext-mysql` and `ext-mcrypt`, add `"phpunit/phpunit": "^11.0"`, and add:
     ```json
     "autoload": {
         "psr-4": {
             "MedCare\\": "src/"
         }
     }
     ```
2. **Extract Business Logic from `public/patients.php`**:
   - Create `src/Repository/PatientRepositoryInterface.php` and `src/Repository/PdoPatientRepository.php`.
   - Create `src/Service/PatientSearchService.php` with `declare(strict_types=1);` containing:
     - `search(int $tenantId, string $keyword = '', string $status = ''): array`
     - `summarizeStatuses(array $patients): array` (replacing the inline `$active_count`/`$pending_count` loop in `public/patients.php`).
3. **Keep `public/patients.php` Thin**:
   - `public/patients.php` should only authenticate, read `$_GET`/`$_POST`, call `PatientSearchService`, and render HTML.
4. **Write Unit Tests** for `PatientSearchService` using an in-memory fake repository (no database required!).

---

## Module 8: Database Access and Behaviour Preservation (3:45–5:00 pm)

### Objectives
- Replace `mysql_*` with **PDO** + **prepared statements**.
- Enforce **transaction boundaries** (`beginTransaction` / `commit` / `rollBack`) on multi-step billing writes (`MED-103`).
- Validate result types, `utf8mb4` character encoding, and `rowCount()` behaviour.

### Step-by-Step Practical Exercise (`MED-103`)
1. **Create `src/Database/ConnectionFactory.php`**:
   - Configure PDO with `PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`, `PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC`, `PDO::ATTR_EMULATE_PREPARES => false`, and `charset=utf8mb4`.
2. **Refactor `BillingManager::recordPayment()` into `src/Service/BillingService.php`**:
   - Wrap `SELECT ... FOR UPDATE`, `INSERT INTO payments`, and `UPDATE invoices` inside a **PDO transaction**.
   - Reject `$amount <= 0` and overpayments (`$amount > ($totalDue - $amountPaid)`).
   - Redact `card_input` so raw card numbers are **never** written to `logs/app.log`.
   - Flag the `calculate_invoice_total()` tax-order ambiguity as a Finance sign-off item rather than silently guessing.
3. **Verify Atomicity**:
   - Write an integration test simulating a failure on step 2 (`UPDATE invoices`) and assert that the `payments` row is rolled back (0 orphaned rows).
   - Note that `audit_logs` in `database/schema.sql` uses `ENGINE=MyISAM` (which ignores rollbacks!) — document converting `audit_logs` to `InnoDB` in the DB migration workstream.

> **Day 2 Outputs**: Migrated `helpers.php`, `reports.php`, extracted `PatientSearchService`, transactional PDO `BillingService`, updated `composer.json`, and passing PHPUnit results.

---

# DAY 3 — Ticket Workflow, Quality and Migration Planning

## Module 9: Building an AI-Assisted Ticket Workflow (9:00–10:30 am)

### Objectives
- Standardise what context Claude receives at each ticket stage (Triage → Analysis → Implementation → Review).
- Create reusable prompt templates and output formats while keeping humans accountable for priority and acceptance.

### Step-by-Step Practical Exercise
1. **Define Stage Context Matrix**:
   - *Triage*: Sanitised ticket + `docs/architecture.md` + `logs/` (redacted).
   - *Analysis*: Above + relevant source files + `CLAUDE.md` (read-only mode).
   - *Implementation*: Approved option + `docs/coding-standards.md` + baseline tests.
   - *Review*: `git diff` + PHPUnit/PHPStan output + security/PCI checklist.
2. **Produce an Evidence-Based Technical Recommendation for `MED-104`**:
   - Read `tickets/MED-104_maintenance_reports_export.md` and `logs/php_errors.log`.
   - Use your reusable prompt template to generate a complete technical recommendation covering root causes, minimal fix vs. service extraction, risks, and test plan.

---

## Module 10: Testing and Reviewing AI-Generated Changes (10:45 am–1:00 pm)

### Objectives
- Inspect AI-generated diffs critically for hallucinations, security regressions, and silent behaviour changes.
- Evaluate AI accuracy and hallucination rates for auditability.
- Introduce static analysis (**PHPStan**) and CI quality gates.

### Step-by-Step Practical Exercise: Review the Deliberately Flawed AI Patch
1. **Open `patches/flawed_ai_patch_MED-101.diff`** (do **not** apply blindly!).
2. **Conduct a Line-by-Line Code Review** and identify all **5 planted defects**:
   1. **Hallucinated Column Name**: Changed `tenant_id` to `clinic_id` (does not exist in `patients` table!).
   2. **Removed Multi-Tenant Isolation**: Replaced `WHERE tenant_id = ...` with `WHERE 1=1` (severe cross-tenant data breach!).
   3. **SQL Injection Introduced**: Removed `db_escape()` and interpolated `'$keyword'` and `'$status'` directly into SQL.
   4. **Unintended Behaviour Change**: Changed `ORDER BY last_name ASC, first_name ASC` to `ORDER BY created_at DESC`.
   5. **Incomplete Compatibility & Edge Cases**: Ignored the `status='0'` legacy bookmark requirement from `MED-101` and left undeclared dynamic property `$this->last_query` (PHP 8.2 deprecation).
3. **Correct the Patch & Validate**:
   - Implement the clean PDO version with strict tenant scoping, parameterised queries, preserved sort order, and explicit `status` handling.
   - Run PHPUnit + PHPStan (`phpstan analyse src --level=6`) and record the actual CLI output.

---

## Module 11: Capstone — Modernise a Ticket-Driven Feature (2:00–3:30 pm, 90 Minutes)

### Scenario (`tickets/MED-105_capstone_patient_billing_report.md`)
Resolve and modernise the **Patient Search & Clinic Revenue Reporting** workflow for **PHP 8.3** using Claude with full developer review.

### Required Deliverables
1. Structured 8-part ticket analysis & clarification questions.
2. Code & dependency map for touched files.
3. Proposed implementation & rationale (compatibility fix vs. refactoring).
4. Focused PHP 8.3 migration/refactoring diff.
5. Automated PHPUnit tests with **actual execution output**.
6. Pull-request summary (including PCI/PII, multi-tenant checks, limitations, and review notes).
7. Deployment & rollback plan.

### Capstone Assessment Rubric
| Criterion | Weight |
| --- | --- |
| Ticket understanding and evidence | **20%** |
| Implementation correctness and PHP 8.3 compatibility | **30%** |
| Test quality and behaviour preservation | **25%** |
| Maintainability and code review rigour | **15%** |
| Documentation and migration planning | **10%** |

---

## Module 12: Demonstration and Product Migration Roadmaps (3:45–5:00 pm)

### Objectives
- Present your Capstone pilot, live PHP 8.3 demo, and actual test evidence.
- Build an actionable **Migration Roadmap** (and separate roadmaps when migrating two distinct legacy products).

### Roadmap Checklist to Complete
- **Pilot Scope**: Patient Search & Clinic Revenue Reporting (validated in Capstone).
- **Remaining Waves**:
  - *Wave 1 (Security & Data Integrity)*: `auth.php` (`password_hash`), `logs` PII/PCI redaction, `BillingManager` PDO transactions.
  - *Wave 2 (Core Runtime Compatibility)*: Remove `mysql_*`, `ereg*`, `mcrypt`, `each`, `create_function` across remaining pages (`appointments.php`, `billing.php`).
  - *Wave 3 (Database Workstream)*: MySQL 5.7 → 8.0 (`audit_logs` to InnoDB, `utf8` → `utf8mb4`, replace `'0000-00-00'` dates).
- **UAT Criteria**: Zero cross-tenant leakage, exact invoice total parity with Finance sign-off, zero PHP 8.3 warnings in `php_errors.log`.
- **Staged Rollout & Rollback**: Blue/green or canary deployment per clinic (`tenant_id`), feature-flagged cutover, automated DB backup + instant switchback to PHP 5.6 container if error rate spikes.

---

## Catering for Intermediate vs. Expert Participants

| Module Area | Intermediate Track | Expert Track Extension |
| --- | --- | --- |
| **Day 1 Discovery** | Complete inventory & trace `patients.php` using guided prompts | Audit cross-module tenant leaks (`appointments.php` POST) & design MySQL 5.7→8.0 plan |
| **Day 2 Migration** | Refactor `PatientManager` & `reports.php` with provided test cases | Introduce Rector + PHPStan CI workflow, compare framework migration vs. strangler-fig refactoring |
| **Day 3 Quality** | Catch all 5 flaws in `flawed_ai_patch_MED-101.diff` & complete Capstone | Build automated AI prompt-evaluation rubric for hallucination detection & multi-tenant security tests |

---

## Technical References
- PHP Unsupported Branches (EOL): https://www.php.net/eol.php
- Migrating from PHP 5.6.x to PHP 7.0.x: https://www.php.net/manual/en/migration70.php
- PHP Supported Versions: https://www.php.net/supported-versions.php
- PHP 8.0 Backward Incompatible Changes: https://www.php.net/manual/en/migration80.incompatible.php
- Claude Code Best Practices: https://code.claude.com/docs/en/best-practices
