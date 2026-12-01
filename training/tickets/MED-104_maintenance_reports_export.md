# Ticket MED-104: Monthly Clinic Revenue Report Fails on PHP 8.3 & CSV Export Crashes

- **Type**: Maintenance / Compatibility Ticket
- **Reported By**: Engineering Lead
- **Environment**: Staging PHP 8.3 Smoke Test (`logs/php_errors.log`)
- **Related Files**: `public/reports.php`, `includes/helpers.php`

## Reported Behaviour
During our PHP 8.3 staging test, loading `public/reports.php` immediately fails with:
- `Fatal error: Call to undefined function mysql_connect()`
- `Fatal error: Call to undefined function each()`
- `Fatal error: Call to undefined function create_function()`
- Exporting CSV fails with `TypeError` due to reversed `implode($array, '; ')` arguments.
- Voided invoices trigger a PHP warning: `"continue" targeting switch is equivalent to "break"`.

## Expected Behaviour
- `public/reports.php` runs cleanly on PHP 8.3 with zero warnings or fatal errors.
- Voided invoices (`status = 'void'`) are excluded from `grand_total`, `collected_total`, and doctor summaries.
- Doctors are sorted in descending order of total billed revenue.
- CSV export downloads valid RFC-4180 CSV with `; `-separated invoice numbers.
