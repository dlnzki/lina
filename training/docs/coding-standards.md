# MedCare CRM - Target PHP 8.x Coding Standards

1. **Runtime Target**: PHP 8.3 (with `declare(strict_types=1);` on newly extracted or refactored classes).
2. **Database Access**: Use **PDO** (`PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`, `PDO::ATTR_EMULATE_PREPARES => false`) with parameterised queries (`?` or named placeholders). Never interpolate variables into SQL.
3. **Multi-Tenant Guard**: Every repository method MUST accept an explicit `int $tenantId` and enforce `tenant_id = :tenant_id` with proper parentheses around any `OR` clauses.
4. **Transactions**: Multi-table write operations (e.g., recording a payment and updating an invoice) MUST run inside `beginTransaction()` / `commit()` / `rollBack()`.
5. **Security & Compliance**:
   - Use `password_hash()` / `password_verify()` instead of `md5()`.
   - Use `preg_match()` instead of `ereg()` / `eregi()`.
   - Redact PII (`national_id`, `email`, `phone`) and payment card data before logging.
6. **Testing**:
   - Write PHPUnit tests for all bug fixes and refactored services.
   - Never claim tests passed without actual CLI execution output.
7. **Small Reviewable Changes**: Separate PHP 8 compatibility fixes from optional structural refactors.
