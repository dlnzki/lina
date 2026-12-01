<?php
/**
 * MedCare CRM - Legacy Configuration (PHP 5.6)
 * Warning: Legacy error suppression hides notices and deprecation warnings.
 */

error_reporting(E_ALL ^ E_NOTICE ^ E_DEPRECATED);
ini_set('display_errors', '1');
date_default_timezone_set('Asia/Singapore');

define('APP_NAME', 'MedCare CRM');
define('APP_VERSION', '5.7.2-legacy'); // Product version (often confused with PHP version!)
define('TAX_RATE', 0.09);              // 9% GST

define('DB_HOST', getenv('DB_HOST'));
define('DB_PORT', getenv('DB_PORT'));
define('DB_USER', getenv('DB_USER'));
define('DB_PASS', getenv('DB_PASS'));
define('DB_NAME', getenv('DB_NAME'));

define('LOG_FILE', dirname(__FILE__) . '/../logs/app.log');
define('LEGACY_CRYPTO_KEY', 'medcare_static_key_2015'); // Legacy static key for mcrypt example
