/*
 Navicat Premium Dump SQL

 Source Server         : localhost
 Source Server Type    : MySQL
 Source Server Version : 50738 (5.7.38-log)
 Source Host           : localhost:3306
 Source Schema         : hpe_activity

 Target Server Type    : MySQL
 Target Server Version : 50738 (5.7.38-log)
 File Encoding         : 65001

 Date: 15/06/2026 17:51:15
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
-- 线上导入前请先在数据库面板中选中目标库。
-- 为避免线上账号无建库权限导致失败，这里不再执行 CREATE DATABASE / USE。

-- ----------------------------

-- ----------------------------
-- Drop tables in dependency order for online import
-- ----------------------------
DROP TABLE IF EXISTS `operation_logs`;
DROP TABLE IF EXISTS `quota_applications`;
DROP TABLE IF EXISTS `activity_settings`;
DROP TABLE IF EXISTS `api_tokens`;
DROP TABLE IF EXISTS `game_records`;
DROP TABLE IF EXISTS `lottery_qualifications`;
DROP TABLE IF EXISTS `prize_claims`;
DROP TABLE IF EXISTS `lottery_records`;
DROP TABLE IF EXISTS `registration_profiles`;
DROP TABLE IF EXISTS `work_votes`;
DROP TABLE IF EXISTS `works`;
DROP TABLE IF EXISTS `uploaded_files`;
DROP TABLE IF EXISTS `prizes`;
DROP TABLE IF EXISTS `personal_access_tokens`;
DROP TABLE IF EXISTS `sessions`;
DROP TABLE IF EXISTS `password_reset_tokens`;
DROP TABLE IF EXISTS `migrations`;
DROP TABLE IF EXISTS `jobs`;
DROP TABLE IF EXISTS `job_batches`;
DROP TABLE IF EXISTS `failed_jobs`;
DROP TABLE IF EXISTS `cache_locks`;
DROP TABLE IF EXISTS `cache`;
DROP TABLE IF EXISTS `users`;

-- ----------------------------
-- Table structure for users
-- ----------------------------
CREATE TABLE `users`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_no` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nickname` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `role` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `users_email_unique`(`email`) USING BTREE,
  UNIQUE INDEX `users_employee_no_unique`(`employee_no`) USING BTREE,
  INDEX `users_status_index`(`status`) USING BTREE,
  INDEX `users_role_index`(`role`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'Demo User', 'demo@example.com', 'E0001', 'demo', '13800000000', 'Shanghai', NULL, 'active', 'user', NULL, '$2y$12$S9p4eXXCNLmzm4Fmx7WsCu2rKDyasPwYkDMStXQRsEs9SrrEeTGwO', NULL, '2026-06-12 05:34:43', '2026-06-12 05:34:43');
INSERT INTO `users` VALUES (2, 'Author User', 'author@example.com', 'E0002', 'author', '13900000000', 'Shanghai', NULL, 'active', 'user', NULL, '$2y$12$wNz4iCATUY7sxBtn8QVEu.4l7MyAh4W8CkBt5bW5ZX9e0Ul1x2MJW', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `users` VALUES (3, 'Admin User', 'admin@example.com', 'A0001', 'admin', '13700000000', 'Shanghai', NULL, 'active', 'admin', NULL, '$2y$12$v1WY2UzQGO/sRrilQZSD1.K.sqT8zMeLHMZ6zKNc9So38ZDunTu2O', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `users` VALUES (4, '测试用户一', 'user1001@example.com', 'E1001', '像素筑梦用户1', '13810001001', '上海', NULL, 'active', 'user', NULL, '$2y$12$985hMgMD0UcG79HO.I3EfOYH4ebbBFnBK0Rn4nvQtwflKjTzJgn2e', NULL, '2026-06-13 05:39:17', '2026-06-13 05:39:17');
INSERT INTO `users` VALUES (5, '测试用户二', 'user1002@example.com', 'E1002', '像素筑梦用户2', '13810001002', '北京', NULL, 'active', 'user', NULL, '$2y$12$MMsnwElJ8kOV.q0EDWnedOFLKT3O5zcHnx0A6HmZCK07FgDziseGS', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (6, '测试用户三', 'user1003@example.com', 'E1003', '像素筑梦用户3', '13810001003', '广州', NULL, 'active', 'user', NULL, '$2y$12$F3yMBTSPzwnpImboLJK7dOZflAkAwsz74QTykYguVea.IWWr6Nv7i', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (7, '测试用户四', 'user1004@example.com', 'E1004', '像素筑梦用户4', '13810001004', '深圳', NULL, 'active', 'user', NULL, '$2y$12$.Qi6pqPVz.dTLJT9t7i8p.jHTFrdksZRTiufeXUAeQII61jHF7LHe', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (8, '儿童组测试家长', 'child1005@example.com', 'E1005', '小画家家长', '13810001005', '杭州', NULL, 'active', 'user', NULL, '$2y$12$wnil71n01wtkQbH7X2Uyu.qsC5xdheBUqtCjaxuzEJAjO3A5xwlBu', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (9, '员工组测试用户', 'staff1006@example.com', 'E1006', '员工绘趣', '13810001006', '成都', NULL, 'active', 'user', NULL, '$2y$12$BAqeeXQ5DF41HPngDPJoqO/nqRDY.UUmcS5mNQGmmo/P8iVqgWSfy', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (10, '测试管理员', 'admin1001@example.com', 'A1001', '像素筑梦管理员', '13810001999', '上海', NULL, 'active', 'admin', NULL, '$2y$12$cmzg3ngItYBee4SJYKVy3umn/P1qqMg3qcHcixDNK.W0VmySY/xSa', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');

-- ----------------------------
-- Table structure for cache
-- ----------------------------
CREATE TABLE `cache`  (
  `key` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`) USING BTREE,
  INDEX `cache_expiration_index`(`expiration`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of cache
-- ----------------------------

-- ----------------------------
-- Table structure for cache_locks
-- ----------------------------
CREATE TABLE `cache_locks`  (
  `key` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`) USING BTREE,
  INDEX `cache_locks_expiration_index`(`expiration`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of cache_locks
-- ----------------------------

-- ----------------------------
-- Table structure for failed_jobs
-- ----------------------------
CREATE TABLE `failed_jobs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `uuid` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `failed_jobs_uuid_unique`(`uuid`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of failed_jobs
-- ----------------------------

-- ----------------------------
-- Table structure for job_batches
-- ----------------------------
CREATE TABLE `job_batches`  (
  `id` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `cancelled_at` int(11) NULL DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of job_batches
-- ----------------------------

-- ----------------------------
-- Table structure for jobs
-- ----------------------------
CREATE TABLE `jobs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `queue` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED NULL DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `jobs_queue_index`(`queue`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of jobs
-- ----------------------------

-- ----------------------------
-- Table structure for migrations
-- ----------------------------
CREATE TABLE `migrations`  (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of migrations
-- ----------------------------
INSERT INTO `migrations` VALUES (1, '0001_01_01_000000_create_users_table', 1);
INSERT INTO `migrations` VALUES (2, '0001_01_01_000001_create_cache_table', 1);
INSERT INTO `migrations` VALUES (3, '0001_01_01_000002_create_jobs_table', 1);
INSERT INTO `migrations` VALUES (4, '2026_06_12_000001_create_activity_domain_tables', 1);
INSERT INTO `migrations` VALUES (5, '2026_06_12_000002_create_personal_access_tokens_table', 1);
INSERT INTO `migrations` VALUES (6, '2026_06_17_000001_add_material_file_ids_to_registration_profiles', 1);
INSERT INTO `migrations` VALUES (7, '2026_06_17_000002_create_quota_applications_table', 1);
INSERT INTO `migrations` VALUES (8, '2026_06_17_021320_create_activity_settings_table', 1);
INSERT INTO `migrations` VALUES (9, '2026_06_17_021320_create_operation_logs_table', 1);

-- ----------------------------
-- Table structure for password_reset_tokens
-- ----------------------------
CREATE TABLE `password_reset_tokens`  (
  `email` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of password_reset_tokens
-- ----------------------------

-- ----------------------------
-- Table structure for sessions
-- ----------------------------
CREATE TABLE `sessions`  (
  `id` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `sessions_user_id_index`(`user_id`) USING BTREE,
  INDEX `sessions_last_activity_index`(`last_activity`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sessions
-- ----------------------------
INSERT INTO `sessions` VALUES ('9rwa7wy2NiepvENi4OKAEmeYOxEkVnQBSaWRnNl2', NULL, '127.0.0.1', 'node', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiTHNUOTJyV2N2c1dSbXZkYm9LQkt0YnRZRFJvTjV3bEF0V3FWNWZZMyI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjI6Imh0dHA6Ly8xMjcuMC4wLjE6MTgwMDAiO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1781252608);
INSERT INTO `sessions` VALUES ('DcEf2JOGAWbZZZrnSjj7vrkkVSio6vBVRcqZ0bhQ', NULL, '127.0.0.1', 'node', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiUWpidFhJOHN3RVo4MG1CRzc5Yk84OHpYZHZjUVZCYUR1NGdNb2tIRSI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjI6Imh0dHA6Ly8xMjcuMC4wLjE6MTgwMDAiO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1781252608);
INSERT INTO `sessions` VALUES ('ioNECGseAdtTDgZgo0b1uookgoHZMdV1ZyaXjhTl', NULL, '127.0.0.1', 'node', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoibUF0NlBJTXJTRVRycDlwNERCcjJ1TzlKM0Y3OHNlamliSUdLQUxFQSI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjI6Imh0dHA6Ly8xMjcuMC4wLjE6MTgwMDAiO3M6NToicm91dGUiO047fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=', 1781252608);
INSERT INTO `sessions` VALUES ('R5rFiRZs8Zw9qDxVghkIkVX33CRLKBGv7z1fOked', NULL, '127.0.0.1', 'Codex local server discovery', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiNlpPTVFldUR4Nk5XQmhqeVlVbXJJbkczVmVjYktqclRVRExPQXRsSiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAxMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1781502494);

-- ----------------------------
-- Table structure for personal_access_tokens
-- ----------------------------
CREATE TABLE `personal_access_tokens`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `personal_access_tokens_token_unique`(`token`) USING BTREE,
  INDEX `personal_access_tokens_tokenable_type_tokenable_id_index`(`tokenable_type`, `tokenable_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of personal_access_tokens
-- ----------------------------
INSERT INTO `personal_access_tokens` VALUES (2, 'App\\Models\\User', 4, 'h5-api', 'e54262e13a16d35e1f302d7787cb039d64f9fc3ff655df9643d2f5f6e4b94428', '[\"*\"]', NULL, NULL, '2026-06-13 05:47:54', '2026-06-13 05:47:54');
INSERT INTO `personal_access_tokens` VALUES (3, 'App\\Models\\User', 4, 'h5-api', '2e35c6c1e848da47b77bf2e4263c79e88947aafed5a2a7f58caff80fefe5cb20', '[\"*\"]', NULL, NULL, '2026-06-13 05:51:00', '2026-06-13 05:51:00');
INSERT INTO `personal_access_tokens` VALUES (4, 'App\\Models\\User', 4, 'h5-api', '583bbc7474a66b0aa8216d24e38229d60d30db2c964b580bc92c0c2a32443ed8', '[\"*\"]', NULL, NULL, '2026-06-13 05:54:17', '2026-06-13 05:54:17');
INSERT INTO `personal_access_tokens` VALUES (5, 'App\\Models\\User', 4, 'h5-api', '628c123970f29baa2fb7ce9d94742d60b31fff97393eac92fcf3841e45952ca0', '[\"*\"]', NULL, NULL, '2026-06-13 05:58:34', '2026-06-13 05:58:34');
INSERT INTO `personal_access_tokens` VALUES (6, 'App\\Models\\User', 10, 'h5-api', 'aca6bff8e06b6be86ed0ff01e8f074224233835324b7d481e8e9c8af9918cd38', '[\"*\"]', '2026-06-15 07:25:58', NULL, '2026-06-15 06:50:58', '2026-06-15 07:25:58');
INSERT INTO `personal_access_tokens` VALUES (7, 'App\\Models\\User', 10, 'h5-api', '78ed44b3f2a6513b23204d886adea0e7710f8d6b6312b5c961f166066b1773ce', '[\"*\"]', '2026-06-15 09:12:12', NULL, '2026-06-15 07:26:36', '2026-06-15 09:12:12');
INSERT INTO `personal_access_tokens` VALUES (8, 'App\\Models\\User', 1, 'h5-api', '3c7bad8dc90f69fe2cfb3ab8c6885003b01896d972d50b1e1862fb453749ae8f', '[\"*\"]', '2026-06-15 08:40:16', NULL, '2026-06-15 08:26:11', '2026-06-15 08:40:16');

-- ----------------------------
-- Table structure for activity_settings
-- ----------------------------
CREATE TABLE `activity_settings`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `key` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'string',
  `value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `activity_settings_key_unique`(`key`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of activity_settings
-- ----------------------------

-- ----------------------------
-- Table structure for operation_logs
-- ----------------------------
CREATE TABLE `operation_logs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `module` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `action` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_type` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `target_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `operation_logs_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `operation_logs_module_index`(`module`) USING BTREE,
  INDEX `operation_logs_action_index`(`action`) USING BTREE,
  INDEX `operation_logs_target_type_index`(`target_type`) USING BTREE,
  INDEX `operation_logs_target_id_index`(`target_id`) USING BTREE,
  CONSTRAINT `operation_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of operation_logs
-- ----------------------------

-- ----------------------------
-- Table structure for prizes
-- ----------------------------
CREATE TABLE `prizes`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `level` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `stock` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `prizes_level_index`(`level`) USING BTREE,
  INDEX `prizes_status_index`(`status`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of prizes
-- ----------------------------
INSERT INTO `prizes` VALUES (1, '手有余香奖', 'vote_lucky', 10, 'active', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `prizes` VALUES (2, '逐梦乐园奖', 'dream_park', 3, 'active', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `prizes` VALUES (3, '赛博筑梦家才艺大赛奖', 'talent_top', 60, 'active', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `prizes` VALUES (4, '线上小游戏奖/像素游戏王', 'game_top', 10, 'active', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `prizes` VALUES (5, '阳光普照奖', 'participation', 0, 'active', NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');

-- ----------------------------
-- Table structure for uploaded_files
-- ----------------------------
CREATE TABLE `uploaded_files`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `disk` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'local',
  `path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mime_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'application/octet-stream',
  `size` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `checksum` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `usage_type` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_committed` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `uploaded_files_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `uploaded_files_usage_type_index`(`usage_type`) USING BTREE,
  CONSTRAINT `uploaded_files_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of uploaded_files
-- ----------------------------

-- ----------------------------
-- Table structure for works
-- ----------------------------
CREATE TABLE `works`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `group` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `cover_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `content_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `tool_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `prompt_text` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `audit_status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `publish_status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'hidden',
  `vote_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `works_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `works_cover_file_id_foreign`(`cover_file_id`) USING BTREE,
  INDEX `works_content_file_id_foreign`(`content_file_id`) USING BTREE,
  INDEX `works_type_index`(`type`) USING BTREE,
  INDEX `works_group_index`(`group`) USING BTREE,
  INDEX `works_audit_status_index`(`audit_status`) USING BTREE,
  INDEX `works_publish_status_index`(`publish_status`) USING BTREE,
  CONSTRAINT `works_content_file_id_foreign` FOREIGN KEY (`content_file_id`) REFERENCES `uploaded_files` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `works_cover_file_id_foreign` FOREIGN KEY (`cover_file_id`) REFERENCES `uploaded_files` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `works_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of works
-- ----------------------------
INSERT INTO `works` VALUES (1, 2, 'traditional', 'employee', 'Demo Work', 'Seed work for local API testing.', NULL, NULL, NULL, NULL, 'published', 'published', 0, NULL, NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');

-- ----------------------------
-- Table structure for api_tokens
-- ----------------------------
CREATE TABLE `api_tokens`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `token_hash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `api_tokens_token_hash_unique`(`token_hash`) USING BTREE,
  INDEX `api_tokens_user_id_foreign`(`user_id`) USING BTREE,
  CONSTRAINT `api_tokens_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of api_tokens
-- ----------------------------

-- ----------------------------
-- Table structure for game_records
-- ----------------------------
CREATE TABLE `game_records`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `distance` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `score` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `duration` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `played_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `game_records_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `game_records_score_distance_index`(`score`, `distance`) USING BTREE,
  CONSTRAINT `game_records_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of game_records
-- ----------------------------
INSERT INTO `game_records` VALUES (1, 10, 6486, 13200, 30, '2026-06-15 07:27:09', '2026-06-15 07:27:09', '2026-06-15 07:27:09');

-- ----------------------------
-- Table structure for lottery_qualifications
-- ----------------------------
CREATE TABLE `lottery_qualifications`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `source_type` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `qualified` tinyint(1) NOT NULL DEFAULT 0,
  `chance_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `used_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `lottery_qualifications_user_id_source_type_unique`(`user_id`, `source_type`) USING BTREE,
  INDEX `lottery_qualifications_source_type_index`(`source_type`) USING BTREE,
  CONSTRAINT `lottery_qualifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of lottery_qualifications
-- ----------------------------

-- ----------------------------
-- Table structure for lottery_records
-- ----------------------------
CREATE TABLE `lottery_records`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `prize_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `result_status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `drawn_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `lottery_records_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `lottery_records_prize_id_foreign`(`prize_id`) USING BTREE,
  INDEX `lottery_records_result_status_index`(`result_status`) USING BTREE,
  CONSTRAINT `lottery_records_prize_id_foreign` FOREIGN KEY (`prize_id`) REFERENCES `prizes` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `lottery_records_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of lottery_records
-- ----------------------------
INSERT INTO `lottery_records` VALUES (1, 2, 3, 'won', '2026-06-12 05:34:58', '2026-06-12 05:34:58', '2026-06-12 05:34:58');

-- ----------------------------
-- Table structure for prize_claims
-- ----------------------------
CREATE TABLE `prize_claims`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `lottery_record_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `claim_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `pickup_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `pickup_phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `pickup_employee_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `pickup_remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `claim_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `prize_claims_lottery_record_id_unique`(`lottery_record_id`) USING BTREE,
  INDEX `prize_claims_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `prize_claims_claim_status_index`(`claim_status`) USING BTREE,
  CONSTRAINT `prize_claims_lottery_record_id_foreign` FOREIGN KEY (`lottery_record_id`) REFERENCES `lottery_records` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `prize_claims_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of prize_claims
-- ----------------------------

-- ----------------------------
-- Table structure for registration_profiles
-- ----------------------------
CREATE TABLE `registration_profiles`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `employee_no` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `department` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `material_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `material_file_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `audit_status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `audit_remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `registration_profiles_user_id_unique`(`user_id`) USING BTREE,
  INDEX `registration_profiles_material_file_id_foreign`(`material_file_id`) USING BTREE,
  INDEX `registration_profiles_employee_no_index`(`employee_no`) USING BTREE,
  INDEX `registration_profiles_audit_status_index`(`audit_status`) USING BTREE,
  CONSTRAINT `registration_profiles_material_file_id_foreign` FOREIGN KEY (`material_file_id`) REFERENCES `uploaded_files` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `registration_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of registration_profiles
-- ----------------------------
INSERT INTO `registration_profiles` VALUES (1, 1, 'E0001', 'Demo User', 'Demo Department', '13800000000', NULL, NULL, 'draft', NULL, NULL, NULL, '2026-06-12 05:34:44', '2026-06-12 05:34:44');

-- ----------------------------
-- Table structure for quota_applications
-- ----------------------------
CREATE TABLE `quota_applications`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `employee_no` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `material_file_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `audit_status` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `audit_remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `quota_applications_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `quota_applications_employee_no_index`(`employee_no`) USING BTREE,
  INDEX `quota_applications_audit_status_index`(`audit_status`) USING BTREE,
  CONSTRAINT `quota_applications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of quota_applications
-- ----------------------------

-- ----------------------------
-- Table structure for work_votes
-- ----------------------------
CREATE TABLE `work_votes`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `work_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `vote_date` date NOT NULL,
  `source` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'h5',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `work_votes_work_id_foreign`(`work_id`) USING BTREE,
  INDEX `work_votes_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `work_votes_vote_date_index`(`vote_date`) USING BTREE,
  CONSTRAINT `work_votes_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `work_votes_work_id_foreign` FOREIGN KEY (`work_id`) REFERENCES `works` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of work_votes
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;
