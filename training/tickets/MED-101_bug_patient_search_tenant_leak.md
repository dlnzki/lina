# Ticket MED-101: Patient Search Leaks Other Clinics' Patients & Ignores "Pending" Status Filter

- **Type**: Bug (High Severity — Security / Data Isolation)
- **Reported By**: Clinic Manager, Sunrise Family Clinic (`tenant_id = 1`)
- **Environment**: Production (`PHP 5.6`, `MySQL 5.7`, MedCare CRM `v5.7.2-legacy`)
- **Related Files**: `public/patients.php`, `classes/PatientManager.php`, `logs/app.log`

## Reported Behaviour
1. When a receptionist at Sunrise Family Clinic (`admin_sunrise`, `tenant_id = 1`) searches for `"Chua"` in `public/patients.php`, the results display **two** patients:
   - `MRN-1001` Daniel Chua (`tenant_id = 1`)
   - `MRN-2001` Liam Chua (`tenant_id = 2` — belongs to Harborview Medical Centre!)
2. When selecting Status = `Pending` (`?status=pending`) in the filter dropdown, **all** patients (including `active` and `inactive`) are still returned instead of only `pending` patients.

## Expected Behaviour
1. A user logged into Sunrise Family Clinic (`tenant_id = 1`) must **never** see patient records belonging to any other clinic (`tenant_id != 1`), regardless of search keyword or filter combination.
2. Filtering by `status=pending` must return only patients with `status = 'pending'`.
3. Passing `status=''` or `status='0'` (used by legacy bookmarks) should continue to return all statuses for the current tenant.

## Acceptance Criteria
- Searching `"Chua"` as `tenant_id = 1` returns only `MRN-1001` (1 row).
- Filtering by `status=pending` as `tenant_id = 1` returns only `MRN-1003` (Raymond Koh).
- Behaviour is identical on PHP 5.6 and PHP 8.3 (no loose-comparison regression).
- Automated regression tests cover cross-tenant isolation and status filtering.
