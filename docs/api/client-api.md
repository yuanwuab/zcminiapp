# Client API 仕様書（C側 / 微信小程序・将来 iOS/Android）

## 共通仕様

### ベースURL
```
https://api.example.com/api/v1
```

### 認証
- すべての保護API は `Authorization: Bearer <JWT>` を要求
- パブリックAPI は認証不要（明示的にマークする）

### 共通レスポンス形式
```json
{
  "code": 0,
  "message": "ok",
  "data": { ... }
}
```

### 共通エラーコード
| code | 説明 |
|---|---|
| 0 | 成功 |
| 4001 | 認証失敗 |
| 4003 | 権限なし |
| 4004 | リソース未存在 |
| 4009 | 会員限定コンテンツ |
| 4029 | レート制限 |
| 5000 | サーバーエラー |

### ページング
- クエリ: `page=1&page_size=20`
- レスポンス: `{ "list": [...], "total": 100, "page": 1, "page_size": 20 }`

---

## 1. 認証 (Auth) — 5本

### 1.1 微信小程序ログイン
- **POST** `/auth/wechat/login` `[Public]`
- Request: `{ "code": "wx_login_code", "user_info": { "nickname": "...", "avatar_url": "..." } }`
- Response: `{ "access_token": "...", "refresh_token": "...", "expires_in": 7200, "user": {...}, "need_phone_bind": true }`

### 1.2 携帯番号バインド（小程序の getPhoneNumber 経由）
- **POST** `/auth/phone/bind` `[Auth]`
- Request: `{ "encrypted_data": "...", "iv": "..." }` または `{ "phone": "13800000000", "sms_code": "1234" }`
- Response: `{ "user": {...} }`

### 1.3 SMS 認証コード送信（将来App用）
- **POST** `/auth/sms/send` `[Public]`
- Request: `{ "phone": "13800000000", "scene": "login|bind" }`
- Response: `{ "expire_seconds": 300 }`

### 1.4 トークンリフレッシュ
- **POST** `/auth/token/refresh` `[Public]`
- Request: `{ "refresh_token": "..." }`
- Response: `{ "access_token": "...", "expires_in": 7200 }`

### 1.5 ログアウト
- **POST** `/auth/logout` `[Auth]`
- Response: `{}`

---

## 2. ユーザー / マイページ (User) — 5本

### 2.1 自分の情報取得
- **GET** `/users/me` `[Auth]`
- Response: `{ "id": 1, "nickname": "...", "avatar_url": "...", "phone_bound": true, "membership": { "active": true, "plan": "yearly", "end_at": "..." } }`

### 2.2 プロフィール更新
- **PUT** `/users/me` `[Auth]`
- Request: `{ "nickname": "...", "avatar_url": "..." }`

### 2.3 デバイス登録（プッシュ用）
- **POST** `/users/me/devices` `[Auth]`
- Request: `{ "platform": "wechat_mp|ios|android", "push_token": "..." }`

### 2.4 アカウント削除リクエスト
- **DELETE** `/users/me` `[Auth]`

### 2.5 マイページサマリ（参加試験数・演習統計）
- **GET** `/users/me/summary` `[Auth]`
- Response: `{ "follow_exam_count": 5, "favorite_count": 12, "total_answered": 530, "correct_rate": 0.72, "streak_days": 7, "today_answered": 30 }`

---

## 3. 試験 (Exam) — 8本

### 3.1 試験カテゴリ一覧
- **GET** `/exams/categories` `[Public]`
- Response: `{ "list": [{ "id": 1, "name": "国考", "icon_url": "...", "children": [...] }] }`

### 3.2 地域マスタ取得
- **GET** `/exams/regions` `[Public]`
- Query: `parent_id?`
- Response: `{ "list": [...] }`

### 3.3 試験一覧（検索 / 絞り込み）
- **GET** `/exams` `[Public]`
- Query: `category_id?, region_id?, year?, status?, keyword?, page, page_size, sort=hot|new|deadline`
- Response: ページング形式

### 3.4 試験詳細
- **GET** `/exams/{exam_id}` `[Public]`
- Response: `{ "id": 1, "title": "...", "category": {...}, "region": {...}, "content": "html...", "follow_count": 100, "is_followed": true, "is_favorited": false }`

### 3.5 試験スケジュール一覧
- **GET** `/exams/{exam_id}/schedules` `[Public]`
- Response: `{ "list": [{ "event_type": "apply_start", "event_title": "...", "start_at": "..." }] }`

### 3.6 過去問一覧
- **GET** `/exams/{exam_id}/past-papers` `[Public]`
- Query: `year?`
- Response: 試験に紐づく過去問の年度別一覧

### 3.7 試験フォロー
- **POST** `/exams/{exam_id}/follow` `[Auth]`

### 3.8 試験フォロー解除
- **DELETE** `/exams/{exam_id}/follow` `[Auth]`

---

## 4. 演習・問題 (Practice) — 9本

### 4.1 問題セット一覧（試験内）
- **GET** `/practice/sets` `[Auth]`
- Query: `exam_id?, subject_id?, set_type=daily|mock|chapter|past_paper, page, page_size`

### 4.2 問題セット詳細
- **GET** `/practice/sets/{set_id}` `[Auth]`
- Response: 設定情報のみ（問題本体は別API）

### 4.3 演習セッション開始
- **POST** `/practice/sessions` `[Auth]`
- Request: `{ "set_id": 10, "mode": "exam|practice|wrong_review" }`
- Response: `{ "session_id": 1001, "questions": [{ "id": 1, "stem": "...", "options": [...], "type": "single", "score": 1 }], "time_limit": 5400 }`
- ※ 会員限定セットの場合 4009 を返す

### 4.4 解答送信（1問ずつ or 一括）
- **POST** `/practice/sessions/{session_id}/answers` `[Auth]`
- Request: `{ "answers": [{ "question_id": 1, "user_answer": ["A"], "time_spent_sec": 30 }] }`
- Response: `{ "results": [{ "question_id": 1, "is_correct": true, "correct_answer": ["A"], "explanation": "..." }] }`

### 4.5 セッション提出（採点完了）
- **POST** `/practice/sessions/{session_id}/submit` `[Auth]`
- Response: `{ "session_id": 1001, "total": 50, "correct": 38, "wrong": 12, "score": 76, "duration_sec": 3200, "subject_breakdown": [...] }`

### 4.6 セッション結果取得（履歴閲覧）
- **GET** `/practice/sessions/{session_id}` `[Auth]`

### 4.7 演習履歴一覧
- **GET** `/practice/sessions` `[Auth]`
- Query: `exam_id?, status?, page, page_size`

### 4.8 错题本一覧
- **GET** `/practice/wrong-book` `[Auth]`
- Query: `subject_id?, mastered=false, page, page_size`

### 4.9 错题マスター済みマーク
- **PUT** `/practice/wrong-book/{question_id}/mastered` `[Auth]`
- Request: `{ "mastered": true }`

---

## 5. お気に入り (Favorite) — 4本

### 5.1 お気に入り追加
- **POST** `/favorites` `[Auth]`
- Request: `{ "target_type": "exam|question", "target_id": 1 }`

### 5.2 お気に入り削除
- **DELETE** `/favorites` `[Auth]`
- Query: `target_type, target_id`

### 5.3 お気に入り試験一覧
- **GET** `/favorites/exams` `[Auth]`

### 5.4 お気に入り問題一覧
- **GET** `/favorites/questions` `[Auth]`

---

## 6. カレンダー (Calendar) — 3本

### 6.1 月別カレンダー（フォロー試験のスケジュール統合）
- **GET** `/calendar/events` `[Auth]`
- Query: `year=2026&month=5`
- Response: `{ "list": [{ "date": "2026-05-15", "events": [{ "type": "apply_start", "exam": {...}, "title": "..." }] }] }`

### 6.2 ユーザーメモ追加
- **POST** `/calendar/notes` `[Auth]`
- Request: `{ "event_date": "2026-05-15", "title": "...", "content": "...", "related_exam_id": 1 }`

### 6.3 ユーザーメモ削除
- **DELETE** `/calendar/notes/{note_id}` `[Auth]`

---

## 7. 会員 / 決済 (Membership & Payment) — 7本

### 7.1 会員プラン一覧
- **GET** `/membership/plans` `[Public]`
- Response: `{ "list": [{ "id": 1, "code": "yearly", "name": "年会員", "price_cents": 19900, "duration_days": 365, "benefits": [...] }] }`

### 7.2 自分の会員ステータス
- **GET** `/membership/me` `[Auth]`
- Response: `{ "active": true, "plan": {...}, "start_at": "...", "end_at": "...", "auto_renew": false }`

### 7.3 注文作成 + 決済情報取得
- **POST** `/orders` `[Auth]`
- Request: `{ "plan_id": 1, "pay_channel": "wechat_pay" }`
- Response: `{ "order_no": "...", "wechat_pay_params": { "timeStamp": "...", "nonceStr": "...", "package": "...", "signType": "RSA", "paySign": "..." } }`

### 7.4 注文一覧（マイページ用）
- **GET** `/orders` `[Auth]`
- Query: `status?, page, page_size`

### 7.5 注文詳細
- **GET** `/orders/{order_no}` `[Auth]`

### 7.6 微信支付 コールバック（外部から呼ばれる）
- **POST** `/payments/wechat/notify` `[Public, signature検証]`

### 7.7 激活码 引換
- **POST** `/membership/activation-codes/redeem` `[Auth]`
- Request: `{ "code": "ABCD-1234-XXXX" }`
- Response: `{ "membership": {...} }`

---

## 8. 通知 (Notification) — 4本

### 8.1 订阅消息テンプレート購読登録
- **POST** `/notifications/subscriptions` `[Auth]`
- Request: `{ "template_codes": ["exam_reminder", "apply_deadline"], "channel": "wechat_mp" }`
- ※ 微信の wx.requestSubscribeMessage 後に呼び出す

### 8.2 購読状態取得
- **GET** `/notifications/subscriptions` `[Auth]`

### 8.3 通知履歴一覧
- **GET** `/notifications/inbox` `[Auth]`
- Query: `unread_only?, page, page_size`

### 8.4 通知既読化
- **PUT** `/notifications/inbox/read` `[Auth]`
- Request: `{ "ids": [1, 2, 3] }` または `{ "all": true }`

---

## 9. その他・ユーティリティ — 3本

### 9.1 アプリ起動時設定
- **GET** `/app/config` `[Public]`
- Response: `{ "min_version": "1.0.0", "force_update": false, "announcement": {...}, "tabs": [...] }`

### 9.2 画像アップロード（小程序からCOSへ直接の場合は署名取得）
- **GET** `/uploads/cos-signature` `[Auth]`
- Response: `{ "url": "...", "fields": {...}, "expire_at": "..." }`

### 9.3 アプリ内検索（試験・問題・記事横断、初期は試験のみ）
- **GET** `/search` `[Public]`
- Query: `keyword, type=exam|question|all`

---

## 集計
| カテゴリ | エンドポイント数 |
|---|---|
| 認証 | 5 |
| ユーザー | 5 |
| 試験 | 8 |
| 演習 | 9 |
| お気に入り | 4 |
| カレンダー | 3 |
| 会員・決済 | 7 |
| 通知 | 4 |
| ユーティリティ | 3 |
| **合計** | **48** |
