# Exercise 01 — Product Discovery and Migration Readiness (Module 1)

**Estimated Time:** 55 minutes  
**Workspace:** `legacy-project/training/` (read-only during discovery)  
**Your Assigned Credentials:** `traineeXX` / `TraineeXX#Med` (`medcare_legacy_XX` and `medcare_php8_XX`)

---

## Goal
Verify the actual PHP, extension, and database versions of **MedCare CRM**, map all entry points and multi-tenant isolation rules, and produce a **Product Inventory** and **Initial Migration Risk Register**.

---

## Tasks

### Task 1: Verify Runtime & Database Versions
Run commands against your lab containers (or local CLI) and record the exact outputs below:

```bash
# 1. Check PHP CLI version & extensions on legacy and target runtimes
docker exec medcare_php56 php -v
docker exec medcare_php56 php -m
docker exec medcare_php83 php -v
docker exec medcare_php83 php -m

# 2. Check database engine & version using YOUR trainee user (not root)
docker exec 1088629632fe mariadb -u trainee01 -pTrainee01#Med -e "SELECT VERSION();"
```

Also inspect `legacy-project/training/config/config.php` and `composer.json`.  
* **Question to answer:** Look at `APP_VERSION` in `config/config.php`. Why do stakeholders sometimes mistakenly report this project as "PHP 5.7", and what are the actual PHP and DB versions?

---

### Task 2: Map Entry Points, Dependencies & Multi-Tenant Boundaries
Inspect all files in `legacy-project/training/public/`, `config/`, `includes/`, `classes/`, and `database/`:
1. List every `.php` file in `public/` and record what business workflow it serves and which `includes/` or `classes/` files it requires.
2. Inspect `database/schema_legacy_tables.sql` vs. `database/schema_php8_tables.sql` and note at least **3 differences** between the legacy and target schemas.
3. Identify the column that isolates clinics (`tenants`), and write down the multi-tenant isolation rule for both application SQL queries and any AI retrieval tool.

---

### Task 3: Generate & Verify Inventory Using Claude AI
Run this read-only prompt in Claude against `legacy-project/training/`:

> **Prompt:**
> Inspect `legacy-project/training/` (`composer.json`, `config/`, `includes/`, `classes/`, `public/`, `database/`). Do **not** modify any files.
> Produce:
> 1. A **Product Inventory** table (runtime versions, extensions, entry points, shared libraries, and DB differences between legacy and target schemas).
> 2. A comparison of the **Patient/Clinic module** (`patients.php`, `appointments.php`) vs. the **Billing/Reporting module** (`billing.php`, `reports.php`).
> 3. An initial **Migration Risk Register** ranked by Business Impact (Critical / High / Medium / Low), citing exact `file:line` references and separating confirmed observations from assumptions.

**Verify Claude's Work:** Open at least 4 cited files yourself and confirm every line number and symbol name Claude reported actually exists.

---

## Deliverable Template (Fill In Your Findings)

### 1. Verified Runtime Summary
| Component | Legacy Baseline | Target Environment | Evidence / Command Used |
| --- | --- | --- | --- |
| PHP Version | | | |
| Database Engine & Version | | | |
| Product Version (`APP_VERSION`) | | | |
| Missing Extensions on Target | | | |

### 2. Initial Migration Risk Register
| Risk ID | File & Line(s) | Issue Description | Category (PHP 8.3 / DB / Security) | Severity |
| --- | --- | --- | --- | --- |
| `R-01` | | | | |
| `R-02` | | | | |
| `R-03` | | | | |
| `R-04` | | | | |
| `R-05` | | | | |

---

## Bonus Challenge (Expert Track)
Inspect `public/appointments.php` around the `POST` scheduling handler. Does it verify that the submitted `patient_id` and `doctor_id` belong to the logged-in clinic? Add your finding to the Risk Register.
