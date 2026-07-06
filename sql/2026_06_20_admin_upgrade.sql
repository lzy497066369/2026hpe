SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 2026-06-20 admin upgrade
-- 请先在数据库管理工具中选中线上库 hpe_activity 后再执行。

ALTER TABLE `users`
  ADD COLUMN `username` varchar(255) NULL AFTER `name`,
  ADD COLUMN `work_city` varchar(255) NULL AFTER `address`,
  ADD COLUMN `mail_code` varchar(255) NULL AFTER `work_city`,
  ADD COLUMN `work_address_code` varchar(255) NULL AFTER `mail_code`;

CREATE TABLE `exports` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `completed_at` timestamp NULL DEFAULT NULL,
  `file_disk` varchar(255) NOT NULL,
  `file_name` varchar(255) NULL DEFAULT NULL,
  `exporter` varchar(255) NOT NULL,
  `processed_rows` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `total_rows` int(10) UNSIGNED NOT NULL,
  `successful_rows` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `exports_user_id_foreign` (`user_id`) USING BTREE,
  CONSTRAINT `exports_user_id_foreign`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

ALTER TABLE `works`
  ADD INDEX `works_submitted_at_index` (`submitted_at`),
  ADD INDEX `works_audit_submitted_index` (`audit_status`, `submitted_at`),
  ADD INDEX `works_group_type_submitted_index` (`group`, `type`, `submitted_at`),
  ADD INDEX `works_vote_count_index` (`vote_count`);

ALTER TABLE `registration_profiles`
  ADD INDEX `registration_profiles_submitted_at_index` (`submitted_at`),
  ADD INDEX `registration_profiles_audit_submitted_index` (`audit_status`, `submitted_at`);

ALTER TABLE `quota_applications`
  ADD INDEX `quota_applications_submitted_at_index` (`submitted_at`),
  ADD INDEX `quota_applications_audit_submitted_index` (`audit_status`, `submitted_at`);

ALTER TABLE `lottery_records`
  ADD INDEX `lottery_records_drawn_at_index` (`drawn_at`),
  ADD INDEX `lottery_records_result_drawn_index` (`result_status`, `drawn_at`);

ALTER TABLE `game_records`
  ADD INDEX `game_records_played_at_index` (`played_at`),
  ADD INDEX `game_records_distance_index` (`distance`),
  ADD INDEX `game_records_duration_index` (`duration`);

ALTER TABLE `operation_logs`
  ADD INDEX `operation_logs_created_at_index` (`created_at`),
  ADD INDEX `operation_logs_module_created_index` (`module`, `created_at`);

SET FOREIGN_KEY_CHECKS = 1;
