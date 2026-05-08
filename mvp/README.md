# MVP - 試験対策ミニアプリ（最小修正版）

`demo/` をベースに、お客さんが実際に触って見るための最小修正版。

## 何が違う（demoとの差分）

| 項目 | demo | **mvp** |
|---|---|---|
| データ | メモリ・固定 | **SQLite で永続化** |
| 認証 | 固定token | **JWT** (ユーザー / 管理者) |
| 管理画面 | なし | **Vue 3 シングルHTML Admin** |
| 試験管理 | 不可 | 試験/カテゴリ/スケジュールCRUD |
| 問題管理 | 不可 | 問題CRUD（単選/複選/判断） |
| マイページ | なし | 統計、フォロー、履歴 |
| 会員プラン | モーダル簡易 | プランページ、注文、有効期限管理 |
| 決済フロー | なし | 注文→mock-pay-success→VIP付与 |
| 演習履歴 | 揮発 | 永続、履歴ページで一覧 |

## 何が変わってない（意図的に）

- クロスプラットフォーム化（Taro等）はしない → 微信原生のまま
- 性能対応（Redis, クラスタリング, レプリカ）はしない
- 通知（订阅消息）の実配信はしない
- 実 WeChat Pay は組み込まない（mock-pay-success で代替）
- ICP備案・本番ドメインは不要

---

## 起動手順

### 1) バックエンド

```bash
cd /Users/ban/work/testapp/mvp/backend
npm install
npm start
```

初回起動時に SQLite DB (`data/data.db`) が自動生成され、シードデータが投入されます。

ターミナル：
```
  MVP backend:  http://localhost:3000
  Admin UI:     http://localhost:3000/admin/
  Admin login:  admin / admin123
```

DBを初期化したい場合：
```bash
npm run reset
```

### 2) 管理画面（ブラウザで開く）

`http://localhost:3000/admin/` にアクセス。
- ユーザー名: `admin`
- パスワード: `admin123`

または `editor` / `editor123`（編集者ロール）。

操作できること：
- ダッシュボード（KPI）
- カテゴリ管理（追加・削除）
- 試験管理（CRUD、スケジュール編集）
- 問題管理（CRUD、選択肢編集、正解選択）
- 会員プラン閲覧
- ユーザー一覧、注文履歴

### 3) ミニアプリ

1. 微信开发者工具 → 「**导入项目**」
2. 项目目录: `/Users/ban/work/testapp/mvp/miniprogram`
3. AppID: 「**测试号**」を選択
4. **「详情」→「本地设置」→ ☑ 不校验合法域名…** にチェック

タブ：
- **首頁** - カテゴリ表示、統計、会員ステータス
- **試験** - 試験一覧（カテゴリ絞り込み・キーワード検索）→ 詳細
- **演習** - 5問ランダム出題・採点・解説
- **我的** - マイページ（統計、フォロー、メニュー）

---

## ディレクトリ

```
mvp/
├── README.md
├── backend/
│   ├── package.json
│   ├── server.js               # Express、ルーティング
│   ├── db.js                   # SQLite初期化、スキーマ
│   ├── middleware.js           # JWT、認証
│   ├── routes/
│   │   ├── auth.js             # 微信ログイン、Adminログイン
│   │   ├── exam.js             # 試験 (C側)
│   │   ├── practice.js         # 演習
│   │   ├── membership.js       # プラン、注文
│   │   ├── user.js             # マイページ
│   │   └── admin.js            # Admin CRUD
│   └── data/
│       ├── seed.js             # 初期データ投入
│       └── data.db             # SQLite (gitignore)
├── miniprogram/                # demo + (mypage, plans, history)
│   ├── app.{js,json,wxss}
│   ├── project.config.json
│   ├── utils/request.js        # JWT対応、再ログイン
│   └── pages/
│       ├── home/
│       ├── exam-list/
│       ├── exam-detail/
│       ├── practice/
│       ├── mypage/             # NEW
│       ├── plans/              # NEW
│       └── history/            # NEW
└── admin/
    └── index.html              # Vue 3 シングルファイル管理画面
```

---

## デモシナリオ（お客さんに見せるおすすめ順序）

1. **管理画面で試験を1件追加**（カテゴリ・スケジュール込み）
2. **管理画面で問題を2-3件追加**（その試験に紐付け）
3. **ミニアプリで該当試験を表示**（追加した内容が反映されている）
4. **ミニアプリで演習** → 採点・解説表示
5. **マイページで統計確認** → 解答数・正答率が反映
6. **プランページで購入** → VIP付与シミュレート
7. **管理画面のユーザー/注文ページで確認** → ユーザーの会員状態・注文が見える

---

## 本番化に向けての追加作業（参考）

| 項目 | 工数概算 |
|---|---|
| パスワードハッシュ化 (bcrypt) | 0.5日 |
| MySQL移行 (better-sqlite3 → mysql2) | 2-3日 |
| 実 WeChat Pay 統合 | 5-7日 |
| 实 wx.login (code → session_key 変換) | 1-2日 |
| 携帯番号バインド (wx.getPhoneNumber) | 1日 |
| 订阅消息送信 | 2-3日 |
| Excel/CSV 一括インポート | 2-3日 |
| カレンダー連動 | 1-2日 |
| 画像アップロード (COS) | 1-2日 |
| ICP備案・小程序審査 | 並行 2-4週間 |

---

## トラブルシュート

### Q. better-sqlite3 のインストールでエラー
A. node-gyp が必要。Mac: `xcode-select --install`、Windows: `npm i -g windows-build-tools`

### Q. ミニアプリで "请求失败"
A. ドメインチェック無効化を再確認、バックエンドが起動しているか確認。

### Q. Adminで「unauthorized」が出る
A. トークン期限切れの可能性。一度ログアウトして再ログイン。

### Q. データを消したい
A. `cd backend && npm run reset` で初期化。
