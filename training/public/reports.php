<?php
/**
 * MedCare CRM - Clinic Revenue & Doctor Utilization Report (PHP 5.6)
 * Used in:
 *  - Module 5: Compatibility checklist exercise
 *  - Module 6: AI-assisted migration workshop
 *  - Module 9: Maintenance ticket MED-104
 *  - Module 11: Capstone (MED-105)
 *
 * Intentional PHP 5.x -> 8.x blockers:
 *  1. mysql_* calls via db.php
 *  2. each() loop (removed in PHP 8.0)
 *  3. create_function() (removed in PHP 8.0)
 *  4. switch statement using 'continue' expecting to skip outer foreach (Warning in PHP 7.3+)
 *  5. implode($array, ',') reversed arguments (removed in PHP 8.0)
 *  6. count($null_var) -> TypeError in PHP 8.0
 *  7. Undefined array keys $_GET['from'] / $_GET['to']
 */

require_once dirname(__FILE__) . '/../includes/auth.php';
require_once dirname(__FILE__) . '/../config/db.php';
require_once dirname(__FILE__) . '/../includes/helpers.php';

require_login();
$tenant_id = current_tenant_id();

$from = $_GET['from']; // PHP 8 warning if not set
$to   = $_GET['to'];   // PHP 8 warning if not set

$where = "i.tenant_id = $tenant_id";
if ($from != '' && $to != '') {
    $where .= " AND i.issued_date BETWEEN '" . db_escape($from) . "' AND '" . db_escape($to) . "'";
}

$sql = "SELECT i.invoice_no, i.status, i.total_due, i.amount_paid, i.issued_date, "
     . "p.mrn, p.first_name, p.last_name, u.full_name AS doctor_name "
     . "FROM invoices i "
     . "JOIN patients p ON p.id = i.patient_id "
     . "LEFT JOIN appointments a ON a.id = i.appointment_id "
     . "LEFT JOIN users u ON u.id = a.doctor_id "
     . "WHERE $where "
     . "ORDER BY i.issued_date DESC";

$rows = db_fetch_all(db_query($sql));

$summary_by_doctor = array();
$grand_total       = 0;
$collected_total   = 0;

// Legacy each() + switch/continue trap
reset($rows);
while (list($k, $row) = each($rows)) {
    switch ($row['status']) {
        case 'void':
            // PHP 7.3+ Warning: "continue" targeting switch is equivalent to "break"
            // Did the original author intend `continue 2;` to skip voided invoices?
            continue;
        case 'paid':
        case 'partial':
        case 'unpaid':
            $doc = !empty($row['doctor_name']) ? $row['doctor_name'] : 'Unassigned';
            if (!isset($summary_by_doctor[$doc])) {
                $summary_by_doctor[$doc] = array('doctor' => $doc, 'billed' => 0, 'collected' => 0, 'invoices' => array());
            }
            $summary_by_doctor[$doc]['billed']     += (float)$row['total_due'];
            $summary_by_doctor[$doc]['collected']  += (float)$row['amount_paid'];
            $summary_by_doctor[$doc]['invoices'][]  = $row['invoice_no'];
            $grand_total     += (float)$row['total_due'];
            $collected_total += (float)$row['amount_paid'];
            break;
    }
}

// Legacy create_function() sort (removed in PHP 8.0)
$doctor_list = array_values($summary_by_doctor);
if (count($doctor_list) > 1) {
    usort($doctor_list, create_function('$a, $b', 'return $b["billed"] - $a["billed"];'));
}

// Optional CSV export
if (isset($_GET['export']) && $_GET['export'] == 'csv') {
    header('Content-Type: text/csv');
    header('Content-Disposition: attachment; filename="clinic_report.csv"');
    echo "Doctor,Billed,Collected,Invoices\n";
    foreach ($doctor_list as $item) {
        // Reversed implode() arguments (removed in PHP 8.0)
        $inv_list = implode($item['invoices'], '; ');
        echo sprintf("\"%s\",%.2f,%.2f,\"%s\"\n", $item['doctor'], $item['billed'], $item['collected'], $inv_list);
    }
    exit;
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Clinic Reports - <?php echo APP_NAME; ?></title>
</head>
<body>
    <h1>Clinic Revenue Report (Tenant #<?php echo $tenant_id; ?>)</h1>
    <p><a href="index.php">Home</a> | <a href="patients.php">Patients</a> | <a href="appointments.php">Appointments</a> | <a href="billing.php">Billing</a></p>

    <form method="get" action="reports.php">
        From: <input type="date" name="from" value="<?php echo htmlspecialchars($from); ?>">
        To: <input type="date" name="to" value="<?php echo htmlspecialchars($to); ?>">
        <button type="submit">Filter</button>
        <a href="reports.php?from=<?php echo urlencode($from); ?>&amp;to=<?php echo urlencode($to); ?>&amp;export=csv">Export CSV</a>
    </form>

    <p>Total Billed: <strong>$<?php echo number_format($grand_total, 2); ?></strong> |
       Total Collected: <strong>$<?php echo number_format($collected_total, 2); ?></strong> |
       Outstanding: <strong>$<?php echo number_format($grand_total - $collected_total, 2); ?></strong></p>

    <table border="1" cellpadding="6">
        <tr>
            <th>Doctor</th>
            <th>Invoices</th>
            <th>Total Billed</th>
            <th>Total Collected</th>
        </tr>
        <?php foreach ($doctor_list as $doc): ?>
        <tr>
            <td><?php echo htmlspecialchars($doc['doctor']); ?></td>
            <td><?php echo htmlspecialchars(format_tags_legacy($doc['invoices'])); ?></td>
            <td>$<?php echo number_format($doc['billed'], 2); ?></td>
            <td>$<?php echo number_format($doc['collected'], 2); ?></td>
        </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
