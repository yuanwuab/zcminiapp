# ローカルデモ - 試験対策ミニアプリ

ICP備案・微信支付・サーバー不要で、ローカルだけで動く最小デモ。

## 前提

| ソフト | バージョン | 取得 |
|---|---|---|
| Node.js | 18+ | https://nodejs.org/ |
| 微信开发者工具 | 最新安定版 | https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html |

> 微信開発者ツールへのログインは個人用の WeChat アカウントでOK。AppID は持っていなくても **「测试号」** または `project.config.json` の `touristappid` のままで動きます。

---

## 起動手順

### Step 1: バックエンド起動

```bash
cd /Users/ban/work/testapp/demo/backend
npm install
npm start
```

ターミナルに以下が表示されればOK：
```
  Demo backend: http://localhost:3000
  Health check: http://localhost:3000/api/v1/exams/categories
```

ブラウザで `http://localhost:3000/api/v1/exams/categories` を開いてJSONが返れば成功。

### Step 2: 微信开发者工具で小程序を開く

1. 微信开发者工具を起動 → 「**导入项目**」
2. 项目目录: `/Users/ban/work/testapp/demo/miniprogram`
3. AppID: 「**测试号**」を選択（または既存のAppIDでも可）
4. 「导入」

### Step 3: ドメインチェックを無効化（重要！）

`http://localhost` は通常 HTTPS じゃないと小程序が拒否します。デモではこれを無効化：

1. 開発者ツール右上の **「详情」** をクリック
2. **「本地设置」** タブ
3. 以下にチェック：
   - ☑ **不校验合法域名、web-view（业务域名）、TLS 版本以及 HTTPS 证书**
   - ☑ **启用调试**

### Step 4: 動作確認

1. ホームタブ：カテゴリ・統計・会員ステータスが表示される
2. 「開始選崗」→ 試験タブへ移動
3. 試験タブ：5件の試験リスト、カテゴリで絞り込み可能、検索可能
4. 試験詳細：「情報」「スケジュール」タブ切替、フォローON/OFF
5. 演習タブ：「演習開始」→ 5問解答 → 「提出」→ 採点結果＋解説

---

## できること（実装済み）

| 機能 | 状態 |
|---|---|
| ホーム（カテゴリ表示・統計・会員ステータス） | ✓ |
| 試験一覧（カテゴリ絞り込み・キーワード検索） | ✓ |
| 試験詳細（情報・スケジュール表示・フォロー） | ✓ |
| 演習（5問・選択肢・採点・解説表示） | ✓ |
| 会員プラン（モーダル表示＋VIP特典付与シミュレート） | ✓ |
| 微信ログイン（モック：固定openid） | ✓ |

## やっていない（本番で必要）

- 実際の WeChat OpenID 取得（`wx.login` の code を本物のWX serverに送る）
- 携帯番号バインド（`wx.getPhoneNumber`）
- 微信支付の実決済
- 订阅消息の実配信
- DB（MySQL）への永続化（メモリだけで動く）
- 管理画面 (B側)

---

## デモ用の特殊エンドポイント

| エンドポイント | 用途 |
|---|---|
| `POST /api/v1/demo/mock-payment-success` | VIP特典付与をシミュレート |
| `POST /api/v1/demo/reset` | フォロー・会員状態を初期化 |

---

## ディレクトリ

```
demo/
├── backend/
│   ├── package.json
│   ├── server.js              # Express + 全APIモック
│   └── data/
│       └── mock.json          # 試験5件・問題5問
└── miniprogram/
    ├── app.js                 # globalData / ログイン
    ├── app.json               # ページ・タブバー
    ├── app.wxss               # 共通スタイル
    ├── project.config.json    # urlCheck=false 含む
    ├── sitemap.json
    ├── utils/request.js       # API呼び出しヘルパー
    └── pages/
        ├── home/              # ホーム
        ├── exam-list/         # 試験一覧
        ├── exam-detail/       # 試験詳細
        └── practice/          # 演習
```

---

## トラブルシュート

### Q. 「请求失败」と出る
A. Step 3 のドメインチェック無効化を忘れていないか確認。

### Q. ポート3000が他で使われている
A. `PORT=4000 npm start` で別ポートに変えて、`miniprogram/app.js` の `apiBase` も合わせて変更。

### Q. ホームが空白
A. 開発者ツールの右側「Console」でエラーを確認。バックエンドが起動しているか確認。

### Q. AppIDが必要と言われる
A. 「测试号」を選択するか、個人用WeChatアカウントで無料の個人小程序AppIDを取得（ICP備案不要）。

---

## 次のステップ

- 本番に近づける場合：DDL（`/Users/ban/work/testapp/db/migrations/001_initial_schema.sql`）を MySQL に投入し、Express を NestJS + MySQL に置き換え
- 管理画面を作る場合：別途 `admin/` ディレクトリで Vue 3 プロジェクト作成
- iOS/Android展開：このネイティブ小程序を Taro に移植
