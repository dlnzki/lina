<?php
/**
 * MedCare CRM - Billing & Invoices Page (PHP 5.6)
 * Used in Module 4 (Baseline), Module 8 (Database Access & Transactions - MED-103)
 */

require_once dirname(__FILE__) . '/../includes/auth.php';
require_once dirname(__FILE__) . '/../classes/BillingManager.php';

require_login();
$tenant_id = current_tenant_id();
$billing   = new BillingManager($tenant_id);
$notice    = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST' && $_POST['action'] == 'record_payment') {
    $res = $billing->recordPayment(
        $_POST['invoice_id'],
        $_POST['amount'],
        $_POST['payment_method'],
        current_user_id(),
        isset($_POST['card_number']) ? $_POST['card_number'] : ''
    );
    if (isset($res['error'])) {
        $notice = 'Payment error: ' . $res['error'];
    } else {
        $notice = 'Payment recorded (' . $res['reference_no'] . '). New status: ' . $res['status'];
    }
}

if ($_SERVER['REQUEST_METHOD'] == 'POST' && $_POST['action'] == 'preview_total') {
    $calc = calculate_invoice_total(
        (float)$_POST['discount_percent'],
        (float)$_POST['subtotal'],
        (float)$_POST['insurance_coverage']
    );
    $notice = 'Preview Total Due: $' . number_format($calc['total_due'], 2)
            . ' (Tax: $' . number_format($calc['tax_amount'], 2) . ')';
}

$status   = isset($_GET['status']) ? $_GET['status'] : null;
$invoices = $billing->listInvoices($status);
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Billing - <?php echo APP_NAME; ?></title>
</head>
<body>
    <h1>Billing &amp; Invoices (Clinic Tenant #<?php echo $tenant_id; ?>)</h1>
    <p><a href="index.php">Home</a> | <a href="patients.php">Patients</a> | <a href="appointments.php">Appointments</a> | <a href="reports.php">Reports</a></p>

    <?php if ($notice != ''): ?>
        <p><strong><?php echo htmlspecialchars($notice); ?></strong></p>
    <?php endif; ?>

    <table border="1" cellpadding="6">
        <tr>
            <th>Invoice #</th>
            <th>MRN</th>
            <th>Patient</th>
            <th>Subtotal</th>
            <th>Discount %</th>
            <th>Insurance</th>
            <th>Tax</th>
            <th>Total Due</th>
            <th>Paid</th>
            <th>Status</th>
        </tr>
        <?php foreach ($invoices as $inv): ?>
        <tr>
            <td><?php echo htmlspecialchars($inv['invoice_no']); ?></td>
            <td><?php echo htmlspecialchars($inv['mrn']); ?></td>
            <td><?php echo htmlspecialchars($inv['first_name'] . ' ' . $inv['last_name']); ?></td>
            <td>$<?php echo number_format($inv['subtotal'], 2); ?></td>
            <td><?php echo number_format($inv['discount_percent'], 2); ?>%</td>
            <td>$<?php echo number_format($inv['insurance_coverage'], 2); ?></td>
            <td>$<?php echo number_format($inv['tax_amount'], 2); ?></td>
            <td>$<?php echo number_format($inv['total_due'], 2); ?></td>
            <td>$<?php echo number_format($inv['amount_paid'], 2); ?></td>
            <td><?php echo htmlspecialchars($inv['status']); ?></td>
        </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
