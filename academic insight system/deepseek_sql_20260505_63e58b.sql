-- ============================================================
-- ACADEMIC INSIGHT SYSTEM — Complete Database Setup
-- MySQL 8.0+ Compatible with PL/SQL Features
-- Run this in MySQL Workbench:
--   File → Open SQL Script → Select this file → Execute (Ctrl+Shift+Enter)
-- ============================================================

-- Drop and recreate database
DROP DATABASE IF EXISTS student_insight;
CREATE DATABASE student_insight CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_insight;

-- ============================================================
-- TABLE CREATION
-- ============================================================

CREATE TABLE students (
    student_id   INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    branch       VARCHAR(60)  NOT NULL,
    semester     TINYINT      NOT NULL CHECK (semester BETWEEN 1 AND 8),
    contact_no   VARCHAR(15)  UNIQUE
);

CREATE TABLE subjects (
    subject_id   INT AUTO_INCREMENT PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL,
    credits      TINYINT NOT NULL CHECK (credits BETWEEN 1 AND 5)
);

CREATE TABLE enrollments (
    enroll_id  INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    UNIQUE (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

CREATE TABLE assessments (
    assessment_id   INT AUTO_INCREMENT PRIMARY KEY,
    subject_id      INT NOT NULL,
    assessment_type ENUM('Quiz','Mid-Term','End-Term','Assignment','Lab') NOT NULL,
    max_marks       DECIMAL(5,2) NOT NULL,
    assessment_date DATE NOT NULL,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

CREATE TABLE marks (
    mark_id       INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    assessment_id INT NOT NULL,
    obtained_marks DECIMAL(5,2) NOT NULL,
    UNIQUE (student_id, assessment_id),
    CHECK (obtained_marks >= 0),
    FOREIGN KEY (student_id)    REFERENCES students(student_id)   ON DELETE CASCADE,
    FOREIGN KEY (assessment_id) REFERENCES assessments(assessment_id) ON DELETE CASCADE
);

CREATE TABLE attendance (
    attendance_id        INT AUTO_INCREMENT PRIMARY KEY,
    student_id           INT NOT NULL,
    subject_id           INT NOT NULL,
    attendance_percentage DECIMAL(5,2) NOT NULL CHECK (attendance_percentage BETWEEN 0 AND 100),
    UNIQUE (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- Log table for tracking changes
CREATE TABLE student_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    action VARCHAR(50),
    action_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details VARCHAR(200)
);

-- ============================================================
-- INSERT SAMPLE DATA
-- ============================================================

-- STUDENTS (40 students across branches)
INSERT INTO students (name, branch, semester, contact_no) VALUES
-- Computer Science Sem 3 (1-7)
('Aarav Sharma',      'Computer Science',    3, '9876543210'),
('Priya Mehta',       'Computer Science',    3, '9876543211'),
('Rohan Verma',       'Computer Science',    3, '9876543212'),
('Sneha Kapoor',      'Computer Science',    3, '9876543213'),
('Arjun Singh',       'Computer Science',    3, '9876543214'),
('Dev Patel',         'Computer Science',    3, '9876543230'),
('Kavya Reddy',       'Computer Science',    3, '9876543231'),
-- Electronics Sem 3 (8-13)
('Divya Nair',        'Electronics',         3, '9876543215'),
('Karan Gupta',       'Electronics',         3, '9876543216'),
('Meera Joshi',       'Electronics',         3, '9876543217'),
('Nikhil Patel',      'Electronics',         3, '9876543218'),
('Pooja Reddy',       'Electronics',         3, '9876543219'),
('Ravi Kumar',        'Electronics',         3, '9876543232'),
-- Mechanical Sem 3 (14-18)
('Rahul Bose',        'Mechanical',          3, '9876543220'),
('Sanya Malik',       'Mechanical',          3, '9876543221'),
('Tarun Khanna',      'Mechanical',          3, '9876543222'),
('Usha Iyer',         'Mechanical',          3, '9876543223'),
('Vikram Singh',      'Mechanical',          3, '9876543233'),
-- Civil Sem 3 (19-22)
('Varun Agarwal',     'Civil',               3, '9876543224'),
('Waqar Ahmed',       'Civil',               3, '9876543225'),
('Xenia D''Souza',    'Civil',               3, '9876543226'),
('Zara Khan',         'Civil',               3, '9876543234'),
-- Computer Science Sem 5 (23-26)
('Yashika Choudhary', 'Computer Science',    5, '9876543227'),
('Ananya Pillai',     'Computer Science',    5, '9876543229'),
('Harsh Gupta',       'Computer Science',    5, '9876543235'),
('Ishita Sharma',     'Computer Science',    5, '9876543236'),
-- Electronics Sem 5 (27-28)
('Zaid Khan',         'Electronics',         5, '9876543228'),
('Bhavna Joshi',      'Electronics',         5, '9876543237'),
-- Mechanical Sem 5 (29-30)
('Chirag Malhotra',   'Mechanical',          5, '9876543238'),
('Deepika Singh',     'Mechanical',          5, '9876543239'),
-- Civil Sem 5 (31)
('Esha Patel',        'Civil',               5, '9876543240'),
-- Information Technology Sem 3 (32-35)
('Farhan Ali',        'Information Technology', 3, '9876543241'),
('Gauri Deshmukh',    'Information Technology', 3, '9876543242'),
('Hemant Joshi',      'Information Technology', 3, '9876543243'),
('Isha Reddy',        'Information Technology', 3, '9876543244'),
-- Biotechnology Sem 3 (36-39)
('Jay Singh',         'Biotechnology',          3, '9876543245'),
('Kriti Sharma',      'Biotechnology',          3, '9876543246'),
('Lakshay Gupta',     'Biotechnology',          3, '9876543247'),
('Megha Patel',       'Biotechnology',          3, '9876543248');

-- SUBJECTS (10 subjects)
INSERT INTO subjects (subject_name, credits) VALUES
('Database Management Systems', 4),
('Data Structures & Algorithms', 4),
('Operating Systems',            4),
('Computer Networks',            3),
('Mathematics III',              4),
('Digital Electronics',          3),
('Software Engineering',         3),
('Artificial Intelligence',      3),
('Machine Learning',             3),
('Web Technologies',             3);

-- ENROLLMENTS
-- CS sem 3 students (1-7) → subjects 1-5, 8
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Computer Science' AND s.semester = 3 
AND sub.subject_id IN (1,2,3,4,5,8);

-- Electronics sem 3 (8-13) → subjects 1,4,5,6,10
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Electronics' AND s.semester = 3 
AND sub.subject_id IN (1,4,5,6,10);

-- Mechanical sem 3 (14-18) → subjects 3,5,6,10
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Mechanical' AND s.semester = 3 
AND sub.subject_id IN (3,5,6,10);

-- Civil sem 3 (19-22) → subjects 3,5,7
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Civil' AND s.semester = 3 
AND sub.subject_id IN (3,5,7);

-- Senior CS sem 5 (23-26) → subjects 1,2,3,7,9
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Computer Science' AND s.semester = 5 
AND sub.subject_id IN (1,2,3,7,9);

-- Senior Electronics sem 5 (27-28) → subjects 1,4,6,7,8
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Electronics' AND s.semester = 5 
AND sub.subject_id IN (1,4,6,7,8);

-- Senior Mechanical sem 5 (29-30) → subjects 3,5,8,10
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Mechanical' AND s.semester = 5 
AND sub.subject_id IN (3,5,8,10);

-- Civil sem 5 (31) → subjects 3,5,9
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Civil' AND s.semester = 5 
AND sub.subject_id IN (3,5,9);

-- IT sem 3 (32-35) → subjects 1,2,4,10
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Information Technology' AND s.semester = 3 
AND sub.subject_id IN (1,2,4,10);

-- Biotechnology sem 3 (36-39) → subjects 5,8,10
INSERT INTO enrollments (student_id, subject_id)
SELECT s.student_id, sub.subject_id
FROM students s, subjects sub
WHERE s.branch = 'Biotechnology' AND s.semester = 3 
AND sub.subject_id IN (5,8,10);

-- ASSESSMENTS (3 per subject = 30 total)
INSERT INTO assessments (subject_id, assessment_type, max_marks, assessment_date) VALUES
-- DBMS (1)
(1,'Quiz',     20, '2025-08-15'),
(1,'Mid-Term', 50, '2025-09-20'),
(1,'End-Term',100, '2025-11-25'),
-- DSA (2)
(2,'Quiz',     20, '2025-08-16'),
(2,'Mid-Term', 50, '2025-09-21'),
(2,'End-Term',100, '2025-11-26'),
-- OS (3)
(3,'Quiz',     20, '2025-08-17'),
(3,'Mid-Term', 50, '2025-09-22'),
(3,'End-Term',100, '2025-11-27'),
-- CN (4)
(4,'Quiz',     20, '2025-08-18'),
(4,'Mid-Term', 50, '2025-09-23'),
(4,'End-Term',100, '2025-11-28'),
-- Math (5)
(5,'Quiz',     20, '2025-08-19'),
(5,'Mid-Term', 50, '2025-09-24'),
(5,'End-Term',100, '2025-11-29'),
-- Digital (6)
(6,'Quiz',     20, '2025-08-20'),
(6,'Mid-Term', 50, '2025-09-25'),
(6,'End-Term',100, '2025-11-30'),
-- SE (7)
(7,'Quiz',     20, '2025-08-21'),
(7,'Mid-Term', 50, '2025-09-26'),
(7,'End-Term',100, '2025-12-01'),
-- AI (8)
(8,'Quiz',     20, '2025-08-22'),
(8,'Mid-Term', 50, '2025-09-27'),
(8,'End-Term',100, '2025-12-02'),
-- ML (9)
(9,'Quiz',     20, '2025-08-23'),
(9,'Mid-Term', 50, '2025-09-28'),
(9,'End-Term',100, '2025-12-03'),
-- Web Tech (10)
(10,'Quiz',    20, '2025-08-24'),
(10,'Mid-Term',50, '2025-09-29'),
(10,'End-Term',100,'2025-12-04');

-- ============================================================
-- STORED PROCEDURE: Generate marks using CURSOR
-- ============================================================
DELIMITER $$

CREATE PROCEDURE sp_generate_marks()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_student_id INT;
    DECLARE v_subject_id INT;
    DECLARE v_assessment_id INT;
    DECLARE v_max_marks DECIMAL(5,2);
    DECLARE v_obtained DECIMAL(5,2);
    
    -- CURSOR for each enrollment
    DECLARE cur_marks CURSOR FOR 
        SELECT e.student_id, e.subject_id
        FROM enrollments e
        ORDER BY e.student_id, e.subject_id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN cur_marks;
    
    read_loop: LOOP
        FETCH cur_marks INTO v_student_id, v_subject_id;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- For each assessment of this subject
        BEGIN
            DECLARE done_assessment INT DEFAULT FALSE;
            DECLARE cur_assessment CURSOR FOR 
                SELECT assessment_id, max_marks 
                FROM assessments 
                WHERE subject_id = v_subject_id;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_assessment = TRUE;
            
            OPEN cur_assessment;
            
            assessment_loop: LOOP
                FETCH cur_assessment INTO v_assessment_id, v_max_marks;
                
                IF done_assessment THEN
                    LEAVE assessment_loop;
                END IF;
                
                -- Random marks between 35% and 98%
                SET v_obtained = ROUND(v_max_marks * (0.35 + RAND() * 0.63), 1);
                
                -- Insert if not exists
                INSERT IGNORE INTO marks (student_id, assessment_id, obtained_marks) 
                VALUES (v_student_id, v_assessment_id, v_obtained);
                
            END LOOP assessment_loop;
            
            CLOSE cur_assessment;
        END;
        
    END LOOP read_loop;
    
    CLOSE cur_marks;
    
    SELECT CONCAT('Marks generated for ', COUNT(DISTINCT student_id), ' students') AS result 
    FROM marks;
END$$

DELIMITER ;

-- Execute the procedure
CALL sp_generate_marks();
DROP PROCEDURE IF EXISTS sp_generate_marks;

-- ============================================================
-- STORED PROCEDURE: Generate attendance using CURSOR
-- ============================================================
DELIMITER $$

CREATE PROCEDURE sp_generate_attendance()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_student_id INT;
    DECLARE v_subject_id INT;
    DECLARE v_attendance DECIMAL(5,2);
    
    -- CURSOR for each enrollment
    DECLARE cur_att CURSOR FOR 
        SELECT student_id, subject_id 
        FROM enrollments 
        ORDER BY student_id, subject_id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN cur_att;
    
    att_loop: LOOP
        FETCH cur_att INTO v_student_id, v_subject_id;
        
        IF done THEN
            LEAVE att_loop;
        END IF;
        
        -- Random attendance between 45% and 100%
        SET v_attendance = ROUND(45 + RAND() * 55, 1);
        
        INSERT IGNORE INTO attendance (student_id, subject_id, attendance_percentage)
        VALUES (v_student_id, v_subject_id, v_attendance);
        
    END LOOP att_loop;
    
    CLOSE cur_att;
    
    SELECT CONCAT('Attendance generated for ', COUNT(*), ' records') AS result 
    FROM attendance;
END$$

DELIMITER ;

-- Execute the procedure
CALL sp_generate_attendance();
DROP PROCEDURE IF EXISTS sp_generate_attendance;

-- ============================================================
-- STORED FUNCTION: Calculate student overall percentage
-- ============================================================
DELIMITER $$

CREATE FUNCTION fn_student_overall_pct(p_student_id INT) 
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_pct DECIMAL(5,2);
    
    SELECT ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2)
    INTO v_pct
    FROM marks m
    JOIN assessments a ON m.assessment_id = a.assessment_id
    WHERE m.student_id = p_student_id;
    
    RETURN IFNULL(v_pct, 0);
END$$

DELIMITER ;

-- ============================================================
-- STORED FUNCTION: Get student rank
-- ============================================================
DELIMITER $$

CREATE FUNCTION fn_student_rank(p_student_id INT) 
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_rank INT;
    DECLARE v_avg DECIMAL(5,2);
    
    SET v_avg = fn_student_overall_pct(p_student_id);
    
    SELECT COUNT(*) + 1 INTO v_rank
    FROM (
        SELECT student_id, 
               ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2) AS avg_p
        FROM marks m 
        JOIN assessments a ON m.assessment_id = a.assessment_id
        GROUP BY student_id
        HAVING avg_p > v_avg
    ) t;
    
    RETURN v_rank;
END$$

DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: Get subject-wise report using CURSOR
-- ============================================================
DELIMITER $$

CREATE PROCEDURE sp_student_subject_report(IN p_student_id INT)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_subject_name VARCHAR(100);
    DECLARE v_avg_pct DECIMAL(5,2);
    DECLARE v_attendance DECIMAL(5,2);
    DECLARE v_grade VARCHAR(20);
    
    -- CURSOR for subject-wise performance
    DECLARE cur_report CURSOR FOR
        SELECT 
            sub.subject_name,
            ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2) AS avg_pct,
            att.attendance_percentage
        FROM enrollments e
        JOIN marks m ON e.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id 
            AND a.subject_id = e.subject_id
        JOIN subjects sub ON e.subject_id = sub.subject_id
        LEFT JOIN attendance att ON att.student_id = e.student_id 
            AND att.subject_id = e.subject_id
        WHERE e.student_id = p_student_id
        GROUP BY sub.subject_name, att.attendance_percentage
        ORDER BY avg_pct DESC;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Create temporary table
    DROP TEMPORARY TABLE IF EXISTS temp_subject_report;
    CREATE TEMPORARY TABLE temp_subject_report (
        subject_name VARCHAR(100),
        avg_percentage DECIMAL(5,2),
        attendance DECIMAL(5,2),
        grade VARCHAR(20)
    );
    
    OPEN cur_report;
    
    read_loop: LOOP
        FETCH cur_report INTO v_subject_name, v_avg_pct, v_attendance;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Grade assignment
        IF v_avg_pct >= 90 THEN
            SET v_grade = 'A+';
        ELSEIF v_avg_pct >= 80 THEN
            SET v_grade = 'A';
        ELSEIF v_avg_pct >= 70 THEN
            SET v_grade = 'B+';
        ELSEIF v_avg_pct >= 60 THEN
            SET v_grade = 'B';
        ELSEIF v_avg_pct >= 50 THEN
            SET v_grade = 'C';
        ELSE
            SET v_grade = 'F';
        END IF;
        
        INSERT INTO temp_subject_report VALUES 
        (v_subject_name, v_avg_pct, IFNULL(v_attendance, 0), v_grade);
        
    END LOOP read_loop;
    
    CLOSE cur_report;
    
    -- Return results
    SELECT * FROM temp_subject_report ORDER BY avg_percentage DESC;
    DROP TEMPORARY TABLE temp_subject_report;
END$$

DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: Get weak students using CURSOR
-- ============================================================
DELIMITER $$

CREATE PROCEDURE sp_get_weak_students(
    IN p_score_threshold DECIMAL(5,2),
    IN p_att_threshold DECIMAL(5,2)
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_student_id INT;
    DECLARE v_name VARCHAR(100);
    DECLARE v_branch VARCHAR(60);
    DECLARE v_semester INT;
    DECLARE v_avg_pct DECIMAL(5,2);
    DECLARE v_avg_att DECIMAL(5,2);
    
    -- CURSOR for weak students
    DECLARE cur_weak CURSOR FOR
        SELECT 
            s.student_id,
            s.name,
            s.branch,
            s.semester,
            ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2) AS avg_pct,
            ROUND(AVG(att.attendance_percentage), 2) AS avg_att
        FROM students s
        JOIN marks m ON s.student_id = m.student_id
        JOIN assessments a ON m.assessment_id = a.assessment_id
        JOIN attendance att ON s.student_id = att.student_id
        GROUP BY s.student_id, s.name, s.branch, s.semester
        HAVING avg_pct < p_score_threshold OR avg_att < p_att_threshold
        ORDER BY avg_pct ASC;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Create temporary table
    DROP TEMPORARY TABLE IF EXISTS temp_weak_students;
    CREATE TEMPORARY TABLE temp_weak_students (
        student_id INT,
        name VARCHAR(100),
        branch VARCHAR(60),
        semester INT,
        avg_score DECIMAL(5,2),
        avg_attendance DECIMAL(5,2)
    );
    
    OPEN cur_weak;
    
    weak_loop: LOOP
        FETCH cur_weak INTO v_student_id, v_name, v_branch, v_semester, v_avg_pct, v_avg_att;
        
        IF done THEN
            LEAVE weak_loop;
        END IF;
        
        INSERT INTO temp_weak_students VALUES 
        (v_student_id, v_name, v_branch, v_semester, v_avg_pct, v_avg_att);
        
    END LOOP weak_loop;
    
    CLOSE cur_weak;
    
    SELECT * FROM temp_weak_students;
    DROP TEMPORARY TABLE temp_weak_students;
END$$

DELIMITER ;

-- ============================================================
-- STORED PROCEDURE: Get branch-wise analysis using CURSOR
-- ============================================================
DELIMITER $$

CREATE PROCEDURE sp_branch_analysis()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_branch VARCHAR(60);
    DECLARE v_total_students INT;
    DECLARE v_avg_score DECIMAL(5,2);
    DECLARE v_avg_attendance DECIMAL(5,2);
    DECLARE v_passing_percentage DECIMAL(5,2);
    
    DECLARE cur_branch CURSOR FOR
        SELECT DISTINCT branch FROM students ORDER BY branch;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    DROP TEMPORARY TABLE IF EXISTS temp_branch_analysis;
    CREATE TEMPORARY TABLE temp_branch_analysis (
        branch VARCHAR(60),
        total_students INT,
        avg_score DECIMAL(5,2),
        avg_attendance DECIMAL(5,2),
        passing_percentage DECIMAL(5,2)
    );
    
    OPEN cur_branch;
    
    branch_loop: LOOP
        FETCH cur_branch INTO v_branch;
        
        IF done THEN
            LEAVE branch_loop;
        END IF;
        
        -- Get stats for this branch
        SELECT 
            COUNT(DISTINCT s.student_id),
            ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2),
            ROUND(AVG(att.attendance_percentage), 2)
        INTO v_total_students, v_avg_score, v_avg_attendance
        FROM students s
        LEFT JOIN marks m ON s.student_id = m.student_id
        LEFT JOIN assessments a ON m.assessment_id = a.assessment_id
        LEFT JOIN attendance att ON s.student_id = att.student_id
        WHERE s.branch = v_branch;
        
        -- Calculate passing percentage (>50%)
        SELECT 
            ROUND(COUNT(DISTINCT CASE WHEN avg_pct >= 50 THEN student_id END) / 
                  COUNT(DISTINCT student_id) * 100, 2)
        INTO v_passing_percentage
        FROM (
            SELECT s.student_id, AVG(m.obtained_marks / a.max_marks * 100) AS avg_pct
            FROM students s
            JOIN marks m ON s.student_id = m.student_id
            JOIN assessments a ON m.assessment_id = a.assessment_id
            WHERE s.branch = v_branch
            GROUP BY s.student_id
        ) t;
        
        INSERT INTO temp_branch_analysis VALUES 
        (v_branch, v_total_students, v_avg_score, v_avg_attendance, IFNULL(v_passing_percentage, 0));
        
    END LOOP branch_loop;
    
    CLOSE cur_branch;
    
    SELECT * FROM temp_branch_analysis ORDER BY avg_score DESC;
    DROP TEMPORARY TABLE temp_branch_analysis;
END$$

DELIMITER ;

-- ============================================================
-- TRIGGERS
-- ============================================================

-- 1. Trigger: Log new student insertions
CREATE TRIGGER trg_after_student_insert
AFTER INSERT ON students
FOR EACH ROW
BEGIN
    INSERT INTO student_log (student_id, action, details)
    VALUES (NEW.student_id, 'INSERT', 
            CONCAT('New student added: ', NEW.name, ', Branch: ', NEW.branch));
END$$

-- 2. Trigger: Auto-enroll new students in Mathematics III
CREATE TRIGGER trg_auto_enroll
AFTER INSERT ON students
FOR EACH ROW
BEGIN
    -- Auto enroll all new students in Mathematics III (subject_id = 5)
    INSERT IGNORE INTO enrollments (student_id, subject_id)
    VALUES (NEW.student_id, 5);
    
    -- CS and IT students also get DBMS (subject_id = 1)
    IF NEW.branch IN ('Computer Science', 'Information Technology') THEN
        INSERT IGNORE INTO enrollments (student_id, subject_id)
        VALUES (NEW.student_id, 1);
    END IF;
END$$

-- 3. Trigger: Validate marks before insert (cap instead of error)
CREATE TRIGGER trg_marks_before_insert
BEFORE INSERT ON marks
FOR EACH ROW
BEGIN
    DECLARE v_max DECIMAL(5,2);
    
    SELECT max_marks INTO v_max 
    FROM assessments 
    WHERE assessment_id = NEW.assessment_id;
    
    -- Cap marks to max_marks
    IF NEW.obtained_marks > v_max THEN
        SET NEW.obtained_marks = v_max;
    END IF;
    
    -- Prevent negative marks
    IF NEW.obtained_marks < 0 THEN
        SET NEW.obtained_marks = 0;
    END IF;
END$$

-- 4. Trigger: Validate marks before update
CREATE TRIGGER trg_marks_before_update
BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN
    DECLARE v_max DECIMAL(5,2);
    
    SELECT max_marks INTO v_max 
    FROM assessments 
    WHERE assessment_id = NEW.assessment_id;
    
    IF NEW.obtained_marks > v_max THEN
        SET NEW.obtained_marks = v_max;
    END IF;
    
    IF NEW.obtained_marks < 0 THEN
        SET NEW.obtained_marks = 0;
    END IF;
END$$

-- 5. Trigger: Validate attendance before insert
CREATE TRIGGER trg_attendance_before_insert
BEFORE INSERT ON attendance
FOR EACH ROW
BEGIN
    IF NEW.attendance_percentage < 0 THEN
        SET NEW.attendance_percentage = 0;
    ELSEIF NEW.attendance_percentage > 100 THEN
        SET NEW.attendance_percentage = 100;
    END IF;
END$$

-- 6. Trigger: Validate attendance before update
CREATE TRIGGER trg_attendance_before_update
BEFORE UPDATE ON attendance
FOR EACH ROW
BEGIN
    IF NEW.attendance_percentage < 0 THEN
        SET NEW.attendance_percentage = 0;
    ELSEIF NEW.attendance_percentage > 100 THEN
        SET NEW.attendance_percentage = 100;
    END IF;
END$$

-- 7. Trigger: Log student deletions
CREATE TRIGGER trg_before_student_delete
BEFORE DELETE ON students
FOR EACH ROW
BEGIN
    INSERT INTO student_log (student_id, action, details)
    VALUES (OLD.student_id, 'DELETE', 
            CONCAT('Student deleted: ', OLD.name, ', Branch: ', OLD.branch));
END$$

DELIMITER ;

-- ============================================================
-- VIEWS
-- ============================================================

CREATE OR REPLACE VIEW v_student_performance AS
SELECT
    s.student_id,
    s.name,
    s.branch,
    s.semester,
    ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2) AS overall_pct,
    ROUND(AVG(att.attendance_percentage), 2) AS avg_attendance,
    CASE
        WHEN AVG(m.obtained_marks / a.max_marks * 100) >= 90 THEN 'A+'
        WHEN AVG(m.obtained_marks / a.max_marks * 100) >= 80 THEN 'A'
        WHEN AVG(m.obtained_marks / a.max_marks * 100) >= 70 THEN 'B+'
        WHEN AVG(m.obtained_marks / a.max_marks * 100) >= 60 THEN 'B'
        WHEN AVG(m.obtained_marks / a.max_marks * 100) >= 50 THEN 'C'
        ELSE 'F'
    END AS performance_grade
FROM students s
LEFT JOIN marks m ON s.student_id = m.student_id
LEFT JOIN assessments a ON m.assessment_id = a.assessment_id
LEFT JOIN attendance att ON s.student_id = att.student_id
GROUP BY s.student_id, s.name, s.branch, s.semester;

CREATE OR REPLACE VIEW v_subject_analysis AS
SELECT
    sub.subject_id,
    sub.subject_name,
    sub.credits,
    COUNT(DISTINCT e.student_id) AS enrolled_students,
    ROUND(AVG(m.obtained_marks / a.max_marks * 100), 2) AS avg_score_pct,
    ROUND(MAX(m.obtained_marks / a.max_marks * 100), 2) AS highest_pct,
    ROUND(MIN(m.obtained_marks / a.max_marks * 100), 2) AS lowest_pct
FROM subjects sub
LEFT JOIN enrollments e ON sub.subject_id = e.subject_id
LEFT JOIN assessments a ON sub.subject_id = a.subject_id
LEFT JOIN marks m ON a.assessment_id = m.assessment_id
GROUP BY sub.subject_id, sub.subject_name, sub.credits;

CREATE OR REPLACE VIEW v_attendance_alert AS
SELECT
    s.student_id,
    s.name AS student_name,
    sub.subject_name,
    att.attendance_percentage,
    CASE
        WHEN att.attendance_percentage < 50 THEN 'CRITICAL'
        WHEN att.attendance_percentage < 60 THEN 'SEVERE'
        WHEN att.attendance_percentage < 75 THEN 'WARNING'
        ELSE 'OK'
    END AS alert_level,
    CASE
        WHEN att.attendance_percentage < 75 THEN 
            CONCAT('Short by ', ROUND(75 - att.attendance_percentage, 1), '% for minimum requirement')
        ELSE 'Meets minimum requirement'
    END AS recommendation
FROM attendance att
JOIN students s ON att.student_id = s.student_id
JOIN subjects sub ON att.subject_id = sub.subject_id
WHERE att.attendance_percentage < 75
ORDER BY att.attendance_percentage ASC;

-- ============================================================
-- VERIFICATION
-- ============================================================

SELECT '========================================' AS '';
SELECT 'DATABASE SETUP COMPLETE!' AS status;
SELECT '========================================' AS '';

-- Count records
SELECT 
    (SELECT COUNT(*) FROM students) AS total_students,
    (SELECT COUNT(*) FROM subjects) AS total_subjects,
    (SELECT COUNT(*) FROM enrollments) AS total_enrollments,
    (SELECT COUNT(*) FROM assessments) AS total_assessments,
    (SELECT COUNT(*) FROM marks) AS total_marks,
    (SELECT COUNT(*) FROM attendance) AS total_attendance;

-- Verify stored procedures
SELECT 'Stored Procedures:' AS '';
SELECT ROUTINE_NAME, ROUTINE_TYPE 
FROM information_schema.ROUTINES 
WHERE ROUTINE_SCHEMA = 'student_insight' 
AND ROUTINE_TYPE = 'PROCEDURE';

-- Verify functions
SELECT 'Functions:' AS '';
SELECT ROUTINE_NAME, ROUTINE_TYPE 
FROM information_schema.ROUTINES 
WHERE ROUTINE_SCHEMA = 'student_insight' 
AND ROUTINE_TYPE = 'FUNCTION';

-- Verify triggers
SELECT 'Triggers:' AS '';
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'student_insight'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING;

-- Verify views
SELECT 'Views:' AS '';
SELECT TABLE_NAME 
FROM information_schema.VIEWS 
WHERE TABLE_SCHEMA = 'student_insight';

-- Test functions
SELECT 'Testing Functions:' AS '';
SELECT 
    fn_student