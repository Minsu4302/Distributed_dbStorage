#!/usr/bin/env bash
# 05_check_replication.sh
# Slave 노드(각각)에서 복제 상태 & 데이터 복제 여부 확인

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="${SCRIPT_DIR}/common"
# shellcheck source=/dev/null
source "${COMMON_DIR}/mysql_env.sh"

echo "[1/3] Slave 상태 확인..."
mysql -e "SHOW SLAVE STATUS\G" | egrep 'Master_Host|Slave_IO_Running|Slave_SQL_Running|Last_IO_Error|Last_SQL_Error' || true

echo
echo "[2/3] DB 존재 여부 확인..."
mysql -e "SHOW DATABASES LIKE '${MYSQL_TEST_DB}';" || true

echo
echo "[3/3] 테스트 테이블 데이터 확인..."
mysql -e "SELECT * FROM ${MYSQL_TEST_DB}.${MYSQL_TEST_TABLE};" || true

echo
echo "=== 05_check_replication.sh 완료 ==="
echo "위 출력에서 Slave_IO_Running=Yes, Slave_SQL_Running=Yes 이고"
echo "${MYSQL_TEST_DB}.${MYSQL_TEST_TABLE} 의 데이터가 Master와 동일하면 복제 성공입니다."
