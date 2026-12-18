-- SCGS DBMS PROJECT: COMPLETE MYSQL DEMONSTRATION SCRIPT
-- MySQL 8.0+
-- Run the entire script in MySQL Workbench.

DROP DATABASE IF EXISTS scgs_db;
CREATE DATABASE scgs_db;
USE scgs_db;

-- =====================================================
-- PHASE 3: CREATE THE 16 NORMALIZED TABLES
-- =====================================================

CREATE TABLE Postal_Directory (
    pincode VARCHAR(10) PRIMARY KEY,
    city VARCHAR(60) NOT NULL,
    state VARCHAR(60) NOT NULL
);

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    dob DATE NOT NULL,
    gender VARCHAR(15) NOT NULL CHECK (gender IN ('Male','Female','Other')),
    street_address VARCHAR(150) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    cgpa DECIMAL(4,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10),
    career_goal VARCHAR(100) DEFAULT 'Undecided',
    FOREIGN KEY (pincode) REFERENCES Postal_Directory(pincode) ON DELETE RESTRICT
);

CREATE TABLE Education (
    student_id INT NOT NULL,
    edu_id INT NOT NULL,
    degree_level VARCHAR(40) NOT NULL,
    institution_name VARCHAR(120) NOT NULL,
    board_university VARCHAR(120) NOT NULL,
    specialization VARCHAR(80) NOT NULL DEFAULT 'General',
    passing_year INT NOT NULL CHECK (passing_year BETWEEN 2000 AND 2035),
    percentage_cgpa DECIMAL(5,2) NOT NULL CHECK (percentage_cgpa BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, edu_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE
);

CREATE TABLE Skill (
    skill_id INT PRIMARY KEY,
    skill_name VARCHAR(80) NOT NULL UNIQUE,
    skill_category VARCHAR(50) NOT NULL,
    skill_description VARCHAR(255) NOT NULL
);

CREATE TABLE Student_Skill (
    student_id INT NOT NULL,
    skill_id INT NOT NULL,
    proficiency_level VARCHAR(20) NOT NULL CHECK (proficiency_level IN ('Beginner','Intermediate','Advanced','Expert')),
    years_experience DECIMAL(3,1) NOT NULL DEFAULT 0 CHECK (years_experience >= 0),
    last_assessed_date DATE NOT NULL,
    PRIMARY KEY (student_id, skill_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id) ON DELETE CASCADE
);

CREATE TABLE Career (
    career_id INT PRIMARY KEY,
    career_title VARCHAR(100) NOT NULL UNIQUE,
    domain VARCHAR(80) NOT NULL,
    job_description VARCHAR(255) NOT NULL,
    avg_salary_lpa DECIMAL(6,2),
    market_demand VARCHAR(30)
);

CREATE TABLE Career_Skill (
    career_id INT NOT NULL,
    skill_id INT NOT NULL,
    required_proficiency VARCHAR(20) NOT NULL CHECK (required_proficiency IN ('Beginner','Intermediate','Advanced','Expert')),
    importance_weight INT NOT NULL CHECK (importance_weight BETWEEN 1 AND 10),
    PRIMARY KEY (career_id, skill_id),
    FOREIGN KEY (career_id) REFERENCES Career(career_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id) ON DELETE CASCADE
);

CREATE TABLE Assessment (
    assessment_id INT PRIMARY KEY,
    skill_id INT NOT NULL,
    assessment_title VARCHAR(120) NOT NULL UNIQUE,
    assessment_type VARCHAR(40) NOT NULL,
    max_marks DECIMAL(6,2) NOT NULL CHECK (max_marks > 0),
    passing_marks DECIMAL(6,2) NOT NULL CHECK (passing_marks BETWEEN 0 AND max_marks),
    duration_minutes INT NOT NULL,
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);

CREATE TABLE Assessment_Result (
    result_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    assessment_id INT NOT NULL,
    marks_obtained DECIMAL(6,2) NOT NULL CHECK (marks_obtained >= 0),
    result_status VARCHAR(20) NOT NULL,
    attempt_date DATE NOT NULL,
    UNIQUE (student_id, assessment_id, attempt_date),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (assessment_id) REFERENCES Assessment(assessment_id) ON DELETE CASCADE
);

CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    skill_id INT NOT NULL,
    course_title VARCHAR(150) NOT NULL UNIQUE,
    platform VARCHAR(100) NOT NULL,
    instructor VARCHAR(100),
    duration_hours INT NOT NULL,
    difficulty_level VARCHAR(30) NOT NULL,
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);

CREATE TABLE Student_Course (
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    completion_percentage DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (completion_percentage BETWEEN 0 AND 100),
    enrollment_status VARCHAR(20) NOT NULL DEFAULT 'Enrolled',
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE
);

CREATE TABLE Certification (
    cert_id INT PRIMARY KEY,
    skill_id INT NOT NULL,
    cert_name VARCHAR(150) NOT NULL UNIQUE,
    issuing_authority VARCHAR(100) NOT NULL,
    validity_months INT,
    credential_level VARCHAR(50),
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);

CREATE TABLE Student_Certification (
    student_id INT NOT NULL,
    cert_id INT NOT NULL,
    issue_date DATE NOT NULL,
    expiry_date DATE,
    credential_code VARCHAR(100) NOT NULL UNIQUE,
    verification_status VARCHAR(30) NOT NULL,
    PRIMARY KEY (student_id, cert_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (cert_id) REFERENCES Certification(cert_id) ON DELETE CASCADE
);

CREATE TABLE Career_Recommendation (
    rec_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    career_id INT NOT NULL,
    match_score DECIMAL(5,2) NOT NULL CHECK (match_score BETWEEN 0 AND 100),
    recommendation_date DATE NOT NULL,
    readiness_status VARCHAR(30) NOT NULL,
    UNIQUE (student_id, career_id, recommendation_date),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (career_id) REFERENCES Career(career_id) ON DELETE CASCADE
);

CREATE TABLE Career_Milestone (
    milestone_title VARCHAR(120) PRIMARY KEY,
    career_id INT NOT NULL,
    FOREIGN KEY (career_id) REFERENCES Career(career_id) ON DELETE CASCADE
);

CREATE TABLE Career_Path (
    path_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    milestone_title VARCHAR(120) NOT NULL,
    skill_id INT NOT NULL,
    step_number INT NOT NULL,
    target_completion_date DATE NOT NULL,
    completion_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    UNIQUE (student_id, milestone_title, step_number),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (milestone_title) REFERENCES Career_Milestone(milestone_title),
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);

-- =====================================================
-- PHASE 3: INSERT SAMPLE DATA IN FOREIGN-KEY ORDER
-- =====================================================

INSERT INTO Postal_Directory VALUES
('140401','Rajpura','Punjab'),('160036','Chandigarh','Chandigarh'),('134109','Panchkula','Haryana');

INSERT INTO Student VALUES
(101,'Vansh','Aggarwal','vansh.2510993205@chitkara.edu.in','9876543210','2006-04-18','Male','Block B, Chitkara Hostel','140401',9.15,'Machine Learning Engineer'),
(102,'Ananya','Sharma','ananya.2510993212@chitkara.edu.in','9876543211','2006-08-22','Female','House 412, Sector 42-B','160036',8.85,'Data Scientist'),
(103,'Rohan','Verma','rohan.2510993219@chitkara.edu.in','9876543212','2005-12-05','Male','Flat 108, Sector 20','134109',8.40,'Cloud Data Engineer');

INSERT INTO Education VALUES
(101,1,'Class 12','DAV Public School','CBSE','Non-Medical (PCM)',2024,93.40),
(101,2,'B.Tech / BE','Chitkara University','Chitkara University','CSE (AI & ML)',2028,91.50),
(102,1,'B.Tech / BE','Chitkara University','Chitkara University','CSE (AI & ML)',2028,88.50),
(103,1,'B.Tech / BE','Chitkara University','Chitkara University','CSE (AI & ML)',2028,84.00);

INSERT INTO Skill VALUES
(201,'Python Programming','Programming','Core Python, OOP and scientific computing libraries'),
(202,'SQL & Relational Databases','Database Systems','Schema normalization, JOINs and query optimization'),
(203,'Machine Learning','AI & Machine Learning','Supervised and unsupervised algorithms'),
(204,'Deep Learning & PyTorch','AI & Machine Learning','Neural networks, CNNs and GPU model training'),
(205,'AWS Cloud Architecture','Cloud & DevOps','EC2, S3, IAM and cloud ML deployment');

INSERT INTO Student_Skill VALUES
(101,201,'Advanced',2.0,'2026-10-12'),(101,202,'Advanced',1.5,'2026-10-20'),(101,203,'Intermediate',1.0,'2026-10-25'),
(102,201,'Advanced',1.8,'2026-10-10'),(102,202,'Intermediate',1.0,'2026-10-15'),
(103,202,'Advanced',1.5,'2026-10-18'),(103,205,'Intermediate',1.0,'2026-10-28');

INSERT INTO Career VALUES
(301,'Machine Learning Engineer','Artificial Intelligence','Builds and deploys production ML/DL systems',14.50,'Very High'),
(302,'Data Scientist','Data Analytics','Performs statistical modeling, ML and BI analytics',12.80,'Very High'),
(303,'Cloud Data Engineer','Cloud & Data Systems','Architects cloud ETL pipelines and databases',11.75,'High');

INSERT INTO Career_Skill VALUES
(301,201,'Advanced',10),(301,202,'Intermediate',7),(301,203,'Advanced',10),(301,204,'Intermediate',9),
(302,201,'Advanced',9),(302,202,'Advanced',9),(302,203,'Intermediate',8),
(303,202,'Advanced',10),(303,205,'Advanced',9);

INSERT INTO Assessment VALUES
(401,201,'Python Fundamentals Assessment','Skill',100,50,60),
(402,202,'SQL Database Assessment','Skill',100,50,60),
(403,203,'Machine Learning Assessment','Skill',100,50,60),
(404,205,'Cloud Fundamentals Assessment','Skill',100,50,60);

INSERT INTO Assessment_Result VALUES
(501,101,401,88,'Pass','2026-12-01'),
(502,102,402,72,'Pass','2026-12-02'),
(503,103,404,45,'Fail','2026-12-03');

INSERT INTO Course VALUES
(601,203,'Machine Learning Foundations','Coursera','Andrew Ng',40,'Intermediate'),
(602,204,'Deep Learning with PyTorch','Coursera','Course Instructor',35,'Advanced'),
(603,201,'Python for Everybody','Coursera','Charles Severance',30,'Beginner'),
(604,205,'AWS Cloud Practitioner','AWS Skill Builder','AWS',25,'Intermediate');

INSERT INTO Student_Course VALUES
(101,602,'2026-11-01',60,'In Progress'),
(102,601,'2026-11-05',100,'Completed'),
(103,603,'2026-11-10',100,'Completed'),
(103,604,'2026-11-15',30,'In Progress');

INSERT INTO Certification VALUES
(701,201,'Python Developer Certificate','Python Institute',36,'Associate'),
(702,202,'SQL Certified Associate','Oracle',36,'Associate'),
(703,205,'AWS Cloud Practitioner','Amazon Web Services',36,'Foundational');

INSERT INTO Student_Certification VALUES
(101,701,'2026-09-01','2029-09-01','PY-101-VANSH','Verified'),
(102,702,'2026-10-01','2029-10-01','SQL-102-ANANYA','Verified');

INSERT INTO Career_Recommendation VALUES
(801,101,301,64.44,'2026-12-01','Skill Building'),
(802,101,302,100.00,'2026-12-01','Job Ready'),
(803,102,302,59.62,'2026-12-01','Skill Building');

INSERT INTO Career_Milestone VALUES
('Learn Machine Learning',301),('Build Deep Learning Projects',301),
('Master Data Analytics',302),('Learn Cloud Computing',303);

INSERT INTO Career_Path VALUES
(901,101,'Learn Machine Learning',203,1,'2027-01-01','Pending'),
(902,101,'Build Deep Learning Projects',204,2,'2027-02-01','Pending'),
(903,102,'Master Data Analytics',202,1,'2027-01-15','In Progress');

-- =====================================================
-- PHASE 3: SQL JOIN DEMONSTRATIONS
-- =====================================================

-- Query 1: Student profiles, postal lookup and education history
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student_name,
       p.city,p.state,s.cgpa,e.edu_id,e.degree_level,e.institution_name,e.percentage_cgpa
FROM Student s
INNER JOIN Postal_Directory p ON s.pincode=p.pincode
LEFT JOIN Education e ON s.student_id=e.student_id
ORDER BY s.student_id,e.edu_id;

-- Query 2: Student possessed skills
SELECT s.student_id,CONCAT(s.first_name,' ',s.last_name) AS student_name,
       sk.skill_name,sk.skill_category,ss.proficiency_level,ss.years_experience
FROM Student s
JOIN Student_Skill ss ON s.student_id=ss.student_id
JOIN Skill sk ON ss.skill_id=sk.skill_id
ORDER BY s.student_id,sk.skill_id;

-- Query 3: Career competency requirements
SELECT c.career_title,c.domain,c.avg_salary_lpa,sk.skill_name,
       cs.required_proficiency,cs.importance_weight
FROM Career c
JOIN Career_Skill cs ON c.career_id=cs.career_id
JOIN Skill sk ON cs.skill_id=sk.skill_id
ORDER BY c.career_id,cs.importance_weight DESC;

-- Query 4: Assessment results with student and skill details
SELECT ar.result_id,CONCAT(s.first_name,' ',s.last_name) AS student_name,
       sk.skill_name,a.assessment_title,ar.marks_obtained,a.max_marks,ar.result_status,ar.attempt_date
FROM Assessment_Result ar
JOIN Student s ON ar.student_id=s.student_id
JOIN Assessment a ON ar.assessment_id=a.assessment_id
JOIN Skill sk ON a.skill_id=sk.skill_id
ORDER BY ar.attempt_date DESC;

-- Query 5: Student course enrollments and certifications
SELECT s.student_id,CONCAT(s.first_name,' ',s.last_name) AS student_name,
       c.course_title,sc.completion_percentage,sc.enrollment_status,
       COALESCE(cert.cert_name,'None') AS certification,scert.credential_code
FROM Student s
LEFT JOIN Student_Course sc ON s.student_id=sc.student_id
LEFT JOIN Course c ON sc.course_id=c.course_id
LEFT JOIN Student_Certification scert ON s.student_id=scert.student_id
LEFT JOIN Certification cert ON scert.cert_id=cert.cert_id
ORDER BY s.student_id;

-- =====================================================
-- PHASE 4: TWO STORED FUNCTIONS
-- =====================================================
DELIMITER //

DROP FUNCTION IF EXISTS fn_calculate_career_match_score //
CREATE FUNCTION fn_calculate_career_match_score(p_student_id INT,p_career_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_student_exists INT DEFAULT 0;
    DECLARE v_career_exists INT DEFAULT 0;
    DECLARE v_total_weight DECIMAL(10,2) DEFAULT 0;
    DECLARE v_earned_weight DECIMAL(10,2) DEFAULT 0;
    DECLARE v_match_score DECIMAL(5,2) DEFAULT 0;

    SELECT COUNT(*) INTO v_student_exists FROM Student WHERE student_id=p_student_id;
    IF v_student_exists=0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid student_id.';
    END IF;
    SELECT COUNT(*) INTO v_career_exists FROM Career WHERE career_id=p_career_id;
    IF v_career_exists=0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid career_id.';
    END IF;

    SELECT COALESCE(SUM(cs.importance_weight),0),
           COALESCE(SUM(CASE
             WHEN ss.skill_id IS NULL THEN 0
             WHEN FIELD(ss.proficiency_level,'Beginner','Intermediate','Advanced','Expert') >=
                  FIELD(cs.required_proficiency,'Beginner','Intermediate','Advanced','Expert')
               THEN cs.importance_weight
             ELSE cs.importance_weight *
                  (FIELD(ss.proficiency_level,'Beginner','Intermediate','Advanced','Expert') /
                   FIELD(cs.required_proficiency,'Beginner','Intermediate','Advanced','Expert'))
           END),0)
    INTO v_total_weight,v_earned_weight
    FROM Career_Skill cs
    LEFT JOIN Student_Skill ss ON cs.skill_id=ss.skill_id AND ss.student_id=p_student_id
    WHERE cs.career_id=p_career_id;

    IF v_total_weight=0 THEN
        RETURN 0.00;
    END IF;
    SET v_match_score=(v_earned_weight/v_total_weight)*100;
    RETURN ROUND(v_match_score,2);
END //

DROP FUNCTION IF EXISTS fn_get_student_readiness_status //
CREATE FUNCTION fn_get_student_readiness_status(p_student_id INT,p_career_id INT)
RETURNS VARCHAR(30)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_score DECIMAL(5,2);
    DECLARE v_missing_critical INT DEFAULT 0;
    SET v_score=fn_calculate_career_match_score(p_student_id,p_career_id);
    SELECT COUNT(*) INTO v_missing_critical
    FROM Career_Skill cs
    LEFT JOIN Student_Skill ss ON cs.skill_id=ss.skill_id AND ss.student_id=p_student_id
    WHERE cs.career_id=p_career_id
      AND cs.importance_weight>=9
      AND (ss.skill_id IS NULL OR
           FIELD(ss.proficiency_level,'Beginner','Intermediate','Advanced','Expert') <
           FIELD(cs.required_proficiency,'Beginner','Intermediate','Advanced','Expert'));
    IF v_score>=80 AND v_missing_critical=0 THEN
        RETURN 'Job Ready';
    ELSEIF v_score>=50 THEN
        RETURN 'Skill Building';
    ELSE
        RETURN 'Needs Improvement';
    END IF;
END //

-- =====================================================
-- PHASE 4: TWO CURSOR-BASED PROCEDURES
-- =====================================================

DROP PROCEDURE IF EXISTS sp_batch_generate_recommendations //
CREATE PROCEDURE sp_batch_generate_recommendations(
    IN p_min_threshold DECIMAL(5,2),OUT p_records_created INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_career_id INT;
    DECLARE v_score DECIMAL(5,2);
    DECLARE v_status VARCHAR(30);
    DECLARE v_next_rec_id INT;
    DECLARE v_existing_rec_id INT;
    DECLARE cur_career_candidates CURSOR FOR
        SELECT s.student_id,c.career_id FROM Student s CROSS JOIN Career c
        ORDER BY s.student_id,c.career_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_records_created=-1;
        RESIGNAL;
    END;

    IF p_min_threshold<0 OR p_min_threshold>100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Threshold must be between 0 and 100.';
    END IF;
    SET p_records_created=0;
    START TRANSACTION;
    OPEN cur_career_candidates;
    read_loop: LOOP
        FETCH cur_career_candidates INTO v_student_id,v_career_id;
        IF v_done=1 THEN LEAVE read_loop; END IF;
        SET v_score=fn_calculate_career_match_score(v_student_id,v_career_id);
        IF v_score>=p_min_threshold THEN
            SET v_status=fn_get_student_readiness_status(v_student_id,v_career_id);
            SET v_existing_rec_id=NULL;
            SELECT MAX(rec_id) INTO v_existing_rec_id
            FROM Career_Recommendation
            WHERE student_id=v_student_id AND career_id=v_career_id
              AND recommendation_date=CURDATE();
            IF v_existing_rec_id IS NULL THEN
                SELECT COALESCE(MAX(rec_id),700)+1 INTO v_next_rec_id FROM Career_Recommendation;
                INSERT INTO Career_Recommendation
                    (rec_id,student_id,career_id,match_score,recommendation_date,readiness_status)
                VALUES(v_next_rec_id,v_student_id,v_career_id,v_score,CURDATE(),v_status);
                SET p_records_created=p_records_created+1;
            ELSE
                UPDATE Career_Recommendation
                SET match_score=v_score,readiness_status=v_status
                WHERE rec_id=v_existing_rec_id;
            END IF;
        END IF;
    END LOOP;
    CLOSE cur_career_candidates;
    COMMIT;
END //

DROP PROCEDURE IF EXISTS sp_sync_completed_courses_to_skills //
CREATE PROCEDURE sp_sync_completed_courses_to_skills(OUT p_skills_synced INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_skill_id INT;
    DECLARE v_difficulty VARCHAR(30);
    DECLARE v_target_prof VARCHAR(20);
    DECLARE v_current_prof VARCHAR(20);
    DECLARE cur_completed_enrollments CURSOR FOR
        SELECT sc.student_id,c.skill_id,c.difficulty_level
        FROM Student_Course sc JOIN Course c ON sc.course_id=c.course_id
        WHERE sc.enrollment_status='Completed' AND sc.completion_percentage=100.00;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_skills_synced=-1;
        RESIGNAL;
    END;

    SET p_skills_synced=0;
    START TRANSACTION;
    OPEN cur_completed_enrollments;
    sync_loop: LOOP
        FETCH cur_completed_enrollments INTO v_student_id,v_skill_id,v_difficulty;
        IF v_done=1 THEN LEAVE sync_loop; END IF;
        SET v_target_prof=CASE v_difficulty
            WHEN 'Beginner' THEN 'Beginner'
            WHEN 'Intermediate' THEN 'Intermediate'
            WHEN 'Advanced' THEN 'Advanced'
            ELSE 'Intermediate' END;
        SET v_current_prof=NULL;
        SELECT MAX(proficiency_level) INTO v_current_prof
        FROM Student_Skill WHERE student_id=v_student_id AND skill_id=v_skill_id;
        IF v_current_prof IS NULL THEN
            INSERT INTO Student_Skill(student_id,skill_id,proficiency_level,years_experience,last_assessed_date)
            VALUES(v_student_id,v_skill_id,v_target_prof,0.5,CURDATE());
            SET p_skills_synced=p_skills_synced+1;
        ELSE
            UPDATE Student_Skill
            SET proficiency_level=IF(
                FIELD(v_target_prof,'Beginner','Intermediate','Advanced','Expert') >
                FIELD(v_current_prof,'Beginner','Intermediate','Advanced','Expert'),
                v_target_prof,v_current_prof),
                last_assessed_date=CURDATE()
            WHERE student_id=v_student_id AND skill_id=v_skill_id;
        END IF;
    END LOOP;
    CLOSE cur_completed_enrollments;
    COMMIT;
END //

-- =====================================================
-- PHASE 4: TWO STORED PROCEDURES
-- =====================================================

DROP PROCEDURE IF EXISTS sp_record_assessment_attempt //
CREATE PROCEDURE sp_record_assessment_attempt(
    IN p_student_id INT,IN p_assessment_id INT,IN p_marks_obtained DECIMAL(6,2),
    OUT p_result_id INT,OUT p_result_status VARCHAR(20))
BEGIN
    DECLARE v_skill_id INT;
    DECLARE v_max_marks DECIMAL(6,2);
    DECLARE v_passing_marks DECIMAL(6,2);
    DECLARE v_pct DECIMAL(5,2);
    DECLARE v_earned_prof VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result_id=NULL;
        SET p_result_status='Error';
        RESIGNAL;
    END;

    SELECT skill_id,max_marks,passing_marks
    INTO v_skill_id,v_max_marks,v_passing_marks
    FROM Assessment WHERE assessment_id=p_assessment_id;
    IF v_max_marks IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Specified assessment_id does not exist.';
    END IF;
    IF p_marks_obtained<0 OR p_marks_obtained>v_max_marks THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks must be between 0 and max_marks.';
    END IF;
    START TRANSACTION;
    SET p_result_status=IF(p_marks_obtained>=v_passing_marks,'Pass','Fail');
    SELECT COALESCE(MAX(result_id),500)+1 INTO p_result_id FROM Assessment_Result;
    INSERT INTO Assessment_Result(result_id,student_id,assessment_id,marks_obtained,result_status,attempt_date)
    VALUES(p_result_id,p_student_id,p_assessment_id,p_marks_obtained,p_result_status,CURDATE());
    IF p_result_status='Pass' THEN
        SET v_pct=(p_marks_obtained/v_max_marks)*100;
        SET v_earned_prof=CASE
            WHEN v_pct>=90 THEN 'Expert'
            WHEN v_pct>=75 THEN 'Advanced'
            WHEN v_pct>=60 THEN 'Intermediate'
            ELSE 'Beginner' END;
        INSERT INTO Student_Skill(student_id,skill_id,proficiency_level,years_experience,last_assessed_date)
        VALUES(p_student_id,v_skill_id,v_earned_prof,0.5,CURDATE())
        ON DUPLICATE KEY UPDATE
          proficiency_level=IF(FIELD(VALUES(proficiency_level),'Beginner','Intermediate','Advanced','Expert')>
                               FIELD(proficiency_level,'Beginner','Intermediate','Advanced','Expert'),
                               VALUES(proficiency_level),proficiency_level),
          last_assessed_date=CURDATE();
    END IF;
    COMMIT;
END //

DROP PROCEDURE IF EXISTS sp_initialize_student_career_path //
CREATE PROCEDURE sp_initialize_student_career_path(
    IN p_student_id INT,IN p_career_id INT,IN p_start_date DATE,OUT p_steps_added INT)
BEGIN
    DECLARE v_career_title VARCHAR(100);
    DECLARE v_milestone_count INT DEFAULT 0;
    DECLARE v_base_path_id INT DEFAULT 900;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_steps_added=-1;
        RESIGNAL;
    END;

    SELECT career_title INTO v_career_title FROM Career WHERE career_id=p_career_id;
    IF v_career_title IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Target career_id does not exist.';
    END IF;
    SELECT COUNT(*) INTO v_milestone_count FROM Career_Milestone WHERE career_id=p_career_id;
    IF v_milestone_count=0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No milestones configured for this career.';
    END IF;
    START TRANSACTION;
    UPDATE Student SET career_goal=v_career_title WHERE student_id=p_student_id;
    IF ROW_COUNT()=0 AND NOT EXISTS(SELECT 1 FROM Student WHERE student_id=p_student_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Specified student_id does not exist.';
    END IF;
    SELECT COALESCE(MAX(path_id),900)+1 INTO v_base_path_id FROM Career_Path;
    INSERT INTO Career_Path(path_id,student_id,milestone_title,skill_id,step_number,target_completion_date,completion_status)
    SELECT v_base_path_id+ROW_NUMBER() OVER(ORDER BY cs.skill_id)-1,
           p_student_id,cm.milestone_title,cs.skill_id,
           ROW_NUMBER() OVER(ORDER BY cs.skill_id),
           DATE_ADD(p_start_date,INTERVAL (ROW_NUMBER() OVER(ORDER BY cs.skill_id)*30) DAY),
           'Pending'
    FROM Career_Milestone cm
    JOIN Career_Skill cs ON cs.career_id=cm.career_id
    WHERE cm.career_id=p_career_id;
    SET p_steps_added=ROW_COUNT();
    COMMIT;
END //

-- =====================================================
-- PHASE 4: TWO TRIGGERS
-- =====================================================

DROP TRIGGER IF EXISTS trg_before_insert_assessment_result //
CREATE TRIGGER trg_before_insert_assessment_result
BEFORE INSERT ON Assessment_Result
FOR EACH ROW
BEGIN
    DECLARE v_max_marks DECIMAL(6,2);
    DECLARE v_passing_marks DECIMAL(6,2);
    SELECT max_marks,passing_marks INTO v_max_marks,v_passing_marks
    FROM Assessment WHERE assessment_id=NEW.assessment_id;
    IF v_max_marks IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Referenced assessment_id does not exist.';
    END IF;
    IF NEW.marks_obtained<0 OR NEW.marks_obtained>v_max_marks THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Marks exceed max_marks or are negative.';
    END IF;
    IF NEW.marks_obtained>=v_passing_marks THEN
        SET NEW.result_status='Pass';
    ELSE
        SET NEW.result_status='Fail';
    END IF;
END //

DROP TRIGGER IF EXISTS trg_after_update_student_course //
CREATE TRIGGER trg_after_update_student_course
AFTER UPDATE ON Student_Course
FOR EACH ROW
BEGIN
    DECLARE v_skill_id INT;
    DECLARE v_difficulty VARCHAR(30);
    DECLARE v_new_prof VARCHAR(20);
    IF NEW.enrollment_status='Completed' AND NEW.completion_percentage<100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot complete a course below 100 percent.';
    END IF;
    IF OLD.enrollment_status<>'Completed' AND NEW.enrollment_status='Completed' THEN
        SELECT skill_id,difficulty_level INTO v_skill_id,v_difficulty
        FROM Course WHERE course_id=NEW.course_id;
        SET v_new_prof=CASE v_difficulty
            WHEN 'Beginner' THEN 'Beginner'
            WHEN 'Intermediate' THEN 'Intermediate'
            WHEN 'Advanced' THEN 'Advanced'
            ELSE 'Intermediate' END;
        INSERT INTO Student_Skill(student_id,skill_id,proficiency_level,years_experience,last_assessed_date)
        VALUES(NEW.student_id,v_skill_id,v_new_prof,0.5,CURDATE())
        ON DUPLICATE KEY UPDATE
          proficiency_level=IF(FIELD(VALUES(proficiency_level),'Beginner','Intermediate','Advanced','Expert')>
                               FIELD(proficiency_level,'Beginner','Intermediate','Advanced','Expert'),
                               VALUES(proficiency_level),proficiency_level),
          last_assessed_date=CURDATE();
    END IF;
END //

DELIMITER ;

-- =====================================================
-- DEMONSTRATION: SHOW TABLES, FUNCTIONS AND PROGRAM OUTPUTS
-- =====================================================
SHOW TABLES;

SELECT fn_calculate_career_match_score(101,301) AS career_match_score;
SELECT fn_get_student_readiness_status(101,301) AS readiness_status;

-- Cursor procedure 1: batch career recommendations
CALL sp_batch_generate_recommendations(50.00,@created_count);
SELECT @created_count AS new_recommendations_generated;
SELECT * FROM Career_Recommendation ORDER BY rec_id;

-- Cursor procedure 2: synchronize completed courses to skills
CALL sp_sync_completed_courses_to_skills(@synced_total);
SELECT @synced_total AS skills_synchronized;
SELECT * FROM Student_Skill ORDER BY student_id,skill_id;

-- Stored procedure 1: assessment attempt (uses assessment 403 in original report;
-- this script uses assessment_id 403 as the Machine Learning assessment below only if present).
-- Use 403? The sample assessment IDs here are 401-404; 403 is Machine Learning.
CALL sp_record_assessment_attempt(102,403,92.00,@new_res_id,@status);
SELECT @new_res_id AS result_id,@status AS outcome;
SELECT * FROM Assessment_Result WHERE result_id=@new_res_id;

-- Stored procedure 2: initialize a student's career path.
-- This demo uses student 103 and career 303.
CALL sp_initialize_student_career_path(103,303,CURDATE(),@steps_created);
SELECT @steps_created AS roadmap_steps_created;
SELECT * FROM Career_Path WHERE student_id=103 ORDER BY step_number;

-- Trigger 1: valid assessment insert; trigger derives Pass/Fail.
INSERT INTO Assessment_Result(result_id,student_id,assessment_id,marks_obtained,result_status,attempt_date)
VALUES(990,103,401,88.00,'Fail',DATE_ADD(CURDATE(),INTERVAL 1 DAY));
SELECT * FROM Assessment_Result WHERE result_id=990;

-- Trigger 2: complete a course; this automatically adds/upgrades the student's skill.
UPDATE Student_Course
SET completion_percentage=100.00,enrollment_status='Completed'
WHERE student_id=101 AND course_id=602;
SELECT * FROM Student_Skill WHERE student_id=101 AND skill_id=204;

-- Final verification
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema='scgs_db' AND table_type='BASE TABLE';
