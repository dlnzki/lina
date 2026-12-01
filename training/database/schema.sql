-- MedCare CRM Legacy Database Schema (MySQL 5.7)
-- NOTE: Contains intentional legacy patterns for PHP 5.x -> 8.x and MySQL 5.7 -> 8.0 migration training:
--   1. Mixed storage engines (MyISAM on audit_logs vs InnoDB on core tables)
--   2. Legacy utf8 (utf8mb3) charset instead of utf8mb4
--   3. Default '0000-00-00' dates (strict mode / NO_ZERO_DATE issue in MySQL 8.0)
--   4. Legacy integer display widths (INT(11), TINYINT(1))

CREATE DATABASE IF NOT EXISTS medcare_crm
  DEFAULT CHARACTER SET utf8
  DEFAULT COLLATE utf8_general_ci;

USE medcare_crm;

-- 1. Clinics / Tenants (Multi-tenant isolation)
CREATE TABLE IF NOT EXISTS tenants (
  id INT(11) NOT NULL AUTO_INCREMENT,
  clinic_code VARCHAR(32) NOT NULL,
  clinic_name VARCHAR(150) NOT NULL,
  license_number VARCHAR(64) DEFAULT NULL,
  timezone VARCHAR(64) DEFAULT 'Asia/Singapore',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_clinic_code (clinic_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 2. Users (Doctors, Receptionists, Clinic Admins)
CREATE TABLE IF NOT EXISTS users (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  username VARCHAR(64) NOT NULL,
  password_hash VARCHAR(64) NOT NULL COMMENT 'Legacy MD5 hash - upgrade to password_hash()',
  full_name VARCHAR(120) NOT NULL,
  role ENUM('admin','doctor','receptionist') NOT NULL DEFAULT 'receptionist',
  email VARCHAR(150) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  last_login DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_username (username),
  KEY idx_users_tenant (tenant_id),
  CONSTRAINT fk_users_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 3. Patients (Contains fictional/anonymised PII for PCI DSS / privacy training)
CREATE TABLE IF NOT EXISTS patients (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  mrn VARCHAR(32) NOT NULL COMMENT 'Medical Record Number',
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  dob DATE NOT NULL DEFAULT '0000-00-00',
  gender ENUM('M','F','O') NOT NULL DEFAULT 'O',
  national_id VARCHAR(32) DEFAULT NULL COMMENT 'Fictional ID - PII sensitive',
  phone VARCHAR(32) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  address TEXT,
  insurance_provider VARCHAR(100) DEFAULT NULL,
  insurance_policy_no VARCHAR(64) DEFAULT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'active' COMMENT 'active, inactive, pending, archived',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tenant_mrn (tenant_id, mrn),
  KEY idx_patients_tenant_status (tenant_id, status),
  KEY idx_patients_name (last_name, first_name),
  CONSTRAINT fk_patients_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 4. Appointments
CREATE TABLE IF NOT EXISTS appointments (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  patient_id INT(11) NOT NULL,
  doctor_id INT(11) NOT NULL,
  appointment_date DATETIME NOT NULL,
  duration_minutes INT(11) NOT NULL DEFAULT 30,
  visit_type ENUM('consultation','follow_up','lab_review','vaccination') NOT NULL DEFAULT 'consultation',
  status VARCHAR(20) NOT NULL DEFAULT 'scheduled' COMMENT 'scheduled, completed, cancelled, no_show',
  chief_complaint VARCHAR(255) DEFAULT NULL,
  clinical_notes TEXT,
  consultation_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_appt_tenant_date (tenant_id, appointment_date),
  KEY idx_appt_patient (patient_id),
  KEY idx_appt_doctor (doctor_id),
  CONSTRAINT fk_appt_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients (id),
  CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 5. Invoices & Billing
CREATE TABLE IF NOT EXISTS invoices (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  invoice_no VARCHAR(32) NOT NULL,
  patient_id INT(11) NOT NULL,
  appointment_id INT(11) DEFAULT NULL,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  insurance_coverage DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total_due DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  amount_paid DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  payment_method VARCHAR(32) DEFAULT 'cash',
  card_last4 VARCHAR(4) DEFAULT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'unpaid' COMMENT 'unpaid, partial, paid, void',
  issued_date DATE NOT NULL,
  paid_at DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_invoice_no (invoice_no),
  KEY idx_inv_tenant_status (tenant_id, status),
  KEY idx_inv_patient (patient_id),
  CONSTRAINT fk_inv_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_inv_patient FOREIGN KEY (patient_id) REFERENCES patients (id),
  CONSTRAINT fk_inv_appt FOREIGN KEY (appointment_id) REFERENCES appointments (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 6. Payments ledger (for partial payments & transaction exercise in Module 8)
CREATE TABLE IF NOT EXISTS payments (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  invoice_id INT(11) NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method VARCHAR(32) NOT NULL,
  reference_no VARCHAR(64) DEFAULT NULL,
  recorded_by INT(11) NOT NULL,
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_pay_invoice (invoice_id),
  CONSTRAINT fk_pay_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_pay_invoice FOREIGN KEY (invoice_id) REFERENCES invoices (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 7. Audit Logs (Legacy MyISAM table - no transaction support!)
CREATE TABLE IF NOT EXISTS audit_logs (
  id INT(11) NOT NULL AUTO_INCREMENT,
  tenant_id INT(11) NOT NULL,
  user_id INT(11) DEFAULT NULL,
  action VARCHAR(64) NOT NULL,
  entity_type VARCHAR(32) NOT NULL,
  entity_id INT(11) DEFAULT NULL,
  details TEXT,
  ip_address VARCHAR(45) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_audit_tenant (tenant_id, created_at)
) ENGINE=MyISAM DEFAULT CHARSET=utf8;
