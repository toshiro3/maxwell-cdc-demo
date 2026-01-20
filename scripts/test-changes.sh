#!/bin/bash
# ===========================================
# Maxwell CDC データ変更テストスクリプト
# ===========================================

set -e

MYSQL_CMD="docker exec -i maxwell-mysql mysql -uroot -prootpass testdb"

echo "=== Maxwell CDC テスト ==="
echo ""
echo "※ 別ターミナルで 'docker compose logs -f maxwell-stdout' を実行してJSON出力を確認してください"
echo ""
read -p "準備ができたらEnterを押してください..."
echo ""

echo "1. INSERT テスト"
$MYSQL_CMD <<EOF
INSERT INTO users (name, email, status) VALUES ('山田次郎', 'yamada@example.com', 'pending');
EOF
echo "   -> users テーブルに新規レコードを追加しました"
sleep 2

echo ""
echo "2. UPDATE テスト"
$MYSQL_CMD <<EOF
UPDATE users SET status = 'active' WHERE email = 'yamada@example.com';
EOF
echo "   -> status を 'pending' から 'active' に変更しました"
sleep 2

echo ""
echo "3. INSERT テスト (orders)"
$MYSQL_CMD <<EOF
INSERT INTO orders (user_id, product_name, quantity, price) VALUES (1, 'プレミアムプラン', 1, 9800.00);
EOF
echo "   -> orders テーブルに新規注文を追加しました"
sleep 2

echo ""
echo "4. DELETE テスト"
$MYSQL_CMD <<EOF
DELETE FROM users WHERE email = 'yamada@example.com';
EOF
echo "   -> users テーブルからレコードを削除しました"
sleep 2

echo ""
echo "=== テスト完了 ==="
echo ""
echo "Maxwellのログで以下のJSON出力を確認してください："
echo "  - type: insert (2件)"
echo "  - type: update (1件)"
echo "  - type: delete (1件)"
echo ""
echo "Valkeyプロファイルで起動している場合は以下で確認できます："
echo "  docker exec maxwell-valkey-server valkey-cli LRANGE maxwell 0 -1"
