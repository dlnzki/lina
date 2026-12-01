<?php
/**
 * Legacy Utility Functions (PHP 5.x)
 * Contains multiple PHP 7.x / 8.x incompatibilities and compliance hazards for training.
 */

require_once dirname(__FILE__) . '/../config/config.php';

/**
 * Legacy input sanitizer using removed get_magic_quotes_gpc() (removed in PHP 8.0).
 */
function sanitize_input($value) {
    if (get_magic_quotes_gpc()) {
        $value = stripslashes($value);
    }
    return trim($value);
}

/**
 * Validate email using removed POSIX regex eregi() (removed in PHP 7.0).
 */
function validate_email_legacy($email) {
    return eregi("^[a-z0-9._-]+@[a-z0-9.-]+\.[a-z]{2,6}$", $email);
}

/**
 * Validate phone number using removed ereg() (removed in PHP 7.0).
 */
function validate_phone_legacy($phone) {
    return ereg("^\+?[0-9\-]{7,18}$", $phone);
}

/**
 * Parse comma-separated tags using removed split() (removed in PHP 7.0).
 */
function parse_tags_legacy($tag_string) {
    if (empty($tag_string)) {
        return array();
    }
    return split(",", $tag_string);
}

/**
 * Format tags list using reversed implode($pieces, $glue) order (removed in PHP 8.0).
 */
function format_tags_legacy($tags) {
    return implode($tags, ', ');
}

/**
 * Calculate invoice totals.
 * PHP 8.0 DEPRECATION: Optional parameter $discount_percent declared before required parameter $subtotal.
 * BUSINESS BUG (Ticket MED-103): Applies tax BEFORE deducting insurance coverage instead of after
 * discount/insurance rules specified in clinic billing policy, and does not guard against negative total_due.
 */
function calculate_invoice_total($discount_percent = 0, $subtotal, $insurance_coverage = 0, $tax_rate = TAX_RATE) {
    $discount_amount = $subtotal * ($discount_percent / 100);
    $after_discount  = $subtotal - $discount_amount;
    $tax_amount      = round($after_discount * $tax_rate, 2);
    $total_due       = round($after_discount - $insurance_coverage + $tax_amount, 2);

    return array(
        'subtotal'           => round($subtotal, 2),
        'discount_amount'    => round($discount_amount, 2),
        'insurance_coverage' => round($insurance_coverage, 2),
        'tax_amount'         => $tax_amount,
        'total_due'          => $total_due
    );
}

/**
 * Encrypt sensitive patient note using removed mcrypt extension (removed in PHP 7.2).
 */
function encrypt_note_legacy($plaintext) {
    if (function_exists('mcrypt_encrypt')) {
        $iv = substr(md5(LEGACY_CRYPTO_KEY), 0, 16);
        return base64_encode(mcrypt_encrypt(MCRYPT_RIJNDAEL_128, LEGACY_CRYPTO_KEY, $plaintext, MCRYPT_MODE_CBC, $iv));
    }
    // Fallback used only if mcrypt missing (insecure!)
    return base64_encode($plaintext);
}

/**
 * Application logger.
 * PCI DSS / PII HAZARD (Module 2): Logs raw context arrays directly to disk without redacting
 * national_id, card_number, or clinical notes.
 */
function log_crm_event($level, $message, $context = array()) {
    $timestamp = date('Y-m-d H:i:s');
    $line = sprintf("[%s] [%s] %s %s\n", $timestamp, strtoupper($level), $message, json_encode($context));
    @file_put_contents(LOG_FILE, $line, FILE_APPEND);
}
