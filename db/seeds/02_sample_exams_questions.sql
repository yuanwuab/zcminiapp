-- ============================================================
-- 02_sample_exams_questions.sql
-- サンプル試験・スケジュール・問題・問題セット
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- サンプル試験
-- ------------------------------------------------------------
INSERT INTO `exams` (`id`, `category_id`, `region_id`, `title`, `year`, `status`, `summary`, `content`, `cover_image`, `meta`, `publisher`, `sort_weight`, `published_at`) VALUES
  (1, 1, NULL, '2026年度 中央機関及其直属機構公開招聘公務員試験', 2026, 2,
   '2026年国家公務員試験の公告。本年度は招聘人数3.97万人。',
   '<h3>招聘規模</h3><p>本年度の招聘人数は約3.97万人。前年比5%増。</p><h3>主な変更点</h3><ul><li>応届卒生枠の拡大</li><li>基層職位の重点強化</li></ul>',
   '/covers/national_2026.jpg',
   JSON_OBJECT('total_positions', 39700, 'application_method', 'online', 'has_interview', true),
   '中央組織部',
   100, '2025-10-15 10:00:00'),

  (2, 2, 5, '2026年度 広東省公務員試験', 2026, 2,
   '広東省2026年度公務員招聘公告。',
   '<h3>招聘範囲</h3><p>広東省全21地市、合計1.2万人を招聘。</p>',
   '/covers/guangdong_2026.jpg',
   JSON_OBJECT('total_positions', 12000, 'application_method', 'online'),
   '広東省人事庁',
   90, '2026-01-20 09:00:00'),

  (3, 3, 3, '2026年度 上海市事業単位公開招聘', 2026, 1,
   '上海市事業単位2026年度第一波招聘。',
   '<h3>招聘単位</h3><p>市直属事業単位180余り、招聘総数3000人。</p>',
   '/covers/shanghai_unit_2026.jpg',
   JSON_OBJECT('total_positions', 3000, 'has_written', true, 'has_interview', true),
   '上海市人力資源社会保障局',
   80, '2026-04-01 09:00:00'),

  (4, 4, 6, '2026年度 江蘇省特崗教師招聘', 2026, 1,
   '江蘇省2026年特崗教師招聘公告。',
   '<h3>募集職位</h3><p>小学・中学教師、合計5000名。</p>',
   '/covers/jiangsu_teacher_2026.jpg',
   JSON_OBJECT('total_positions', 5000),
   '江蘇省教育庁',
   70, '2026-04-15 09:00:00'),

  (5, 1, NULL, '2025年度 中央機関及其直属機構公開招聘公務員試験', 2025, 4,
   '2025年国家公務員試験(終了)。',
   '<h3>2025年実績</h3><p>招聘3.79万人、応募者約260万人。</p>',
   '/covers/national_2025.jpg',
   JSON_OBJECT('total_positions', 37900),
   '中央組織部',
   60, '2024-10-15 10:00:00');

-- 試験↔タグ
INSERT INTO `exam_tag_relations` (`exam_id`, `tag_id`) VALUES
  (1, 1), (1, 5),  -- 国考: 热门, 高薪
  (2, 1),          -- 広東省考: 热门
  (3, 1), (3, 3),  -- 上海事業: 热门, 应届
  (4, 4),          -- 教師: 基层
  (5, 1);

-- ------------------------------------------------------------
-- 試験スケジュール
-- ------------------------------------------------------------
INSERT INTO `exam_schedules` (`exam_id`, `event_type`, `event_title`, `start_at`, `end_at`, `description`, `sort_order`) VALUES
  -- 2026年国考
  (1, 'announcement', '公告発表',     '2025-10-14 10:00:00', NULL, '中央組織部公告', 1),
  (1, 'apply_start',  '報名開始',     '2025-10-15 08:00:00', NULL, 'オンライン申込開始', 2),
  (1, 'apply_end',    '報名締切',     '2025-10-24 18:00:00', NULL, '締切日時厳守', 3),
  (1, 'exam_date',    '筆記試験',     '2025-11-30 09:00:00', '2025-11-30 17:00:00', '行政職業能力測定+申論', 4),
  (1, 'result_date',  '成績発表',     '2026-01-15 10:00:00', NULL, '人事考試網で照会', 5),

  -- 2026年広東省考
  (2, 'announcement', '公告発表',     '2026-01-20 09:00:00', NULL, '広東省人事庁公告', 1),
  (2, 'apply_start',  '報名開始',     '2026-02-01 09:00:00', NULL, NULL, 2),
  (2, 'apply_end',    '報名締切',     '2026-02-08 17:00:00', NULL, NULL, 3),
  (2, 'exam_date',    '筆記試験',     '2026-03-15 09:00:00', '2026-03-15 17:00:00', NULL, 4),

  -- 2026年上海事業単位
  (3, 'announcement', '公告発表',     '2026-04-01 09:00:00', NULL, NULL, 1),
  (3, 'apply_start',  '報名開始',     '2026-04-10 09:00:00', NULL, NULL, 2),
  (3, 'apply_end',    '報名締切',     '2026-04-20 17:00:00', NULL, NULL, 3),
  (3, 'exam_date',    '筆記試験',     '2026-05-25 09:00:00', '2026-05-25 12:00:00', '総合・専門', 4),

  -- 2026年江蘇教師
  (4, 'announcement', '公告発表',     '2026-04-15 09:00:00', NULL, NULL, 1),
  (4, 'apply_start',  '報名開始',     '2026-05-01 09:00:00', NULL, NULL, 2),
  (4, 'apply_end',    '報名締切',     '2026-05-15 17:00:00', NULL, NULL, 3),
  (4, 'exam_date',    '筆記試験',     '2026-06-20 09:00:00', '2026-06-20 12:00:00', NULL, 4);

-- ------------------------------------------------------------
-- サンプル問題(各種類のサンプル)
-- ------------------------------------------------------------

-- Q1: 単選 言語理解
INSERT INTO `questions` (`id`, `subject_id`, `question_type`, `difficulty`, `stem`, `answer`, `explanation`, `source`, `score`, `status`) VALUES
  (1, 11, 'single', 2,
   '<p>下列各句中、加点成语使用恰当的一句是:</p>',
   JSON_ARRAY('B'),
   '<p>"信手拈来"形容写文章时能自由地选用词句或应用材料、不假思索。B项最契合。</p>',
   '2025年国考真题', 1.00, 1);

INSERT INTO `question_options` (`question_id`, `option_key`, `content`, `sort_order`) VALUES
  (1, 'A', '他做事一向粗心、文不加点。', 1),
  (1, 'B', '老师讲课信手拈来、引人入胜。', 2),
  (1, 'C', '这道题对他来说易如反掌。', 3),
  (1, 'D', '他对这件事不以为然、令人惊讶。', 4);

-- Q2: 単選 数量関係
INSERT INTO `questions` (`id`, `subject_id`, `question_type`, `difficulty`, `stem`, `answer`, `explanation`, `source`, `score`, `status`) VALUES
  (2, 12, 'single', 3,
   '<p>某班共有学生50人、男生比女生多10人、问男女生各多少人?</p>',
   JSON_ARRAY('A'),
   '<p>男+女=50, 男-女=10, 解得男=30, 女=20</p>',
   '2025年国考真題', 1.00, 1);

INSERT INTO `question_options` (`question_id`, `option_key`, `content`, `sort_order`) VALUES
  (2, 'A', '男30、女20', 1),
  (2, 'B', '男25、女25', 2),
  (2, 'C', '男35、女15', 3),
  (2, 'D', '男28、女22', 4);

-- Q3: 多選 判断推理
INSERT INTO `questions` (`id`, `subject_id`, `question_type`, `difficulty`, `stem`, `answer`, `explanation`, `source`, `score`, `status`) VALUES
  (3, 13, 'multiple', 4,
   '<p>下列属于行政行为的是(多選):</p>',
   JSON_ARRAY('A', 'B', 'D'),
   '<p>C項は民事行為のため不該当。</p>',
   '2024年国考真題', 2.00, 1);

INSERT INTO `question_options` (`question_id`, `option_key`, `content`, `sort_order`) VALUES
  (3, 'A', '行政許可', 1),
  (3, 'B', '行政処罰', 2),
  (3, 'C', '商品売買契約', 3),
  (3, 'D', '行政強制', 4);

-- Q4: 判断問題 常識
INSERT INTO `questions` (`id`, `subject_id`, `question_type`, `difficulty`, `stem`, `answer`, `explanation`, `source`, `score`, `status`) VALUES
  (4, 15, 'judge', 1,
   '<p>中華人民共和国憲法は1982年に制定された。</p>',
   JSON_ARRAY(true),
   '<p>現行憲法は1982年12月4日に第五届全国人大第五次会議で採択された。</p>',
   '基礎知識', 1.00, 1);

-- Q5: 単選 資料分析
INSERT INTO `questions` (`id`, `subject_id`, `question_type`, `difficulty`, `stem`, `answer`, `explanation`, `source`, `score`, `status`) VALUES
  (5, 14, 'single', 3,
   '<p>2025年某地区GDP为2000亿元、同比增长8%、上一年GDP约为多少?</p>',
   JSON_ARRAY('B'),
   '<p>2000 ÷ 1.08 ≈ 1851.85亿元</p>',
   '練習問題', 1.00, 1);

INSERT INTO `question_options` (`question_id`, `option_key`, `content`, `sort_order`) VALUES
  (5, 'A', '1840亿元', 1),
  (5, 'B', '1852亿元', 2),
  (5, 'C', '1860亿元', 3),
  (5, 'D', '1880亿元', 4);

-- 問題タグ紐付け
INSERT INTO `question_tag_relations` (`question_id`, `tag_id`) VALUES
  (1, 7),    -- 言語表達
  (2, 8),    -- 数学運算
  (3, 1), (3, 13), -- 逻辑判断, 法律
  (4, 11),   -- 政治
  (5, 9);    -- 资料分析-增长

-- 試験↔問題リンク(過去問)
INSERT INTO `exam_question_links` (`exam_id`, `question_id`, `relation_type`, `year`, `section`, `sort_order`) VALUES
  (5, 1, 'past_paper', 2025, '行測-言語', 1),
  (5, 2, 'past_paper', 2025, '行測-数量', 2),
  (5, 3, 'past_paper', 2024, '行測-判断', 3);

-- ------------------------------------------------------------
-- 問題セット
-- ------------------------------------------------------------

-- 毎日刷題セット(全試験向け、ランダム)
INSERT INTO `question_sets` (`id`, `set_type`, `exam_id`, `subject_id`, `title`, `description`, `total_count`, `time_limit`, `total_score`, `pick_strategy`, `pick_config`, `is_member_only`, `status`, `sort_order`) VALUES
  (1, 'daily', NULL, NULL, '今日の演習(行測10問)', '行政職業能力測定からランダム10問', 10, 600, 10.00, 'random',
   JSON_OBJECT('subject_ids', JSON_ARRAY(11,12,13,14,15), 'difficulty_min', 1, 'difficulty_max', 5),
   0, 1, 1),

  (2, 'daily', NULL, NULL, '今日の演習(申論)', '申論演習', 5, 1200, 10.00, 'random',
   JSON_OBJECT('subject_ids', JSON_ARRAY(2)),
   1, 1, 2),

  -- 国考専用 模試
  (3, 'mock', 1, NULL, '2026国考模試 第1回', '国考形式に準拠したフルスケール模試', 130, 7200, 130.00, 'random',
   JSON_OBJECT('subject_ids', JSON_ARRAY(11,12,13,14,15), 'distribution', JSON_OBJECT('11', 40, '12', 15, '13', 40, '14', 20, '15', 15)),
   1, 1, 1),

  -- 章別演習
  (4, 'chapter', NULL, 13, '判断推理 専項訓練', '判断推理だけを集中演習', 30, 1800, 30.00, 'random',
   JSON_OBJECT('subject_ids', JSON_ARRAY(13)),
   0, 1, 1),

  -- 過去問セット
  (5, 'past_paper', 5, NULL, '2025年国考 行測 過去問', '2025年国考の行政職業能力測定全問', 5, 0, 5.00, 'manual',
   NULL,
   0, 1, 1);

-- 過去問セットの問題
INSERT INTO `question_set_items` (`set_id`, `question_id`, `sort_order`, `score`) VALUES
  (5, 1, 1, 1.00),
  (5, 2, 2, 1.00),
  (5, 3, 3, 2.00),
  (5, 4, 4, 1.00),
  (5, 5, 5, 1.00);

-- ------------------------------------------------------------
-- サンプルユーザー(テスト用)
-- ------------------------------------------------------------
INSERT INTO `users` (`id`, `nickname`, `avatar_url`, `gender`, `status`, `created_at`) VALUES
  (1, 'テストユーザー1', '/avatars/default.png', 1, 0, '2026-04-01 10:00:00'),
  (2, 'テストユーザー2', '/avatars/default.png', 2, 0, '2026-04-15 10:00:00'),
  (3, 'VIPテストユーザー', '/avatars/default.png', 1, 0, '2026-04-20 10:00:00');

INSERT INTO `user_auths` (`user_id`, `auth_type`, `auth_identifier`, `union_id`) VALUES
  (1, 'wechat_mp', 'openid_test_001', 'unionid_test_001'),
  (1, 'phone',     '13800138001', ''),
  (2, 'wechat_mp', 'openid_test_002', 'unionid_test_002'),
  (2, 'phone',     '13800138002', ''),
  (3, 'wechat_mp', 'openid_test_003', 'unionid_test_003'),
  (3, 'phone',     '13800138003', '');

-- VIPユーザーに会員付与
INSERT INTO `memberships` (`user_id`, `plan_id`, `start_at`, `end_at`, `status`, `source_type`) VALUES
  (3, 3, '2026-04-20 10:00:00', '2027-04-20 10:00:00', 1, 'grant');

-- フォロー試験
INSERT INTO `user_exam_follows` (`user_id`, `exam_id`) VALUES
  (1, 1), (1, 2),
  (2, 1), (2, 3),
  (3, 1), (3, 2), (3, 3), (3, 4);

-- お気に入り
INSERT INTO `user_favorites` (`user_id`, `target_type`, `target_id`) VALUES
  (1, 'exam',     1),
  (1, 'question', 3),
  (3, 'exam',     1),
  (3, 'question', 1),
  (3, 'question', 2);

-- ------------------------------------------------------------
-- サンプル激活码(VIP配布用、5枚)
-- ------------------------------------------------------------
INSERT INTO `activation_codes` (`code`, `plan_id`, `batch_id`, `status`, `valid_until`) VALUES
  ('VIP-2026-DEMO-001', 3, 1, 0, '2027-12-31 23:59:59'),
  ('VIP-2026-DEMO-002', 3, 1, 0, '2027-12-31 23:59:59'),
  ('VIP-2026-DEMO-003', 3, 1, 0, '2027-12-31 23:59:59'),
  ('VIP-2026-DEMO-004', 1, 1, 0, '2027-12-31 23:59:59'),
  ('VIP-2026-DEMO-005', 1, 1, 0, '2027-12-31 23:59:59');

-- ------------------------------------------------------------
-- サンプル演習履歴(テストユーザー1)
-- ------------------------------------------------------------
INSERT INTO `practice_sessions` (`id`, `user_id`, `set_id`, `mode`, `started_at`, `finished_at`, `duration_sec`, `total_count`, `correct_count`, `wrong_count`, `score`, `status`) VALUES
  (1, 1, 5, 'practice', '2026-04-25 20:00:00', '2026-04-25 20:08:00', 480, 5, 3, 2, 4.00, 2);

INSERT INTO `answer_records` (`session_id`, `user_id`, `question_id`, `user_answer`, `is_correct`, `score`, `time_spent_sec`) VALUES
  (1, 1, 1, JSON_ARRAY('B'),         1, 1.00, 80),
  (1, 1, 2, JSON_ARRAY('A'),         1, 1.00, 120),
  (1, 1, 3, JSON_ARRAY('A','B'),     0, 0.00, 150),
  (1, 1, 4, JSON_ARRAY(true),        1, 1.00, 30),
  (1, 1, 5, JSON_ARRAY('C'),         0, 0.00, 100);

-- 错题本(間違えた問題を登録)
INSERT INTO `wrong_answer_book` (`user_id`, `question_id`, `wrong_count`, `last_wrong_at`, `mastered`) VALUES
  (1, 3, 1, '2026-04-25 20:05:00', 0),
  (1, 5, 1, '2026-04-25 20:08:00', 0);

-- ユーザー統計
INSERT INTO `user_statistics` (`user_id`, `stat_date`, `answered_count`, `correct_count`, `duration_sec`, `streak_days`) VALUES
  (1, '2026-04-25', 5, 3, 480, 1);
