# DB マイグレーション & サンプルデータ

## ディレクトリ構成
```
db/
├── migrations/
│   └── 001_initial_schema.sql   # 初期スキーマ(32テーブル)
└── seeds/
    ├── 01_master_data.sql       # マスタ(カテゴリ・地域・科目・タグ・権限・プラン・通知)
    └── 02_sample_exams_questions.sql  # サンプル試験・問題・ユーザー
```

## 実行手順(MySQL 8.0+)

```bash
# 1. データベース作成
mysql -uroot -p -e "CREATE DATABASE shanganTong DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 2. スキーマ投入
mysql -uroot -p shanganTong < db/migrations/001_initial_schema.sql

# 3. マスタデータ投入
mysql -uroot -p shanganTong < db/seeds/01_master_data.sql

# 4. サンプルデータ投入(開発・テスト環境のみ)
mysql -uroot -p shanganTong < db/seeds/02_sample_exams_questions.sql
```

## 主要なテストアカウント
| ID | nickname | OpenID | 携帯番号 | 会員 |
|---|---|---|---|---|
| 1 | テストユーザー1 | openid_test_001 | 13800138001 | なし |
| 2 | テストユーザー2 | openid_test_002 | 13800138002 | なし |
| 3 | VIPテストユーザー | openid_test_003 | 13800138003 | 年会員(2027-04-20まで) |

## サンプル激活码
- `VIP-2026-DEMO-001` 〜 `VIP-2026-DEMO-003` : 年会員プラン
- `VIP-2026-DEMO-004`, `VIP-2026-DEMO-005`  : 月会員プラン

## 管理者アカウント
- username: `admin`
- password: `admin123` (※本番投入時必ず変更)
- ロール: スーパー管理者(全権限)

## 注意
- `01_master_data.sql` の `password_hash` は **プレースホルダ** です。実環境では bcrypt(10ラウンド) でハッシュ化した値に置換してください。
- 本番環境には `02_sample_*` を投入しないでください。
