-- ============================================================
-- 001_initial_schema.sql
-- 試験対策アプリ 初期スキーマ (MySQL 8.0+)
-- 文字コード: utf8mb4 / 照合: utf8mb4_unicode_ci
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- 1. User Domain
-- ============================================================

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nickname`       VARCHAR(64)     NOT NULL DEFAULT '',
  `avatar_url`     VARCHAR(512)    NOT NULL DEFAULT '',
  `gender`         TINYINT         NOT NULL DEFAULT 0 COMMENT '0=未設定 1=男 2=女',
  `status`         TINYINT         NOT NULL DEFAULT 0 COMMENT '0=正常 1=禁用',
  `last_login_at`  DATETIME        NULL,
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_status_created` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ユーザー本体';

DROP TABLE IF EXISTS `user_auths`;
CREATE TABLE `user_auths` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`          BIGINT UNSIGNED NOT NULL,
  `auth_type`        VARCHAR(16)     NOT NULL COMMENT 'wechat_mp/wechat_open/phone/apple/google',
  `auth_identifier`  VARCHAR(128)    NOT NULL COMMENT 'OpenID/携帯番号等',
  `credential`       VARCHAR(256)    NOT NULL DEFAULT '' COMMENT 'パスワードハッシュ等',
  `union_id`         VARCHAR(64)     NOT NULL DEFAULT '' COMMENT 'WeChat UnionID',
  `created_at`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_type_identifier` (`auth_type`, `auth_identifier`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_union_id` (`union_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='認証情報(複数方式対応)';

DROP TABLE IF EXISTS `user_devices`;
CREATE TABLE `user_devices` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`        BIGINT UNSIGNED NOT NULL,
  `platform`       VARCHAR(16)     NOT NULL COMMENT 'wechat_mp/ios/android',
  `push_token`     VARCHAR(256)    NOT NULL DEFAULT '',
  `active`         TINYINT(1)      NOT NULL DEFAULT 1,
  `last_active_at` DATETIME        NULL,
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_platform` (`user_id`, `platform`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='デバイス(プッシュ用)';

-- ============================================================
-- 2. Exam Domain
-- ============================================================

DROP TABLE IF EXISTS `exam_categories`;
CREATE TABLE `exam_categories` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `parent_id`  BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `name`       VARCHAR(64)     NOT NULL,
  `icon_url`   VARCHAR(512)    NOT NULL DEFAULT '',
  `sort_order` INT             NOT NULL DEFAULT 0,
  `status`     TINYINT         NOT NULL DEFAULT 1 COMMENT '0=非公開 1=公開',
  `created_at` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_parent_sort` (`parent_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験カテゴリ(階層対応)';

DROP TABLE IF EXISTS `regions`;
CREATE TABLE `regions` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `parent_id`  BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `code`       VARCHAR(16)     NOT NULL DEFAULT '',
  `name`       VARCHAR(64)     NOT NULL,
  `level`      TINYINT         NOT NULL DEFAULT 1 COMMENT '1=省 2=市 3=区',
  `sort_order` INT             NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_parent` (`parent_id`),
  UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='地域マスタ';

DROP TABLE IF EXISTS `exams`;
CREATE TABLE `exams` (
  `id`                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_id`       BIGINT UNSIGNED NOT NULL,
  `region_id`         BIGINT UNSIGNED NULL,
  `title`             VARCHAR(255)    NOT NULL,
  `year`              SMALLINT        NOT NULL,
  `status`            TINYINT         NOT NULL DEFAULT 1 COMMENT '1=募集予定 2=募集中 3=締切 4=終了',
  `summary`           TEXT            NULL,
  `content`           MEDIUMTEXT      NULL,
  `cover_image`       VARCHAR(512)    NOT NULL DEFAULT '',
  `meta`              JSON            NULL,
  `publisher`         VARCHAR(128)    NOT NULL DEFAULT '',
  `sort_weight`       INT             NOT NULL DEFAULT 0,
  `view_count`        INT UNSIGNED    NOT NULL DEFAULT 0,
  `follow_count`      INT UNSIGNED    NOT NULL DEFAULT 0,
  `published_at`      DATETIME        NULL,
  `created_at`        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `created_by`        BIGINT UNSIGNED NULL,
  PRIMARY KEY (`id`),
  KEY `idx_search` (`category_id`, `region_id`, `status`, `year`),
  KEY `idx_listing` (`status`, `sort_weight`, `published_at`),
  KEY `idx_year` (`year`),
  FULLTEXT KEY `ft_title_summary` (`title`, `summary`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験本体';

DROP TABLE IF EXISTS `exam_schedules`;
CREATE TABLE `exam_schedules` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `exam_id`      BIGINT UNSIGNED NOT NULL,
  `event_type`   VARCHAR(32)     NOT NULL COMMENT 'announcement/apply_start/apply_end/exam_date/result_date',
  `event_title`  VARCHAR(128)    NOT NULL DEFAULT '',
  `start_at`     DATETIME        NOT NULL,
  `end_at`       DATETIME        NULL,
  `description`  TEXT            NULL,
  `sort_order`   INT             NOT NULL DEFAULT 0,
  `created_at`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_exam_start` (`exam_id`, `start_at`),
  KEY `idx_start_at` (`start_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験スケジュール';

DROP TABLE IF EXISTS `exam_tags`;
CREATE TABLE `exam_tags` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`       VARCHAR(64)     NOT NULL,
  `created_at` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験タグ';

DROP TABLE IF EXISTS `exam_tag_relations`;
CREATE TABLE `exam_tag_relations` (
  `exam_id` BIGINT UNSIGNED NOT NULL,
  `tag_id`  BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`exam_id`, `tag_id`),
  KEY `idx_tag` (`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験↔タグ';

-- ============================================================
-- 3. Content Domain (Question)
-- ============================================================

DROP TABLE IF EXISTS `subjects`;
CREATE TABLE `subjects` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `parent_id`  BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `name`       VARCHAR(64)     NOT NULL,
  `icon_url`   VARCHAR(512)    NOT NULL DEFAULT '',
  `sort_order` INT             NOT NULL DEFAULT 0,
  `status`     TINYINT         NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_parent_sort` (`parent_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='科目';

DROP TABLE IF EXISTS `questions`;
CREATE TABLE `questions` (
  `id`                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `subject_id`          BIGINT UNSIGNED NOT NULL,
  `question_type`       VARCHAR(16)     NOT NULL COMMENT 'single/multiple/judge/fill_blank/essay',
  `difficulty`          TINYINT         NOT NULL DEFAULT 3 COMMENT '1-5',
  `stem`                MEDIUMTEXT      NOT NULL,
  `stem_images`         JSON            NULL,
  `answer`              JSON            NOT NULL COMMENT '正答(typeに応じて柔軟)',
  `explanation`         MEDIUMTEXT      NULL,
  `explanation_images`  JSON            NULL,
  `source`              VARCHAR(255)    NOT NULL DEFAULT '',
  `score`               DECIMAL(5,2)    NOT NULL DEFAULT 1.00,
  `status`              TINYINT         NOT NULL DEFAULT 1 COMMENT '0=下書き 1=公開',
  `created_by`          BIGINT UNSIGNED NULL,
  `created_at`          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_subject_status` (`subject_id`, `status`, `difficulty`),
  KEY `idx_status_created` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='問題';

DROP TABLE IF EXISTS `question_options`;
CREATE TABLE `question_options` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `question_id`  BIGINT UNSIGNED NOT NULL,
  `option_key`   VARCHAR(8)      NOT NULL COMMENT 'A/B/C/D',
  `content`      TEXT            NOT NULL,
  `image_url`    VARCHAR(512)    NOT NULL DEFAULT '',
  `sort_order`   INT             NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_question_sort` (`question_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='選択肢';

DROP TABLE IF EXISTS `question_tags`;
CREATE TABLE `question_tags` (
  `id`   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(64)     NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='問題タグ(知識点)';

DROP TABLE IF EXISTS `question_tag_relations`;
CREATE TABLE `question_tag_relations` (
  `question_id` BIGINT UNSIGNED NOT NULL,
  `tag_id`      BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`question_id`, `tag_id`),
  KEY `idx_tag` (`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='問題↔タグ';

DROP TABLE IF EXISTS `exam_question_links`;
CREATE TABLE `exam_question_links` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `exam_id`        BIGINT UNSIGNED NOT NULL,
  `question_id`    BIGINT UNSIGNED NOT NULL,
  `relation_type`  VARCHAR(16)     NOT NULL DEFAULT 'past_paper' COMMENT 'past_paper/recommended',
  `year`           SMALLINT        NULL,
  `section`        VARCHAR(64)     NOT NULL DEFAULT '',
  `sort_order`     INT             NOT NULL DEFAULT 0,
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exam_question_type` (`exam_id`, `question_id`, `relation_type`),
  KEY `idx_question` (`question_id`),
  KEY `idx_exam_year` (`exam_id`, `year`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験↔問題リンク';

-- ============================================================
-- 4. Question Set (演習セット)
-- ============================================================

DROP TABLE IF EXISTS `question_sets`;
CREATE TABLE `question_sets` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `set_type`        VARCHAR(16)     NOT NULL COMMENT 'daily/mock/chapter/past_paper/category',
  `exam_id`         BIGINT UNSIGNED NULL,
  `subject_id`      BIGINT UNSIGNED NULL,
  `title`           VARCHAR(128)    NOT NULL,
  `description`     TEXT            NULL,
  `total_count`     INT             NOT NULL DEFAULT 0,
  `time_limit`      INT             NOT NULL DEFAULT 0 COMMENT '制限秒数 0=なし',
  `total_score`     DECIMAL(6,2)    NOT NULL DEFAULT 0,
  `pick_strategy`   VARCHAR(16)     NOT NULL DEFAULT 'manual' COMMENT 'manual/random',
  `pick_config`     JSON            NULL,
  `difficulty_min`  TINYINT         NOT NULL DEFAULT 1,
  `difficulty_max`  TINYINT         NOT NULL DEFAULT 5,
  `is_member_only`  TINYINT(1)      NOT NULL DEFAULT 0,
  `status`          TINYINT         NOT NULL DEFAULT 1,
  `sort_order`      INT             NOT NULL DEFAULT 0,
  `created_by`      BIGINT UNSIGNED NULL,
  `created_at`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_exam_type` (`exam_id`, `set_type`, `status`),
  KEY `idx_subject_type` (`subject_id`, `set_type`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='問題セット';

DROP TABLE IF EXISTS `question_set_items`;
CREATE TABLE `question_set_items` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `set_id`       BIGINT UNSIGNED NOT NULL,
  `question_id`  BIGINT UNSIGNED NOT NULL,
  `sort_order`   INT             NOT NULL DEFAULT 0,
  `score`        DECIMAL(5,2)    NULL COMMENT 'NULL=デフォルト',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_set_question` (`set_id`, `question_id`),
  KEY `idx_set_sort` (`set_id`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='セット内問題';

-- ============================================================
-- 5. Practice Domain (演習履歴)
-- ============================================================

DROP TABLE IF EXISTS `practice_sessions`;
CREATE TABLE `practice_sessions` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`        BIGINT UNSIGNED NOT NULL,
  `set_id`         BIGINT UNSIGNED NULL,
  `exam_id`        BIGINT UNSIGNED NULL,
  `mode`           VARCHAR(16)     NOT NULL DEFAULT 'practice' COMMENT 'exam/practice/wrong_review',
  `started_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finished_at`    DATETIME        NULL,
  `duration_sec`   INT             NOT NULL DEFAULT 0,
  `total_count`    INT             NOT NULL DEFAULT 0,
  `correct_count`  INT             NOT NULL DEFAULT 0,
  `wrong_count`    INT             NOT NULL DEFAULT 0,
  `score`          DECIMAL(6,2)    NOT NULL DEFAULT 0,
  `status`         TINYINT         NOT NULL DEFAULT 1 COMMENT '1=進行中 2=完了 3=中断',
  PRIMARY KEY (`id`),
  KEY `idx_user_started` (`user_id`, `started_at`),
  KEY `idx_user_status` (`user_id`, `status`),
  KEY `idx_set` (`set_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='演習セッション';

DROP TABLE IF EXISTS `answer_records`;
CREATE TABLE `answer_records` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `session_id`      BIGINT UNSIGNED NOT NULL,
  `user_id`         BIGINT UNSIGNED NOT NULL COMMENT '集計用に冗長保持',
  `question_id`     BIGINT UNSIGNED NOT NULL,
  `user_answer`     JSON            NOT NULL,
  `is_correct`      TINYINT(1)      NOT NULL DEFAULT 0,
  `score`           DECIMAL(5,2)    NOT NULL DEFAULT 0,
  `time_spent_sec`  INT             NOT NULL DEFAULT 0,
  `answered_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_session` (`session_id`),
  KEY `idx_user_answered` (`user_id`, `answered_at`),
  KEY `idx_user_question` (`user_id`, `question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='解答記録';

DROP TABLE IF EXISTS `wrong_answer_book`;
CREATE TABLE `wrong_answer_book` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`        BIGINT UNSIGNED NOT NULL,
  `question_id`    BIGINT UNSIGNED NOT NULL,
  `wrong_count`    INT             NOT NULL DEFAULT 1,
  `last_wrong_at`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `mastered`       TINYINT(1)      NOT NULL DEFAULT 0,
  `mastered_at`    DATETIME        NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_question` (`user_id`, `question_id`),
  KEY `idx_user_status` (`user_id`, `mastered`, `last_wrong_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='错题本';

DROP TABLE IF EXISTS `user_statistics`;
CREATE TABLE `user_statistics` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`         BIGINT UNSIGNED NOT NULL,
  `stat_date`       DATE            NOT NULL,
  `answered_count`  INT             NOT NULL DEFAULT 0,
  `correct_count`   INT             NOT NULL DEFAULT 0,
  `duration_sec`    INT             NOT NULL DEFAULT 0,
  `streak_days`     INT             NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_date` (`user_id`, `stat_date`),
  KEY `idx_date` (`stat_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ユーザー日次統計';

-- ============================================================
-- 6. User Interaction (フォロー・お気に入り)
-- ============================================================

DROP TABLE IF EXISTS `user_exam_follows`;
CREATE TABLE `user_exam_follows` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`    BIGINT UNSIGNED NOT NULL,
  `exam_id`    BIGINT UNSIGNED NOT NULL,
  `created_at` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_exam` (`user_id`, `exam_id`),
  KEY `idx_exam` (`exam_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='試験フォロー';

DROP TABLE IF EXISTS `user_favorites`;
CREATE TABLE `user_favorites` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`      BIGINT UNSIGNED NOT NULL,
  `target_type`  VARCHAR(16)     NOT NULL COMMENT 'exam/question',
  `target_id`    BIGINT UNSIGNED NOT NULL,
  `created_at`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_target` (`user_id`, `target_type`, `target_id`),
  KEY `idx_target` (`target_type`, `target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='お気に入り';

-- ============================================================
-- 7. Calendar & Notification
-- ============================================================

DROP TABLE IF EXISTS `user_calendar_notes`;
CREATE TABLE `user_calendar_notes` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`          BIGINT UNSIGNED NOT NULL,
  `event_date`       DATE            NOT NULL,
  `title`            VARCHAR(128)    NOT NULL,
  `content`          TEXT            NULL,
  `related_exam_id`  BIGINT UNSIGNED NULL,
  `created_at`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_date` (`user_id`, `event_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ユーザーカレンダーメモ';

DROP TABLE IF EXISTS `notification_templates`;
CREATE TABLE `notification_templates` (
  `id`           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code`         VARCHAR(64)     NOT NULL,
  `platform`     VARCHAR(16)     NOT NULL DEFAULT 'wechat_mp' COMMENT 'wechat_mp/apns/fcm',
  `template_id`  VARCHAR(128)    NOT NULL DEFAULT '' COMMENT 'プラットフォーム側ID',
  `name`         VARCHAR(128)    NOT NULL,
  `variables`    JSON            NULL,
  `status`       TINYINT         NOT NULL DEFAULT 1,
  `created_at`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code_platform` (`code`, `platform`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知テンプレート';

DROP TABLE IF EXISTS `notification_subscriptions`;
CREATE TABLE `notification_subscriptions` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`        BIGINT UNSIGNED NOT NULL,
  `template_code`  VARCHAR(64)     NOT NULL,
  `channel`        VARCHAR(16)     NOT NULL DEFAULT 'wechat_mp',
  `enabled`        TINYINT(1)      NOT NULL DEFAULT 1,
  `quota`          INT             NOT NULL DEFAULT 0 COMMENT '微信订阅消息の残回数',
  `updated_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_template_channel` (`user_id`, `template_code`, `channel`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知購読';

DROP TABLE IF EXISTS `notification_logs`;
CREATE TABLE `notification_logs` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`        BIGINT UNSIGNED NOT NULL,
  `template_code`  VARCHAR(64)     NOT NULL,
  `channel`        VARCHAR(16)     NOT NULL,
  `target`         VARCHAR(256)    NOT NULL DEFAULT '',
  `payload`        JSON            NULL,
  `status`         TINYINT         NOT NULL DEFAULT 0 COMMENT '0=pending 1=success 2=failed',
  `error_msg`      VARCHAR(512)    NOT NULL DEFAULT '',
  `read_at`        DATETIME        NULL,
  `sent_at`        DATETIME        NULL,
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_created` (`user_id`, `created_at`),
  KEY `idx_status_sent` (`status`, `sent_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知送信ログ';

-- ============================================================
-- 8. Membership Domain
-- ============================================================

DROP TABLE IF EXISTS `membership_plans`;
CREATE TABLE `membership_plans` (
  `id`                    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code`                  VARCHAR(32)     NOT NULL,
  `name`                  VARCHAR(64)     NOT NULL,
  `description`           TEXT            NULL,
  `duration_days`         INT             NOT NULL,
  `price_cents`           INT             NOT NULL COMMENT 'RMB分(=0.01元)',
  `original_price_cents`  INT             NOT NULL DEFAULT 0,
  `auto_renew_supported`  TINYINT(1)      NOT NULL DEFAULT 0,
  `benefits`              JSON            NULL,
  `status`                TINYINT         NOT NULL DEFAULT 1,
  `sort_order`            INT             NOT NULL DEFAULT 0,
  `created_at`            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会員プラン';

DROP TABLE IF EXISTS `memberships`;
CREATE TABLE `memberships` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`          BIGINT UNSIGNED NOT NULL,
  `plan_id`          BIGINT UNSIGNED NOT NULL,
  `start_at`         DATETIME        NOT NULL,
  `end_at`           DATETIME        NOT NULL,
  `status`           TINYINT         NOT NULL DEFAULT 1 COMMENT '1=active 2=expired 3=canceled',
  `auto_renew`       TINYINT(1)      NOT NULL DEFAULT 0,
  `source_type`     VARCHAR(16)     NOT NULL DEFAULT 'order' COMMENT 'order/activation_code/grant',
  `source_order_id`  BIGINT UNSIGNED NULL,
  `created_at`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_status_end` (`user_id`, `status`, `end_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会員履歴';

DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_no`      VARCHAR(64)     NOT NULL,
  `user_id`       BIGINT UNSIGNED NOT NULL,
  `plan_id`       BIGINT UNSIGNED NOT NULL,
  `amount_cents`  INT             NOT NULL,
  `status`        TINYINT         NOT NULL DEFAULT 0 COMMENT '0=pending 1=paid 2=canceled 3=refunded',
  `pay_channel`   VARCHAR(16)     NOT NULL DEFAULT 'wechat_pay' COMMENT 'wechat_pay/apple_iap/google_play',
  `expires_at`    DATETIME        NULL COMMENT '注文期限',
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid_at`       DATETIME        NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_user_created` (`user_id`, `created_at`),
  KEY `idx_status_created` (`status`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='注文';

DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `id`              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id`        BIGINT UNSIGNED NOT NULL,
  `pay_channel`     VARCHAR(16)     NOT NULL,
  `transaction_id`  VARCHAR(128)    NOT NULL DEFAULT '',
  `amount_cents`    INT             NOT NULL,
  `status`          TINYINT         NOT NULL DEFAULT 0 COMMENT '0=pending 1=success 2=failed 3=refunded',
  `raw_response`    JSON            NULL,
  `paid_at`         DATETIME        NULL,
  `created_at`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_transaction` (`pay_channel`, `transaction_id`),
  KEY `idx_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='決済';

DROP TABLE IF EXISTS `activation_codes`;
CREATE TABLE `activation_codes` (
  `id`               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code`             VARCHAR(32)     NOT NULL,
  `plan_id`          BIGINT UNSIGNED NOT NULL,
  `batch_id`         BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `status`           TINYINT         NOT NULL DEFAULT 0 COMMENT '0=unused 1=used 2=disabled 3=expired',
  `used_by_user_id`  BIGINT UNSIGNED NULL,
  `used_at`          DATETIME        NULL,
  `valid_until`      DATETIME        NULL,
  `created_at`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_batch_status` (`batch_id`, `status`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='激活码';

-- ============================================================
-- 9. Admin Domain
-- ============================================================

DROP TABLE IF EXISTS `admin_users`;
CREATE TABLE `admin_users` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`       VARCHAR(64)     NOT NULL,
  `password_hash`  VARCHAR(128)    NOT NULL,
  `name`           VARCHAR(64)     NOT NULL DEFAULT '',
  `email`          VARCHAR(128)    NOT NULL DEFAULT '',
  `status`         TINYINT         NOT NULL DEFAULT 1 COMMENT '0=禁止 1=正常',
  `last_login_at`  DATETIME        NULL,
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理者';

DROP TABLE IF EXISTS `admin_roles`;
CREATE TABLE `admin_roles` (
  `id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code`        VARCHAR(32)     NOT NULL,
  `name`        VARCHAR(64)     NOT NULL,
  `description` VARCHAR(255)    NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理者ロール';

DROP TABLE IF EXISTS `admin_permissions`;
CREATE TABLE `admin_permissions` (
  `id`     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code`   VARCHAR(64)     NOT NULL COMMENT '例: exam:create',
  `name`   VARCHAR(128)    NOT NULL,
  `module` VARCHAR(32)     NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='権限マスタ';

DROP TABLE IF EXISTS `admin_user_roles`;
CREATE TABLE `admin_user_roles` (
  `admin_user_id` BIGINT UNSIGNED NOT NULL,
  `role_id`       BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`admin_user_id`, `role_id`),
  KEY `idx_role` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理者↔ロール';

DROP TABLE IF EXISTS `admin_role_permissions`;
CREATE TABLE `admin_role_permissions` (
  `role_id`       BIGINT UNSIGNED NOT NULL,
  `permission_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`),
  KEY `idx_permission` (`permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ロール↔権限';

DROP TABLE IF EXISTS `admin_audit_logs`;
CREATE TABLE `admin_audit_logs` (
  `id`             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `admin_user_id`  BIGINT UNSIGNED NOT NULL,
  `action`         VARCHAR(64)     NOT NULL,
  `target_type`    VARCHAR(32)     NOT NULL DEFAULT '',
  `target_id`      BIGINT UNSIGNED NULL,
  `diff`           JSON            NULL,
  `ip`             VARCHAR(64)     NOT NULL DEFAULT '',
  `user_agent`     VARCHAR(255)    NOT NULL DEFAULT '',
  `created_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_admin_created` (`admin_user_id`, `created_at`),
  KEY `idx_target` (`target_type`, `target_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作監査ログ';

-- ============================================================
-- 10. System Settings
-- ============================================================

DROP TABLE IF EXISTS `system_settings`;
CREATE TABLE `system_settings` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `key_name`   VARCHAR(64)     NOT NULL,
  `value`      TEXT            NULL,
  `description` VARCHAR(255)   NOT NULL DEFAULT '',
  `updated_at` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_key` (`key_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='システム設定';

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- テーブル数: 32
-- ============================================================
