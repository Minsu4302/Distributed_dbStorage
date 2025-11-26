#!/usr/bin/env bash
# 04_create_test_db.sh
# Master 노드에서 테스트 데이터베이스/테이블 생성 + 샘플 데이터 insert

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="${SCRIPT_DIR}/common"
# shellcheck source=/dev/null
source "${COMMON_DIR}/mysql_env.sh"

echo "[1/2] 테스트 DB/테이블 생성..."
mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_TEST_DB};
USE ${MYSQL_TEST_DB};

CREATE TABLE IF NOT EXISTS ${MYSQL_TEST_TABLE} (
  id INT AUTO_INCREMENT PRIMARY KEY,
  msg VARCHAR(100)
);
EOF

echo "[2/2] 샘플 데이터 insert..."
mysql <<EOF
USE ${MYSQL_TEST_DB};

INSERT INTO ${MYSQL_TEST_TABLE} (msg)
VALUES
  ('from master row 1'),
  ('from master row 2'),
  ('from master row 3');
EOF

echo
echo "=== 04_create_test_db.sh 완료 ==="
echo "Slave 노드에서 05_check_replication.sh 로 데이터가 복제되었는지 확인하세요."
