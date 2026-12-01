-- MedCare CRM Target PHP 8.x Database Schema (MariaDB 12 / MySQL 8 Strict-Mode Compatible)
-- Loaded into medcare_php8_01 .. medcare_php8_20 for Day 2/3 migration exercises:
--   1. All tables use InnoDB (full ACID transaction support including audit_logs)
--   2. Full utf8mb4 / utf8mb4_unicode_ci character set
--   3. Strict-mode safe dates (dob DATE DEFAULT NULL instead of '0000-00-00')
--   4. VARCHAR(255) password_hash for password_hash() / PASSWORD_BCRYPT / PASSWORD_ARGON2ID
--   5. Standard INT / TINYINT types without deprecated display widths

-- 1. Clinics / Tenants
CREATE TABLE IF NOT EXISTS tenants (
  id INT NOT NULL AUTO_INCREMENT,
  clinic_code VARCHAR(32) NOT NULL,
  clinic_name VARCHAR(150) NOT NULL,
  license_number VARCHAR(64) DEFAULT NULL,
  timezone VARCHAR(64) NOT NULL DEFAULT 'Asia/Singapore',
  is_active TINYINT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_clinic_code (clinic_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Users (Doctors, Receptionists, Clinic Admins)
CREATE TABLE IF NOT EXISTS users (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  username VARCHAR(64) NOT NULL,
  password_hash VARCHAR(255) NOT NULL COMMENT 'PHP password_hash() bcrypt/argon2id',
  full_name VARCHAR(120) NOT NULL,
  role ENUM('admin','doctor','receptionist') NOT NULL DEFAULT 'receptionist',
  email VARCHAR(150) NOT NULL,
  is_active TINYINT NOT NULL DEFAULT 1,
  last_login DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_username (username),
  KEY idx_users_tenant (tenant_id),
  CONSTRAINT fk_users_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Patients (Synthetic PII)
CREATE TABLE IF NOT EXISTS patients (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  mrn VARCHAR(32) NOT NULL COMMENT 'Medical Record Number',
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  dob DATE DEFAULT NULL,
  gender ENUM('M','F','O') NOT NULL DEFAULT 'O',
  national_id VARCHAR(32) DEFAULT NULL COMMENT 'Fictional ID - PII sensitive',
  phone VARCHAR(32) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  address TEXT,
  insurance_provider VARCHAR(100) DEFAULT NULL,
  insurance_policy_no VARCHAR(64) DEFAULT NULL,
  status ENUM('active','inactive','pending','archived') NOT NULL DEFAULT 'active',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tenant_mrn (tenant_id, mrn),
  KEY idx_patients_tenant_status (tenant_id, status),
  KEY idx_patients_name (last_name, first_name),
  CONSTRAINT fk_patients_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Appointments
CREATE TABLE IF NOT EXISTS appointments (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  appointment_date DATETIME NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 30,
  visit_type ENUM('consultation','follow_up','lab_review','vaccination') NOT NULL DEFAULT 'consultation',
  status ENUM('scheduled','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Invoices & Billing
CREATE TABLE IF NOT EXISTS invoices (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  invoice_no VARCHAR(32) NOT NULL,
  patient_id INT NOT NULL,
  appointment_id INT DEFAULT NULL,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  insurance_coverage DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total_due DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  amount_paid DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  payment_method VARCHAR(32) DEFAULT 'cash',
  card_last4 VARCHAR(4) DEFAULT NULL,
  status ENUM('unpaid','partial','paid','void') NOT NULL DEFAULT 'unpaid',
  issued_date DATE NOT NULL,
  paid_at DATETIME DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_invoice_no (invoice_no),
  KEY idx_inv_tenant_status (tenant_id, status),
  KEY idx_inv_patient (patient_id),
  CONSTRAINT fk_inv_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_inv_patient FOREIGN KEY (patient_id) REFERENCES patients (id),
  CONSTRAINT fk_inv_appt FOREIGN KEY (appointment_id) REFERENCES appointments (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Payments Ledger
CREATE TABLE IF NOT EXISTS payments (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  invoice_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method VARCHAR(32) NOT NULL,
  reference_no VARCHAR(64) DEFAULT NULL,
  recorded_by INT NOT NULL,
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_pay_invoice (invoice_id),
  CONSTRAINT fk_pay_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_pay_invoice FOREIGN KEY (invoice_id) REFERENCES invoices (id),
  CONSTRAINT fk_pay_user FOREIGN KEY (recorded_by) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Audit Logs (Upgraded to InnoDB for transactional integrity)
CREATE TABLE IF NOT EXISTS audit_logs (
  id INT NOT NULL AUTO_INCREMENT,
  tenant_id INT NOT NULL,
  user_id INT DEFAULT NULL,
  action VARCHAR(64) NOT NULL,
  entity_type VARCHAR(32) NOT NULL,
  entity_id INT DEFAULT NULL,
  details TEXT,
  ip_address VARCHAR(45) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_audit_tenant (tenant_id, created_at),
  CONSTRAINT fk_audit_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
