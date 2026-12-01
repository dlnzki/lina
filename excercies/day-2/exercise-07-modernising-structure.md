# Exercise 07 — Modernising Application Structure (Module 7)

**Estimated Time:** 55 minutes  
**Workspace:** `migrated/`  
**Target Legacy Page:** `migrated/public/patients.php` & `migrated/classes/PatientManager.php`

---

## Goal
Separate presentation, business logic, and persistence in `migrated/public/patients.php` by introducing **PSR-4 namespaces**, **interfaces**, **dependency injection**, and **PHP 8.3 strict types**, then verify with pure unit tests.

---

## Tasks

### Task 1: Enable PSR-4 Autoloading in `migrated/composer.json`
Add PSR-4 mappings to `migrated/composer.json` and regenerate the autoloader:
```json
"autoload": {
    "psr-4": { "MedCare\\": "src/" }
},
"autoload-dev": {
    "psr-4": { "MedCare\\Tests\\": "tests/" }
}
```
```powershell
cd e:\training\php_claude\migrated
composer dump-autoload
```

---

### Task 2: Extract Persistence & Business Logic Out of `public/patients.php`
Prompt Claude Code to refactor patient search and status summarization into `migrated/src/` using `declare(strict_types=1);`:
1. **`MedCare\Repository\PatientRepositoryInterface`**:
   * `searchByTenant(int $tenantId, string $keyword = '', ?string $status = null): array`
   * `findByIdForTenant(int $tenantId, int $patientId): ?array`
   * `createForTenant(int $tenantId, array $data): int`
2. **`MedCare\Repository\PdoPatientRepository`**:
   * Implements `PatientRepositoryInterface` using PDO prepared statements.
   * Enforces `tenant_id = :tenant_id` with proper parentheses around `OR` search predicates and preserves alphabetical `ORDER BY last_name ASC, first_name ASC`.
3. **`MedCare\Service\PatientSearchService`**:
   * Accepts `PatientRepositoryInterface` via constructor dependency injection.
   * Implements `search(int $tenantId, string $keyword = '', string $status = ''): array` (normalises `''` and `'0'` to `null`, trims keyword, computes `total`, `active_count`, and `pending_count` previously calculated inline in `public/patients.php`).
   * Contains **zero** references to `$_GET`, `$_POST`, `$_SESSION`, or HTML.
4. **Refactor `migrated/public/patients.php`**:
   * Keep it as a thin controller + HTML template calling `PatientSearchService`, using null-coalescing (`?? ''`) and safe output escaping.

---

### Task 3: Write Pure Unit Tests (In-Memory Double)
Create `migrated/tests/Unit/PatientSearchServiceTest.php` using an **in-memory fake** `PatientRepositoryInterface` (zero database connection required):
* Test that `status = '0'` and `status = ''` pass `null` to the repository.
* Test that `status = 'pending'` passes `'pending'`.
* Test that `active_count` and `pending_count` match expected totals.
* Test that `$tenantId <= 0` throws `InvalidArgumentException`.

Run PHPUnit:
```powershell
.\migrated\vendor\bin\phpunit --testdox .\migrated\tests\Unit\PatientSearchServiceTest.php
```

---

### Task 4: Architecture Comparison Note
Write 4–6 bullet points comparing **focused refactoring** (what you just did) vs. a **full Laravel/Symfony migration** for MedCare CRM (risk, delivery time, testability, and rollback complexity).

---

## Bonus Challenge (Expert Track)
Extract inline patient creation validation (`validate_email_legacy` / `validate_phone_legacy` → `filter_var` / `preg_match`, plus nullable `dob` validation for `medcare_php8_XX`) into `MedCare\Service\PatientRegistrationService` with unit tests.
