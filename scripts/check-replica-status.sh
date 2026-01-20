#!/bin/bash
# ===========================================
# MySQL から Maxwell のレプリカ認識を確認
# ===========================================

set -e

MYSQL_CMD="docker exec -i maxwell-mysql mysql -uroot -prootpass"

echo "=== MySQL レプリカ認識確認 ==="
echo ""

echo "1. SHOW PROCESSLIST (接続中のプロセス)"
echo "   ※ maxwell ユーザーが 'Binlog Dump' コマンドで接続していれば正常"
echo "---"
$MYSQL_CMD <<EOF
SHOW PROCESSLIST;
EOF
echo ""

echo "2. Maxwell ポジション確認"
echo "   ※ Maxwellが読み取り位置を記録しているテーブル"
echo "---"
$MYSQL_CMD <<EOF
SELECT * FROM maxwell.positions\G
EOF
echo ""

echo "3. SHOW BINARY LOG STATUS (Binlog状態)"
echo "---"
$MYSQL_CMD <<EOF
SHOW BINARY LOG STATUS;
EOF
echo ""

echo "4. SHOW BINARY LOGS (Binlog一覧)"
echo "---"
$MYSQL_CMD <<EOF
SHOW BINARY LOGS;
EOF
echo ""

echo "=== 確認完了 ==="
