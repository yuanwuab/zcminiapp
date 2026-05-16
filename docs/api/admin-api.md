# Admin API 仕様書（B側 / 管理画面）

## 共通仕様

### ベースURL
```
https://api.example.com/admin/v1
```

### 認証
- ログインAPI を除き `Authorization: Bearer <Admin JWT>` を要求
- ロール / パーミッション を JWT クレームに含めて RBAC 制御

### 共通レスポンス
Client API と同じ `{ code, message, data }`

### 共通操作
全リソースで原則 CRUD ＋ ページング ＋ 検索：
- `GET /resource` 一覧（page, page_size, keyword, sort）
- `GET /resource/{id}` 取得
- `POST /resource` 作成
- `PUT /resource/{id}` 更新
- `DELETE /resource/{id}` 論理削除

---

## 1. 認証 / 管理者 — 6本

### 1.1 管理者ログイン
- **POST** `/auth/login` `[Public]`
- Request: `{ "username": "...", "password": "..." }`
- Response: `{ "access_token": "...", "admin_user": {...}, "permissions": [...] }`

### 1.2 ログアウト
- **POST** `/auth/logout`

### 1.3 自分の情報取得
- **GET** `/auth/me`

### 1.4 パスワード変更
- **PUT** `/auth/password`
- Request: `{ "old_password": "...", "new_password": "..." }`

### 1.5 アクセスログ取得（自分）
- **GET** `/auth/login-history`

### 1.6 トークンリフレッシュ
- **POST** `/auth/token/refresh`

---

## 2. 管理者 / ロール / 権限 — 8本

### 2.1 管理者一覧
- **GET** `/admin-users`
### 2.2 管理者作成
- **POST** `/admin-users`
- Request: `{ "username": "...", "password": "...", "name": "...", "email": "...", "role_ids": [1,2] }`
### 2.3 管理者更新
- **PUT** `/admin-users/{id}`
### 2.4 管理者無効化
- **DELETE** `/admin-users/{id}`
### 2.5 ロール一覧
- **GET** `/roles`
### 2.6 ロール作成
- **POST** `/roles`
- Request: `{ "name": "editor", "permission_codes": ["exam:create", "question:edit", ...] }`
### 2.7 ロール更新
- **PUT** `/roles/{id}`
### 2.8 権限マスタ一覧
- **GET** `/permissions`

---

## 3. 試験カテゴリ / 地域マスタ — 7本

### 3.1 カテゴリ一覧（ツリー）
- **GET** `/exam-categories`
### 3.2 カテゴリ作成
- **POST** `/exam-categories`
- Request: `{ "parent_id": 0, "name": "国考", "icon_url": "...", "sort_order": 1 }`
### 3.3 カテゴリ更新
- **PUT** `/exam-categories/{id}`
### 3.4 カテゴリ削除
- **DELETE** `/exam-categories/{id}`
### 3.5 地域一覧（ツリー）
- **GET** `/regions`
### 3.6 地域作成
- **POST** `/regions`
### 3.7 地域更新 / 削除
- **PUT/DELETE** `/regions/{id}`

---

## 4. 試験管理 — 9本

### 4.1 試験一覧（フィルタ多数）
- **GET** `/exams`
- Query: `category_id, region_id, year, status, keyword, page, page_size`

### 4.2 試験作成
- **POST** `/exams`
- Request: `{ "category_id": 1, "region_id": 11, "title": "...", "year": 2026, "status": 1, "summary": "...", "content": "html...", "cover_image": "...", "publisher": "...", "meta": {...} }`

### 4.3 試験詳細
- **GET** `/exams/{id}`

### 4.4 試験更新
- **PUT** `/exams/{id}`

### 4.5 試験ステータス変更（公開/非公開/締切）
- **PATCH** `/exams/{id}/status`
- Request: `{ "status": 2 }`

### 4.6 試験複製（年度違いを作る用）
- **POST** `/exams/{id}/clone`
- Request: `{ "year": 2027 }`

### 4.7 試験スケジュール一覧
- **GET** `/exams/{id}/schedules`

### 4.8 試験スケジュール一括設定
- **PUT** `/exams/{id}/schedules`
- Request: `{ "schedules": [{ "event_type": "apply_start", "event_title": "...", "start_at": "..." }, ...] }`

### 4.9 試験統計（フォロー数・閲覧数等）
- **GET** `/exams/{id}/statistics`

---

## 5. 科目 / 章節 / タグ — 6本

### 5.1 科目一覧
- **GET** `/subjects`
### 5.2 科目 CRUD
- **POST/PUT/DELETE** `/subjects/{id?}`
### 5.3 タグ一覧
- **GET** `/question-tags`
### 5.4 タグ CRUD
- **POST/PUT/DELETE** `/question-tags/{id?}`
### 5.5 試験タグ一覧
- **GET** `/exam-tags`
### 5.6 試験タグ CRUD
- **POST/PUT/DELETE** `/exam-tags/{id?}`

---

## 6. 問題管理 — 10本

### 6.1 問題一覧（高度フィルタ）
- **GET** `/questions`
- Query: `subject_id, question_type, difficulty, tag_id, exam_id, status, keyword, page, page_size`

### 6.2 問題詳細
- **GET** `/questions/{id}`

### 6.3 問題作成
- **POST** `/questions`
- Request: `{ "subject_id": 1, "question_type": "single", "difficulty": 3, "stem": "html", "stem_images": [...], "options": [{ "option_key": "A", "content": "..." }], "answer": ["A"], "explanation": "...", "explanation_images": [...], "score": 1, "tags": [...] }`

### 6.4 問題更新
- **PUT** `/questions/{id}`

### 6.5 問題削除
- **DELETE** `/questions/{id}`

### 6.6 問題ステータス変更
- **PATCH** `/questions/{id}/status`

### 6.7 問題一括インポート（Excel/CSV）
- **POST** `/questions/import`
- multipart/form-data: `{ "file": <xlsx>, "subject_id": 1, "default_status": 1 }`
- Response: `{ "task_id": "...", "total": 200, "success": 195, "failed": 5, "errors": [...] }`

### 6.8 問題一括インポート進捗
- **GET** `/questions/import/{task_id}`

### 6.9 問題一括ステータス更新
- **PATCH** `/questions/batch/status`
- Request: `{ "ids": [...], "status": 1 }`

### 6.10 問題エクスポート
- **GET** `/questions/export`
- Query: フィルタ条件、Response: ファイルダウンロード

---

## 7. 試験↔問題リンク（過去問） — 4本

### 7.1 試験紐付け問題一覧
- **GET** `/exams/{exam_id}/questions`

### 7.2 試験への問題追加
- **POST** `/exams/{exam_id}/questions`
- Request: `{ "question_ids": [...], "relation_type": "past_paper", "year": 2025, "section": "行测" }`

### 7.3 試験から問題除外
- **DELETE** `/exams/{exam_id}/questions/{question_id}`

### 7.4 試験↔問題一括取込（過去問丸ごと取込）
- **POST** `/exams/{exam_id}/questions/import`
- multipart/form-data

---

## 8. 問題セット管理 — 6本

### 8.1 問題セット一覧
- **GET** `/question-sets`
### 8.2 問題セット作成
- **POST** `/question-sets`
- Request: `{ "set_type": "daily", "exam_id": 1, "title": "...", "total_count": 30, "time_limit": 1800, "pick_strategy": "random", "pick_config": {...}, "is_member_only": true }`
### 8.3 問題セット更新
- **PUT** `/question-sets/{id}`
### 8.4 問題セット削除
- **DELETE** `/question-sets/{id}`
### 8.5 セット内問題並び替え（manual時）
- **PUT** `/question-sets/{id}/items`
- Request: `{ "items": [{ "question_id": 1, "sort_order": 1, "score": 1 }, ...] }`
### 8.6 セットプレビュー（実際の出題シミュレーション）
- **GET** `/question-sets/{id}/preview`

---

## 9. 会員プラン / 注文 / 決済 — 8本

### 9.1 プラン一覧
- **GET** `/membership-plans`
### 9.2 プラン作成
- **POST** `/membership-plans`
- Request: `{ "code": "yearly", "name": "年会員", "duration_days": 365, "price_cents": 19900, "benefits": [...] }`
### 9.3 プラン更新
- **PUT** `/membership-plans/{id}`
### 9.4 プラン削除
- **DELETE** `/membership-plans/{id}`
### 9.5 注文一覧（全ユーザー）
- **GET** `/orders`
- Query: `user_id?, status?, plan_id?, date_from?, date_to?, page, page_size`
### 9.6 注文詳細
- **GET** `/orders/{id}`
### 9.7 返金処理
- **POST** `/orders/{id}/refund`
- Request: `{ "reason": "...", "amount_cents": 19900 }`
### 9.8 決済履歴一覧
- **GET** `/payments`

---

## 10. 激活码管理 — 4本

### 10.1 激活码一覧
- **GET** `/activation-codes`
- Query: `batch_id?, status?, plan_id?`

### 10.2 激活码一括生成
- **POST** `/activation-codes/batch`
- Request: `{ "plan_id": 1, "count": 100, "valid_until": "2027-12-31", "prefix": "VIP-2026" }`
- Response: `{ "batch_id": 10, "codes": [...] }`

### 10.3 激活码エクスポート
- **GET** `/activation-codes/export`

### 10.4 激活码無効化
- **POST** `/activation-codes/{id}/disable`

---

## 11. 会員 / ユーザー管理 — 6本

### 11.1 ユーザー一覧
- **GET** `/users`
- Query: `keyword?, membership_status?, registered_from?, registered_to?, page, page_size`

### 11.2 ユーザー詳細
- **GET** `/users/{id}`

### 11.3 ユーザー会員手動付与（プロモ用）
- **POST** `/users/{id}/grants`
- Request: `{ "plan_id": 1, "duration_days": 30, "reason": "..." }`

### 11.4 ユーザー禁止 / 解除
- **PATCH** `/users/{id}/status`

### 11.5 ユーザー演習履歴一覧
- **GET** `/users/{id}/practice-history`

### 11.6 ユーザー注文履歴
- **GET** `/users/{id}/orders`

---

## 12. 通知管理 — 5本

### 12.1 通知テンプレート一覧
- **GET** `/notification-templates`
### 12.2 通知テンプレート作成 / 更新
- **POST/PUT** `/notification-templates/{id?}`
### 12.3 手動通知送信（特定ユーザー / 一括）
- **POST** `/notifications/send`
- Request: `{ "template_code": "...", "user_filter": { "all": true } | { "user_ids": [...] }, "variables": {...} }`
### 12.4 通知送信ログ一覧
- **GET** `/notification-logs`
- Query: `template_code?, status?, date_from?, date_to?, page, page_size`
### 12.5 通知再送
- **POST** `/notification-logs/{id}/retry`

---

## 13. 統計ダッシュボード — 5本

### 13.1 ダッシュボード概況
- **GET** `/dashboard/overview`
- Response: `{ "total_users": 1000, "active_today": 200, "new_today": 30, "total_orders": 500, "revenue_today_cents": 500000, "revenue_month_cents": 12000000, "active_members": 350 }`

### 13.2 ユーザー推移
- **GET** `/dashboard/users/trend`
- Query: `range=7d|30d|90d`

### 13.3 売上推移
- **GET** `/dashboard/revenue/trend`

### 13.4 試験ランキング（人気試験）
- **GET** `/dashboard/exams/ranking`
- Query: `metric=follow|view, range`

### 13.5 演習統計
- **GET** `/dashboard/practice/statistics`

---

## 14. システム / その他 — 4本

### 14.1 ファイルアップロード（直接バックエンド経由）
- **POST** `/uploads/file`
- multipart/form-data
- Response: `{ "url": "..." }`

### 14.2 COS署名取得（フロントから直接アップ）
- **GET** `/uploads/cos-signature`

### 14.3 操作ログ一覧
- **GET** `/audit-logs`
- Query: `admin_user_id?, action?, target_type?, date_from?, date_to?, page, page_size`

### 14.4 システム設定取得 / 更新
- **GET / PUT** `/settings`
- Request: `{ "site_name": "...", "site_logo": "...", "default_member_only": false, ... }`

---

## 集計
| カテゴリ | エンドポイント数 |
|---|---|
| 認証 | 6 |
| 管理者・ロール・権限 | 8 |
| 試験カテゴリ・地域 | 7 |
| 試験管理 | 9 |
| 科目・タグ | 6 |
| 問題管理 | 10 |
| 試験↔問題リンク | 4 |
| 問題セット | 6 |
| 会員・注文・決済 | 8 |
| 激活码 | 4 |
| ユーザー管理 | 6 |
| 通知 | 5 |
| ダッシュボード | 5 |
| システム | 4 |
| **合計** | **88** |

> 当初想定 50〜60 を超えていますが、CRUDの細分化（一覧/作成/更新/削除/状態変更）によるもの。実装上は共通基盤クラスで効率化可能。
