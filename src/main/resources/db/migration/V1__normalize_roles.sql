-- Migration: Normalize roles to STUDENT / STAFF only
-- Adjust table / column names if different in your schema.

-- 1. Update any legacy roles to STAFF
UPDATE user_tb SET role = 'STAFF' WHERE role IN ('LIBRARIAN','ADMIN','TEACHER');

-- 2. (Optional safety) Force any NULL or empty roles to STUDENT
UPDATE user_tb SET role = 'STUDENT' WHERE (role IS NULL OR role = '');

-- 3. Modify ENUM to only allowed values (MySQL specific). Adjust if using another DB.
-- NOTE: This requires ALTER privilege. If using a different RDBMS, replace accordingly.
ALTER TABLE user_tb MODIFY role ENUM('STUDENT','STAFF') NOT NULL;

-- 4. Report counts after migration (MySQL only; harmless if ignored by tooling)
SELECT 'STUDENT' AS role, COUNT(*) AS count FROM user_tb WHERE role='STUDENT'
UNION ALL
SELECT 'STAFF', COUNT(*) FROM user_tb WHERE role='STAFF';
