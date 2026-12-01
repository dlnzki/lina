# Exercise 03 — AI-Assisted Ticket Analysis (Module 3)

**Estimated Time:** 55 minutes  
**Tickets:**  
* `legacy-project/training/tickets/MED-101_bug_patient_search_tenant_leak.md` (Bug)  
* `legacy-project/training/tickets/MED-102_change_request_appointment_reminder.md` (Change Request)

---

## Goal
Use Claude AI and the **8-Part AI Ticket Analysis Framework** to investigate one bug ticket and one change request **without modifying any code**, surfacing confirmed root causes, missing requirements, and PHP 8.3 migration implications.

---

## Tasks

### Task 1: Analyse Bug Ticket `MED-101`
Read `tickets/MED-101_bug_patient_search_tenant_leak.md` and `logs/app.log`, then run this prompt:

> **Prompt:**
> Analyse `tickets/MED-101_bug_patient_search_tenant_leak.md` using the supplied repository (`public/patients.php`, `classes/PatientManager.php`, `config/db.php`), `logs/app.log`, and `docs/architecture.md`.
>
> Fill out the 8-part analysis below. Cite exact `file:line` evidence for every finding. Separate **Confirmed Findings** from **Root Cause Hypotheses**. List **Missing Information** before recommending a change. Propose the smallest suitable fix, identify PHP 8.3 migration implications, and define acceptance tests.
>
> **Strict Rule:** Do not invent business rules, do not claim tests passed, and do not modify code.

**Your Investigation Check:** Verify by reading `classes/PatientManager.php` directly:
1. Why does searching `"Chua"` as `tenant_id = 1` return a patient from `tenant_id = 2`?
2. Why does `?status=pending` fail to filter on PHP 5.6, and how would that exact line behave differently on PHP 8.3?
3. What legacy bookmark constraint (`status='0'`) must your fix preserve?

---

### Task 2: Analyse Change Request `MED-102`
Run the same 8-part prompt on `tickets/MED-102_change_request_appointment_reminder.md` and `public/appointments.php`.
* Focus specifically on **Section 3 (Missing Information)** and **Section 6 (Impact / Security Assessment)**.
* List at least **3 clarification questions** that must be answered by Operations/QA before writing code.
* Inspect the `POST` handler in `public/appointments.php` for any security or PHP 8.3 compatibility issues.

---

### Task 3: Critically Review Claude's Output
Check Claude's recommendations against these reviewer questions:
- [ ] Did Claude verify column names against `database/schema_legacy_tables.sql`?
- [ ] Did Claude separate minimal corrective fixes from full-page rewrites?
- [ ] Did Claude clearly distinguish verified facts from hypotheses?

---

## 8-Part Ticket Analysis Worksheet (Complete for Both Tickets)

| Section | Your Verified Findings (`MED-101` / `MED-102`) |
| --- | --- |
| **1. Ticket Summary** | Expected vs. reported behaviour & business impact |
| **2. Evidence** | Exact `file:line` and log citations |
| **3. Missing Information** | Clarification questions needed before implementation |
| **4. Root Cause Hypotheses vs. Verified Findings** | Separate proven facts from untested theories |
| **5. Solution Options** | Option A (minimal fix) vs. Option B (PHP 8.3 modernisation) |
| **6. Impact Assessment** | Affected callers, DB queries, multi-tenant risk |
| **7. Test Plan** | Acceptance tests, edge cases, regression checks |
| **8. Recommendation** | Next action, rationale, remaining uncertainty |

---

## Bonus Challenge (Expert Track)
Run the same 8-part analysis on `tickets/MED-103_bug_billing_discount_calculation.md` (`classes/BillingManager.php` & `includes/helpers.php`). Identify which part of `MED-103` is a confirmed code/PCI bug vs. a business-rule question requiring Finance sign-off.
