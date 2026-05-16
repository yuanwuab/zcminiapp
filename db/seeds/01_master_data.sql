-- ============================================================
-- 01_master_data.sql
-- マスタデータ投入(カテゴリ・地域・科目・タグ・権限・プラン・通知テンプレ)
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 試験カテゴリ
-- ------------------------------------------------------------
INSERT INTO `exam_categories` (`id`, `parent_id`, `name`, `icon_url`, `sort_order`, `status`) VALUES
  (1, 0, '国考',      '/icons/cat_national.png', 1, 1),
  (2, 0, '省考',      '/icons/cat_province.png', 2, 1),
  (3, 0, '事業単位',  '/icons/cat_unit.png',     3, 1),
  (4, 0, '教師',      '/icons/cat_teacher.png',  4, 1),
  (5, 0, '医療',      '/icons/cat_medical.png',  5, 1),
  (6, 0, '銀行',      '/icons/cat_bank.png',     6, 1),
  (7, 0, '軍隊文職',  '/icons/cat_army.png',     7, 1);

-- ------------------------------------------------------------
-- 地域マスタ(主要省・直轄市のみ抜粋)
-- ------------------------------------------------------------
INSERT INTO `regions` (`id`, `parent_id`, `code`, `name`, `level`, `sort_order`) VALUES
  (1,  0,  '110000', '北京市',     1, 1),
  (2,  0,  '120000', '天津市',     1, 2),
  (3,  0,  '310000', '上海市',     1, 3),
  (4,  0,  '500000', '重慶市',     1, 4),
  (5,  0,  '440000', '広東省',     1, 5),
  (6,  0,  '320000', '江蘇省',     1, 6),
  (7,  0,  '330000', '浙江省',     1, 7),
  (8,  0,  '370000', '山東省',     1, 8),
  (9,  0,  '410000', '河南省',     1, 9),
  (10, 0,  '510000', '四川省',     1, 10),
  (11, 0,  '420000', '湖北省',     1, 11),
  (12, 0,  '430000', '湖南省',     1, 12),
  (13, 0,  '350000', '福建省',     1, 13),
  (14, 0,  '210000', '遼寧省',     1, 14),
  (15, 0,  '220000', '吉林省',     1, 15),
  (16, 0,  '230000', '黒龍江省',   1, 16),
  (17, 0,  '610000', '陝西省',     1, 17),
  (18, 0,  '530000', '雲南省',     1, 18),
  (19, 0,  '450000', '広西',       1, 19),
  (20, 0,  '150000', '内モンゴル', 1, 20);

-- 広東省の市(サンプル)
INSERT INTO `regions` (`id`, `parent_id`, `code`, `name`, `level`, `sort_order`) VALUES
  (101, 5, '440100', '広州市', 2, 1),
  (102, 5, '440300', '深セン市', 2, 2),
  (103, 5, '440600', '仏山市', 2, 3),
  (104, 5, '441900', '東莞市', 2, 4);

-- ------------------------------------------------------------
-- 科目マスタ
-- ------------------------------------------------------------
INSERT INTO `subjects` (`id`, `parent_id`, `name`, `sort_order`, `status`) VALUES
  (1,  0, '行政職業能力測定',  1, 1),
  (2,  0, '申論',              2, 1),
  (3,  0, '公共基礎知識',      3, 1),
  (4,  0, '専門知識',          4, 1),
  (5,  0, '教育心理学',        5, 1),
  (6,  0, '医学基礎',          6, 1),
  -- 行測のサブ科目
  (11, 1, '言語理解',          1, 1),
  (12, 1, '数量関係',          2, 1),
  (13, 1, '判断推理',          3, 1),
  (14, 1, '資料分析',          4, 1),
  (15, 1, '常識判断',          5, 1);

-- ------------------------------------------------------------
-- 問題タグ(知識点)
-- ------------------------------------------------------------
INSERT INTO `question_tags` (`id`, `name`) VALUES
  (1, '逻辑判断'),
  (2, '类比推理'),
  (3, '图形推理'),
  (4, '定义判断'),
  (5, '主旨概括'),
  (6, '细节理解'),
  (7, '语句表达'),
  (8, '数学运算'),
  (9, '资料分析-增长'),
  (10, '资料分析-比重'),
  (11, '常识-政治'),
  (12, '常识-经济'),
  (13, '常识-法律');

-- ------------------------------------------------------------
-- 試験タグ
-- ------------------------------------------------------------
INSERT INTO `exam_tags` (`id`, `name`) VALUES
  (1, '热门'),
  (2, '新增'),
  (3, '应届'),
  (4, '基层'),
  (5, '高薪');

-- ------------------------------------------------------------
-- 会員プラン
-- ------------------------------------------------------------
INSERT INTO `membership_plans` (`id`, `code`, `name`, `description`, `duration_days`, `price_cents`, `original_price_cents`, `auto_renew_supported`, `benefits`, `status`, `sort_order`) VALUES
  (1, 'monthly',   '月会员', '月度会员，畅享全部题库和模拟考试', 30,  1900,  2900,  0,
   JSON_ARRAY('全部题库无限制', '模拟考试', '错题本'),
   1, 1),
  (2, 'quarterly', '季度会员', '季度会员，含全部权益', 90,  4900,  8700,  0,
   JSON_ARRAY('全部题库无限制', '模拟考试', '错题本', '专属客服'),
   1, 2),
  (3, 'yearly',    '年会员',   '年度会员，最划算', 365, 14900, 22800, 0,
   JSON_ARRAY('全部题库无限制', '模拟考试', '错题本', '专属客服', '年度报告'),
   1, 3);

-- ------------------------------------------------------------
-- 通知テンプレート
-- ------------------------------------------------------------
INSERT INTO `notification_templates` (`id`, `code`, `platform`, `template_id`, `name`, `variables`, `status`) VALUES
  (1, 'exam_apply_start',    'wechat_mp', 'tmpl_apply_start_xxx',    '试验申込開始通知',
   JSON_ARRAY('exam_title', 'apply_start_at', 'apply_end_at'), 1),
  (2, 'exam_apply_deadline', 'wechat_mp', 'tmpl_apply_deadline_xxx', '申込締切リマインド',
   JSON_ARRAY('exam_title', 'apply_end_at', 'remaining_hours'), 1),
  (3, 'exam_date_reminder',  'wechat_mp', 'tmpl_exam_date_xxx',      '試験日リマインド',
   JSON_ARRAY('exam_title', 'exam_date', 'days_left'), 1),
  (4, 'membership_expire',   'wechat_mp', 'tmpl_member_expire_xxx',  '会員期限切れ通知',
   JSON_ARRAY('plan_name', 'end_at', 'days_left'), 1);

-- ------------------------------------------------------------
-- 管理者権限マスタ
-- ------------------------------------------------------------
INSERT INTO `admin_permissions` (`id`, `code`, `name`, `module`) VALUES
  (1,  'exam:view',           '試験閲覧',         'exam'),
  (2,  'exam:create',         '試験作成',         'exam'),
  (3,  'exam:update',         '試験更新',         'exam'),
  (4,  'exam:delete',         '試験削除',         'exam'),
  (5,  'question:view',       '問題閲覧',         'question'),
  (6,  'question:create',     '問題作成',         'question'),
  (7,  'question:update',     '問題更新',         'question'),
  (8,  'question:delete',     '問題削除',         'question'),
  (9,  'question:import',     '問題インポート',   'question'),
  (10, 'set:manage',          '問題セット管理',   'set'),
  (11, 'membership:view',     '会員閲覧',         'membership'),
  (12, 'membership:manage',   '会員管理',         'membership'),
  (13, 'order:view',          '注文閲覧',         'order'),
  (14, 'order:refund',        '返金処理',         'order'),
  (15, 'activation:manage',   '激活码管理',       'activation'),
  (16, 'user:view',           'ユーザー閲覧',     'user'),
  (17, 'user:manage',         'ユーザー管理',     'user'),
  (18, 'notification:send',   '通知送信',         'notification'),
  (19, 'notification:manage', '通知テンプレ管理', 'notification'),
  (20, 'admin:manage',        '管理者管理',       'admin'),
  (21, 'role:manage',         'ロール管理',       'admin'),
  (22, 'audit:view',          '監査ログ閲覧',     'admin'),
  (23, 'dashboard:view',      'ダッシュボード',   'dashboard'),
  (24, 'settings:manage',     'システム設定',     'system');

-- ------------------------------------------------------------
-- 管理者ロール
-- ------------------------------------------------------------
INSERT INTO `admin_roles` (`id`, `code`, `name`, `description`) VALUES
  (1, 'super_admin', 'スーパー管理者', '全権限'),
  (2, 'editor',      'コンテンツ編集者', '試験・問題・セットの編集'),
  (3, 'operator',    '運用担当',         '通知・会員・注文'),
  (4, 'viewer',      '閲覧者',           '読み取り専用');

-- スーパー管理者は全権限
INSERT INTO `admin_role_permissions` (`role_id`, `permission_id`)
  SELECT 1, id FROM `admin_permissions`;

-- 編集者
INSERT INTO `admin_role_permissions` (`role_id`, `permission_id`) VALUES
  (2, 1), (2, 2), (2, 3), (2, 5), (2, 6), (2, 7), (2, 9), (2, 10);

-- 運用担当
INSERT INTO `admin_role_permissions` (`role_id`, `permission_id`) VALUES
  (3, 1), (3, 5), (3, 11), (3, 12), (3, 13), (3, 14), (3, 15),
  (3, 16), (3, 17), (3, 18), (3, 23);

-- 閲覧者
INSERT INTO `admin_role_permissions` (`role_id`, `permission_id`) VALUES
  (4, 1), (4, 5), (4, 11), (4, 13), (4, 16), (4, 22), (4, 23);

-- ------------------------------------------------------------
-- 初期管理者アカウント
-- パスワードは bcrypt('admin123') の例
-- 本番投入時は必ず変更すること
-- ------------------------------------------------------------
INSERT INTO `admin_users` (`id`, `username`, `password_hash`, `name`, `email`, `status`) VALUES
  (1, 'admin', '$2b$10$wYx5oPlaceholderHashForAdmin123ChangeInProductionUseBcryptToHash', 'システム管理者', 'admin@example.com', 1);

INSERT INTO `admin_user_roles` (`admin_user_id`, `role_id`) VALUES
  (1, 1);

-- ------------------------------------------------------------
-- システム設定
-- ------------------------------------------------------------
INSERT INTO `system_settings` (`key_name`, `value`, `description`) VALUES
  ('site_name',          '上岸通',                                       'サイト名'),
  ('site_logo',          '/logo.png',                                    'サイトロゴ'),
  ('default_member_only', '0',                                           '新規セットの会員限定デフォルト'),
  ('order_expire_minutes', '30',                                          '注文有効期限(分)'),
  ('practice_daily_limit_free', '20',                                    '無料ユーザーの1日演習上限'),
  ('streak_reset_grace_hours', '6',                                      '連続日数リセット猶予');
