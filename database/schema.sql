CREATE DATABASE complaint_management;
USE complaint_management;
CREATE TABLE departments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) NOT NULL UNIQUE,
    description TEXT,
    contact_email VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    routing_rules JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    mobile_number VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL,
    state VARCHAR(100),
    preferred_language VARCHAR(50),
    department_id INT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (department_id)
        REFERENCES departments(id)
);
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE subcategories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    category_id INT NOT NULL,
    department_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (category_id)
        REFERENCES categories(id),

    FOREIGN KEY (department_id)
        REFERENCES departments(id)
);
CREATE TABLE complaints (
    id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_number VARCHAR(30) NOT NULL UNIQUE,

    citizen_id INT NOT NULL,
    department_id INT NOT NULL,
    assigned_officer_id INT,
    subcategory_id INT NOT NULL,

    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,

    priority VARCHAR(20) DEFAULT 'Medium',
    status VARCHAR(30) DEFAULT 'Submitted',

    ai_quality_score DECIMAL(5,2),
    ai_priority VARCHAR(20),
    ai_department_confidence DECIMAL(5,2),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL,

    FOREIGN KEY (citizen_id)
        REFERENCES users(id),

    FOREIGN KEY (department_id)
        REFERENCES departments(id),

    FOREIGN KEY (assigned_officer_id)
        REFERENCES users(id),

    FOREIGN KEY (subcategory_id)
        REFERENCES subcategories(id)
);
CREATE TABLE attachments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    uploaded_by INT NOT NULL,

    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(100),
    file_size BIGINT,
    storage_path VARCHAR(500) NOT NULL,

    is_deleted BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(id),

    FOREIGN KEY (uploaded_by)
        REFERENCES users(id)
);
CREATE TABLE complaint_status_history (
    id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    changed_by INT NOT NULL,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(id),

    FOREIGN KEY (changed_by)
        REFERENCES users(id)
);
CREATE TABLE internal_notes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    officer_id INT NOT NULL,

    note TEXT NOT NULL,
    is_internal BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(id),

    FOREIGN KEY (officer_id)
        REFERENCES users(id)
);
CREATE TABLE notifications (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    complaint_id INT,
    notification_type VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP NULL,

    FOREIGN KEY (user_id)
        REFERENCES users(id),

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(id)
);
CREATE TABLE knowledge_documents (
    id INT PRIMARY KEY AUTO_INCREMENT,
    department_id INT NOT NULL,

    title VARCHAR(255) NOT NULL,
    document_type VARCHAR(50),
    source VARCHAR(255),
    version VARCHAR(30),
    content TEXT NOT NULL,

    is_active BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (department_id)
        REFERENCES departments(id)
);
CREATE TABLE ai_decision_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT NOT NULL,
    officer_id INT,

    ai_feature VARCHAR(100) NOT NULL,
    ai_prediction TEXT,
    confidence_score DECIMAL(5,2),

    officer_action VARCHAR(50),
    officer_override BOOLEAN DEFAULT FALSE,
    officer_reason TEXT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    metadata JSON,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(id),

    FOREIGN KEY (officer_id)
        REFERENCES users(id)
);
CREATE TABLE audit_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,

    user_id INT NOT NULL,

    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    resource_id INT,

    previous_value JSON,
    new_value JSON,

    ip_address VARCHAR(45),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES users(id)
);
SHOW TABLES;
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'complaint_management'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

ALTER TABLE complaints
ADD CONSTRAINT fk_complaints_assigned_officer
FOREIGN KEY (assigned_officer_id)
REFERENCES users(id);

ALTER TABLE attachments
ADD CONSTRAINT fk_attachments_complaint
FOREIGN KEY (complaint_id)
REFERENCES complaints(id);
ALTER TABLE attachments
ADD CONSTRAINT fk_attachments_uploaded_by
FOREIGN KEY (uploaded_by)
REFERENCES users(id);

ALTER TABLE complaint_status_history
ADD CONSTRAINT fk_status_history_complaint
FOREIGN KEY (complaint_id)
REFERENCES complaints(id);
ALTER TABLE complaint_status_history
ADD CONSTRAINT fk_status_history_changed_by
FOREIGN KEY (changed_by)
REFERENCES users(id);

ALTER TABLE audit_logs
ADD CONSTRAINT fk_audit_logs_user
FOREIGN KEY (user_id)
REFERENCES users(id);

ALTER TABLE attachments
DROP FOREIGN KEY fk_attachments_complaint;

ALTER TABLE attachments
DROP FOREIGN KEY fk_attachments_uploaded_by;

ALTER TABLE audit_logs
DROP FOREIGN KEY fk_audit_logs_user;

ALTER TABLE complaint_status_history
DROP FOREIGN KEY fk_status_history_changed_by;

ALTER TABLE complaints
DROP FOREIGN KEY fk_complaints_assigned_officer;

ALTER TABLE complaint_status_history
DROP FOREIGN KEY fk_status_history_complaint;

INSERT INTO departments
(name, code, description, contact_email, is_active, routing_rules)
VALUES
('Water Supply', 'WATER',
 'Handles water supply, leakage and pipeline related complaints.',
 'water@city.gov', TRUE,
 '{"keywords":["water","leakage","pipeline","supply"]}'),

('Electricity', 'ELEC',
 'Handles electricity, streetlight and power related complaints.',
 'electricity@city.gov', TRUE,
 '{"keywords":["electricity","streetlight","power","transformer"]}'),

('Sanitation', 'SAN',
 'Handles garbage collection, drainage and sanitation complaints.',
 'sanitation@city.gov', TRUE,
 '{"keywords":["garbage","waste","drainage","sanitation"]}'),

('Roads and Transport', 'ROAD',
 'Handles roads, potholes, traffic and public transport complaints.',
 'roads@city.gov', TRUE,
 '{"keywords":["road","pothole","traffic","transport"]}');
 
 SELECT* FROM departments;
 
 INSERT INTO categories
(name, description, is_active)
VALUES
('Water Issues',
 'Complaints related to water supply, leakage and pipelines.',
 TRUE),

('Electricity Issues',
 'Complaints related to electricity, power supply and streetlights.',
 TRUE),

('Sanitation Issues',
 'Complaints related to garbage, waste disposal and drainage.',
 TRUE),

('Road Issues',
 'Complaints related to roads, potholes, traffic and transport.',
 TRUE);
 
 SELECT * FROM categories;
 
 INSERT INTO subcategories
(category_id, department_id, name, description, is_active)
VALUES
(1, 1, 'Water Leakage',
 'Complaints about leaking water pipelines or public water infrastructure.',
 TRUE),

(1, 1, 'Water Supply',
 'Complaints about interruption or shortage of water supply.',
 TRUE),

(2, 2, 'Power Outage',
 'Complaints about electricity supply interruptions.',
 TRUE),

(2, 2, 'Streetlight',
 'Complaints about damaged or non-functional streetlights.',
 TRUE),

(3, 3, 'Garbage Collection',
 'Complaints about missed or irregular garbage collection.',
 TRUE),

(3, 3, 'Drainage',
 'Complaints about blocked or overflowing drainage systems.',
 TRUE),

(4, 4, 'Pothole',
 'Complaints about potholes and damaged roads.',
 TRUE),

(4, 4, 'Traffic Issues',
 'Complaints related to traffic management and road congestion.',
 TRUE);
 
 SELECT* FROM subcategories ;
 
 INSERT INTO users
(full_name, email, mobile_number, password_hash, role, state,
 preferred_language, department_id, is_active)
VALUES
('Rahul Sharma', 'rahul.sharma@gmail.com', '9876543210',
 '$2b$12$dummyhash001', 'citizen', 'Delhi',
 'English', NULL, TRUE),

('Priya Verma', 'priya.verma@gmail.com', '9876543211',
 '$2b$12$dummyhash002', 'citizen', 'Delhi',
 'Hindi', NULL, TRUE),

('Amit Kumar', 'amit.kumar@city.gov', '9876543212',
 '$2b$12$dummyhash003', 'officer', 'Delhi',
 'English', 1, TRUE),

('Neha Singh', 'neha.singh@city.gov', '9876543213',
 '$2b$12$dummyhash004', 'officer', 'Delhi',
 'Hindi', 2, TRUE),

('Rohit Mehta', 'rohit.mehta@city.gov', '9876543214',
 '$2b$12$dummyhash005', 'officer', 'Delhi',
 'English', 3, TRUE),

('Anjali Gupta', 'anjali.gupta@city.gov', '9876543215',
 '$2b$12$dummyhash006', 'officer', 'Delhi',
 'English', 4, TRUE),

('System Admin', 'admin@city.gov', '9876543216',
 '$2b$12$dummyhash007', 'admin', 'Delhi',
 'English', NULL, TRUE);
 SELECT id, full_name, email, role, department_id, is_active
FROM users;

INSERT INTO complaints
(
    complaint_number,
    citizen_id,
    department_id,
    assigned_officer_id,
    subcategory_id,
    title,
    description,
    priority,
    status,
    ai_quality_score,
    ai_priority,
    ai_department_confidence
)
VALUES

(
    'CMP-2026-0001',
    1,
    1,
    3,
    1,
    'Water pipeline leakage',
    'A major water pipeline is leaking near the main road and wasting a large amount of water.',
    'High',
    'Assigned',
    92.50,
    'High',
    95.00
),

(
    'CMP-2026-0002',
    2,
    2,
    4,
    3,
    'Power outage in residential area',
    'Electricity has been unavailable in the area since last night.',
    'High',
    'In Progress',
    88.00,
    'High',
    91.50
),

(
    'CMP-2026-0003',
    1,
    3,
    5,
    5,
    'Garbage not collected',
    'Garbage has not been collected for the last three days and waste is accumulating.',
    'Medium',
    'Submitted',
    90.00,
    'Medium',
    94.00
),

(
    'CMP-2026-0004',
    2,
    4,
    6,
    7,
    'Large pothole on main road',
    'A large pothole has developed on the main road and is creating problems for vehicles.',
    'High',
    'Assigned',
    93.00,
    'High',
    96.50
);
SELECT
    id,
    complaint_number,
    citizen_id,
    department_id,
    assigned_officer_id,
    subcategory_id,
    title,
    priority,
    status
FROM complaints;

INSERT INTO attachments
(complaint_id, uploaded_by, file_name, file_type, file_size, storage_path, is_deleted)
VALUES
(1, 1, 'water_leakage.jpg', 'image/jpeg', 245760,
 '/uploads/complaints/1/water_leakage.jpg', FALSE),

(1, 3, 'pipeline_report.pdf', 'application/pdf', 524288,
 '/uploads/complaints/1/pipeline_report.pdf', FALSE),

(2, 2, 'power_outage.jpg', 'image/jpeg', 318400,
 '/uploads/complaints/2/power_outage.jpg', FALSE),

(4, 2, 'road_pothole.jpg', 'image/jpeg', 412300,
 '/uploads/complaints/4/road_pothole.jpg', FALSE);
 SELECT
    id,
    complaint_id,
    uploaded_by,
    file_name,
    file_type,
    file_size,
    is_deleted
FROM attachments;

INSERT INTO complaint_status_history
(complaint_id, old_status, new_status, changed_by, comment)
VALUES
(1, 'Submitted', 'Assigned', 3,
 'Complaint assigned to the Water Supply officer.'),

(1, 'Assigned', 'In Progress', 3,
 'Officer has started investigating the water pipeline leakage.'),

(2, 'Submitted', 'Assigned', 4,
 'Complaint assigned to the Electricity officer.'),

(2, 'Assigned', 'In Progress', 4,
 'Electricity team is investigating the power outage.'),

(3, 'Submitted', 'Assigned', 5,
 'Complaint assigned to the Sanitation officer.'),

(4, 'Submitted', 'Assigned', 6,
 'Complaint assigned to the Roads and Transport officer.'),

(4, 'Assigned', 'In Progress', 6,
 'Road inspection has been initiated.');
 SELECT
    id,
    complaint_id,
    old_status,
    new_status,
    changed_by,
    comment,
    created_at
FROM complaint_status_history
ORDER BY complaint_id, id;

INSERT INTO internal_notes
(complaint_id, officer_id, note)
VALUES
(1, 3,
 'Inspected the reported pipeline leakage. Leakage appears to be from a damaged underground joint.'),

(1, 3,
 'Repair team has been informed and temporary water diversion is being arranged.'),

(2, 4,
 'Checked the local transformer and found a possible supply fault. Technical team has been notified.'),

(3, 5,
 'Garbage collection vehicle missed this location for the last two scheduled rounds.'),

(4, 6,
 'Site inspection confirms a large pothole near the main road intersection. Repair request has been raised.');
 SELECT
    id,
    complaint_id,
    officer_id,
    note,
    created_at
FROM internal_notes
ORDER BY complaint_id, id;

INSERT INTO notifications
(user_id, complaint_id, notification_type, title, message, is_read)
VALUES
(1, 1, 'STATUS_UPDATE',
 'Complaint Status Updated',
 'Your water pipeline leakage complaint has been assigned to the Water Supply department.',
 FALSE),

(1, 1, 'STATUS_UPDATE',
 'Complaint In Progress',
 'Your complaint is now being investigated by the Water Supply officer.',
 FALSE),

(2, 2, 'STATUS_UPDATE',
 'Complaint Assigned',
 'Your electricity complaint has been assigned to the Electricity department.',
 TRUE),

(2, 4, 'STATUS_UPDATE',
 'Complaint Assigned',
 'Your road pothole complaint has been assigned to the Roads and Transport department.',
 FALSE),

(1, 3, 'COMPLAINT_UPDATE',
 'Complaint Received',
 'Your garbage collection complaint has been received and assigned for processing.',
 TRUE);
 SELECT
    id,
    user_id,
    complaint_id,
    notification_type,
    title,
    is_read,
    created_at,
    read_at
FROM notifications
ORDER BY id;

INSERT INTO knowledge_documents
(department_id, title, document_type, source, version, content, is_active)
VALUES
(1,
 'Water Leakage Handling Guidelines',
 'SOP',
 'Water Supply Department',
 '1.0',
 'Water leakage complaints should be inspected within 24 hours. Major pipeline leaks should be temporarily isolated and forwarded to the repair team.',
 TRUE),

(2,
 'Electricity Complaint Resolution Guide',
 'SOP',
 'Electricity Department',
 '1.0',
 'Electricity outage complaints should be checked for transformer faults, supply interruptions and local wiring issues before assigning a repair team.',
 TRUE),

(3,
 'Garbage Collection Policy',
 'Policy',
 'Sanitation Department',
 '2.0',
 'Garbage collection complaints should be verified against the collection schedule. Missed collection complaints should be forwarded to the responsible sanitation team.',
 TRUE),

(4,
 'Road and Pothole Repair Guidelines',
 'SOP',
 'Roads and Transport Department',
 '1.0',
 'Pothole complaints should be inspected for road damage severity. High-risk potholes near major roads should be prioritized for immediate repair.',
 TRUE);
 SELECT
    id,
    department_id,
    title,
    document_type,
    source,
    version,
    is_active
FROM knowledge_documents;

INSERT INTO ai_decision_logs
(
    complaint_id,
    officer_id,
    ai_feature,
    ai_prediction,
    confidence_score,
    officer_action,
    officer_override,
    officer_reason,
    metadata
)
VALUES
(
    1,
    3,
    'Department Classification',
    'Water Supply',
    95.00,
    'Accepted',
    FALSE,
    NULL,
    '{"model":"complaint-classifier-v1","keywords":["water","pipeline","leakage"]}'
),

(
    2,
    4,
    'Department Classification',
    'Electricity',
    91.50,
    'Accepted',
    FALSE,
    NULL,
    '{"model":"complaint-classifier-v1","keywords":["power","electricity","outage"]}'
),

(
    3,
    5,
    'Department Classification',
    'Sanitation',
    94.00,
    'Accepted',
    FALSE,
    NULL,
    '{"model":"complaint-classifier-v1","keywords":["garbage","collection","waste"]}'
),

(
    4,
    6,
    'Priority Classification',
    'High',
    96.50,
    'Accepted',
    FALSE,
    NULL,
    '{"model":"priority-classifier-v1","keywords":["large","pothole","main road"]}'
);
SELECT
    id,
    complaint_id,
    officer_id,
    ai_feature,
    ai_prediction,
    confidence_score,
    officer_action,
    officer_override,
    officer_reason
FROM ai_decision_logs;

INSERT INTO audit_logs
(
    user_id,
    action,
    resource_type,
    resource_id,
    previous_value,
    new_value,
    ip_address
)
VALUES
(
    3,
    'UPDATE',
    'COMPLAINT',
    1,
    '{"status":"Assigned"}',
    '{"status":"In Progress"}',
    '192.168.1.10'
),

(
    4,
    'UPDATE',
    'COMPLAINT',
    2,
    '{"status":"Assigned"}',
    '{"status":"In Progress"}',
    '192.168.1.11'
),

(
    5,
    'UPDATE',
    'COMPLAINT',
    3,
    '{"status":"Submitted"}',
    '{"status":"Assigned"}',
    '192.168.1.12'
),

(
    6,
    'UPDATE',
    'COMPLAINT',
    4,
    '{"status":"Assigned"}',
    '{"status":"In Progress"}',
    '192.168.1.13'
),

(
    7,
    'UPDATE',
    'KNOWLEDGE_DOCUMENT',
    1,
    '{"version":"0.9"}',
    '{"version":"1.0"}',
    '192.168.1.20'
);
SELECT
    id,
    user_id,
    action,
    resource_type,
    resource_id,
    previous_value,
    new_value,
    ip_address,
    created_at
FROM audit_logs
ORDER BY id;

SELECT 'departments' AS table_name, COUNT(*) AS records FROM departments
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'subcategories', COUNT(*) FROM subcategories
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'complaints', COUNT(*) FROM complaints
UNION ALL
SELECT 'attachments', COUNT(*) FROM attachments
UNION ALL
SELECT 'complaint_status_history', COUNT(*) FROM complaint_status_history
UNION ALL
SELECT 'internal_notes', COUNT(*) FROM internal_notes
UNION ALL
SELECT 'notifications', COUNT(*) FROM notifications
UNION ALL
SELECT 'knowledge_documents', COUNT(*) FROM knowledge_documents
UNION ALL
SELECT 'ai_decision_logs', COUNT(*) FROM ai_decision_logs
UNION ALL
SELECT 'audit_logs', COUNT(*) FROM audit_logs;

SELECT
    c.complaint_number,
    u.full_name AS citizen,
    d.name AS department,
    o.full_name AS assigned_officer,
    s.name AS subcategory,
    c.priority,
    c.status
FROM complaints c
JOIN users u
    ON c.citizen_id = u.id
JOIN departments d
    ON c.department_id = d.id
JOIN users o
    ON c.assigned_officer_id = o.id
JOIN subcategories s
    ON c.subcategory_id = s.id
ORDER BY c.id;

SELECT
    c.complaint_number,
    c.status AS current_status,
    h.new_status AS latest_history_status,
    h.created_at AS status_changed_at
FROM complaints c
JOIN complaint_status_history h
    ON h.complaint_id = c.id
WHERE h.id = (
    SELECT MAX(h2.id)
    FROM complaint_status_history h2
    WHERE h2.complaint_id = c.id
);

UPDATE complaints
SET status = 'In Progress'
WHERE id = 1;

UPDATE complaints
SET status = 'Assigned'
WHERE id = 3;

UPDATE complaints
SET status = 'In Progress'
WHERE id = 4;

SELECT
    c.complaint_number,
    c.title,
    d.name AS department,
    u.full_name AS officer,
    a.ai_feature,
    a.ai_prediction,
    a.confidence_score,
    a.officer_action,
    a.officer_override
FROM ai_decision_logs a
JOIN complaints c
    ON a.complaint_id = c.id
JOIN users u
    ON a.officer_id = u.id
JOIN departments d
    ON c.department_id = d.id
ORDER BY a.id;

SELECT
    n.id,
    c.complaint_number,
    u.full_name AS user_name,
    n.notification_type,
    n.title,
    n.is_read,
    n.created_at,
    n.read_at
FROM notifications n
JOIN users u
    ON n.user_id = u.id
JOIN complaints c
    ON n.complaint_id = c.id
ORDER BY n.id;

SET SQL_SAFE_UPDATES = 0;

UPDATE notifications
SET read_at = NOW()
WHERE is_read = 1	
  AND read_at IS NULL;

SET SQL_SAFE_UPDATES = 1;
  
  SELECT
    id,
    user_id,
    complaint_id,
    title,
    is_read,
    created_at,
    read_at
FROM notifications
ORDER BY id;

SELECT
    a.id,
    c.complaint_number,
    u.full_name AS uploaded_by,
    a.file_name,
    a.file_type,
    a.file_size,
    a.is_deleted
FROM attachments a
JOIN complaints c
    ON a.complaint_id = c.id
JOIN users u
    ON a.uploaded_by = u.id
ORDER BY a.id;
SET SQL_SAFE_UPDATES = 0;

DELETE FROM attachments
WHERE id IN (5, 6, 7, 8);

SET SQL_SAFE_UPDATES = 1;
SELECT
    id,
    complaint_id,
    uploaded_by,
    file_name,
    file_type,
    file_size,
    is_deleted
FROM attachments
ORDER BY id;

SELECT c.id, c.complaint_number, c.citizen_id
FROM complaints c
LEFT JOIN users u ON c.citizen_id = u.id
WHERE u.id IS NULL;

SELECT c.id, c.complaint_number, c.department_id
FROM complaints c
LEFT JOIN departments d ON c.department_id = d.id
WHERE d.id IS NULL;

SELECT c.id, c.complaint_number, c.assigned_officer_id
FROM complaints c
LEFT JOIN users u ON c.assigned_officer_id = u.id
WHERE u.id IS NULL;

SELECT c.id, c.complaint_number, c.subcategory_id
FROM complaints c
LEFT JOIN subcategories s ON c.subcategory_id = s.id
WHERE s.id IS NULL;

SELECT a.id, a.complaint_id
FROM attachments a
LEFT JOIN complaints c ON a.complaint_id = c.id
WHERE c.id IS NULL;

SELECT a.id, a.uploaded_by
FROM attachments a
LEFT JOIN users u ON a.uploaded_by = u.id
WHERE u.id IS NULL;

SELECT h.id, h.complaint_id
FROM complaint_status_history h
LEFT JOIN complaints c ON h.complaint_id = c.id
WHERE c.id IS NULL;

SELECT h.id, h.changed_by
FROM complaint_status_history h
LEFT JOIN users u ON h.changed_by = u.id
WHERE u.id IS NULL;

-- 1. Internal Notes → Officer
SELECT n.id, n.officer_id
FROM internal_notes n
LEFT JOIN users u ON n.officer_id = u.id
WHERE u.id IS NULL;


-- 2. Notifications → User
SELECT n.id, n.user_id
FROM notifications n
LEFT JOIN users u ON n.user_id = u.id
WHERE u.id IS NULL;


-- 3. Notifications → Complaint
SELECT n.id, n.complaint_id
FROM notifications n
LEFT JOIN complaints c ON n.complaint_id = c.id
WHERE c.id IS NULL;


-- 4. AI Decision Logs → Officer
SELECT a.id, a.officer_id
FROM ai_decision_logs a
LEFT JOIN users u ON a.officer_id = u.id
WHERE u.id IS NULL;


-- 5. Knowledge Documents → Department
SELECT k.id, k.department_id
FROM knowledge_documents k
LEFT JOIN departments d ON k.department_id = d.id
WHERE d.id IS NULL;

SELECT a.id, a.user_id
FROM audit_logs a
LEFT JOIN users u ON a.user_id = u.id
WHERE u.id IS NULL;

START TRANSACTION;

UPDATE complaints
SET priority = 'Low'
WHERE id = 1;

SELECT id, complaint_number, priority
FROM complaints
WHERE id = 1;

ROLLBACK;

SELECT id, complaint_number, priority
FROM complaints
WHERE id = 1;

START TRANSACTION;

UPDATE complaints
SET priority = 'Low'
WHERE id = 1;

SELECT id, complaint_number, priority
FROM complaints
WHERE id = 1;

COMMIT;

SELECT id, complaint_number, priority
FROM complaints
WHERE id = 1;

START TRANSACTION;

UPDATE complaints
SET priority = 'High'
WHERE id = 1;

SAVEPOINT before_status_change;

UPDATE complaints
SET status = 'Resolved'
WHERE id = 1;

SELECT id, complaint_number, priority, status
FROM complaints
WHERE id = 1;

ROLLBACK TO SAVEPOINT before_status_change;

SELECT id, complaint_number, priority, status
FROM complaints
WHERE id = 1;

COMMIT;

UPDATE complaints
SET priority = 'High'
WHERE id = 1;

SELECT id, complaint_number, priority
FROM complaints
WHERE id = 1;

UPDATE attachments
SET is_deleted = TRUE
WHERE id = 1;

SELECT id, file_name, is_deleted
FROM attachments
WHERE id = 1;

SELECT
    c.complaint_number,
    u.full_name AS citizen,
    d.name AS department,
    s.name AS subcategory,
    o.full_name AS officer,
    c.priority,
    c.status
FROM complaints c
JOIN users u
    ON c.citizen_id = u.id
JOIN departments d
    ON c.department_id = d.id
JOIN subcategories s
    ON c.subcategory_id = s.id
LEFT JOIN users o
    ON c.assigned_officer_id = o.id;
    
SELECT
d.name AS department,
COUNT(c.id) AS total_complaints
FROM departments d
LEFT JOIN complaints c
    ON d.id = c.department_id
GROUP BY d.id, d.name
ORDER BY total_complaints DESC;

SELECT
    complaint_number,
    title,
    priority
FROM complaints
WHERE priority = (
    SELECT priority
    FROM complaints
    WHERE id = 1
);

CREATE OR REPLACE VIEW complaint_overview AS
SELECT
    c.id,
    c.complaint_number,
    u.full_name AS citizen,
    d.name AS department,
    s.name AS subcategory,
    o.full_name AS assigned_officer,
    c.priority,
    c.status,
    c.created_at
FROM complaints c
JOIN users u
    ON c.citizen_id = u.id
JOIN departments d
    ON c.department_id = d.id
JOIN subcategories s
    ON c.subcategory_id = s.id
LEFT JOIN users o
    ON c.assigned_officer_id = o.id;
SELECT * FROM complaint_overview;