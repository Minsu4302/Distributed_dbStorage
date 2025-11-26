#!/usr/bin/env bash
# 02_setup_master.sh
# Master 노드에서만 실행
# - Master용 replication 설정
# - repl@'%' 계정 생성
# - SHOW MASTER STATUS 안내

set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
  echo "이 스크립트는 root 권한으로 실행해야 합니다. (sudo bash ...)"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="${SCRIPT_DIR}/common"
# shellcheck source=/dev/null
source "${COMMON_DIR}/mysql_env.sh"

echo "[1/4] Master 복제 설정 파일 생성 (/etc/mysql/mysql.conf.d/99-replication.cnf)..."

cat >/etc/mysql/mysql.conf.d/99-replication.cnf <<EOF
[mysqld]
server-id = 1
log_bin = /var/log/mysql/mysql-bin.log
binlog_format = ROW
bind-address = 0.0.0.0
EOF

mkdir -p /var/log/mysql
chown mysql:mysql /var/log/mysql

echo "[2/4] MySQL 재시작..."
systemctl restart mysql

echo "[3/4] 복제 계정 생성/갱신..."

mysql <<EOF
CREATE USER IF NOT EXISTS '${MYSQL_REPL_USER}'@'%' IDENTIFIED WITH ${MYSQL_REPL_PLUGIN} BY '${MYSQL_REPL_PASSWORD}';
GRANT REPLICATION SLAVE ON *.* TO '${MYSQL_REPL_USER}'@'%';
FLUSH PRIVILEGES;
EOF

echo "[4/4] 현재 Master binlog 위치 확인 (Slave 설정 시 필요)..."
mysql -e "SHOW MASTER STATUS\G" || true

echo
echo "=== 02_setup_master.sh 완료 ==="
echo "위 출력된 File / Position 값을 메모해 두세요."
echo "Slave 노드에서 03_setup_slave.sh 실행 시 인자로 사용합니다."
