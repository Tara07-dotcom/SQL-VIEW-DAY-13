-- ✅ Use target database
USE Collegedb;
GO

-- 🧱 Create Students table
CREATE TABLE dbo.Students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(50),
    email VARCHAR(50),
    major VARCHAR(50),
    enrollment_year INT
);

-- 🧱 Create Courses table
CREATE TABLE dbo.Courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(50),
    credit_hours INT,
    department VARCHAR(50)
);

-- 🧱 Create StudentCourses table (enrollments)
CREATE TABLE dbo.StudentCourses (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    semester VARCHAR(20),
    grade CHAR(2),
    FOREIGN KEY (student_id) REFERENCES dbo.Students(student_id),
    FOREIGN KEY (course_id) REFERENCES dbo.Courses(course_id)
);

-- 🗃️ Insert sample student data
INSERT INTO dbo.Students VALUES
(1, 'John Doe', 'john@example.com', 'Computer Science', 2020),
(2, 'Jane Smith', 'jane@example.com', 'Mathematics', 2021),
(3, 'Mike Johnson', 'mike@example.com', 'Physics', 2020);

-- 🗃️ Insert sample course data
INSERT INTO dbo.Courses VALUES
(101, 'Database Systems', 3, 'CS'),
(102, 'Calculus II', 4, 'MATH'),
(103, 'Quantum Physics', 4, 'PHYSICS');

-- 🗃️ Insert enrollment records
INSERT INTO dbo.StudentCourses VALUES
(1, 1, 101, 'Fall 2023', 'A'),
(2, 1, 102, 'Spring 2024', 'B'),
(3, 2, 102, 'Fall 2023', 'A'),
(4, 3, 103, 'Spring 2024', 'B+');

-- 🕵️ Basic Select across tables (avoid Cartesian join)
SELECT * FROM dbo.Students;
SELECT * FROM dbo.Courses;
SELECT * FROM dbo.StudentCourses;

-- 🧮 Create simple view for CS students
CREATE VIEW dbo.CS_Students AS
SELECT student_id, student_name, email
FROM dbo.Students
WHERE major = 'Computer Science';

-- 📊 Query CS students
SELECT * FROM dbo.CS_Students;

-- 📊 Create complex view: StudentEnrollments
CREATE VIEW dbo.StudentEnrollments AS
SELECT s.student_name, c.course_name, sc.semester, sc.grade
FROM dbo.Students s
INNER JOIN dbo.StudentCourses sc ON s.student_id = sc.student_id
INNER JOIN dbo.Courses c ON sc.course_id = c.course_id;

-- 📊 Query complex view
SELECT * FROM dbo.StudentEnrollments;
SELECT TOP 100 * FROM dbo.CS_Students;
SELECT TOP 3 * FROM dbo.StudentEnrollments;
SELECT * FROM dbo.StudentEnrollments WHERE grade = 'A';

-- 🔁 Update via simple view with transaction + rollback
BEGIN TRANSACTION;
UPDATE dbo.CS_Students
SET email = 'john_doe_university.edu'
WHERE student_id = 1;
ROLLBACK TRANSACTION;

-- 🔎 Verify rollback
SELECT * FROM dbo.CS_Students WHERE student_id = 1;

-- ⚠️ Attempt update on complex view with error handling
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.StudentEnrollments
    SET grade = 'A+'
    WHERE student_name = 'John Doe' AND course_name = 'Database Systems';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'Error occurred: ' + ERROR_MESSAGE();
END CATCH;

-- 🔧 Drop and recreate updated simple view
IF EXISTS (
    SELECT * FROM sys.views
    WHERE name = 'CS_Students_NEW'
    AND schema_id = SCHEMA_ID('dbo')
)
DROP VIEW dbo.CS_Students_NEW;

CREATE VIEW dbo.CS_Students_NEW AS
SELECT student_id, student_name, email, enrollment_year
FROM dbo.Students
WHERE major = 'Computer Science';

-- 🧾 View updated CS students
SELECT * FROM dbo.CS_Students_NEW;

-- 🔍 View metadata: definition and registry
SELECT OBJECT_DEFINITION(OBJECT_ID('dbo.CS_Students_NEW')) AS ViewDefinition;

SELECT name AS ViewName, create_date, modify_date
FROM sys.views
WHERE is_ms_shipped = 0
ORDER BY name;