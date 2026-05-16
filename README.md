# 試験対策アプリ - 設計ドキュメント

QuestionWechatApp を参照ベースとした、試験対策アプリ（微信小程序＋将来 iOS/Android 拡張）の設計成果物一式。

## ディレクトリ構成

```
testapp/
├── README.md                          # 本ファイル
├── docs/
│   ├── api/
│   │   ├── client-api.md              # C側 API 仕様 (48本)
│   │   └── admin-api.md               # Admin API 仕様 (88本)
│   └── design/
│       ├── sequence-diagrams.md       # 主要ユースケース シーケンス図
│       └── sprint-plan.md             # Phase 1 詳細スプリント計画
└── db/
    ├── migrations/
    │   └── 001_initial_schema.sql     # 初期スキーマ (32テーブル)
    └── seeds/
        ├── README.md                  # 投入手順
        ├── 01_master_data.sql         # マスタデータ
        └── 02_sample_exams_questions.sql  # サンプル試験・問題・ユーザー
```

## 設計サマリ

| 項目 | 内容 |
|---|---|
| プラットフォーム | 微信小程序 (Phase 1) → iOS/Android (Phase 3) |
| 想定MAU | 1,000 以下 |
| SLA | API p95 < 500ms |
| フロント | Taro 4 (React) |
| バックエンド | NestJS (TypeScript) |
| 管理画面 | Vue 3 + Element Plus (若依テンプレ) |
| DB | MySQL 8 + Redis |
| インフラ | 腾讯云 (中国国内) |
| 課金 | 会員制 (月/季/年) + 激活码、微信支付 |
| 開発期間 | 約 4〜5 ヶ月 (18週) |
| 工数 | 約 25〜32 人月 |

## API 集計

| カテゴリ | 本数 |
|---|---|
| Client API (C側) | 48 |
| Admin API (B側)  | 88 |
| **合計** | **136** |

## 次のステップ

1. **(B-2 完了済) DDL を MySQL に投入**して動作確認
2. **(B-3 完了済) サンプルデータを投入**してAPIモック開発開始
3. **OpenAPI (Swagger) 仕様**を本リポジトリに追加
4. **Figma ワイヤーフレーム** 作成
5. **Sprint 0 着手**（ICP備案・微信支付申請を即時開始）
