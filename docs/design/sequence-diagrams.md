# 主要ユースケース シーケンス図

> Mermaid 形式。GitHub / VS Code(プレビュー) / Mermaid Live Editor で表示可。

---

## 1. ユーザー登録 / ログイン (微信小程序)

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant WX as 微信サーバー
    participant DB as MySQL
    participant R as Redis

    U->>MP: アプリ起動
    MP->>WX: wx.login()
    WX-->>MP: code
    MP->>API: POST /auth/wechat/login {code, user_info}
    API->>WX: code2Session(code)
    WX-->>API: openid, session_key, unionid
    API->>DB: SELECT user_auths WHERE auth_type='wechat_mp' AND auth_identifier=openid
    alt 既存ユーザー
        DB-->>API: user_auth row
        API->>DB: SELECT users WHERE id=user_id
    else 新規ユーザー
        API->>DB: INSERT users
        API->>DB: INSERT user_auths(wechat_mp)
    end
    API->>R: SET refresh_token (TTL 30d)
    API-->>MP: {access_token, refresh_token, user, need_phone_bind}

    alt 携帯番号未バインド
        MP->>U: getPhoneNumber ボタン表示
        U->>MP: タップ
        MP->>WX: button.bindgetphonenumber
        WX-->>MP: encrypted_data, iv
        MP->>API: POST /auth/phone/bind {encrypted_data, iv}
        API->>WX: phonenumber.getPhoneNumber
        WX-->>API: phoneNumber
        API->>DB: INSERT user_auths(phone)
        API-->>MP: {user}
    end
```

---

## 2. 演習フロー (毎日刷题)

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant DB as MySQL
    participant R as Redis

    U->>MP: 「今日の演習」タップ
    MP->>API: GET /practice/sets?set_type=daily
    API->>DB: SELECT question_sets
    DB-->>API: list
    API-->>MP: 一覧
    U->>MP: セット選択
    MP->>API: POST /practice/sessions {set_id, mode:practice}

    API->>DB: SELECT question_sets WHERE id=:set_id
    alt is_member_only=1 かつ 非会員
        API-->>MP: 4009 会員限定
        MP->>U: 会員ページへ誘導
    else 通常
        alt pick_strategy=random
            API->>DB: SELECT questions ランダム抽出 (pick_configに従う)
        else pick_strategy=manual
            API->>DB: SELECT question_set_items + questions
        end
        API->>DB: INSERT practice_sessions (status=進行中)
        API->>R: SET session_questions:{session_id} (TTL 6h)
        API-->>MP: {session_id, questions, time_limit}
    end

    loop 各問題
        U->>MP: 解答
        MP->>MP: ローカル保存(中断対策)
        opt 即時採点モード(練習)
            MP->>API: POST /practice/sessions/:id/answers {answers:[1問]}
            API->>R: GET session_questions
            API->>API: 採点
            API->>DB: INSERT answer_records
            API-->>MP: {is_correct, correct_answer, explanation}
            MP->>U: 結果・解説表示
        end
    end

    U->>MP: 「提出」
    MP->>API: POST /practice/sessions/:id/submit {answers:[全問]}
    API->>R: GET session_questions
    API->>API: 一括採点
    API->>DB: INSERT answer_records (バルク)
    API->>DB: UPDATE practice_sessions (correct_count, score, status=完了)
    API->>DB: UPSERT wrong_answer_book (間違えた問題)
    API->>DB: UPSERT user_statistics (本日)
    API->>R: ZADD daily_ranking (オプション)
    API-->>MP: {total, correct, score, breakdown}
    MP->>U: 結果画面
```

---

## 3. 決済フロー (会員購入 / 微信支付)

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant WXP as 微信支付
    participant DB as MySQL

    U->>MP: 会員プラン選択
    MP->>API: POST /orders {plan_id, pay_channel:wechat_pay}
    API->>DB: SELECT membership_plans WHERE id=:plan_id AND status=1
    API->>DB: INSERT orders (status=pending, expires_at=NOW()+30min)
    API->>WXP: unifiedorder (jsapi)<br/>{out_trade_no, openid, total_fee}
    WXP-->>API: prepay_id
    API->>API: 署名生成 (paySign)
    API-->>MP: {order_no, wechat_pay_params}

    MP->>WX as 微信SDK: wx.requestPayment(params)
    activate WX
    Note over U,WX: ユーザーがパスワード/指紋認証
    WX-->>MP: success
    deactivate WX
    MP->>API: ポーリング GET /orders/:order_no (オプション)

    par 並行処理
        WXP->>API: POST /payments/wechat/notify (XML)
        API->>API: 署名検証
        API->>DB: SELECT orders WHERE order_no=:out_trade_no
        alt 既処理 (idempotent)
            API-->>WXP: SUCCESS (再送防止)
        else 未処理
            API->>DB: INSERT payments (transaction_id, raw_response)
            API->>DB: UPDATE orders SET status=paid, paid_at=NOW()
            API->>DB: SELECT memberships WHERE user_id AND status=active AND end_at>NOW()
            alt 既存有効会員あり (期間延長)
                API->>DB: UPDATE memberships SET end_at=end_at+duration_days
            else 新規会員
                API->>DB: INSERT memberships (start_at=NOW, end_at=NOW+duration)
            end
            API-->>WXP: SUCCESS
        end
    and
        MP->>API: GET /membership/me (ユーザー操作)
        API->>DB: SELECT memberships
        API-->>MP: {active, end_at}
        MP->>U: 会員ステータス更新表示
    end
```

---

## 4. 激活码引換フロー

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant DB as MySQL

    U->>MP: 激活码入力 → 「引換」
    MP->>API: POST /membership/activation-codes/redeem {code}
    API->>DB: BEGIN TRANSACTION
    API->>DB: SELECT activation_codes WHERE code=:code FOR UPDATE
    alt 存在しない
        API->>DB: ROLLBACK
        API-->>MP: 4004 コードが見つかりません
    else status != 0 (使用済み/無効)
        API->>DB: ROLLBACK
        API-->>MP: 4009 このコードは使用済みです
    else valid_until < NOW()
        API->>DB: UPDATE activation_codes SET status=3 (expired)
        API->>DB: COMMIT
        API-->>MP: 4009 期限切れ
    else 有効
        API->>DB: UPDATE activation_codes SET status=1, used_by_user_id, used_at
        API->>DB: SELECT memberships WHERE user_id AND status=active AND end_at>NOW()
        alt 既存有効会員
            API->>DB: UPDATE memberships SET end_at=end_at+duration_days
        else 新規
            API->>DB: INSERT memberships
        end
        API->>DB: COMMIT
        API-->>MP: {membership}
        MP->>U: 引換完了
    end
```

---

## 5. 通知フロー (試験リマインド)

### 5.1 ユーザー側 購読登録

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant WX as 微信サーバー
    participant DB as MySQL

    U->>MP: 試験フォロー
    MP->>API: POST /exams/:id/follow
    API->>DB: INSERT user_exam_follows
    API-->>MP: ok

    MP->>U: 「リマインド受け取りますか?」
    U->>MP: 同意
    MP->>WX: wx.requestSubscribeMessage([template_ids])
    WX-->>MP: {tmpl_id: 'accept'}
    MP->>API: POST /notifications/subscriptions {template_codes:['exam_apply_start','exam_apply_deadline'], channel:'wechat_mp'}
    API->>DB: UPSERT notification_subscriptions
    API->>DB: UPDATE notification_subscriptions SET quota=quota+1
    API-->>MP: ok
```

### 5.2 バッチ送信 (cron / job)

```mermaid
sequenceDiagram
    autonumber
    participant CRON as Scheduler (cron)
    participant JOB as Notification Worker
    participant DB as MySQL
    participant WX as 微信サーバー (订阅消息API)
    participant Q as Job Queue (Redis)

    Note over CRON: 毎時 00分起動
    CRON->>JOB: tick
    JOB->>DB: SELECT exam_schedules<br/>WHERE event_type IN (apply_start, apply_end, exam_date)<br/>AND start_at BETWEEN NOW() AND NOW()+24h
    DB-->>JOB: scheduled_events

    loop 各イベント
        JOB->>DB: SELECT user_exam_follows<br/>JOIN notification_subscriptions<br/>WHERE exam_id=? AND template_code=? AND quota>0
        DB-->>JOB: target_users

        loop ユーザーごと
            JOB->>Q: enqueue send_notification job
        end
    end

    Note over Q,WX: ワーカー(複数)が並行消化
    Q->>JOB: dequeue
    JOB->>DB: SELECT user_auths WHERE user_id=? AND auth_type='wechat_mp'
    JOB->>DB: SELECT notification_templates WHERE code=? AND platform='wechat_mp'
    JOB->>DB: INSERT notification_logs (status=pending)
    JOB->>WX: subscribeMessage.send<br/>{touser:openid, template_id, data:{...}}
    alt 成功
        WX-->>JOB: errcode=0
        JOB->>DB: UPDATE notification_logs SET status=success, sent_at=NOW()
        JOB->>DB: UPDATE notification_subscriptions SET quota=quota-1
    else 失敗
        WX-->>JOB: errcode!=0, errmsg
        JOB->>DB: UPDATE notification_logs SET status=failed, error_msg
        Note over JOB: errcode=43101(ユーザー拒否) は再送禁止
    end
```

---

## 6. 試験スケジュール → カレンダー表示

```mermaid
sequenceDiagram
    autonumber
    participant U as ユーザー
    participant MP as 小程序
    participant API as Backend API
    participant DB as MySQL

    U->>MP: カレンダータブ
    MP->>API: GET /calendar/events?year=2026&month=5
    API->>DB: SELECT user_exam_follows WHERE user_id=:uid
    DB-->>API: followed_exam_ids
    API->>DB: SELECT exam_schedules<br/>WHERE exam_id IN (...)<br/>AND start_at BETWEEN '2026-05-01' AND '2026-05-31'
    API->>DB: SELECT user_calendar_notes<br/>WHERE user_id=:uid AND event_date BETWEEN ...
    API->>API: 日付別にグルーピング
    API-->>MP: {list:[{date, events:[...]}]}
    MP->>U: カレンダー表示
```

---

## 7. 管理画面: 問題一括インポート

```mermaid
sequenceDiagram
    autonumber
    participant A as 編集者
    participant W as Admin Web
    participant API as Admin API
    participant Q as Job Queue
    participant W2 as Import Worker
    participant DB as MySQL
    participant COS as 腾讯云COS

    A->>W: Excelファイルアップロード
    W->>API: POST /questions/import (multipart)
    API->>COS: ファイル一時保存
    API->>DB: INSERT import_tasks (task_id, status=pending)
    API->>Q: enqueue import job (task_id)
    API-->>W: {task_id}
    W->>A: 「処理中」表示

    Q->>W2: dequeue
    W2->>COS: ファイル取得
    W2->>W2: Excel パース (各行を Question に変換)
    loop 各行
        W2->>W2: バリデーション (必須項目、選択肢、正答)
        alt 有効
            W2->>DB: INSERT questions + question_options + question_tag_relations
        else エラー
            W2->>W2: error_log に追加
        end
    end
    W2->>DB: UPDATE import_tasks SET status=completed, total, success, failed, errors

    loop ポーリング
        W->>API: GET /questions/import/:task_id
        API->>DB: SELECT import_tasks
        API-->>W: {status, total, success, failed, errors}
    end
    W->>A: 結果表示
```

---

## 8. 多端末同期 (将来 App 版で重要)

```mermaid
sequenceDiagram
    autonumber
    participant MP as 小程序
    participant APP as iOS/Androidアプリ
    participant API as Backend API
    participant DB as MySQL

    Note over MP,APP: 同一ユーザー(同じphone or unionid)

    MP->>API: 演習完了
    API->>DB: INSERT answer_records, UPDATE user_statistics
    API-->>MP: ok

    APP->>API: GET /users/me/summary
    API->>DB: SELECT (最新の集計)
    API-->>APP: {total_answered:30, today:5, ...}

    APP->>API: GET /practice/sessions
    API->>DB: SELECT (全デバイス共通の履歴)
    API-->>APP: 履歴一覧 (小程序での演習も含む)

    APP->>API: GET /practice/wrong-book
    API->>DB: SELECT wrong_answer_book WHERE user_id
    API-->>APP: 错题(端末横断)
```

> **キーポイント**: ユーザー識別を `users.id` に統一し、`user_auths` で複数認証方式を束ねることで、小程序↔Appの履歴同期を自然に実現。

---

## 補足: エラーハンドリング全般

| 状況 | 推奨対処 |
|---|---|
| API タイムアウト | クライアントは指数バックオフで2回まで再試行 |
| 決済コールバック重複 | `transaction_id` で冪等性確保 |
| 演習中ネットワーク断 | クライアント側で localStorage 保存、復帰時に submit |
| トークン期限切れ | 401 → refresh_token で更新 → 元APIをリトライ |
| 微信订阅消息 quota=0 | UI 上で再取得を促す |
