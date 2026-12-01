# Exercise 11 — Capstone: Modernise a Ticket-Driven Feature (Module 11)

**Time Limit:** 90 minutes (Pair or small-team challenge)  
**Ticket:** `legacy-project/training/tickets/MED-105_capstone_patient_billing_report.md`  
**Target Workspace:** `migrated/` (PHP 8.3 + `medcare_php8_XX` with `traineeXX`)

---

## Challenge Brief
Complete a full, reviewed ticket-driven modernisation of MedCare CRM's **Patient Search & Clinic Revenue Reporting** workflow (`MED-105`) for **PHP 8.3** using Claude AI + disciplined developer review.

*(If working in pairs, switch **Driver / AI Prompter** and **Reviewer / Navigator** roles at the 45-minute mark.)*

---

## Suggested 90-Minute Timebox
1. **0:00–0:15 — Ticket Analysis & Clarification Questions** (read-only; apply Module 9 workflow).
2. **0:15–0:30 — Code & Dependency Map + Implementation Plan** (compatibility fixes vs. service extraction).
3. **0:30–1:05 — Implementation & Refactoring in `migrated/`**:
   * Extract `MedCare\Repository\ReportRepositoryInterface` & `MedCare\Repository\PdoReportRepository` (PDO prepared statements strictly scoped by `tenant_id`).
   * Extract `MedCare\Service\RevenueReportService` (`declare(strict_types=1);`) excluding `'void'` invoices, sorting doctors descending with `<=>`, and generating RFC-4180 CSV via `fputcsv()`.
   * Keep `migrated/public/reports.php` thin and warning-free on PHP 8.3.
   * Ensure Patient Search (`MED-101`), PDO access, and PCI/PII log safety are intact.
4. **1:05–1:20 — Verification**: Run `php -l`, `phpstan analyse src --level=6`, and `phpunit` against `medcare_php8_XX` and capture **verbatim** terminal output.
5. **1:20–1:30 — Package Deliverables** into `migrated/CAPSTONE_SUBMISSION.md`.

---

## Required Submission Checklist (`migrated/CAPSTONE_SUBMISSION.md`)
Your submission file must include all **7 deliverables**:
- [ ] **1. Structured Ticket Analysis & Clarification Questions** (using the 8-part framework).
- [ ] **2. Code & Dependency Map** (entry points, services, repositories, DB tables, helpers).
- [ ] **3. Proposed Implementation & Rationale** (separating compatibility fixes from structural refactoring).
- [ ] **4. Focused PHP 8.3 Migration / Refactoring Diff** (`git diff --stat` + key diff summary).
- [ ] **5. Automated PHPUnit & PHPStan Tests + Actual CLI Results** (verbatim command & pass/fail counts).
- [ ] **6. Pull-Request Summary** (limitations, security/PCI/multi-tenant checks, review notes).
- [ ] **7. Deployment & Rollback Considerations** (staging verification, canary rollout, instant rollback plan).

---

## Assessment Criteria (How Your Capstone Is Evaluated)
| Criterion | Weight |
| --- | --- |
| Ticket understanding and evidence | 20% |
| Implementation correctness and compatibility | 30% |
| Test quality and behaviour preservation | 25% |
| Maintainability and code review | 15% |
| Documentation and migration planning | 10% |

---

## Bonus Challenge (Expert Track)
Add CSV formula-injection protection (documented and tested), validate `from`/`to` date inputs with `DateTimeImmutable`, and raise PHPStan to `--level=8` across `migrated/src/`.
