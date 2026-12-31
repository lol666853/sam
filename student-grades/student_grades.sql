-- Student grades | PostgreSQL
-- Run once in an empty database. Generated IDs start at 1.

-- 3.1 Create the parent tables before grades.
CREATE TABLE students (
    student_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL,
    email text NOT NULL UNIQUE,
    birth_date date,
    enrollment_date date NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE courses (
    course_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_name text NOT NULL,
    instructor_name text NOT NULL,
    credits integer NOT NULL CHECK (credits > 0)
);

CREATE TABLE grades (
    grade_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id integer NOT NULL REFERENCES students(student_id),
    course_id integer NOT NULL REFERENCES courses(course_id),
    grade numeric NOT NULL CHECK (grade BETWEEN 0 AND 100),
    UNIQUE (student_id, course_id)
);

-- 3.2 Add three courses, three students and five grades.
INSERT INTO courses (course_name, instructor_name, credits) VALUES
    ('Databases', 'Meera Rao', 4),
    ('Statistics', 'Arjun Shah', 3),
    ('Marketing Analytics', 'Leena Das', 3);

INSERT INTO students (full_name, email, birth_date) VALUES
    ('Asha Patel', 'asha.p@example.com', DATE '2003-04-12'),
    ('Ravi Kumar', 'ravi@example.com', NULL),
    ('Maya Singh', 'maya@example.com', NULL);

INSERT INTO grades (student_id, course_id, grade) VALUES
    (1, 1, 92),
    (1, 2, 87.5),
    (2, 2, 90),
    (2, 3, 95),
    (3, 1, 84);

-- 3.3 Correct Asha's email and add Ravi's birth date.
UPDATE students
SET email = 'asha.patel@example.com'
WHERE student_id = 1;

UPDATE students
SET birth_date = DATE '2002-09-18'
WHERE student_id = 2;

-- 3.4 Remove Maya's grade first so the foreign key remains valid.
DELETE FROM grades WHERE student_id = 3;

DELETE FROM students WHERE student_id = 3;

-- 4. Verify both updated students and the four remaining grades.
SELECT * FROM students ORDER BY student_id;

SELECT s.full_name, c.course_name, g.grade
FROM grades AS g
JOIN students AS s ON s.student_id = g.student_id
JOIN courses AS c ON c.course_id = g.course_id
ORDER BY s.student_id, c.course_id;

