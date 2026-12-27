-- Online Quiz Management System v2 : database script
-- WARNING: this recreates all tables (old data is deleted).
CREATE DATABASE IF NOT EXISTS quizdb;
USE quizdb;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS results, attempt_answers, attempts, quiz_questions, quizzes, questions,
                     users, subjects, courses, departments, activity_log, violations, settings;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) UNIQUE NOT NULL
);

CREATE TABLE courses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    dept_id INT NOT NULL,
    name VARCHAR(80) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(id)
);

CREATE TABLE subjects (
    id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    semester INT NOT NULL,
    name VARCHAR(80) NOT NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id)
);

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password CHAR(64) NOT NULL,                       -- SHA-256 hash
    full_name VARCHAR(80) NOT NULL,
    role VARCHAR(10) NOT NULL,                        -- admin / faculty / student
    email VARCHAR(100) UNIQUE NULL,                   -- used for login, OTP and password reset
    auth_provider VARCHAR(10) NOT NULL DEFAULT 'local', -- local / google
    roll_no VARCHAR(30),
    course_id INT NULL,
    semester INT NULL,
    section VARCHAR(10) NULL,                         -- batch / section (A, B ...)
    active TINYINT NOT NULL DEFAULT 1,
    session_token VARCHAR(40) NULL,                   -- for single-session login
    last_seen DATETIME NULL,
    FOREIGN KEY (course_id) REFERENCES courses(id)
);

CREATE TABLE questions (                              -- question bank
    id INT AUTO_INCREMENT PRIMARY KEY,
    subject_id INT NOT NULL,
    created_by INT NOT NULL,
    topic VARCHAR(60),
    difficulty VARCHAR(10) NOT NULL DEFAULT 'medium', -- easy / medium / hard
    question VARCHAR(500) NOT NULL,
    option_a VARCHAR(200) NOT NULL,
    option_b VARCHAR(200) NOT NULL,
    option_c VARCHAR(200) NOT NULL,
    option_d VARCHAR(200) NOT NULL,
    correct_option CHAR(1) NOT NULL,
    marks DECIMAL(5,2) NOT NULL DEFAULT 1,
    explanation VARCHAR(500),
    FOREIGN KEY (subject_id) REFERENCES subjects(id),
    FOREIGN KEY (created_by) REFERENCES users(id)
);

CREATE TABLE quizzes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    subject_id INT NOT NULL,
    created_by INT NOT NULL,
    course_id INT NULL,                               -- NULL = all courses
    semester INT NULL,                                -- NULL = all semesters
    section VARCHAR(10) NOT NULL DEFAULT 'ALL',
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    duration_min INT NOT NULL,
    max_attempts INT NOT NULL DEFAULT 1,
    num_questions INT NOT NULL DEFAULT 0,             -- 0 = use all selected questions
    shuffle_q TINYINT NOT NULL DEFAULT 1,
    shuffle_opt TINYINT NOT NULL DEFAULT 1,
    neg_marks DECIMAL(5,2) NOT NULL DEFAULT 0,        -- deducted for each wrong answer
    strict TINYINT NOT NULL DEFAULT 1,                -- strict proctoring on/off
    pass_percent INT NOT NULL DEFAULT 40,             -- pass mark in percent
    FOREIGN KEY (subject_id) REFERENCES subjects(id),
    FOREIGN KEY (created_by) REFERENCES users(id)
);

CREATE TABLE quiz_questions (
    quiz_id INT NOT NULL,
    question_id INT NOT NULL,
    PRIMARY KEY (quiz_id, question_id),
    FOREIGN KEY (quiz_id) REFERENCES quizzes(id),
    FOREIGN KEY (question_id) REFERENCES questions(id)
);

CREATE TABLE attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    quiz_id INT NOT NULL,
    user_id INT NOT NULL,
    started_at DATETIME NOT NULL,
    submitted_at DATETIME NULL,
    score DECIMAL(7,2) NOT NULL DEFAULT 0,
    total_marks DECIMAL(7,2) NOT NULL DEFAULT 0,
    tab_warnings INT NOT NULL DEFAULT 0,
    auto_submitted TINYINT NOT NULL DEFAULT 0,
    ip VARCHAR(45),
    answered INT NOT NULL DEFAULT 0,                  -- live progress (Live Proctoring)
    q_count INT NOT NULL DEFAULT 0,
    last_ping DATETIME NULL,
    faculty_msg VARCHAR(255) NULL,                    -- warning sent by faculty during the exam
    FOREIGN KEY (quiz_id) REFERENCES quizzes(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE attempt_answers (
    attempt_id INT NOT NULL,
    question_id INT NOT NULL,
    sort_no INT NOT NULL,
    chosen CHAR(1) NULL,                              -- original option letter, NULL = not answered
    marks_awarded DECIMAL(5,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (attempt_id, question_id),
    FOREIGN KEY (attempt_id) REFERENCES attempts(id),
    FOREIGN KEY (question_id) REFERENCES questions(id)
);

CREATE TABLE activity_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    action VARCHAR(30) NOT NULL,
    details VARCHAR(255),
    ip VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE violations (                             -- anti-cheating log (AI apps, focus loss, screenshots ...)
    id INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id INT NULL,
    user_id INT NOT NULL,
    type VARCHAR(30) NOT NULL,
    detail VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE settings (                               -- admin Policy Engine
    skey VARCHAR(50) PRIMARY KEY,
    sval VARCHAR(2000) NOT NULL
);
INSERT INTO settings (skey, sval) VALUES ('max_warnings','2'),('block_clipboard','1'),('scan_apps','1'),('block_extra_monitor','1'),
 ('flag_fast_answers','1'),('watermark','1'),('staff_2fa','0'),('pass_percent','40'),('auto_backup','1');

-- ---------------- sample data ----------------
INSERT INTO departments (name) VALUES ('Computer Science'), ('Electronics');
INSERT INTO courses (dept_id, name) VALUES (1, 'B.Tech CSE'), (2, 'B.Tech ECE'), (1, 'BCA');
INSERT INTO subjects (course_id, semester, name) VALUES
(1, 3, 'Java Programming'), (1, 3, 'Database Management'), (2, 3, 'Digital Electronics');

-- passwords are hashed with SHA-256
INSERT INTO users (username, password, full_name, role, roll_no, course_id, semester, section, email) VALUES
('admin',    SHA2('admin123',256),   'System Admin',  'admin',   NULL,     NULL, NULL, NULL, 'admin@quizpro.local'),
('faculty1', SHA2('faculty123',256), 'Dr. Sharma',    'faculty', NULL,     NULL, NULL, NULL, 'faculty1@quizpro.local'),
('rahul',    SHA2('rahul123',256),   'Rahul Verma',   'student', 'CSE001', 1, 3, 'A', 'rahul@quizpro.local'),
('priya',    SHA2('priya123',256),   'Priya Singh',   'student', 'CSE002', 1, 3, 'A', 'priya@quizpro.local'),
('amit',     SHA2('amit123',256),    'Amit Kumar',    'student', 'CSE003', 1, 3, 'B', 'amit@quizpro.local');

INSERT INTO questions (subject_id, created_by, topic, difficulty, question, option_a, option_b, option_c, option_d, correct_option, marks, explanation) VALUES
(1, 2, 'OOP',  'easy',   'Which keyword is used to inherit a class in Java?', 'implements', 'extends', 'inherits', 'super', 'B', 1, 'extends is used for class inheritance; implements is for interfaces.'),
(1, 2, 'JDBC', 'easy',   'Which package contains JDBC classes?', 'java.io', 'java.util', 'java.sql', 'java.net', 'C', 1, 'JDBC API lives in java.sql (and javax.sql).'),
(1, 2, 'JDBC', 'medium', 'Which interface is used to execute precompiled SQL?', 'Statement', 'PreparedStatement', 'ResultSet', 'Connection', 'B', 1, 'PreparedStatement precompiles SQL and prevents SQL injection.'),
(1, 2, 'JDBC', 'medium', 'Which method loads the JDBC driver class?', 'Class.forName()', 'new Driver()', 'System.load()', 'Driver.start()', 'A', 1, 'Class.forName("com.mysql.cj.jdbc.Driver") loads and registers the driver.'),
(1, 2, 'Basics','easy',   'Which is NOT a primitive data type in Java?', 'int', 'boolean', 'String', 'char', 'C', 1, 'String is a class, not a primitive.'),
(1, 2, 'OOP',  'hard',   'Which concept allows one method name with different parameters?', 'Overriding', 'Overloading', 'Encapsulation', 'Abstraction', 'B', 2, 'Method overloading = same name, different parameter list.'),
(1, 2, 'Collections','hard','Which collection does NOT allow duplicate elements?', 'ArrayList', 'LinkedList', 'HashSet', 'Vector', 'C', 2, 'A Set (HashSet) stores unique elements only.'),
(2, 2, 'Basics','easy',   'Default port of MySQL is?', '1521', '5432', '3306', '8080', 'C', 1, 'MySQL listens on 3306 by default.'),
(2, 2, 'DDL',  'easy',   'Which SQL command is used to remove a table?', 'DELETE', 'REMOVE', 'DROP', 'CLEAR', 'C', 1, 'DROP TABLE removes the table itself.'),
(2, 2, 'DML',  'medium', 'Which SQL clause is used to filter rows?', 'ORDER BY', 'WHERE', 'GROUP BY', 'LIMIT', 'B', 1, 'WHERE filters rows before grouping.');

INSERT INTO quizzes (title, subject_id, created_by, course_id, semester, section, start_time, end_time,
                     duration_min, max_attempts, num_questions, shuffle_q, shuffle_opt, neg_marks) VALUES
('Java Basics Test', 1, 2, 1, 3, 'ALL', NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 30 DAY, 10, 2, 5, 1, 1, 0.25),
('SQL Quick Quiz',   2, 2, 1, 3, 'ALL', NOW() + INTERVAL 2 DAY, NOW() + INTERVAL 9 DAY, 5, 1, 0, 1, 1, 0);

INSERT INTO quiz_questions (quiz_id, question_id) VALUES (1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),(2,8),(2,9),(2,10);
