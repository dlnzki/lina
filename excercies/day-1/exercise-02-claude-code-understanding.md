# Exercise 02 — Claude for PHP Code Understanding (Module 2)

**Estimated Time:** 60 minutes  
**Workspace:** `legacy-project/training/` (and `migrated/CLAUDE.md` for your project instructions)

---

## Goal
Audit the codebase and logs for **PCI DSS / PII data hazards**, create a reusable **`CLAUDE.md`** instruction file, and trace one live HTTP request from entry point to database with verified `file:line` citations.

---

## Tasks

### Task 1: Sensitive Data & PCI DSS Audit
Before pasting anything from `legacy-project/training/` into an AI chat or prompt:
1. Open `includes/helpers.php`, `classes/PatientManager.php`, `classes/BillingManager.php`, and `logs/app.log`.
2. Find every place where sensitive data (patient identifiers, addresses, or payment card inputs) is written to disk in plain text.
3. Write down **3 rules** your team must follow before sharing logs or fixtures with Claude AI.

---

### Task 2: Author `migrated/CLAUDE.md`
Create a `CLAUDE.md` file inside `migrated/` (using `docs/architecture.md` and `docs/coding-standards.md` as references) that defines:
* Legacy baseline (`PHP 5.6`, `medcare_legacy_XX`) vs. Target (`PHP 8.3`, `medcare_php8_XX`, `traineeXX` — never `root`).
* Multi-tenant data isolation invariant (`tenant_id` scoping on all queries).
* PCI DSS & PII redaction rules (never include raw card numbers or `national_id` in logs or prompts).
* Verification rules for Claude: cite exact `file:line`, separate confirmed findings from hypotheses, and never claim tests passed without running them.

---

### Task 3: End-to-End Request Trace Using Claude Code
Ask Claude to trace a single request **without modifying any code**:

> **Prompt:**
> Read `CLAUDE.md`, `docs/architecture.md`, `public/patients.php`, `includes/auth.php`, `classes/PatientManager.php`, and `config/db.php`.
> Trace `GET /public/patients.php?q=Chua&status=pending` when logged in as `admin_sunrise` (`tenant_id = 1`), step by step from session check to HTML rendering.
> Cite exact `file:line` for every step, list any PHP 8.3 incompatibilities or security/logic bugs you observe along that path, and separate **Confirmed Observations** from **Hypotheses**.

**Verify Manually:** Open each cited file and verify:
- [ ] Did Claude trace authentication (`require_login()`, `current_tenant_id()`) accurately?
- [ ] Did Claude inspect the SQL string constructed in `PatientManager::searchPatients()`?
- [ ] Did Claude spot any PHP 8.3 syntax/comparison issues and any data-isolation issues?

---

### Task 4: Draft a Minimal Migration Preview
Ask Claude:
> Based only on the verified trace above and `docs/coding-standards.md`, list the minimal changes required to run `patients.php` + `PatientManager.php` cleanly on PHP 8.3 against `medcare_php8_XX` using PDO — keeping compatibility fixes separate from service extraction. Do **not** edit files yet.

---

## Deliverable Checklist
- [ ] Completed PCI/PII audit table (locations in code & logs + redaction rule).
- [ ] Created `migrated/CLAUDE.md`.
- [ ] Saved verified `file:line` request trace for `GET /public/patients.php?q=Chua&status=pending`.

## Bonus Challenge (Expert Track)
Repeat the end-to-end request trace for `POST /public/billing.php` (`action=record_payment`) and draft a `redactSensitiveContext(array $context): array` function specification for logging.
