-- 2026 HPE activity data reset script
-- Purpose: clear user-generated activity data while keeping accounts and base configuration.
-- Keeps:
--   admin users: role in ('admin', 'super_admin', 'operator', 'auditor')
--   prizes
--   activity_settings
--   migrations
--
-- Usage:
--   1. Backup database first.
--   2. Run in the target MySQL database:
--      mysql -u USER -p DATABASE_NAME < sql/reset_activity_data.sql

SET FOREIGN_KEY_CHECKS = 0;

-- Prize claiming and lottery results
TRUNCATE TABLE prize_claims;
TRUNCATE TABLE lottery_records;
TRUNCATE TABLE lottery_qualifications;

-- Game data
TRUNCATE TABLE game_records;

-- Works and votes
TRUNCATE TABLE work_votes;
TRUNCATE TABLE works;

-- Registration / quota / upload data
TRUNCATE TABLE quota_applications;
TRUNCATE TABLE registration_profiles;
TRUNCATE TABLE uploaded_files;

-- Login/session-like API tokens
TRUNCATE TABLE api_tokens;
TRUNCATE TABLE personal_access_tokens;

-- Export and queued batch records
TRUNCATE TABLE exports;
TRUNCATE TABLE job_batches;

-- Sessions and notifications
TRUNCATE TABLE sessions;
TRUNCATE TABLE notifications;

-- Admin operation logs
TRUNCATE TABLE operation_logs;

-- Users
-- Keep backend/admin accounts, clear normal activity users.
DELETE FROM users
WHERE role IS NULL
   OR role NOT IN ('admin', 'super_admin', 'operator', 'auditor');

SET FOREIGN_KEY_CHECKS = 1;

-- Optional full reset blocks:
-- Uncomment only if you also want to remove prize definitions or settings.
--
-- SET FOREIGN_KEY_CHECKS = 0;
-- TRUNCATE TABLE prizes;
-- TRUNCATE TABLE activity_settings;
-- SET FOREIGN_KEY_CHECKS = 1;
--
-- Do NOT truncate users unless you are sure you want to remove admin accounts.
-- This script intentionally deletes only non-admin users instead.
