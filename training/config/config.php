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

define('DB_HOST', getenv('DB_HOST') ? getenv('DB_HOST') : '127.0.0.1');
define('DB_PORT', getenv('DB_PORT') ? getenv('DB_PORT') : '3306');
define('DB_USER', getenv('DB_USER') ? getenv('DB_USER') : 'trainee01');
define('DB_PASS', getenv('DB_PASS') ? getenv('DB_PASS') : 'Trainee01#Med');
define('DB_NAME', getenv('DB_NAME') ? getenv('DB_NAME') : 'medcare_legacy_01');

define('LOG_FILE', dirname(__FILE__) . '/../logs/app.log');
define('LEGACY_CRYPTO_KEY', 'medcare_static_key_2015'); // Legacy static key for mcrypt example
