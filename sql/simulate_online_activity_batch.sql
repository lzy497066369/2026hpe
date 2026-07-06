-- 线上版本模拟数据批次
-- 批次标识：SIM20260621BATCH
-- 用途：模拟用户、作品发布、游戏数据、用户投票数据。
-- 规模：4 个作品赛道各 25 条作品，共 100 条作品；120 个作者用户；80 个投票用户；120 条游戏记录；约 2150 条投票记录。
--
-- 赛道：
-- 1. traditional / employee  传统创作-员工组
-- 2. traditional / children  传统创作-儿童组
-- 3. ai / employee           AI创作-员工组
-- 4. ai / children           AI创作-儿童组
--
-- 安全说明：
-- 1. 所有模拟用户 employee_no 都以 SIM20260621BATCH- 开头。
-- 2. 所有模拟作品 title 都以 [SIM20260621BATCH] 开头。
-- 3. 所有模拟投票 source 都是 SIM20260621BATCH。
-- 4. 可重复执行。脚本会先清理同批次作品、投票、游戏记录，再重新生成。

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET collation_connection = 'utf8mb4_unicode_ci';
SET @sim_batch := CONVERT('SIM20260621BATCH' USING utf8mb4) COLLATE utf8mb4_unicode_ci;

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

DROP PROCEDURE IF EXISTS simulate_hpe_online_batch;

DELIMITER $$

CREATE PROCEDURE simulate_hpe_online_batch()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE j INT DEFAULT 1;
  DECLARE v INT DEFAULT 0;
  DECLARE serial_no INT DEFAULT 0;
  DECLARE author_id BIGINT UNSIGNED;
  DECLARE voter_id BIGINT UNSIGNED;
  DECLARE work_id BIGINT UNSIGNED;
  DECLARE track_type VARCHAR(32);
  DECLARE track_group VARCHAR(32);
  DECLARE track_label VARCHAR(64);
  DECLARE vote_total INT DEFAULT 0;
  DECLARE created_at_value DATETIME;

  -- 清理同批次可回滚数据。用户保留并更新，避免重复执行产生唯一键问题。
  DELETE FROM work_votes
  WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch;

  DELETE FROM works
  WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%');

  DELETE FROM game_records
  WHERE user_id IN (
    SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%')
  );

  -- 作者用户：120 个。
  SET i = 1;
  WHILE i <= 120 DO
    INSERT INTO users (
      name,
      email,
      employee_no,
      nickname,
      phone,
      address,
      city,
      status,
      role,
      password,
      last_login_at,
      created_at,
      updated_at
    ) VALUES (
      CONCAT('模拟作者', LPAD(i, 3, '0')),
      CONCAT('sim-author-', LPAD(i, 3, '0'), '@example.test'),
      CONCAT(@sim_batch, '-A', LPAD(i, 3, '0')),
      CONCAT('模拟作者', LPAD(i, 3, '0')),
      CONCAT('13988', LPAD(i, 6, '0')),
      ELT((i MOD 5) + 1, '上海', '北京', '广州', '深圳', '成都'),
      ELT((i MOD 5) + 1, '上海', '北京', '广州', '深圳', '成都'),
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
      status = VALUES(status),
      role = VALUES(role),
      last_login_at = VALUES(last_login_at),
      updated_at = NOW();

    SELECT id INTO author_id
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-A', LPAD(i, 3, '0'))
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
      author_id,
      CONCAT(@sim_batch, '-A', LPAD(i, 3, '0')),
      CONCAT('模拟作者', LPAD(i, 3, '0')),
      '模拟数据部门',
      CONCAT('13988', LPAD(i, 6, '0')),
      'approved',
      @sim_batch,
      DATE_SUB(NOW(), INTERVAL 2 DAY),
      DATE_SUB(NOW(), INTERVAL 1 DAY),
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

    SET i = i + 1;
  END WHILE;

  -- 投票用户：80 个。
  SET i = 1;
  WHILE i <= 80 DO
    INSERT INTO users (
      name,
      email,
      employee_no,
      nickname,
      phone,
      address,
      city,
      status,
      role,
      password,
      last_login_at,
      created_at,
      updated_at
    ) VALUES (
      CONCAT('模拟投票用户', LPAD(i, 3, '0')),
      CONCAT('sim-voter-', LPAD(i, 3, '0'), '@example.test'),
      CONCAT(@sim_batch, '-V', LPAD(i, 3, '0')),
      CONCAT('模拟投票', LPAD(i, 3, '0')),
      CONCAT('13877', LPAD(i, 6, '0')),
      ELT((i MOD 5) + 1, '杭州', '南京', '武汉', '西安', '苏州'),
      ELT((i MOD 5) + 1, '杭州', '南京', '武汉', '西安', '苏州'),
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
      status = VALUES(status),
      role = VALUES(role),
      last_login_at = VALUES(last_login_at),
      updated_at = NOW();

    SELECT id INTO voter_id
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-V', LPAD(i, 3, '0'))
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
      voter_id,
      CONCAT(@sim_batch, '-V', LPAD(i, 3, '0')),
      CONCAT('模拟投票用户', LPAD(i, 3, '0')),
      '模拟数据部门',
      CONCAT('13877', LPAD(i, 6, '0')),
      'approved',
      @sim_batch,
      DATE_SUB(NOW(), INTERVAL 2 DAY),
      DATE_SUB(NOW(), INTERVAL 1 DAY),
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

    SET i = i + 1;
  END WHILE;

  -- 作品：4 个赛道各 25 条。
  SET i = 1;
  WHILE i <= 4 DO
    IF i = 1 THEN
      SET track_type = 'traditional';
      SET track_group = 'employee';
      SET track_label = '传统创作-员工组';
    ELSEIF i = 2 THEN
      SET track_type = 'traditional';
      SET track_group = 'children';
      SET track_label = '传统创作-儿童组';
    ELSEIF i = 3 THEN
      SET track_type = 'ai';
      SET track_group = 'employee';
      SET track_label = 'AI创作-员工组';
    ELSE
      SET track_type = 'ai';
      SET track_group = 'children';
      SET track_label = 'AI创作-儿童组';
    END IF;

    SET j = 1;
    WHILE j <= 25 DO
      SET serial_no = serial_no + 1;
      SET created_at_value = DATE_ADD(DATE_SUB(NOW(), INTERVAL 4 DAY), INTERVAL serial_no MINUTE);

      SELECT id INTO author_id
      FROM users
      WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-A', LPAD(serial_no, 3, '0'))
      LIMIT 1;

      INSERT INTO works (
        user_id,
        type,
        `group`,
        title,
        description,
        tool_name,
        prompt_text,
        audit_status,
        publish_status,
        vote_count,
        submitted_at,
        reviewed_at,
        created_at,
        updated_at
      ) VALUES (
        author_id,
        track_type,
        track_group,
        CONCAT('[', @sim_batch, '] ', track_label, ' 模拟作品 ', LPAD(j, 2, '0')),
        CONCAT('线上版本模拟作品数据，批次：', @sim_batch, '。'),
        IF(track_type = 'ai', 'HPE AI Studio 模拟工具', NULL),
        IF(track_type = 'ai', '绿色科技、未来城市、童趣主题。', NULL),
        'approved',
        'published',
        0,
        created_at_value,
        DATE_ADD(created_at_value, INTERVAL 1 DAY),
        created_at_value,
        NOW()
      );

      SET work_id = LAST_INSERT_ID();
      SET vote_total = 8 + ((serial_no * 7) MOD 28);

      SET v = 0;
      WHILE v < vote_total DO
        SELECT id INTO voter_id
        FROM users
        WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-V', LPAD((((serial_no + v * 3) MOD 80) + 1), 3, '0'))
        LIMIT 1;

        INSERT INTO work_votes (
          work_id,
          user_id,
          vote_date,
          source,
          created_at,
          updated_at
        ) VALUES (
          work_id,
          voter_id,
          DATE(DATE_SUB(NOW(), INTERVAL (v MOD 10) DAY)),
          @sim_batch,
          DATE_ADD(DATE_SUB(NOW(), INTERVAL (v MOD 10) DAY), INTERVAL (serial_no + v) MINUTE),
          NOW()
        );

        SET v = v + 1;
      END WHILE;

      UPDATE works
      SET vote_count = (
        SELECT COUNT(*)
        FROM work_votes
        WHERE work_votes.work_id = works.id
      )
      WHERE id = work_id;

      SET j = j + 1;
    END WHILE;

    SET i = i + 1;
  END WHILE;

  -- 游戏数据：120 条，每个模拟作者一条。
  SET i = 1;
  WHILE i <= 120 DO
    SELECT id INTO author_id
    FROM users
    WHERE employee_no COLLATE utf8mb4_unicode_ci = CONCAT(@sim_batch, '-A', LPAD(i, 3, '0'))
    LIMIT 1;

    INSERT INTO game_records (
      user_id,
      distance,
      score,
      duration,
      played_at,
      created_at,
      updated_at
    ) VALUES (
      author_id,
      800 + ((i * 37) MOD 4200),
      1000 + ((i * 113) MOD 9000),
      45 + ((i * 7) MOD 180),
      DATE_SUB(NOW(), INTERVAL (i MOD 72) HOUR),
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
END$$

DELIMITER ;

CALL simulate_hpe_online_batch();

DROP PROCEDURE IF EXISTS simulate_hpe_online_batch;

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
-- SET @sim_batch := CONVERT('SIM20260621BATCH' USING utf8mb4) COLLATE utf8mb4_unicode_ci;
-- DELETE FROM work_votes WHERE source COLLATE utf8mb4_unicode_ci = @sim_batch;
-- DELETE FROM game_records WHERE user_id IN (SELECT id FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%'));
-- DELETE FROM works WHERE title COLLATE utf8mb4_unicode_ci LIKE CONCAT('[', @sim_batch, ']%');
-- DELETE FROM registration_profiles WHERE audit_remark COLLATE utf8mb4_unicode_ci = @sim_batch;
-- DELETE FROM users WHERE employee_no COLLATE utf8mb4_unicode_ci LIKE CONCAT(@sim_batch, '%');
