-- Robust introduction of ADMIN role while preventing data truncation errors.
-- Some environments may still have legacy roles (e.g., LIBRARIAN, TEACHER) making a direct
-- ENUM restriction cause 'Data truncated' on ALTER. We temporarily relax to VARCHAR, clean data, then re-apply ENUM.

-- 1. Temporarily drop ENUM constraint (idempotent even if already VARCHAR)
ALTER TABLE user_tb MODIFY role VARCHAR(20) NOT NULL;

-- 2. Normalize any legacy / invalid roles back to STAFF (keep existing STUDENT/STAFF/ADMIN if present)
UPDATE user_tb SET role='STAFF' WHERE role NOT IN ('STUDENT','STAFF','ADMIN');

-- 3. Add ADMIN as an allowed enum value (final constraint)
ALTER TABLE user_tb MODIFY role ENUM('STUDENT','STAFF','ADMIN') NOT NULL;

-- 4. (Optional) Promote a specific user to ADMIN (uncomment & adjust email)
-- UPDATE user_tb SET role='ADMIN' WHERE email='admin@example.com';

-- 5. Report counts (optional diagnostics)
SELECT role, COUNT(*) AS cnt FROM user_tb GROUP BY role;
