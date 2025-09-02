-- Add blocked flag to user_tb to allow administrators to prevent login
-- Idempotent: only adds column if missing (MySQL syntax; adjust for other DBs)
ALTER TABLE user_tb ADD COLUMN IF NOT EXISTS blocked TINYINT(1) NOT NULL DEFAULT 0;

-- Initialize any NULLs defensively (older MySQL versions may not support IF NOT EXISTS above)
UPDATE user_tb SET blocked = 0 WHERE blocked IS NULL;
