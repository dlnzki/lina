-- MedCare CRM PHP 8.x Seed Data (without USE statement for multi-DB provisioning)
-- Uses PHP password_hash('password123', PASSWORD_BCRYPT) instead of legacy MD5.

INSERT IGNORE INTO tenants (id, clinic_code, clinic_name, license_number, timezone, is_active) VALUES
(1, 'SUNRISE-01', 'Sunrise Family Clinic', 'LIC-SG-9001', 'Asia/Singapore', 1),
(2, 'HARBOR-02',  'Harborview Medical Centre', 'LIC-SG-9002', 'Asia/Singapore', 1);

-- Users (Bcrypt hash for 'password123' generated with PHP password_hash(..., PASSWORD_BCRYPT))
INSERT IGNORE INTO users (id, tenant_id, username, password_hash, full_name, role, email, is_active) VALUES
(1, 1, 'admin_sunrise', '$2y$12$dkXxes5G8Ywe8RrMOlXzMuRVcErVmx5mrOBq4EWmze2dEiGzvsFy.', 'Alicia Tan',     'admin',        'alicia.tan@sunrise.example.test', 1),
(2, 1, 'dr_lim',        '$2y$12$dkXxes5G8Ywe8RrMOlXzMuRVcErVmx5mrOBq4EWmze2dEiGzvsFy.', 'Dr. Kevin Lim',  'doctor',       'kevin.lim@sunrise.example.test',  1),
(3, 1, 'rec_maya',      '$2y$12$dkXxes5G8Ywe8RrMOlXzMuRVcErVmx5mrOBq4EWmze2dEiGzvsFy.', 'Maya Rahman',    'receptionist', 'maya.r@sunrise.example.test',     1),
(4, 2, 'admin_harbor',  '$2y$12$dkXxes5G8Ywe8RrMOlXzMuRVcErVmx5mrOBq4EWmze2dEiGzvsFy.', 'Marcus Ong',     'admin',        'marcus.ong@harbor.example.test',  1),
(5, 2, 'dr_patel',      '$2y$12$dkXxes5G8Ywe8RrMOlXzMuRVcErVmx5mrOBq4EWmze2dEiGzvsFy.', 'Dr. Priya Patel','doctor',       'priya.patel@harbor.example.test', 1);

-- Patients
INSERT IGNORE INTO patients (id, tenant_id, mrn, first_name, last_name, dob, gender, national_id, phone, email, address, insurance_provider, insurance_policy_no, status) VALUES
(1, 1, 'MRN-1001', 'Daniel',  'Chua',   '1985-04-12', 'M', 'S8500001A', '+65-8000-0101', 'daniel.chua@example.test',  '10 Orchard Way, #04-01',    'MediShield Basic', 'POL-MS-1001', 'active'),
(2, 1, 'MRN-1002', 'Siti',    'Nadia',  '1992-09-23', 'F', 'S9200002B', '+65-8000-0102', 'siti.nadia@example.test',   '22 Bukit Timah Rd, #08-12', 'CarePlus Gold',    'POL-CP-2044', 'active'),
(3, 1, 'MRN-1003', 'Raymond', 'Koh',    '1970-11-05', 'M', 'S7000003C', '+65-8000-0103', 'raymond.koh@example.test',  '5 Clementi Ave, #02-09',    NULL,               NULL,          'pending'),
(4, 1, 'MRN-1004', 'Grace',   'Wong',   '1964-02-18', 'F', 'S6400004D', '+65-8000-0104', 'grace.wong@example.test',   '88 Tampines St, #11-03',    'MediShield Basic', 'POL-MS-1088', 'inactive'),
(5, 2, 'MRN-2001', 'Liam',    'Chua',   '1988-07-30', 'M', 'S8800005E', '+65-8000-0201', 'liam.chua@example.test',    '14 Marina Blvd, #19-02',    'HarborCare Plus',  'POL-HC-5501', 'active'),
(6, 2, 'MRN-2002', 'Farah',   'Aziz',   '1995-01-14', 'F', 'S9500006F', '+65-8000-0202', 'farah.aziz@example.test',   '77 Sentosa Cove, #03-04',   'CarePlus Gold',    'POL-CP-7709', 'pending');

-- Appointments
INSERT IGNORE INTO appointments (id, tenant_id, patient_id, doctor_id, appointment_date, duration_minutes, visit_type, status, chief_complaint, clinical_notes, consultation_fee) VALUES
(1, 1, 1, 2, '2026-10-10 09:30:00', 30, 'consultation', 'completed', 'Persistent cough and mild fever', 'Prescribed 5-day course; follow up if symptoms persist.', 80.00),
(2, 1, 2, 2, '2026-10-10 10:30:00', 30, 'follow_up',    'completed', 'Blood pressure check',            'BP 122/78. Continue current dosage.',                    60.00),
(3, 1, 3, 2, '2026-10-12 14:00:00', 45, 'lab_review',   'scheduled', 'Cholesterol panel review',        NULL,                                                     95.00),
(4, 1, 1, 2, '2026-10-20 11:00:00', 30, 'follow_up',    'scheduled', 'Post-recovery checkup',           NULL,                                                     60.00),
(5, 2, 5, 5, '2026-10-11 09:00:00', 30, 'consultation', 'completed', 'Lower back strain',               'Recommended physiotherapy and rest.',                   110.00),
(6, 2, 6, 5, '2026-10-15 15:30:00', 30, 'vaccination',  'scheduled', 'Annual flu vaccination',          NULL,                                                     45.00);

-- Invoices
INSERT IGNORE INTO invoices (id, tenant_id, invoice_no, patient_id, appointment_id, subtotal, discount_percent, insurance_coverage, tax_amount, total_due, amount_paid, payment_method, card_last4, status, issued_date, paid_at) VALUES
(1, 1, 'INV-2026-0001', 1, 1,  80.00, 10.00, 20.00, 4.68, 56.68, 56.68, 'card', '4242', 'paid',    '2026-10-10', '2026-10-10 10:05:00'),
(2, 1, 'INV-2026-0002', 2, 2,  60.00,  0.00, 30.00, 2.70, 32.70, 15.00, 'cash', NULL,   'partial', '2026-10-10', NULL),
(3, 1, 'INV-2026-0003', 3, 3,  95.00,  5.00,  0.00, 8.12, 98.37,  0.00, 'cash', NULL,   'unpaid',  '2026-10-12', NULL),
(4, 2, 'INV-2026-0004', 5, 5, 110.00,  0.00, 50.00, 5.40, 65.40, 65.40, 'card', '1111', 'paid',    '2026-10-11', '2026-10-11 09:45:00');

-- Payments
INSERT IGNORE INTO payments (id, tenant_id, invoice_id, amount, payment_method, reference_no, recorded_by, paid_at) VALUES
(1, 1, 1, 56.68, 'card', 'PAY-TEST-9001', 3, '2026-10-10 10:05:00'),
(2, 1, 2, 15.00, 'cash', 'PAY-TEST-9002', 3, '2026-10-10 11:15:00'),
(3, 2, 4, 65.40, 'card', 'PAY-TEST-9003', 4, '2026-10-11 09:45:00');

-- Audit Logs
INSERT IGNORE INTO audit_logs (id, tenant_id, user_id, action, entity_type, entity_id, details, ip_address) VALUES
(1, 1, 3, 'CREATE_INVOICE', 'invoice', 1, 'Created invoice INV-2026-0001 for patient MRN-1001', '127.0.0.1'),
(2, 1, 2, 'COMPLETE_APPT',  'appointment', 1, 'Completed consultation for patient MRN-1001', '127.0.0.1'),
(3, 2, 4, 'CREATE_INVOICE', 'invoice', 4, 'Created invoice INV-2026-0004 for patient MRN-2001', '127.0.0.1');
