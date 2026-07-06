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

 Date: 18/06/2026 11:51:25
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for activity_settings
-- ----------------------------
DROP TABLE IF EXISTS `activity_settings`;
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
-- Table structure for api_tokens
-- ----------------------------
DROP TABLE IF EXISTS `api_tokens`;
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
-- Table structure for cache
-- ----------------------------
DROP TABLE IF EXISTS `cache`;
CREATE TABLE `cache`  (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
DROP TABLE IF EXISTS `cache_locks`;
CREATE TABLE `cache_locks`  (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE `failed_jobs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
-- Table structure for game_records
-- ----------------------------
DROP TABLE IF EXISTS `game_records`;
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
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of game_records
-- ----------------------------
INSERT INTO `game_records` VALUES (1, 10, 6486, 13200, 30, '2026-06-15 07:27:09', '2026-06-15 07:27:09', '2026-06-15 07:27:09');
INSERT INTO `game_records` VALUES (2, 4, 6900, 14100, 30, '2026-06-17 23:42:33', '2026-06-17 23:42:33', '2026-06-17 23:42:33');
INSERT INTO `game_records` VALUES (3, 4, 87, 1575, 5, '2026-06-18 01:02:10', '2026-06-18 01:02:10', '2026-06-18 01:02:10');
INSERT INTO `game_records` VALUES (4, 4, 159, 2694, 9, '2026-06-18 01:02:21', '2026-06-18 01:02:21', '2026-06-18 01:02:21');
INSERT INTO `game_records` VALUES (5, 4, 87, 1295, 5, '2026-06-18 01:02:55', '2026-06-18 01:02:55', '2026-06-18 01:02:55');
INSERT INTO `game_records` VALUES (6, 4, 760, 14396, 33, '2026-06-18 01:03:58', '2026-06-18 01:03:58', '2026-06-18 01:03:58');
INSERT INTO `game_records` VALUES (7, 4, 69, 835, 4, '2026-06-18 01:06:24', '2026-06-18 01:06:24', '2026-06-18 01:06:24');
INSERT INTO `game_records` VALUES (8, 4, 52, 526, 3, '2026-06-18 01:09:49', '2026-06-18 01:09:49', '2026-06-18 01:09:49');
INSERT INTO `game_records` VALUES (9, 4, 61, 610, 4, '2026-06-18 01:09:55', '2026-06-18 01:09:55', '2026-06-18 01:09:55');
INSERT INTO `game_records` VALUES (10, 4, 52, 1046, 3, '2026-06-18 01:10:03', '2026-06-18 01:10:03', '2026-06-18 01:10:03');
INSERT INTO `game_records` VALUES (11, 4, 116, 2067, 7, '2026-06-18 01:10:13', '2026-06-18 01:10:13', '2026-06-18 01:10:13');
INSERT INTO `game_records` VALUES (12, 4, 215, 3634, 10, '2026-06-18 01:10:25', '2026-06-18 01:10:25', '2026-06-18 01:10:25');
INSERT INTO `game_records` VALUES (13, 4, 812, 13499, 37, '2026-06-18 09:44:21', '2026-06-18 09:44:21', '2026-06-18 09:44:21');
INSERT INTO `game_records` VALUES (14, 4, 480, 8239, 22, '2026-06-18 10:32:31', '2026-06-18 10:32:31', '2026-06-18 10:32:31');
INSERT INTO `game_records` VALUES (15, 4, 91, 1379, 6, '2026-06-18 10:34:05', '2026-06-18 10:34:05', '2026-06-18 10:34:05');

-- ----------------------------
-- Table structure for job_batches
-- ----------------------------
DROP TABLE IF EXISTS `job_batches`;
CREATE TABLE `job_batches`  (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
DROP TABLE IF EXISTS `jobs`;
CREATE TABLE `jobs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
-- Table structure for lottery_qualifications
-- ----------------------------
DROP TABLE IF EXISTS `lottery_qualifications`;
CREATE TABLE `lottery_qualifications`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `source_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
DROP TABLE IF EXISTS `lottery_records`;
CREATE TABLE `lottery_records`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `prize_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `result_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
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
-- Table structure for migrations
-- ----------------------------
DROP TABLE IF EXISTS `migrations`;
CREATE TABLE `migrations`  (
  `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
INSERT INTO `migrations` VALUES (6, '2026_06_17_000001_add_material_file_ids_to_registration_profiles', 2);
INSERT INTO `migrations` VALUES (7, '2026_06_17_021320_create_activity_settings_table', 2);
INSERT INTO `migrations` VALUES (8, '2026_06_17_021320_create_operation_logs_table', 2);
INSERT INTO `migrations` VALUES (9, '2026_06_17_000002_create_quota_applications_table', 3);

-- ----------------------------
-- Table structure for operation_logs
-- ----------------------------
DROP TABLE IF EXISTS `operation_logs`;
CREATE TABLE `operation_logs`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `module` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `target_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `payload` json NULL,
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
) ENGINE = InnoDB AUTO_INCREMENT = 15 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of operation_logs
-- ----------------------------
INSERT INTO `operation_logs` VALUES (1, 3, 'registration_profiles', 'approve', 'App\\Models\\RegistrationProfile', 2, '[]', '127.0.0.1', '2026-06-17 11:11:27', '2026-06-17 11:11:27');
INSERT INTO `operation_logs` VALUES (2, 3, 'works', 'approve', 'App\\Models\\Work', 6, '[]', '127.0.0.1', '2026-06-17 11:53:52', '2026-06-17 11:53:52');
INSERT INTO `operation_logs` VALUES (3, 3, 'works', 'approve', 'App\\Models\\Work', 1, '[]', '127.0.0.1', '2026-06-17 11:53:59', '2026-06-17 11:53:59');
INSERT INTO `operation_logs` VALUES (4, 3, 'registration_profiles', 'approve', 'App\\Models\\RegistrationProfile', 1, '[]', '127.0.0.1', '2026-06-17 11:54:34', '2026-06-17 11:54:34');
INSERT INTO `operation_logs` VALUES (5, 3, 'registration_profiles', 'approve', 'App\\Models\\RegistrationProfile', 3, '[]', '127.0.0.1', '2026-06-17 11:55:07', '2026-06-17 11:55:07');
INSERT INTO `operation_logs` VALUES (6, 3, 'registration_profiles', 'reject', 'App\\Models\\RegistrationProfile', 3, '[]', '127.0.0.1', '2026-06-17 11:55:33', '2026-06-17 11:55:33');
INSERT INTO `operation_logs` VALUES (7, 3, 'registration_profiles', 'approve', 'App\\Models\\RegistrationProfile', 3, '[]', '127.0.0.1', '2026-06-17 11:59:17', '2026-06-17 11:59:17');
INSERT INTO `operation_logs` VALUES (8, 3, 'registration_profiles', 'approve', 'App\\Models\\RegistrationProfile', 3, '[]', '127.0.0.1', '2026-06-17 20:37:03', '2026-06-17 20:37:03');
INSERT INTO `operation_logs` VALUES (9, 3, 'works', 'approve', 'App\\Models\\Work', 7, '[]', '127.0.0.1', '2026-06-17 20:42:38', '2026-06-17 20:42:38');
INSERT INTO `operation_logs` VALUES (10, 3, 'works', 'approve', 'App\\Models\\Work', 8, '[]', '127.0.0.1', '2026-06-17 20:42:40', '2026-06-17 20:42:40');
INSERT INTO `operation_logs` VALUES (11, 3, 'quota_applications', 'approve', 'App\\Models\\QuotaApplication', 3, '[]', '127.0.0.1', '2026-06-17 22:38:22', '2026-06-17 22:38:22');
INSERT INTO `operation_logs` VALUES (12, 3, 'quota_applications', 'approve', 'App\\Models\\QuotaApplication', 2, '[]', '127.0.0.1', '2026-06-17 22:38:25', '2026-06-17 22:38:25');
INSERT INTO `operation_logs` VALUES (13, 3, 'works', 'approve', 'App\\Models\\Work', 9, '[]', '127.0.0.1', '2026-06-17 23:00:06', '2026-06-17 23:00:06');
INSERT INTO `operation_logs` VALUES (14, 3, 'works', 'approve', 'App\\Models\\Work', 10, '[]', '127.0.0.1', '2026-06-17 23:00:08', '2026-06-17 23:00:08');

-- ----------------------------
-- Table structure for password_reset_tokens
-- ----------------------------
DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE `password_reset_tokens`  (
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of password_reset_tokens
-- ----------------------------

-- ----------------------------
-- Table structure for personal_access_tokens
-- ----------------------------
DROP TABLE IF EXISTS `personal_access_tokens`;
CREATE TABLE `personal_access_tokens`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
) ENGINE = InnoDB AUTO_INCREMENT = 29 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of personal_access_tokens
-- ----------------------------
INSERT INTO `personal_access_tokens` VALUES (2, 'App\\Models\\User', 4, 'h5-api', 'e54262e13a16d35e1f302d7787cb039d64f9fc3ff655df9643d2f5f6e4b94428', '[\"*\"]', NULL, NULL, '2026-06-13 05:47:54', '2026-06-13 05:47:54');
INSERT INTO `personal_access_tokens` VALUES (3, 'App\\Models\\User', 4, 'h5-api', '2e35c6c1e848da47b77bf2e4263c79e88947aafed5a2a7f58caff80fefe5cb20', '[\"*\"]', NULL, NULL, '2026-06-13 05:51:00', '2026-06-13 05:51:00');
INSERT INTO `personal_access_tokens` VALUES (4, 'App\\Models\\User', 4, 'h5-api', '583bbc7474a66b0aa8216d24e38229d60d30db2c964b580bc92c0c2a32443ed8', '[\"*\"]', NULL, NULL, '2026-06-13 05:54:17', '2026-06-13 05:54:17');
INSERT INTO `personal_access_tokens` VALUES (5, 'App\\Models\\User', 4, 'h5-api', '628c123970f29baa2fb7ce9d94742d60b31fff97393eac92fcf3841e45952ca0', '[\"*\"]', NULL, NULL, '2026-06-13 05:58:34', '2026-06-13 05:58:34');
INSERT INTO `personal_access_tokens` VALUES (6, 'App\\Models\\User', 10, 'h5-api', 'aca6bff8e06b6be86ed0ff01e8f074224233835324b7d481e8e9c8af9918cd38', '[\"*\"]', '2026-06-15 07:25:58', NULL, '2026-06-15 06:50:58', '2026-06-15 07:25:58');
INSERT INTO `personal_access_tokens` VALUES (7, 'App\\Models\\User', 10, 'h5-api', '78ed44b3f2a6513b23204d886adea0e7710f8d6b6312b5c961f166066b1773ce', '[\"*\"]', '2026-06-15 09:12:12', NULL, '2026-06-15 07:26:36', '2026-06-15 09:12:12');
INSERT INTO `personal_access_tokens` VALUES (8, 'App\\Models\\User', 1, 'h5-api', '3c7bad8dc90f69fe2cfb3ab8c6885003b01896d972d50b1e1862fb453749ae8f', '[\"*\"]', '2026-06-18 00:18:57', NULL, '2026-06-15 08:26:11', '2026-06-18 00:18:57');
INSERT INTO `personal_access_tokens` VALUES (9, 'App\\Models\\User', 1, 'h5-api', 'c72cf23183a66c8a850d12cc4b47ba1096e1d442f30ae7918a2704f18272639a', '[\"*\"]', '2026-06-16 09:49:06', NULL, '2026-06-16 08:28:40', '2026-06-16 09:49:06');
INSERT INTO `personal_access_tokens` VALUES (10, 'App\\Models\\User', 1, 'h5-api', 'fe383b76d9bd5096ac957f54ef6819274c19bae1218e1f3fad0a914c005df5c3', '[\"*\"]', '2026-06-16 09:58:48', NULL, '2026-06-16 09:58:09', '2026-06-16 09:58:48');
INSERT INTO `personal_access_tokens` VALUES (11, 'App\\Models\\User', 10, 'h5-api', 'd88b90e4fa69b60344930c5638e2826f79c6560f14cc96f8e340e0e15dd8f0f4', '[\"*\"]', '2026-06-17 11:25:08', NULL, '2026-06-17 01:39:47', '2026-06-17 11:25:08');
INSERT INTO `personal_access_tokens` VALUES (12, 'App\\Models\\User', 4, 'h5-api', 'b3eb797ded862efcfb705714f4e40ace6dd58787680ef000e9bcb73fbe0b4de7', '[\"*\"]', NULL, NULL, '2026-06-17 11:26:10', '2026-06-17 11:26:10');
INSERT INTO `personal_access_tokens` VALUES (13, 'App\\Models\\User', 4, 'h5-api', '49101bb1982804381f00b3c46c88a7751a0a1a35c09e3aa2c841fa6d1e778440', '[\"*\"]', '2026-06-17 11:27:54', NULL, '2026-06-17 11:26:40', '2026-06-17 11:27:54');
INSERT INTO `personal_access_tokens` VALUES (14, 'App\\Models\\User', 2, 'h5-api', 'fe7fbb2000e5c5ab35df4fd4f064664b4fa3228c9deb6553e72bc41832111041', '[\"*\"]', '2026-06-17 11:29:14', NULL, '2026-06-17 11:29:10', '2026-06-17 11:29:14');
INSERT INTO `personal_access_tokens` VALUES (15, 'App\\Models\\User', 2, 'h5-api', '7b934148e1ee73bda6e0bbf12f065b29e990da924b6125aeeba7ea8e1739de4b', '[\"*\"]', '2026-06-17 11:29:42', NULL, '2026-06-17 11:29:38', '2026-06-17 11:29:42');
INSERT INTO `personal_access_tokens` VALUES (16, 'App\\Models\\User', 2, 'h5-api', '8b5331fc000cb0a2968d17b132d0eab167c2db7bcfca90a0f72a226eee476753', '[\"*\"]', '2026-06-17 11:32:42', NULL, '2026-06-17 11:30:00', '2026-06-17 11:32:42');
INSERT INTO `personal_access_tokens` VALUES (17, 'App\\Models\\User', 2, 'h5-api', '638b438d247e5bb1239ea01936c563ee2677e8d3d3d7b138faf2601570077596', '[\"*\"]', NULL, NULL, '2026-06-17 11:35:36', '2026-06-17 11:35:36');
INSERT INTO `personal_access_tokens` VALUES (18, 'App\\Models\\User', 2, 'h5-api', '139bee4f19cd7a89da9450fa766cc7ab02ae41320e35db55e448d928f6631135', '[\"*\"]', '2026-06-17 11:38:05', NULL, '2026-06-17 11:37:09', '2026-06-17 11:38:05');
INSERT INTO `personal_access_tokens` VALUES (19, 'App\\Models\\User', 2, 'h5-api', '1b4b53bc38894f62f5cb65e26f44515fcface7b28aebd04c76276b681f27060f', '[\"*\"]', NULL, NULL, '2026-06-17 11:42:03', '2026-06-17 11:42:03');
INSERT INTO `personal_access_tokens` VALUES (20, 'App\\Models\\User', 2, 'h5-api', '97ac97e8df4772e823aeed5a6c5cd6967c8697998177559b3c3985e546e80098', '[\"*\"]', NULL, NULL, '2026-06-17 11:42:18', '2026-06-17 11:42:18');
INSERT INTO `personal_access_tokens` VALUES (21, 'App\\Models\\User', 4, 'h5-api', '23ff9c4a19a6542dbf4c4fc571567f5a3e958ffcddf5fb7d3ff6d9029675799e', '[\"*\"]', '2026-06-17 11:59:43', NULL, '2026-06-17 11:42:40', '2026-06-17 11:59:43');
INSERT INTO `personal_access_tokens` VALUES (22, 'App\\Models\\User', 5, 'h5-api', 'd4d7f8e8410d9981fdf5f93e5f6764d53e1c2bf1cc399b14ce5e7efd963bd7b2', '[\"*\"]', '2026-06-17 15:12:46', NULL, '2026-06-17 12:00:08', '2026-06-17 15:12:46');
INSERT INTO `personal_access_tokens` VALUES (23, 'App\\Models\\User', 4, 'h5-api', '7eafa898df158159a1cc0467e066177a318bd48eb47f7bcb0dd36195f949cda1', '[\"*\"]', NULL, NULL, '2026-06-17 16:10:41', '2026-06-17 16:10:41');
INSERT INTO `personal_access_tokens` VALUES (24, 'App\\Models\\User', 4, 'h5-api', '2c6d46dbcf0efe55c08b7d5d62816ea3c9db2d9f1cd67855d4a1748fe38ce945', '[\"*\"]', NULL, NULL, '2026-06-17 16:29:31', '2026-06-17 16:29:31');
INSERT INTO `personal_access_tokens` VALUES (25, 'App\\Models\\User', 4, 'h5-api', '76e2930c7709cdd7b3b4ed877ee73ca800a183373ed65e3235b9fbb647c529f3', '[\"*\"]', NULL, NULL, '2026-06-17 16:36:11', '2026-06-17 16:36:11');
INSERT INTO `personal_access_tokens` VALUES (26, 'App\\Models\\User', 4, 'h5-api', '920e6198c0c3ea431a28e3997b7ff2cf010410e4171c6e544de9fdba145306ac', '[\"*\"]', NULL, NULL, '2026-06-17 16:47:57', '2026-06-17 16:47:57');
INSERT INTO `personal_access_tokens` VALUES (27, 'App\\Models\\User', 4, 'h5-api', 'ae93f025fa0271de656bb1782ff902b141b44daf14a17bae7e47e1c1ba649a25', '[\"*\"]', NULL, NULL, '2026-06-17 16:51:26', '2026-06-17 16:51:26');
INSERT INTO `personal_access_tokens` VALUES (28, 'App\\Models\\User', 4, 'h5-api', '00dc4272d7ad01e20ec936c70df89e7e9d07544238747d30dcdd18d7d734a850', '[\"*\"]', '2026-06-18 10:39:05', NULL, '2026-06-17 16:54:03', '2026-06-18 10:39:05');

-- ----------------------------
-- Table structure for prize_claims
-- ----------------------------
DROP TABLE IF EXISTS `prize_claims`;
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
-- Table structure for prizes
-- ----------------------------
DROP TABLE IF EXISTS `prizes`;
CREATE TABLE `prizes`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `level` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `stock` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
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
-- Table structure for quota_applications
-- ----------------------------
DROP TABLE IF EXISTS `quota_applications`;
CREATE TABLE `quota_applications`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `employee_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `material_file_ids` json NULL,
  `audit_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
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
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of quota_applications
-- ----------------------------
INSERT INTO `quota_applications` VALUES (1, 4, 'E1001', '[\"46\", \"47\"]', 'submitted', NULL, '2026-06-17 21:54:13', NULL, '2026-06-17 21:54:13', '2026-06-17 21:54:13');
INSERT INTO `quota_applications` VALUES (2, 4, 'E1001', '[\"51\", \"52\"]', 'approved', NULL, '2026-06-17 22:30:02', '2026-06-17 22:38:25', '2026-06-17 21:56:45', '2026-06-17 22:38:25');
INSERT INTO `quota_applications` VALUES (3, 4, 'E1001', '[\"53\", \"55\"]', 'approved', NULL, '2026-06-17 22:37:25', '2026-06-17 22:38:22', '2026-06-17 22:37:25', '2026-06-17 22:38:22');

-- ----------------------------
-- Table structure for registration_profiles
-- ----------------------------
DROP TABLE IF EXISTS `registration_profiles`;
CREATE TABLE `registration_profiles`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `employee_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `department` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `material_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `material_file_ids` json NULL,
  `audit_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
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
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of registration_profiles
-- ----------------------------
INSERT INTO `registration_profiles` VALUES (1, 1, 'E0001', 'Demo User', 'Demo Department', '13800000000', NULL, NULL, 'approved', NULL, NULL, '2026-06-17 11:54:34', '2026-06-12 05:34:44', '2026-06-17 11:54:34');
INSERT INTO `registration_profiles` VALUES (2, 10, 'A1001', '测试管理员', '', '13810001999', 15, '[\"15\"]', 'approved', NULL, '2026-06-17 02:21:56', '2026-06-17 11:11:27', '2026-06-17 02:21:56', '2026-06-17 11:11:27');
INSERT INTO `registration_profiles` VALUES (3, 4, 'E1001', '测试用户一', '', '13810001001', 38, '[\"38\", \"39\"]', 'approved', NULL, '2026-06-17 20:31:33', '2026-06-17 20:37:03', '2026-06-17 11:54:56', '2026-06-17 20:37:03');

-- ----------------------------
-- Table structure for sessions
-- ----------------------------
DROP TABLE IF EXISTS `sessions`;
CREATE TABLE `sessions`  (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
INSERT INTO `sessions` VALUES ('tz7UPBBQrT0kYIvxFW1J9Q3vSa8qTnNorMwygYb2', 3, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36', 'YTo2OntzOjY6Il90b2tlbiI7czo0MDoiRkxuREdIenlDbGdQVDNUNnlLdlhneE9GUFgwYVlxQmZYQ0hRMVZVNyI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6NDY6Imh0dHA6Ly9sb2NhbGhvc3Q6ODAxMC9hZG1pbi9xdW90YS1hcHBsaWNhdGlvbnMiO3M6NToicm91dGUiO3M6NDk6ImZpbGFtZW50LmFkbWluLnJlc291cmNlcy5xdW90YS1hcHBsaWNhdGlvbnMuaW5kZXgiO31zOjY6Il9mbGFzaCI7YToyOntzOjM6Im9sZCI7YTowOnt9czozOiJuZXciO2E6MDp7fX1zOjUwOiJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI7aTozO3M6MTc6InBhc3N3b3JkX2hhc2hfd2ViIjtzOjY0OiJhYTRlMDQxMzZhYzc2M2E4ZmY0MzJiZGUwYTc4YzYwZDQ3MTg1N2RjYWQzZWRmZWU4YjAxNzU4NGZiMDhiZTU5IjtzOjY6InRhYmxlcyI7YTo2OntzOjQwOiJiZWYxODI5Y2NkYjZjOTYxMzBiODZjMzkwMDBkZWVlZF9jb2x1bW5zIjthOjY6e2k6MDthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czozOiJrZXkiO3M6NToibGFiZWwiO3M6OToi6YWN572u6ZSuIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo1OiJsYWJlbCI7czo1OiJsYWJlbCI7czoxMjoi6YWN572u5ZCN56ewIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MjthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo0OiJ0eXBlIjtzOjU6ImxhYmVsIjtzOjY6Iuexu+WeiyI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjM7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6NToidmFsdWUiO3M6NToibGFiZWwiO3M6OToi6YWN572u5YC8IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NDthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMToiZGVzY3JpcHRpb24iO3M6NToibGFiZWwiO3M6Njoi6K+05piOIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMDoidXBkYXRlZF9hdCI7czo1OiJsYWJlbCI7czoxMjoi5pu05paw5pe26Ze0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fX1zOjQwOiIwZmMzZjVkY2Q4MjJiZGM4ODY1MjJhOTk0ZWZmZDgyM19jb2x1bW5zIjthOjEzOntpOjA7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTM6InVzZXIubmlja25hbWUiO3M6NToibGFiZWwiO3M6Njoi5pi156ewIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMDoidXNlci5lbWFpbCI7czo1OiJsYWJlbCI7czo2OiLpgq7nrrEiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToyO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjExOiJlbXBsb3llZV9ubyI7czo1OiJsYWJlbCI7czo5OiLlkZjlt6Xlj7ciO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTozO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjQ6Im5hbWUiO3M6NToibGFiZWwiO3M6Njoi5aeT5ZCNIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NDthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMDoiZGVwYXJ0bWVudCI7czo1OiJsYWJlbCI7czo2OiLpg6jpl6giO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo1O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjc6ImNvbnRhY3QiO3M6NToibGFiZWwiO3M6MTI6IuiBlOezu+aWueW8jyI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjY7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTU6Im1hdGVyaWFsX2ltYWdlcyI7czo1OiJsYWJlbCI7czoxMjoi5p2Q5paZ5Zu+54mHIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NzthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMjoiYXVkaXRfc3RhdHVzIjtzOjU6ImxhYmVsIjtzOjEyOiLlrqHmoLjnirbmgIEiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo4O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEyOiJhdWRpdF9yZW1hcmsiO3M6NToibGFiZWwiO3M6MTI6IuWuoeaguOWkh+azqCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjk7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTI6InN1Ym1pdHRlZF9hdCI7czo1OiJsYWJlbCI7czoxMjoi5o+Q5Lqk5pe26Ze0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTA7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTE6InJldmlld2VkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLlrqHmoLjml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToxMTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMDoiY3JlYXRlZF9hdCI7czo1OiJsYWJlbCI7czoxMDoiQ3JlYXRlZCBhdCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjA7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjE7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtiOjE7fWk6MTI7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTA6InVwZGF0ZWRfYXQiO3M6NToibGFiZWwiO3M6MTA6IlVwZGF0ZWQgYXQiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjowO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjoxO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7YjoxO319czo0MDoiNWQwYzM0OTY2ZjZiYzdmMjRjMTllY2I0ODYwYWVlYWZfY29sdW1ucyI7YToxNjp7aTowO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEzOiJjb3ZlckZpbGUudXJsIjtzOjU6ImxhYmVsIjtzOjEyOiLkvZzlk4HlsIHpnaIiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToxO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjk6InVzZXIubmFtZSI7czo1OiJsYWJlbCI7czo2OiLlp5PlkI0iO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToyO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjE2OiJ1c2VyLmVtcGxveWVlX25vIjtzOjU6ImxhYmVsIjtzOjk6IuWRmOW3peWPtyI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjM7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTA6InVzZXIuZW1haWwiO3M6NToibGFiZWwiO3M6Njoi6YKu566xIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MDtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MTtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO2I6MTt9aTo0O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEzOiJ1c2VyLm5pY2tuYW1lIjtzOjU6ImxhYmVsIjtzOjY6IuaYteensCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjU7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6NDoidHlwZSI7czo1OiJsYWJlbCI7czo2OiLnsbvliKsiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo2O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjU6Imdyb3VwIjtzOjU6ImxhYmVsIjtzOjY6IuWIhue7hCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjc7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6NToidGl0bGUiO3M6NToibGFiZWwiO3M6MTI6IuS9nOWTgeagh+mimCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjg7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6OToidG9vbF9uYW1lIjtzOjU6ImxhYmVsIjtzOjEyOiLliJvkvZzlt6XlhbciO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo5O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEyOiJhdWRpdF9zdGF0dXMiO3M6NToibGFiZWwiO3M6MTI6IuWuoeaguOeKtuaAgSI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjEwO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjE0OiJwdWJsaXNoX3N0YXR1cyI7czo1OiJsYWJlbCI7czoxMjoi5Y+R5biD54q25oCBIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTE7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTA6InZvdGVfY291bnQiO3M6NToibGFiZWwiO3M6Njoi56Wo5pWwIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTI7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTI6InN1Ym1pdHRlZF9hdCI7czo1OiJsYWJlbCI7czoxMjoi5o+Q5Lqk5pe26Ze0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTM7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTE6InJldmlld2VkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLlrqHmoLjml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToxNDthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMDoiY3JlYXRlZF9hdCI7czo1OiJsYWJlbCI7czoxMDoiQ3JlYXRlZCBhdCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjA7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjE7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtiOjE7fWk6MTU7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTA6InVwZGF0ZWRfYXQiO3M6NToibGFiZWwiO3M6MTA6IlVwZGF0ZWQgYXQiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjowO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjoxO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7YjoxO319czo0MDoiZTY0NDgzM2Y0ZTRlMDg3MTIzMTVkYTcxYjMzZmFjZDJfY29sdW1ucyI7YToxMjp7aTowO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjQ6Im5hbWUiO3M6NToibGFiZWwiO3M6Njoi5aeT5ZCNIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo1OiJlbWFpbCI7czo1OiJsYWJlbCI7czo2OiLpgq7nrrEiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aToyO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjExOiJlbXBsb3llZV9ubyI7czo1OiJsYWJlbCI7czo5OiLlkZjlt6Xlj7ciO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTozO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjg6Im5pY2tuYW1lIjtzOjU6ImxhYmVsIjtzOjY6IuaYteensCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjQ7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6NToicGhvbmUiO3M6NToibGFiZWwiO3M6Njoi55S16K+dIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo3OiJhZGRyZXNzIjtzOjU6ImxhYmVsIjtzOjY6IuWcsOWdgCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjY7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MjA6ImF2YWlsYWJsZV93b3JrX3F1b3RhIjtzOjU6ImxhYmVsIjtzOjEyOiLkuIrkvKDmnLrkvJoiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo3O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjIwOiJyZW1haW5pbmdfd29ya19xdW90YSI7czo1OiJsYWJlbCI7czoxMjoi5Ymp5L2Z5py65LyaIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6ODthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo2OiJzdGF0dXMiO3M6NToibGFiZWwiO3M6Njoi54q25oCBIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6OTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo0OiJyb2xlIjtzOjU6ImxhYmVsIjtzOjY6IuinkuiJsiI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjEwO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEwOiJjcmVhdGVkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLliJvlu7rml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjowO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjoxO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7YjoxO31pOjExO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEwOiJ1cGRhdGVkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLmm7TmlrDml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjowO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjoxO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7YjoxO319czo0MDoiNDAzYjljZTRmZGFkNjQ5ZDgzNmFhODhmYTQwMTczM2JfY29sdW1ucyI7YToxMDp7aTowO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjc6InVzZXJfaWQiO3M6NToibGFiZWwiO3M6MTg6IuWGhemDqOeUqOaIt+e8luWPtyI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjA7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjE7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtiOjE7fWk6MTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo5OiJ1c2VyLm5hbWUiO3M6NToibGFiZWwiO3M6Njoi5aeT5ZCNIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MjthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxNjoidXNlci5lbXBsb3llZV9ubyI7czo1OiJsYWJlbCI7czo5OiLlkZjlt6Xlj7ciO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTozO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEzOiJ1c2VyLm5pY2tuYW1lIjtzOjU6ImxhYmVsIjtzOjY6IuaYteensCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjQ7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6ODoiZGlzdGFuY2UiO3M6NToibGFiZWwiO3M6Njoi6Led56a7IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NTthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czo1OiJzY29yZSI7czo1OiJsYWJlbCI7czo2OiLliIbmlbAiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo2O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjg6ImR1cmF0aW9uIjtzOjU6ImxhYmVsIjtzOjY6IuaXtumVvyI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjc7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6OToicGxheWVkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLmuLjmiI/ml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo4O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEwOiJjcmVhdGVkX2F0IjtzOjU6ImxhYmVsIjtzOjEwOiJDcmVhdGVkIGF0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MDtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MTtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO2I6MTt9aTo5O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEwOiJ1cGRhdGVkX2F0IjtzOjU6ImxhYmVsIjtzOjEwOiJVcGRhdGVkIGF0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MDtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MTtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO2I6MTt9fXM6NDA6ImNmNGI2ZjZiODNiZTEwZWNhMWFiNDJkYzljZGY1YmQ4X2NvbHVtbnMiO2E6ODp7aTowO2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEzOiJ1c2VyLm5pY2tuYW1lIjtzOjU6ImxhYmVsIjtzOjY6IuaYteensCI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjE7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTA6InVzZXIuZW1haWwiO3M6NToibGFiZWwiO3M6Njoi6YKu566xIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MjthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMToiZW1wbG95ZWVfbm8iO3M6NToibGFiZWwiO3M6OToi5ZGY5bel5Y+3IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6MzthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxNToibWF0ZXJpYWxfaW1hZ2VzIjtzOjU6ImxhYmVsIjtzOjEyOiLmnZDmlpnlm77niYciO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo0O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjEyOiJhdWRpdF9zdGF0dXMiO3M6NToibGFiZWwiO3M6MTI6IuWuoeaguOeKtuaAgSI7czo4OiJpc0hpZGRlbiI7YjowO3M6OToiaXNUb2dnbGVkIjtiOjE7czoxMjoiaXNUb2dnbGVhYmxlIjtiOjA7czoyNDoiaXNUb2dnbGVkSGlkZGVuQnlEZWZhdWx0IjtOO31pOjU7YTo3OntzOjQ6InR5cGUiO3M6NjoiY29sdW1uIjtzOjQ6Im5hbWUiO3M6MTI6ImF1ZGl0X3JlbWFyayI7czo1OiJsYWJlbCI7czoxMjoi5a6h5qC45aSH5rOoIjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fWk6NjthOjc6e3M6NDoidHlwZSI7czo2OiJjb2x1bW4iO3M6NDoibmFtZSI7czoxMjoic3VibWl0dGVkX2F0IjtzOjU6ImxhYmVsIjtzOjEyOiLmj5DkuqTml7bpl7QiO3M6ODoiaXNIaWRkZW4iO2I6MDtzOjk6ImlzVG9nZ2xlZCI7YjoxO3M6MTI6ImlzVG9nZ2xlYWJsZSI7YjowO3M6MjQ6ImlzVG9nZ2xlZEhpZGRlbkJ5RGVmYXVsdCI7Tjt9aTo3O2E6Nzp7czo0OiJ0eXBlIjtzOjY6ImNvbHVtbiI7czo0OiJuYW1lIjtzOjExOiJyZXZpZXdlZF9hdCI7czo1OiJsYWJlbCI7czoxMjoi5a6h5qC45pe26Ze0IjtzOjg6ImlzSGlkZGVuIjtiOjA7czo5OiJpc1RvZ2dsZWQiO2I6MTtzOjEyOiJpc1RvZ2dsZWFibGUiO2I6MDtzOjI0OiJpc1RvZ2dsZWRIaWRkZW5CeURlZmF1bHQiO047fX19fQ==', 1781712007);

-- ----------------------------
-- Table structure for uploaded_files
-- ----------------------------
DROP TABLE IF EXISTS `uploaded_files`;
CREATE TABLE `uploaded_files`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `disk` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'local',
  `path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mime_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'application/octet-stream',
  `size` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `checksum` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `usage_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_committed` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `uploaded_files_user_id_foreign`(`user_id`) USING BTREE,
  INDEX `uploaded_files_usage_type_index`(`usage_type`) USING BTREE,
  CONSTRAINT `uploaded_files_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 70 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of uploaded_files
-- ----------------------------
INSERT INTO `uploaded_files` VALUES (1, 1, 'public', 'uploads/registration_material/20260616/HjHUJNv5tUb4rzev4NZMfT4mrePsJjoBjGkJTutz.webp', 'http://localhost/storage/uploads/registration_material/20260616/HjHUJNv5tUb4rzev4NZMfT4mrePsJjoBjGkJTutz.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:36:53', '2026-06-16 09:36:53');
INSERT INTO `uploaded_files` VALUES (2, 1, 'public', 'uploads/registration_material/20260616/btO18ov4mKzJM5GKEN68ozmEa34EbYfcVakuMX5P.webp', 'http://localhost/storage/uploads/registration_material/20260616/btO18ov4mKzJM5GKEN68ozmEa34EbYfcVakuMX5P.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:36:58', '2026-06-16 09:36:58');
INSERT INTO `uploaded_files` VALUES (3, 1, 'public', 'uploads/registration_material/20260616/jQf1lugJwsG57YNOgIjoqrwwS0S4pqmOCNMsoyEA.webp', 'http://localhost/storage/uploads/registration_material/20260616/jQf1lugJwsG57YNOgIjoqrwwS0S4pqmOCNMsoyEA.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:39:46', '2026-06-16 09:39:46');
INSERT INTO `uploaded_files` VALUES (4, 1, 'public', 'uploads/registration_material/20260616/CO40Gpmq5V7YJiHDeFjMldPmHsPa7SuBOWaGfl4E.webp', 'http://localhost/storage/uploads/registration_material/20260616/CO40Gpmq5V7YJiHDeFjMldPmHsPa7SuBOWaGfl4E.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:39:49', '2026-06-16 09:39:49');
INSERT INTO `uploaded_files` VALUES (5, 1, 'public', 'uploads/registration_material/20260616/7XMiELuDGVryzYuSNQ6EK9BghsUoFioeMl1InaaV.webp', 'http://localhost/storage/uploads/registration_material/20260616/7XMiELuDGVryzYuSNQ6EK9BghsUoFioeMl1InaaV.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:39:51', '2026-06-16 09:39:51');
INSERT INTO `uploaded_files` VALUES (6, 1, 'public', 'uploads/registration_material/20260616/P975jxjCJuy2mqsAX6VbohqOfBvRhucSTogai6sH.webp', 'http://localhost/storage/uploads/registration_material/20260616/P975jxjCJuy2mqsAX6VbohqOfBvRhucSTogai6sH.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-16 09:39:53', '2026-06-16 09:39:53');
INSERT INTO `uploaded_files` VALUES (7, 10, 'public', 'uploads/work_content/20260617/xDHRdIB8E8rHKsoBap9CcmO5eTzuDuhGyHTU82dU.webp', 'http://localhost/storage/uploads/work_content/20260617/xDHRdIB8E8rHKsoBap9CcmO5eTzuDuhGyHTU82dU.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 01:40:02', '2026-06-17 01:40:24');
INSERT INTO `uploaded_files` VALUES (8, 10, 'public', 'uploads/work_content/20260617/u8ipNbQEVmQbgc6B1TlMdsvwnuEOcmyPzqYXesuH.webp', 'http://localhost/storage/uploads/work_content/20260617/u8ipNbQEVmQbgc6B1TlMdsvwnuEOcmyPzqYXesuH.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 01:41:44', '2026-06-17 01:41:44');
INSERT INTO `uploaded_files` VALUES (9, 10, 'public', 'uploads/registration_material/20260617/2IgkZGyn4CnFNi8KCnfkTiAWzITSujk35epqB8wQ.webp', 'http://localhost/storage/uploads/registration_material/20260617/2IgkZGyn4CnFNi8KCnfkTiAWzITSujk35epqB8wQ.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 01:52:04', '2026-06-17 01:52:04');
INSERT INTO `uploaded_files` VALUES (10, 10, 'public', 'uploads/registration_material/20260617/i7EAEGnNE4o954RYYADygL8fEWNCC6WfdC5Zl9QP.webp', 'http://localhost/storage/uploads/registration_material/20260617/i7EAEGnNE4o954RYYADygL8fEWNCC6WfdC5Zl9QP.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 01:52:05', '2026-06-17 01:52:05');
INSERT INTO `uploaded_files` VALUES (11, 10, 'public', 'uploads/registration_material/20260617/DEuCtauVpPguLCLSf2A9lHVPRinGKUeS6jxdNN5B.webp', 'http://localhost/storage/uploads/registration_material/20260617/DEuCtauVpPguLCLSf2A9lHVPRinGKUeS6jxdNN5B.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 01:52:39', '2026-06-17 01:52:39');
INSERT INTO `uploaded_files` VALUES (12, 10, 'public', 'uploads/registration_material/20260617/1z81JSsedpXJcP2vy7n6JF9dc2kBNTSeC5dNRTqN.webp', 'http://localhost/storage/uploads/registration_material/20260617/1z81JSsedpXJcP2vy7n6JF9dc2kBNTSeC5dNRTqN.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 01:52:45', '2026-06-17 01:52:45');
INSERT INTO `uploaded_files` VALUES (13, 10, 'public', 'uploads/registration_material/20260617/4pKlC9Girhfvrr3rmbhUU3uDVVK0LMMksRFibDqB.webp', 'http://localhost/storage/uploads/registration_material/20260617/4pKlC9Girhfvrr3rmbhUU3uDVVK0LMMksRFibDqB.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 02:03:03', '2026-06-17 02:03:03');
INSERT INTO `uploaded_files` VALUES (14, 10, 'public', 'uploads/registration_material/20260617/TlUdb7t8oFbVQiH07o4lWMWYirqgIMMmqM6ACzZt.webp', 'http://localhost/storage/uploads/registration_material/20260617/TlUdb7t8oFbVQiH07o4lWMWYirqgIMMmqM6ACzZt.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 02:03:04', '2026-06-17 02:03:04');
INSERT INTO `uploaded_files` VALUES (15, 10, 'public', 'uploads/registration_material/20260617/59SNmNQIzNrx5wXfSJnC0yxM83HO5WmlhmfgnzdH.webp', 'http://localhost/storage/uploads/registration_material/20260617/59SNmNQIzNrx5wXfSJnC0yxM83HO5WmlhmfgnzdH.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 1, '2026-06-17 02:19:50', '2026-06-17 02:21:56');
INSERT INTO `uploaded_files` VALUES (16, 10, 'public', 'uploads/registration_material/20260617/uLkajYIeD2C3MYSInUUWMZRh0sM6vHRgqBCPhp78.webp', 'http://localhost/storage/uploads/registration_material/20260617/uLkajYIeD2C3MYSInUUWMZRh0sM6vHRgqBCPhp78.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 0, '2026-06-17 02:19:52', '2026-06-17 02:19:52');
INSERT INTO `uploaded_files` VALUES (17, 10, 'public', 'uploads/work_content/20260617/RvhcRJpvj03abYFo4t7hVh2O8bni0e5ucdG2d6xC.webp', 'http://localhost/storage/uploads/work_content/20260617/RvhcRJpvj03abYFo4t7hVh2O8bni0e5ucdG2d6xC.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 11:15:42', '2026-06-17 11:16:23');
INSERT INTO `uploaded_files` VALUES (18, 4, 'public', 'uploads/work_content/20260617/eoWhA0XqQ99zhuPzMH0607vA635mkzIbaixqKnvC.webp', 'http://localhost/storage/uploads/work_content/20260617/eoWhA0XqQ99zhuPzMH0607vA635mkzIbaixqKnvC.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 11:26:51', '2026-06-17 11:27:35');
INSERT INTO `uploaded_files` VALUES (19, 4, 'public', 'uploads/work_content/20260617/2DFy951VOgc4u6AFrg2l3QLGKUje4LuLKY9Jv44t.webp', 'http://localhost/storage/uploads/work_content/20260617/2DFy951VOgc4u6AFrg2l3QLGKUje4LuLKY9Jv44t.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:27:47', '2026-06-17 11:27:47');
INSERT INTO `uploaded_files` VALUES (20, 2, 'public', 'uploads/work_content/20260617/jPjbt3NDOdI06VQaxGVZOI8leI4BPcQeKlScOXXz.webp', 'http://localhost/storage/uploads/work_content/20260617/jPjbt3NDOdI06VQaxGVZOI8leI4BPcQeKlScOXXz.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:37:53', '2026-06-17 11:37:53');
INSERT INTO `uploaded_files` VALUES (21, 4, 'public', 'uploads/work_content/20260617/lJ5eYCciftf9vDzos5pXATeIPI1YH5LbGfjfeV8Y.webp', 'http://localhost/storage/uploads/work_content/20260617/lJ5eYCciftf9vDzos5pXATeIPI1YH5LbGfjfeV8Y.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:42:48', '2026-06-17 11:42:48');
INSERT INTO `uploaded_files` VALUES (22, 4, 'public', 'uploads/work_content/20260617/G6neqkvDsyl0P6N0rdRNazP04bjj2uPu0QQ2QJNE.webp', 'http://localhost/storage/uploads/work_content/20260617/G6neqkvDsyl0P6N0rdRNazP04bjj2uPu0QQ2QJNE.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 11:44:10', '2026-06-17 11:45:12');
INSERT INTO `uploaded_files` VALUES (23, 4, 'public', 'uploads/work_content/20260617/4SIbgprG0bOiU72UfFm2VWc1GKcc5AsApLKdi6hR.webp', 'http://localhost/storage/uploads/work_content/20260617/4SIbgprG0bOiU72UfFm2VWc1GKcc5AsApLKdi6hR.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:45:45', '2026-06-17 11:45:45');
INSERT INTO `uploaded_files` VALUES (24, 4, 'public', 'uploads/registration_material/20260617/AlIrN5Qcan3BVnpww0cknCBxmBQJ9rUoPcUDTaKC.webp', 'http://localhost/storage/uploads/registration_material/20260617/AlIrN5Qcan3BVnpww0cknCBxmBQJ9rUoPcUDTaKC.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 1, '2026-06-17 11:54:51', '2026-06-17 11:54:56');
INSERT INTO `uploaded_files` VALUES (25, 4, 'public', 'uploads/registration_material/20260617/N2jwpuDzj7ahfjllHAhh587HyRTs05XC7o1OUR7f.webp', 'http://localhost/storage/uploads/registration_material/20260617/N2jwpuDzj7ahfjllHAhh587HyRTs05XC7o1OUR7f.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 1, '2026-06-17 11:54:53', '2026-06-17 11:54:56');
INSERT INTO `uploaded_files` VALUES (26, 4, 'public', 'uploads/registration_material/20260617/D5IY9baXOwTrOxwSSUYualRDCkdeDZhQzI0tNE8z.webp', 'http://localhost/storage/uploads/registration_material/20260617/D5IY9baXOwTrOxwSSUYualRDCkdeDZhQzI0tNE8z.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 1, '2026-06-17 11:55:20', '2026-06-17 11:55:23');
INSERT INTO `uploaded_files` VALUES (27, 4, 'public', 'uploads/registration_material/20260617/d3G74KR4LWwEXMaid0aKaNjAj0BBdgQbMQNMIehs.webp', 'http://localhost/storage/uploads/registration_material/20260617/d3G74KR4LWwEXMaid0aKaNjAj0BBdgQbMQNMIehs.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'registration_material', 1, '2026-06-17 11:55:23', '2026-06-17 11:55:23');
INSERT INTO `uploaded_files` VALUES (28, 4, 'public', 'uploads/work_content/20260617/SiR21vyQ7rX7rLafMMNcyvx5ezgBZuTsmf3gw0at.webp', 'http://localhost/storage/uploads/work_content/20260617/SiR21vyQ7rX7rLafMMNcyvx5ezgBZuTsmf3gw0at.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:59:04', '2026-06-17 11:59:04');
INSERT INTO `uploaded_files` VALUES (29, 4, 'public', 'uploads/work_content/20260617/zIw4kqOa4pooBlP2GFIBJcRsyMnKG00gchOrVG4G.webp', 'http://localhost/storage/uploads/work_content/20260617/zIw4kqOa4pooBlP2GFIBJcRsyMnKG00gchOrVG4G.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 11:59:38', '2026-06-17 11:59:38');
INSERT INTO `uploaded_files` VALUES (30, 5, 'public', 'uploads/work_content/20260617/pKODPwnmrVVBvsuOe4gmBQ6zNz2zWrcfHW6n2aQB.webp', 'http://localhost/storage/uploads/work_content/20260617/pKODPwnmrVVBvsuOe4gmBQ6zNz2zWrcfHW6n2aQB.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 12:00:15', '2026-06-17 12:00:20');
INSERT INTO `uploaded_files` VALUES (31, 5, 'public', 'uploads/work_content/20260617/KCcAkgkzhFLXkq02LNsuoLvQ1UXZqlw6xt4ZcQdT.webp', 'http://localhost:8010/storage/uploads/work_content/20260617/KCcAkgkzhFLXkq02LNsuoLvQ1UXZqlw6xt4ZcQdT.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 0, '2026-06-17 13:50:19', '2026-06-17 13:50:19');
INSERT INTO `uploaded_files` VALUES (32, 1, 'public', 'uploads/work_content/20260617/iRXbSiQnFmTAqn7MyMzgFWTUFo97Az6a0rJkismP.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/iRXbSiQnFmTAqn7MyMzgFWTUFo97Az6a0rJkismP.jpg', 'image/jpeg', 282262, 'ed8f335e1fa48fa91878269fda286856fd157f946eb39d34abf8a1db1bbe5f97', 'work_content', 0, '2026-06-17 14:56:01', '2026-06-17 14:56:01');
INSERT INTO `uploaded_files` VALUES (33, 1, 'public', 'uploads/work_content/20260617/po85b3YjYUW1KZxC39FK36ehhmXGB4nJY7j6tsyc.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/po85b3YjYUW1KZxC39FK36ehhmXGB4nJY7j6tsyc.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 1, '2026-06-17 14:56:38', '2026-06-17 14:56:49');
INSERT INTO `uploaded_files` VALUES (34, 4, 'public', 'uploads/work_content/20260617/bBgTHtFqtwN5MXEwbDvXYV3aZDS6vd9s1oMgMKnn.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/bBgTHtFqtwN5MXEwbDvXYV3aZDS6vd9s1oMgMKnn.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 17:44:48', '2026-06-17 17:44:48');
INSERT INTO `uploaded_files` VALUES (35, 4, 'public', 'uploads/registration_material/20260617/Wu1XQsJe7Qnn4MhuXWVB2UMjjnSr84ovTYnXr5DT.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/Wu1XQsJe7Qnn4MhuXWVB2UMjjnSr84ovTYnXr5DT.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 18:22:07', '2026-06-17 18:22:11');
INSERT INTO `uploaded_files` VALUES (36, 4, 'public', 'uploads/registration_material/20260617/qmJ5xzgRsa6dhW7G64hL0AMx6iDyQFqYy0EhWK11.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/qmJ5xzgRsa6dhW7G64hL0AMx6iDyQFqYy0EhWK11.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 18:22:09', '2026-06-17 18:22:11');
INSERT INTO `uploaded_files` VALUES (37, 4, 'public', 'uploads/work_content/20260617/JYEDdIpCTaqBkOEFfA8Uq2ybWuEh6lRxRTeHVzub.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/JYEDdIpCTaqBkOEFfA8Uq2ybWuEh6lRxRTeHVzub.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 20:25:45', '2026-06-17 20:25:45');
INSERT INTO `uploaded_files` VALUES (38, 4, 'public', 'uploads/registration_material/20260617/B22TffmZOVUZTtlHkX7aVMzQ0WHqOHNTgJ2buWqd.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/B22TffmZOVUZTtlHkX7aVMzQ0WHqOHNTgJ2buWqd.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 20:31:30', '2026-06-17 20:31:33');
INSERT INTO `uploaded_files` VALUES (39, 4, 'public', 'uploads/registration_material/20260617/SEmeNdSdUuNYvzjMh0ZtF635eD6pDAbwIEljLWK6.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/SEmeNdSdUuNYvzjMh0ZtF635eD6pDAbwIEljLWK6.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 20:31:32', '2026-06-17 20:31:33');
INSERT INTO `uploaded_files` VALUES (40, 4, 'public', 'uploads/work_content/20260617/mkfFBqXPpVwpTwXPSs5e7obgneE4ooAzvpOq1WMK.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/mkfFBqXPpVwpTwXPSs5e7obgneE4ooAzvpOq1WMK.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 20:39:27', '2026-06-17 20:39:27');
INSERT INTO `uploaded_files` VALUES (41, 4, 'public', 'uploads/work_content/20260617/ChtQLowWczDA9fHFfXCIJG0m2coRVxFdPwj00pao.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/ChtQLowWczDA9fHFfXCIJG0m2coRVxFdPwj00pao.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 20:54:38', '2026-06-17 20:54:38');
INSERT INTO `uploaded_files` VALUES (42, 4, 'public', 'uploads/work_content/20260617/sgz7md4iMqeb1ljgxweQiInqvA1UN6bqZkM3GOJf.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/sgz7md4iMqeb1ljgxweQiInqvA1UN6bqZkM3GOJf.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 21:34:00', '2026-06-17 21:34:00');
INSERT INTO `uploaded_files` VALUES (43, 4, 'public', 'uploads/work_content/20260617/A3Nb3OfGExBOQ6s3zzq6grCY5M9P8vWeUecQL8WK.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/A3Nb3OfGExBOQ6s3zzq6grCY5M9P8vWeUecQL8WK.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 21:34:40', '2026-06-17 21:34:40');
INSERT INTO `uploaded_files` VALUES (44, 4, 'public', 'uploads/work_content/20260617/EBlnpRe0EsayeeamQDQrXBnL3howvxbjmnS0BqxB.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/EBlnpRe0EsayeeamQDQrXBnL3howvxbjmnS0BqxB.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 21:35:14', '2026-06-17 21:35:14');
INSERT INTO `uploaded_files` VALUES (45, 4, 'public', 'uploads/work_content/20260617/f8QL6kYJynpwIHcKc8cxd2cxIVFhjxUDLYAt966m.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/f8QL6kYJynpwIHcKc8cxd2cxIVFhjxUDLYAt966m.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 21:53:51', '2026-06-17 21:53:51');
INSERT INTO `uploaded_files` VALUES (46, 4, 'public', 'uploads/registration_material/20260617/pTuJCa1SCwqdgxiwWySZwuTWYyScMDqFVA9DeYw4.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/pTuJCa1SCwqdgxiwWySZwuTWYyScMDqFVA9DeYw4.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 21:54:09', '2026-06-17 21:56:45');
INSERT INTO `uploaded_files` VALUES (47, 4, 'public', 'uploads/registration_material/20260617/GcHn2Z0OcAAhng1fgC9xreqFcbjDIf2mozfxtTZS.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/GcHn2Z0OcAAhng1fgC9xreqFcbjDIf2mozfxtTZS.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 21:54:11', '2026-06-17 21:56:45');
INSERT INTO `uploaded_files` VALUES (48, 4, 'public', 'uploads/registration_material/20260617/Rlrw4chB0rXHfsGLn9USU9fKow3rgMfOdKYxHADo.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/Rlrw4chB0rXHfsGLn9USU9fKow3rgMfOdKYxHADo.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 22:15:24', '2026-06-17 22:15:27');
INSERT INTO `uploaded_files` VALUES (49, 4, 'public', 'uploads/registration_material/20260617/SNNu4Tk6FYXYoIQNoAL6HhQ4bklJWC4nxbhL6Y5v.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/SNNu4Tk6FYXYoIQNoAL6HhQ4bklJWC4nxbhL6Y5v.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 22:15:27', '2026-06-17 22:15:27');
INSERT INTO `uploaded_files` VALUES (50, 4, 'public', 'uploads/work_content/20260617/G1YVstkRCkWOVLTtJkXgEWlNUSlcb4ug1az1RWgn.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/G1YVstkRCkWOVLTtJkXgEWlNUSlcb4ug1az1RWgn.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 0, '2026-06-17 22:16:49', '2026-06-17 22:16:49');
INSERT INTO `uploaded_files` VALUES (51, 4, 'public', 'uploads/registration_material/20260617/lrgxPGraNRPGWoabpbBDGaUJmyifZHR8vkyyLaZ8.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/lrgxPGraNRPGWoabpbBDGaUJmyifZHR8vkyyLaZ8.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 22:24:11', '2026-06-17 22:30:02');
INSERT INTO `uploaded_files` VALUES (52, 4, 'public', 'uploads/registration_material/20260617/ES3TBj1tjYNL7woV7j3UpzebW6fZeoq4Fw38IHPq.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/ES3TBj1tjYNL7woV7j3UpzebW6fZeoq4Fw38IHPq.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 22:24:13', '2026-06-17 22:30:02');
INSERT INTO `uploaded_files` VALUES (53, 4, 'public', 'uploads/registration_material/20260617/X7dLZQmA440QatoUSt0qKpyTuHMut3tDBKthbWP4.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/X7dLZQmA440QatoUSt0qKpyTuHMut3tDBKthbWP4.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 1, '2026-06-17 22:37:17', '2026-06-17 22:37:25');
INSERT INTO `uploaded_files` VALUES (54, 4, 'public', 'uploads/registration_material/20260617/u645gFUgAOx3NG1T2d6TZMZZeefz6ZNZPqxzEB6j.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/u645gFUgAOx3NG1T2d6TZMZZeefz6ZNZPqxzEB6j.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'registration_material', 0, '2026-06-17 22:37:19', '2026-06-17 22:37:19');
INSERT INTO `uploaded_files` VALUES (55, 4, 'public', 'uploads/registration_material/20260617/bMrn9AwmoX4s55Lp2iMmpQyWppeM1eHu0bH9v80n.jpg', 'http://localhost:8010/storage/uploads/registration_material/20260617/bMrn9AwmoX4s55Lp2iMmpQyWppeM1eHu0bH9v80n.jpg', 'image/jpeg', 759915, '6e007cd855b992d790c71d56c5b3f8cf496638e6cdbc5e437cf130c27bbc879c', 'registration_material', 1, '2026-06-17 22:37:24', '2026-06-17 22:37:25');
INSERT INTO `uploaded_files` VALUES (56, 4, 'public', 'uploads/work_content/20260617/j3xQ08CkBFmJxDYmXza7fBliFoqz4qsnGNLBqtMO.webp', 'http://localhost:8010/storage/uploads/work_content/20260617/j3xQ08CkBFmJxDYmXza7fBliFoqz4qsnGNLBqtMO.webp', 'image/webp', 122084, 'e0cf7fd5b959038f2b3df861055bc7f5774b2d1ed1122b31205fe8c42b0353ca', 'work_content', 1, '2026-06-17 22:38:37', '2026-06-17 22:38:42');
INSERT INTO `uploaded_files` VALUES (57, 4, 'public', 'uploads/work_content/20260617/cJ8QQG0NAwUJwvvgWo1lNCcACd5nPkdT3ypSq3gq.jpg', 'http://localhost:8010/storage/uploads/work_content/20260617/cJ8QQG0NAwUJwvvgWo1lNCcACd5nPkdT3ypSq3gq.jpg', 'image/jpeg', 108497, '6986d3080157baf2f292ab34531c6399caeb7c4a53a43463f4dac2a6adb2910e', 'work_content', 1, '2026-06-17 22:44:03', '2026-06-17 22:44:09');
INSERT INTO `uploaded_files` VALUES (58, 11, 'public', 'demo/works/01.png', 'https://picsum.photos/seed/hpe-work-01/720/520', 'image/png', 512000, NULL, 'work_content', 1, '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `uploaded_files` VALUES (59, 12, 'public', 'demo/works/02.png', 'https://picsum.photos/seed/hpe-work-02/720/520', 'image/png', 513024, NULL, 'work_content', 1, '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `uploaded_files` VALUES (60, 13, 'public', 'demo/works/03.png', 'https://picsum.photos/seed/hpe-work-03/720/520', 'image/png', 514048, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (61, 14, 'public', 'demo/works/04.png', 'https://picsum.photos/seed/hpe-work-04/720/520', 'image/png', 515072, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (62, 15, 'public', 'demo/works/05.png', 'https://picsum.photos/seed/hpe-work-05/720/520', 'image/png', 516096, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (63, 16, 'public', 'demo/works/06.png', 'https://picsum.photos/seed/hpe-work-06/720/520', 'image/png', 517120, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (64, 17, 'public', 'demo/works/07.png', 'https://picsum.photos/seed/hpe-work-07/720/520', 'image/png', 518144, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (65, 18, 'public', 'demo/works/08.png', 'https://picsum.photos/seed/hpe-work-08/720/520', 'image/png', 519168, NULL, 'work_content', 1, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `uploaded_files` VALUES (66, 19, 'public', 'demo/works/09.png', 'https://picsum.photos/seed/hpe-work-09/720/520', 'image/png', 520192, NULL, 'work_content', 1, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `uploaded_files` VALUES (67, 20, 'public', 'demo/works/10.png', 'https://picsum.photos/seed/hpe-work-10/720/520', 'image/png', 521216, NULL, 'work_content', 1, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `uploaded_files` VALUES (68, 21, 'public', 'demo/works/11.png', 'https://picsum.photos/seed/hpe-work-11/720/520', 'image/png', 522240, NULL, 'work_content', 1, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `uploaded_files` VALUES (69, 22, 'public', 'demo/works/12.png', 'https://picsum.photos/seed/hpe-work-12/720/520', 'image/png', 523264, NULL, 'work_content', 1, '2026-06-17 23:02:57', '2026-06-17 23:02:57');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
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
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'Demo User', 'demo@example.com', 'E0001', 'demo', '13800000000', 'Shanghai', NULL, 'active', 'user', NULL, '$2y$12$S9p4eXXCNLmzm4Fmx7WsCu2rKDyasPwYkDMStXQRsEs9SrrEeTGwO', NULL, '2026-06-12 05:34:43', '2026-06-12 05:34:43');
INSERT INTO `users` VALUES (2, '', 'author@example.com', 'E0002', '123123', '13900000000', 'Shanghai', NULL, 'active', 'user', NULL, '$2y$12$wNz4iCATUY7sxBtn8QVEu.4l7MyAh4W8CkBt5bW5ZX9e0Ul1x2MJW', NULL, '2026-06-12 05:34:44', '2026-06-17 11:42:03');
INSERT INTO `users` VALUES (3, 'Admin User', 'admin@example.com', 'A0001', 'admin', '13700000000', 'Shanghai', NULL, 'active', 'admin', NULL, '$2y$12$v1WY2UzQGO/sRrilQZSD1.K.sqT8zMeLHMZ6zKNc9So38ZDunTu2O', 'DSjs0iuLITUO7OqJYIixHBjhVY0PulaSUgK0bgR3aLbN1pYbPQgwrWTLHMJo', '2026-06-12 05:34:44', '2026-06-12 05:34:44');
INSERT INTO `users` VALUES (4, '1231', 'user1001@example.com', 'E1001', '像素筑梦用户1', '13810001001', '上海', NULL, 'active', 'user', NULL, '$2y$12$985hMgMD0UcG79HO.I3EfOYH4ebbBFnBK0Rn4nvQtwflKjTzJgn2e', NULL, '2026-06-13 05:39:17', '2026-06-17 23:50:07');
INSERT INTO `users` VALUES (5, '测试用户二', 'user1002@example.com', 'E1002', '像素筑梦用户2', '13810001002', '北京', NULL, 'active', 'user', NULL, '$2y$12$MMsnwElJ8kOV.q0EDWnedOFLKT3O5zcHnx0A6HmZCK07FgDziseGS', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (6, '测试用户三', 'user1003@example.com', 'E1003', '像素筑梦用户3', '13810001003', '广州', NULL, 'active', 'user', NULL, '$2y$12$F3yMBTSPzwnpImboLJK7dOZflAkAwsz74QTykYguVea.IWWr6Nv7i', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (7, '测试用户四', 'user1004@example.com', 'E1004', '像素筑梦用户4', '13810001004', '深圳', NULL, 'active', 'user', NULL, '$2y$12$.Qi6pqPVz.dTLJT9t7i8p.jHTFrdksZRTiufeXUAeQII61jHF7LHe', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (8, '儿童组测试家长', 'child1005@example.com', 'E1005', '小画家家长', '13810001005', '杭州', NULL, 'active', 'user', NULL, '$2y$12$wnil71n01wtkQbH7X2Uyu.qsC5xdheBUqtCjaxuzEJAjO3A5xwlBu', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (9, '员工组测试用户', 'staff1006@example.com', 'E1006', '员工绘趣', '13810001006', '成都', NULL, 'active', 'user', NULL, '$2y$12$BAqeeXQ5DF41HPngDPJoqO/nqRDY.UUmcS5mNQGmmo/P8iVqgWSfy', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (10, '测试管理员', 'admin1001@example.com', 'A1001', '像素筑梦管理员', '13810001999', '上海', NULL, 'active', 'admin', NULL, '$2y$12$cmzg3ngItYBee4SJYKVy3umn/P1qqMg3qcHcixDNK.W0VmySY/xSa', NULL, '2026-06-13 05:39:18', '2026-06-13 05:39:18');
INSERT INTO `users` VALUES (11, '作品用户01', 'demo-work-01@example.com', 'DEMO-WORK-01', '筑梦者01', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$NqtWb6Bzw7pZiahLfR0wFeiO/hzdCfMkmGh0uZ.xH4dT52o2cy5C6', NULL, '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `users` VALUES (12, '作品用户02', 'demo-work-02@example.com', 'DEMO-WORK-02', '筑梦者02', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$mIb0y8DK2uCAzcxzsgSK..s3aI1E2ciKtlwnPDXEMTlsktnndHTk.', NULL, '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `users` VALUES (13, '作品用户03', 'demo-work-03@example.com', 'DEMO-WORK-03', '筑梦者03', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$n6grVDQD3KM6Emz4pqy60.gHwPVsh4yMC3IOexetIm4fgyL7Z6N4q', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (14, '作品用户04', 'demo-work-04@example.com', 'DEMO-WORK-04', '筑梦者04', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$xrk0Ll6r6M39WqGpP0zw/eB9phyyE3iO56wkyjThMcsrhw5lKidaO', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (15, '作品用户05', 'demo-work-05@example.com', 'DEMO-WORK-05', '筑梦者05', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$PQj1oJhfxTnaRqFL.FJX6uKKBevQ4QH4Bmi2PJiB1C33V3Ty0cfzu', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (16, '作品用户06', 'demo-work-06@example.com', 'DEMO-WORK-06', '筑梦者06', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$xjpf2FHRkDTNitc9/jx72u0.2dVFe/ZlhkMcO2aO7Ajr.WGx.2kxe', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (17, '作品用户07', 'demo-work-07@example.com', 'DEMO-WORK-07', '筑梦者07', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$0pztVfSQQfkMs1VsAIHEV.NTrYAN/njrXN0/JYUceLTV38CV9p7A2', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (18, '作品用户08', 'demo-work-08@example.com', 'DEMO-WORK-08', '筑梦者08', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$7T7VpeIZXWu.zng3n8IF5OrDBRi2bIKUQvDupFH9M2eifEJedEcBW', NULL, '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `users` VALUES (19, '作品用户09', 'demo-work-09@example.com', 'DEMO-WORK-09', '筑梦者09', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$0ievQ2A1QqMTG4iasgYq9OK7sMISm.EeXjqKC0R2f5uqb62maa9tO', NULL, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `users` VALUES (20, '作品用户10', 'demo-work-10@example.com', 'DEMO-WORK-10', '筑梦者10', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$R6dyeC29G4kt/k5fgu1fP.1miyhGRGmKAq7uNsY5aoRlNnVbSmtfW', NULL, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `users` VALUES (21, '作品用户11', 'demo-work-11@example.com', 'DEMO-WORK-11', '筑梦者11', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$qz85sjqibunbqt9YkJl2G.wIEHYI4JEzbkcWkGhxIX1qdYsTc7362', NULL, '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `users` VALUES (22, '作品用户12', 'demo-work-12@example.com', 'DEMO-WORK-12', '筑梦者12', NULL, NULL, NULL, 'active', 'user', NULL, '$2y$12$l6bypJKI8WfFaO2Wiaz3QuzPwTNbYMxM5rLNL43jTDx6jKnsw4bqa', NULL, '2026-06-17 23:02:57', '2026-06-17 23:02:57');

-- ----------------------------
-- Table structure for work_votes
-- ----------------------------
DROP TABLE IF EXISTS `work_votes`;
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
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of work_votes
-- ----------------------------
INSERT INTO `work_votes` VALUES (13, 8, 4, '2026-06-17', 'h5', '2026-06-17 22:09:13', '2026-06-17 22:09:13');
INSERT INTO `work_votes` VALUES (14, 7, 4, '2026-06-17', 'h5', '2026-06-17 22:16:28', '2026-06-17 22:16:28');
INSERT INTO `work_votes` VALUES (15, 1, 4, '2026-06-17', 'h5', '2026-06-17 22:16:37', '2026-06-17 22:16:37');
INSERT INTO `work_votes` VALUES (16, 14, 4, '2026-06-18', 'h5', '2026-06-18 10:38:58', '2026-06-18 10:38:58');

-- ----------------------------
-- Table structure for works
-- ----------------------------
DROP TABLE IF EXISTS `works`;
CREATE TABLE `works`  (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `group` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `cover_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `content_file_id` bigint(20) UNSIGNED NULL DEFAULT NULL,
  `tool_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `prompt_text` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `audit_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'submitted',
  `publish_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'hidden',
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
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of works
-- ----------------------------
INSERT INTO `works` VALUES (1, 2, 'traditional', 'employee', 'Demo Work', 'Seed work for local API testing.', NULL, NULL, NULL, NULL, 'approved', 'published', 1, NULL, '2026-06-17 11:53:59', '2026-06-12 05:34:44', '2026-06-17 22:16:37');
INSERT INTO `works` VALUES (6, 4, 'ai', 'employee', '龙卷风2', '123', NULL, 22, '龙卷风2', '龙卷风2龙卷风2龙卷风2', 'approved', 'published', 0, '2026-06-17 11:45:12', '2026-06-17 11:53:52', '2026-06-17 11:45:12', '2026-06-17 23:01:18');
INSERT INTO `works` VALUES (7, 5, 'ai', 'employee', '123', '123', NULL, 30, '123', '123', 'approved', 'published', 1, '2026-06-17 12:00:20', '2026-06-17 20:42:38', '2026-06-17 12:00:20', '2026-06-17 22:16:28');
INSERT INTO `works` VALUES (8, 1, 'ai', 'children', '123132123', '1231231', NULL, 33, '1231231123', '1231231123', 'approved', 'published', 1, '2026-06-17 14:56:49', '2026-06-17 20:42:40', '2026-06-17 14:56:49', '2026-06-17 22:09:13');
INSERT INTO `works` VALUES (9, 4, 'traditional', 'children', '龙卷风', '龙卷风龙卷风龙卷风龙卷风', NULL, 56, NULL, NULL, 'approved', 'published', 0, '2026-06-17 22:38:42', '2026-06-17 23:00:06', '2026-06-17 22:38:42', '2026-06-17 23:01:07');
INSERT INTO `works` VALUES (10, 4, 'traditional', 'employee', '一个大苹果', '一个大苹果', NULL, 57, NULL, NULL, 'approved', 'published', 0, '2026-06-17 22:44:09', '2026-06-17 23:00:08', '2026-06-17 22:44:09', '2026-06-17 23:00:51');
INSERT INTO `works` VALUES (11, 11, 'traditional', 'children', '像素星空小屋', '孩子用像素画记录夜空下的梦想小屋。', NULL, 58, NULL, NULL, 'approved', 'published', 128, '2026-06-05 23:02:55', '2026-06-06 23:02:55', '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `works` VALUES (12, 12, 'traditional', 'employee', '云端筑梦城市', '用明亮色块描绘科技城市与绿色生活。', NULL, 59, NULL, NULL, 'approved', 'published', 246, '2026-06-06 23:02:55', '2026-06-07 23:02:55', '2026-06-17 23:02:55', '2026-06-17 23:02:55');
INSERT INTO `works` VALUES (13, 13, 'ai', 'children', '会唱歌的机器人', '', NULL, 60, 'Midjourney', '一个会在舞台中央唱歌的可爱像素机器人，霓虹灯，儿童绘本风格', 'approved', 'published', 372, '2026-06-07 23:02:56', '2026-06-08 23:02:56', '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `works` VALUES (14, 14, 'ai', 'employee', '未来实验室', '', NULL, 61, 'Stable Diffusion', 'HPE 风格的未来实验室，像素艺术，蓝色科技感，显微镜和试管', 'approved', 'published', 416, '2026-06-08 23:02:56', '2026-06-09 23:02:56', '2026-06-17 23:02:56', '2026-06-18 10:38:58');
INSERT INTO `works` VALUES (15, 15, 'traditional', 'children', '彩虹飞船', '乘着彩虹飞船去寻找新的星球。', NULL, 62, NULL, NULL, 'approved', 'published', 97, '2026-06-09 23:02:56', '2026-06-10 23:02:56', '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `works` VALUES (16, 16, 'traditional', 'employee', '绿色数据中心', '绿色能源驱动的数据中心与山谷融合。', NULL, 63, NULL, NULL, 'approved', 'published', 188, '2026-06-10 23:02:56', '2026-06-11 23:02:56', '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `works` VALUES (17, 17, 'ai', 'children', '月亮上的游乐场', '', NULL, 64, '即梦 AI', '月亮表面的儿童游乐场，像素风，柔和灯光，蓝紫色天空', 'approved', 'published', 221, '2026-06-11 23:02:56', '2026-06-12 23:02:56', '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `works` VALUES (18, 18, 'ai', 'employee', '数字森林', '', NULL, 65, 'DALL-E', '由服务器和树木组成的数字森林，清晨光线，像素游戏场景', 'approved', 'published', 303, '2026-06-12 23:02:56', '2026-06-13 23:02:56', '2026-06-17 23:02:56', '2026-06-17 23:02:56');
INSERT INTO `works` VALUES (19, 19, 'traditional', 'children', '海底音乐会', '海龟、鲸鱼和小鱼在海底一起开音乐会。', NULL, 66, NULL, NULL, 'approved', 'published', 156, '2026-06-13 23:02:57', '2026-06-14 23:02:57', '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `works` VALUES (20, 20, 'traditional', 'employee', '创新火箭', '团队协作点燃创新火箭，驶向星辰。', NULL, 67, NULL, NULL, 'approved', 'published', 279, '2026-06-14 23:02:57', '2026-06-15 23:02:57', '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `works` VALUES (21, 21, 'ai', 'children', '糖果星球', '', NULL, 68, '通义万相', '糖果组成的星球，孩子穿太空服探索，像素风，明亮色彩', 'approved', 'published', 134, '2026-06-15 23:02:57', '2026-06-16 23:02:57', '2026-06-17 23:02:57', '2026-06-17 23:02:57');
INSERT INTO `works` VALUES (22, 22, 'ai', 'employee', '智慧工厂', '', NULL, 69, 'ComfyUI', '智慧工厂中的机器人和工程师协作，蓝色像素艺术，高科技氛围', 'approved', 'published', 342, '2026-06-16 23:02:57', '2026-06-17 23:02:57', '2026-06-17 23:02:57', '2026-06-17 23:02:57');

SET FOREIGN_KEY_CHECKS = 1;
