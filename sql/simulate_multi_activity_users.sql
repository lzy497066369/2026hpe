-- 同时参加才艺大赛、线上小游戏，并为他人投票的模拟数据
-- 批次标识：SIM20260621MULTI
--
-- 规模：
-- 1. 60 个复合行为用户：每人 1 条才艺作品、1 条小游戏成绩、12 条给他人作品的投票。
-- 2. 20 个外部作者用户：用于补充被投票作品池。
-- 3. 80 条作品：60 条复合行为用户作品 + 20 条外部作品。
-- 4. 约 720 条投票记录。
-- 5. 保留线上已有的 city/work_address_code/last_login_at 等用户字段。
--
-- 安全说明：
-- 1. 所有模拟用户 employee_no 都以 SIM20260621MULTI- 开头。
-- 2. 所有模拟作品 title 都以 [SIM20260621MULTI] 开头。
-- 3. 所有模拟投票 source 都是 SIM20260621MULTI。
-- 4. 可重复执行。脚本会先清理同批次作品、投票、游戏记录，再重新生成。

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET collation_connection = 'utf8mb4_unicode_ci';
SET @sim_batch := CONVERT('SIM20260621MULTI' USING utf8mb4) COLLATE utf8mb4_unicode_ci;

SELECT
  'before' AS stage,
  (SELECT COUNT(*) FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%')) AS batch_users,
  (SELECT COUNT(*) FROM works WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%')) AS batch_works,
  (SELECT COUNT(*) FROM work_votes WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch) AS batch_votes,
  (
    SELECT COUNT(*)
    FROM game_records
    WHERE user_id IN (SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%'))
  ) AS batch_game_records;

DROP PROCEDURE IF EXISTS simulate_hpe_multi_activity_users;

DELIMITER $$

CREATE PROCEDURE simulate_hpe_multi_activity_users()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE v INT DEFAULT 0;
  DECLARE user_id_value BIGINT UNSIGNED;
  DECLARE target_work_id BIGINT UNSIGNED;
  DECLARE created_at_value DATETIME;

  -- 清理同批次可回滚数据。用户保留并更新，避免重复执行产生唯一键问题。
  DELETE FROM work_votes
  WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch;

  DELETE FROM game_records
  WHERE user_id IN (
    SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%')
  );

  DELETE FROM works
  WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%');

  -- 复合行为用户：同时参赛、玩小游戏、投票。
  SET i = 1;
  WHILE i <= 60 DO
    INSERT INTO users (
      name,
      email,
      employee_no,
      nickname,
      phone,
      address,
      city,
      work_address_code,
      status,
      role,
      password,
      last_login_at,
      created_at,
      updated_at
    ) VALUES (
      CONCAT('复合行为用户', LPAD(i, 3, '0')),
      CONCAT('sim-multi-', LPAD(i, 3, '0'), '@example.test'),
      CONCAT(@sim_batch, '-U', LPAD(i, 3, '0')),
      CONCAT('复合用户', LPAD(i, 3, '0')),
      CONCAT('13766', LPAD(i, 6, '0')),
      ELT((i MOD 6) + 1, '上海', '北京', '广州', '深圳', '成都', '杭州'),
      ELT((i MOD 6) + 1, '上海', '北京', '广州', '深圳', '成都', '杭州'),
      CONCAT('WA', LPAD(1000 + i, 5, '0')),
      'active',
      'user',
      '$2y$10$ykRC4zYRZpa1OvaD/fVg5.HMUlbcXEVl03VySKmuZ68LzF/Lgm3EC',
      DATE_SUB(NOW(), INTERVAL i MINUTE),
      NOW(),
      NOW()
    )
    ON DUPLICATE KEY UPDATE
      name = VALUES(name),
      nickname = VALUES(nickname),
      phone = VALUES(phone),
      address = VALUES(address),
      city = VALUES(city),
      work_address_code = VALUES(work_address_code),
      status = VALUES(status),
      role = VALUES(role),
      last_login_at = VALUES(last_login_at),
      updated_at = NOW();

    SELECT id INTO user_id_value
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-U', LPAD(i, 3, '0'))
    LIMIT 1;

    INSERT INTO registration_profiles (
      user_id,
      employee_no,
      name,
      department,
      contact,
      audit_status,
      audit_remark,
      submitted_at,
      reviewed_at,
      created_at,
      updated_at
    ) VALUES (
      user_id_value,
      CONCAT(@sim_batch, '-U', LPAD(i, 3, '0')),
      CONCAT('复合行为用户', LPAD(i, 3, '0')),
      '复合行为模拟部门',
      CONCAT('13766', LPAD(i, 6, '0')),
      'approved',
      @sim_batch,
      DATE_SUB(NOW(), INTERVAL 3 DAY),
      DATE_SUB(NOW(), INTERVAL 2 DAY),
      NOW(),
      NOW()
    )
    ON DUPLICATE KEY UPDATE
      employee_no = VALUES(employee_no),
      name = VALUES(name),
      department = VALUES(department),
      contact = VALUES(contact),
      audit_status = VALUES(audit_status),
      audit_remark = VALUES(audit_remark),
      submitted_at = VALUES(submitted_at),
      reviewed_at = VALUES(reviewed_at),
      updated_at = NOW();

    SET created_at_value = DATE_ADD(DATE_SUB(NOW(), INTERVAL 5 DAY), INTERVAL i MINUTE);

    INSERT INTO works (
      user_id,
      type,
      `group`,
      title,
      description,
      audit_status,
      publish_status,
      vote_count,
      submitted_at,
      reviewed_at,
      created_at,
      updated_at
    ) VALUES (
      user_id_value,
      IF(i MOD 2 = 0, 'ai', 'traditional'),
      IF(i MOD 3 = 0, 'children', 'employee'),
      CONCAT('[', @sim_batch, '] 复合行为用户才艺作品 ', LPAD(i, 3, '0')),
      CONCAT('该用户同时参加才艺大赛、线上小游戏，并为他人投票。批次：', @sim_batch, '。'),
      'approved',
      'published',
      0,
      created_at_value,
      DATE_ADD(created_at_value, INTERVAL 1 DAY),
      created_at_value,
      NOW()
    );

    INSERT INTO game_records (
      user_id,
      distance,
      score,
      duration,
      played_at,
      created_at,
      updated_at
    ) VALUES (
      user_id_value,
      1200 + ((i * 73) MOD 5200),
      1800 + ((i * 211) MOD 12000),
      50 + ((i * 11) MOD 210),
      DATE_SUB(NOW(), INTERVAL (i MOD 96) HOUR),
      NOW(),
      NOW()
    )
    ON DUPLICATE KEY UPDATE
      distance = VALUES(distance),
      score = VALUES(score),
      duration = VALUES(duration),
      played_at = VALUES(played_at),
      updated_at = NOW();

    SET i = i + 1;
  END WHILE;

  -- 外部作者作品池：确保复合行为用户有足够“他人作品”可投。
  SET i = 1;
  WHILE i <= 20 DO
    INSERT INTO users (
      name,
      email,
      employee_no,
      nickname,
      phone,
      address,
      city,
      work_address_code,
      status,
      role,
      password,
      last_login_at,
      created_at,
      updated_at
    ) VALUES (
      CONCAT('被投票作者', LPAD(i, 3, '0')),
      CONCAT('sim-target-author-', LPAD(i, 3, '0'), '@example.test'),
      CONCAT(@sim_batch, '-T', LPAD(i, 3, '0')),
      CONCAT('被投票作者', LPAD(i, 3, '0')),
      CONCAT('13655', LPAD(i, 6, '0')),
      ELT((i MOD 5) + 1, '南京', '武汉', '西安', '苏州', '重庆'),
      ELT((i MOD 5) + 1, '南京', '武汉', '西安', '苏州', '重庆'),
      CONCAT('TW', LPAD(2000 + i, 5, '0')),
      'active',
      'user',
      '$2y$10$ykRC4zYRZpa1OvaD/fVg5.HMUlbcXEVl03VySKmuZ68LzF/Lgm3EC',
      DATE_SUB(NOW(), INTERVAL (200 + i) MINUTE),
      NOW(),
      NOW()
    )
    ON DUPLICATE KEY UPDATE
      name = VALUES(name),
      nickname = VALUES(nickname),
      phone = VALUES(phone),
      address = VALUES(address),
      city = VALUES(city),
      work_address_code = VALUES(work_address_code),
      status = VALUES(status),
      role = VALUES(role),
      last_login_at = VALUES(last_login_at),
      updated_at = NOW();

    SELECT id INTO user_id_value
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-T', LPAD(i, 3, '0'))
    LIMIT 1;

    INSERT INTO registration_profiles (
      user_id,
      employee_no,
      name,
      department,
      contact,
      audit_status,
      audit_remark,
      submitted_at,
      reviewed_at,
      created_at,
      updated_at
    ) VALUES (
      user_id_value,
      CONCAT(@sim_batch, '-T', LPAD(i, 3, '0')),
      CONCAT('被投票作者', LPAD(i, 3, '0')),
      '复合行为模拟部门',
      CONCAT('13655', LPAD(i, 6, '0')),
      'approved',
      @sim_batch,
      DATE_SUB(NOW(), INTERVAL 4 DAY),
      DATE_SUB(NOW(), INTERVAL 3 DAY),
      NOW(),
      NOW()
    )
    ON DUPLICATE KEY UPDATE
      employee_no = VALUES(employee_no),
      name = VALUES(name),
      department = VALUES(department),
      contact = VALUES(contact),
      audit_status = VALUES(audit_status),
      audit_remark = VALUES(audit_remark),
      submitted_at = VALUES(submitted_at),
      reviewed_at = VALUES(reviewed_at),
      updated_at = NOW();

    SET created_at_value = DATE_ADD(DATE_SUB(NOW(), INTERVAL 6 DAY), INTERVAL i MINUTE);

    INSERT INTO works (
      user_id,
      type,
      `group`,
      title,
      description,
      audit_status,
      publish_status,
      vote_count,
      submitted_at,
      reviewed_at,
      created_at,
      updated_at
    ) VALUES (
      user_id_value,
      IF(i MOD 2 = 0, 'traditional', 'ai'),
      IF(i MOD 4 = 0, 'children', 'employee'),
      CONCAT('[', @sim_batch, '] 被投票作品 ', LPAD(i, 3, '0')),
      CONCAT('复合行为模拟批次中的被投票作品。批次：', @sim_batch, '。'),
      'approved',
      'published',
      0,
      created_at_value,
      DATE_ADD(created_at_value, INTERVAL 1 DAY),
      created_at_value,
      NOW()
    );

    SET i = i + 1;
  END WHILE;

  -- 复合行为用户为他人作品投票：每人 12 票，目标作品不属于本人。
  SET i = 1;
  WHILE i <= 60 DO
    SELECT id INTO user_id_value
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-U', LPAD(i, 3, '0'))
    LIMIT 1;

    SET v = 1;
    WHILE v <= 12 DO
      SELECT id INTO target_work_id
      FROM works
      WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%')
        AND user_id <> user_id_value
      ORDER BY MOD(id + (i * 17) + (v * 31), 997), id
      LIMIT 1;

      INSERT INTO work_votes (
        work_id,
        user_id,
        vote_date,
        source,
        created_at,
        updated_at
      ) VALUES (
        target_work_id,
        user_id_value,
        DATE(DATE_SUB(NOW(), INTERVAL (v MOD 7) DAY)),
        @sim_batch,
        DATE_ADD(DATE_SUB(NOW(), INTERVAL (v MOD 7) DAY), INTERVAL ((i * 13) + v) MINUTE),
        NOW()
      );

      SET v = v + 1;
    END WHILE;

    SET i = i + 1;
  END WHILE;

  UPDATE works
  SET vote_count = (
    SELECT COUNT(*)
    FROM work_votes
    WHERE work_votes.work_id = works.id
  )
  WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%');
END$$

DELIMITER ;

CALL simulate_hpe_multi_activity_users();

DROP PROCEDURE IF EXISTS simulate_hpe_multi_activity_users;

SELECT
  'after' AS stage,
  (SELECT COUNT(*) FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%')) AS batch_users,
  (SELECT COUNT(*) FROM works WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%')) AS batch_works,
  (SELECT COUNT(*) FROM work_votes WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch) AS batch_votes,
  (
    SELECT COUNT(*)
    FROM game_records
    WHERE user_id IN (SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%'))
  ) AS batch_game_records;

SELECT
  COUNT(DISTINCT u.id) AS users_with_work_game_and_votes
FROM users u
WHERE u.employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '-U%')
  AND EXISTS (
    SELECT 1
    FROM works w
    WHERE w.user_id = u.id
      AND w.title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%')
  )
  AND EXISTS (
    SELECT 1
    FROM game_records gr
    WHERE gr.user_id = u.id
  )
  AND EXISTS (
    SELECT 1
    FROM work_votes wv
    JOIN works voted_work ON voted_work.id = wv.work_id
    WHERE wv.user_id = u.id
      AND wv.source COLLATE utf8mb4_unicode_ci = @sim_batch
      AND voted_work.user_id <> u.id
  );

SELECT
  type,
  `group`,
  COUNT(*) AS work_count,
  SUM(vote_count) AS vote_count
FROM works
WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%')
GROUP BY type, `group`
ORDER BY type, `group`;

-- 如需回滚本批次模拟数据，请单独执行下面 SQL：
-- SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
-- SET @sim_batch := CONVERT('SIM20260621MULTI' USING utf8mb4) COLLATE utf8mb4_unicode_ci;
-- DELETE FROM work_votes WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch;
-- DELETE FROM game_records WHERE user_id IN (SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%'));
-- DELETE FROM works WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%');
-- DELETE FROM registration_profiles WHERE audit_remark COLLATE utf8mb4_unicode_ci = @sim_batch;
-- DELETE FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%');
