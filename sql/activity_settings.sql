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

 Date: 18/06/2026 10:17:11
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
INSERT INTO `activity_settings` VALUES (1, 'activity_ends_at', '活动结束时间', 'datetime', '2026-07-09 23:59:59', '活动结束后不可上传作品和玩游戏，资料填写与抽奖仍可继续。', NULL, NULL);
INSERT INTO `activity_settings` VALUES (2, 'lottery_opens_at', '抽奖开放时间', 'datetime', '2026-07-09 00:00:00', '抽奖中心开放时间。', NULL, NULL);
INSERT INTO `activity_settings` VALUES (3, 'upload_enabled', '上传作品开关', 'boolean', 'true', '控制前台上传作品入口。', NULL, NULL);
INSERT INTO `activity_settings` VALUES (4, 'game_enabled', '游戏开关', 'boolean', 'true', '控制前台游戏入口。', NULL, NULL);
INSERT INTO `activity_settings` VALUES (5, 'vote_enabled', '投票开关', 'boolean', 'true', '控制前台投票能力。', NULL, NULL);

SET FOREIGN_KEY_CHECKS = 1;
