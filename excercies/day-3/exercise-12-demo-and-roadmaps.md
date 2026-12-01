# Exercise 12 — Demonstration and Product Migration Roadmaps (Module 12)

**Estimated Time:** 50 minutes  
**Deliverables:** 5-minute Capstone Demo + `migrated/ROADMAPS.md`

---

## Goal
Present your validated PHP 8.3 Capstone pilot with **real test evidence**, and produce **separate, actionable migration roadmaps** for both products/workstreams so your team has a clear post-training execution plan.

---

## Tasks

### Task 1: Prepare Your 5-Minute Pilot Demo
Using `migrated/CAPSTONE_SUBMISSION.md`, prepare to show:
1. Live execution on PHP 8.3 (`medcare_php8_XX` as `traineeXX`, `admin_sunrise` / `password123`):
   * `patients.php?q=Chua` (multi-tenant isolation verified)
   * `patients.php?status=pending`
   * `reports.php` & CSV export
2. Verbatim CLI results from `php -l`, `phpstan`, and `phpunit`.
3. Top 2 risks or open business questions still requiring stakeholder sign-off.

---

### Task 2: Draft Separate Migration Roadmaps (`migrated/ROADMAPS.md`)
Based strictly on your Module 1 inventory, risk register, and Day 2–3 pilot evidence, write **two separate roadmaps** (either for your organisation's two real products, or for MedCare CRM's two functional products/workstreams):
* **Roadmap A:** Patient & Appointment Management (`index.php`, `patients.php`, `appointments.php`, `PatientManager.php`, `auth.php`)
* **Roadmap B:** Billing, Payments & Revenue Reporting (`billing.php`, `reports.php`, `BillingManager.php`, `helpers.php`)
* **Shared Database Workstream:** Legacy `medcare_legacy_XX` (MySQL 5.7 / `utf8` / `MyISAM` / `'0000-00-00'`) → Target `medcare_php8_XX` (`utf8mb4` / `InnoDB` / `NULL` DOB / bcrypt hashes)

Fill out the roadmap template below for **each** product independently:

| Roadmap Element | Product / Workstream A | Product / Workstream B |
| --- | --- | --- |
| **1. Validated Pilot Scope** | *(What is already migrated & tested)* | *(What is already migrated & tested)* |
| **2. Remaining Waves** | *(Unmigrated pages/modules in priority order)* | *(Unmigrated pages/modules in priority order)* |
| **3. Technical & Business Dependencies** | *(Auth, DB schema, stakeholder sign-offs)* | *(Finance sign-off, InnoDB audit_logs, PCI logs)* |
| **4. Effort Estimates (Person-Days)** | | |
| **5. UAT Acceptance Criteria** | | |
| **6. Staged Rollout Plan** | *(e.g. Canary clinic `SUNRISE-01` → GA)* | *(e.g. Canary / dual-run parity check → GA)* |
| **7. Monitoring & Alerting** | | |
| **8. Rollback Triggers & Procedure** | | |

---

## Bonus Challenge (Expert Track)
Design a **zero-downtime dual-hash authentication migration** (`md5` → `password_hash()` on first successful PHP 8.3 login) and a **backward-compatible DB cutover checklist** ensuring you can still roll back safely to PHP 5.6 during the canary window.
