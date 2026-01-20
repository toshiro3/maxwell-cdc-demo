# Maxwell CDC Demo

Zendesk Maxwell を使った MySQL CDC（Change Data Capture）のデモ環境です。

## 構成

### デフォルト（stdout出力）

```
┌─────────┐      ┌──────────────────┐      ┌─────────────┐
│  MySQL  │─────▶│ maxwell-stdout   │─────▶│   stdout    │
│ (binlog)│      └──────────────────┘      └─────────────┘
└─────────┘
```

### --profile valkey 指定時（stdout + Valkey出力）

```
┌─────────┐      ┌──────────────────┐      ┌─────────────┐
│  MySQL  │─────▶│ maxwell-stdout   │─────▶│   stdout    │
│ (binlog)│      └──────────────────┘      └─────────────┘
│         │
│         │      ┌──────────────────┐      ┌─────────────┐
│         │─────▶│ maxwell-valkey   │─────▶│   Valkey    │
└─────────┘      └──────────────────┘      │  (lpush)    │
                                           └─────────────┘
```

**Debeziumとの違い**: Kafka Connect が不要で、Maxwell 単体で様々な出力先に直接出力できます。

## 必要環境

- Docker
- Docker Compose

## クイックスタート

### stdout出力（デフォルト）

```bash
# 起動
docker compose up -d

# Maxwellのログを確認（JSON出力がここに表示される）
docker compose logs -f maxwell-stdout
```

### Valkey出力も同時に確認する場合

```bash
# Valkeyプロファイルを有効にして起動
docker compose --profile valkey up -d

# stdout出力を確認
docker compose logs -f maxwell-stdout

# Valkeyに格納されたデータを確認
docker exec maxwell-valkey-server valkey-cli LRANGE maxwell 0 -1
```

## 動作確認

### データ変更テスト

```bash
./scripts/test-changes.sh
```

INSERT / UPDATE / DELETE を実行し、Maxwell の JSON 出力を確認できます。

### レプリカ認識確認

```bash
./scripts/check-replica-status.sh
```

MySQL から見た Maxwell の認識状態（SHOW PROCESSLIST、ポジション管理テーブル等）を確認できます。

## 出力される JSON の例

### INSERT

```json
{
  "database": "testdb",
  "table": "users",
  "type": "insert",
  "ts": 1769010055,
  "xid": 154,
  "commit": true,
  "data": {
    "id": 3,
    "name": "山田次郎",
    "email": "yamada@example.com",
    "status": "pending",
    "created_at": "2026-01-21 10:00:55",
    "updated_at": "2026-01-21 10:00:55"
  }
}
```

### UPDATE

```json
{
  "database": "testdb",
  "table": "users",
  "type": "update",
  "ts": 1769010057,
  "xid": 365,
  "commit": true,
  "data": {
    "id": 3,
    "name": "山田次郎",
    "email": "yamada@example.com",
    "status": "active",
    "created_at": "2026-01-21 10:00:55",
    "updated_at": "2026-01-21 10:00:57"
  },
  "old": {
    "status": "pending",
    "updated_at": "2026-01-21 10:00:55"
  }
}
```

`old` フィールドに変更前の値（差分のみ）が含まれます。

### DELETE

```json
{
  "database": "testdb",
  "table": "users",
  "type": "delete",
  "ts": 1769010061,
  "xid": 551,
  "commit": true,
  "data": {
    "id": 3,
    "name": "山田次郎",
    "email": "yamada@example.com",
    "status": "active",
    "created_at": "2026-01-21 10:00:55",
    "updated_at": "2026-01-21 10:00:57"
  }
}
```

## ファイル構成

```
.
├── docker-compose.yml      # MySQL + Maxwell（profilesでValkey追加可能）
├── mysql/
│   ├── init.sql            # 初期化SQL（権限・テーブル作成）
│   └── charset.cnf         # MySQL文字コード設定（UTF-8）
├── scripts/
│   ├── test-changes.sh     # データ変更テスト
│   └── check-replica-status.sh  # レプリカ認識確認
└── README.md
```

## 設定のカスタマイズ

### 出力先の変更

`docker-compose.yml` の `command` 内の引数を変更することで出力先を切り替えられます。

| Producer | 設定例 |
|----------|--------|
| stdout | `--producer=stdout` |
| Redis/Valkey | `--producer=redis --redis_host=valkey --redis_type=lpush --redis_key=maxwell` |
| Kafka | `--producer=kafka --kafka.bootstrap.servers=kafka:9092` |
| Kinesis | `--producer=kinesis --kinesis_stream=your-stream` |

Redis/Valkeyの `redis_type` は `lpush`（リスト）または `pubsub`（Pub/Sub）を指定できます。

### フィルタリング

特定のデータベース・テーブルのみをキャプチャする場合は、`command` に以下を追加します：

```
--filter='exclude: *.*, include: testdb.users'
```

## クリーンアップ

```bash
docker compose down -v
```

## 参考リンク

- [Maxwell's Daemon - GitHub](https://github.com/zendesk/maxwell)
- [Maxwell Documentation](https://maxwells-daemon.io/)

## License

MIT
