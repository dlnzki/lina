<?php
/**
 * Legacy PatientManager (PHP 5.6 style)
 *
 * Intentional issues for training:
 *  - PHP 4-style constructor (PatientManager() instead of __construct()) -> removed in PHP 8.0
 *  - Undeclared dynamic property ($this->last_query) -> deprecated in PHP 8.2
 *  - Removed each() loop -> removed in PHP 8.0
 *  - Ticket MED-101 BUG 1: Multi-tenant data isolation leak when keyword search is used
 *  - Ticket MED-101 BUG 2: Loose comparison ($status == 0) behaves differently in PHP 8.0
 *    (In PHP 5.6, 'pending' == 0 evaluates to TRUE; in PHP 8.0 it evaluates to FALSE!)
 */

require_once dirname(__FILE__) . '/../config/db.php';
require_once dirname(__FILE__) . '/../includes/helpers.php';

class PatientManager {
    var $tenant_id; // Legacy PHP 4 'var' keyword

    // PHP 4-style constructor
    function PatientManager($tenant_id) {
        $this->tenant_id = (int)$tenant_id;
    }

    /**
     * Search patients by keyword and optional status filter.
     * BUG (MED-101): Operator precedence error in WHERE clause leaks patients from other tenants!
     *   "WHERE tenant_id = 1 AND first_name LIKE '%Chua%' OR last_name LIKE '%Chua%'"
     *   returns rows where last_name matches REGARDLESS of tenant_id!
     */
    function searchPatients($keyword = '', $status = '') {
        $sql = "SELECT id, tenant_id, mrn, first_name, last_name, dob, gender, phone, email, insurance_provider, status "
             . "FROM patients WHERE tenant_id = " . $this->tenant_id;

        if ($keyword != '') {
            $safe = db_escape($keyword);
            // INTENTIONAL BUG: Missing parentheses around OR conditions -> cross-tenant leak!
            $sql .= " AND first_name LIKE '%" . $safe . "%' OR last_name LIKE '%" . $safe . "%' OR mrn = '" . $safe . "'";
        }

        // INTENTIONAL PHP 8.0 COMPARISON TRAP:
        // Legacy callers sometimes pass '0' or '' meaning "all statuses", or pass 'pending'/'active'.
        // In PHP 5.6: ('pending' == 0) is TRUE, so filtering by status='pending' was accidentally skipped!
        // In PHP 8.0: ('pending' == 0) is FALSE, changing runtime behaviour!
        if ($status != '' && $status != 0) {
            $sql .= " AND status = '" . db_escape($status) . "'";
        }

        $sql .= " ORDER BY last_name ASC, first_name ASC";

        // Dynamic property (deprecated in PHP 8.2)
        $this->last_query = $sql;

        $result = db_query($sql);
        $rows = db_fetch_all($result);

        // Legacy each() usage (deprecated PHP 7.2, removed PHP 8.0)
        $formatted = array();
        reset($rows);
        while (list($idx, $patient) = each($rows)) {
            $patient['full_name'] = $patient['first_name'] . ' ' . $patient['last_name'];
            $formatted[] = $patient;
        }

        return $formatted;
    }

    function getPatientById($patient_id) {
        $sql = "SELECT * FROM patients WHERE id = " . (int)$patient_id
             . " AND tenant_id = " . $this->tenant_id . " LIMIT 1";
        $res = db_query($sql);
        if ($res && mysql_num_rows($res) == 1) {
            return mysql_fetch_assoc($res);
        }
        return null;
    }

    function createPatient($data) {
        $mrn        = db_escape(sanitize_input($data['mrn']));
        $first_name = db_escape(sanitize_input($data['first_name']));
        $last_name  = db_escape(sanitize_input($data['last_name']));
        $dob        = !empty($data['dob']) ? db_escape($data['dob']) : '0000-00-00';
        $gender     = db_escape($data['gender']);
        $national_id = db_escape(sanitize_input($data['national_id']));
        $phone      = db_escape(sanitize_input($data['phone']));
        $email      = db_escape(sanitize_input($data['email']));
        $address    = db_escape(sanitize_input($data['address']));
        $insurance  = db_escape(sanitize_input($data['insurance_provider']));
        $policy_no  = db_escape(sanitize_input($data['insurance_policy_no']));

        if ($email != '' && !validate_email_legacy($email)) {
            return array('error' => 'Invalid email format');
        }
        if ($phone != '' && !validate_phone_legacy($phone)) {
            return array('error' => 'Invalid phone format');
        }

        $sql = "INSERT INTO patients "
             . "(tenant_id, mrn, first_name, last_name, dob, gender, national_id, phone, email, address, insurance_provider, insurance_policy_no, status) "
             . "VALUES (" . $this->tenant_id . ", '$mrn', '$first_name', '$last_name', '$dob', '$gender', '$national_id', '$phone', '$email', '$address', '$insurance', '$policy_no', 'active')";

        if (db_query($sql)) {
            $new_id = db_last_insert_id();
            // PCI/PII HAZARD: Logs full $data including national_id and address
            log_crm_event('info', 'Patient created', array('patient_id' => $new_id, 'payload' => $data));
            return array('id' => $new_id);
        }
        return array('error' => 'Failed to create patient');
    }
}
