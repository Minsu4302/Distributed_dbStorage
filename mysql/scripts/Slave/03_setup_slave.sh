#!/usr/bin/env bash
# 03_setup_slave.sh
#
# Slave1 / Slave2에서 공통 사용
# 사용법:
#   sudo bash 03_setup_slave.sh <SERVER_ID> <MASTER_IP> <MASTER_LOG_FILE> <MASTER_LOG_POS>
#
# 예:
#   sudo bash 03_setup_slave.sh 2 192.168.0.10 mysql-bin.000001 157

set -euo pipefail

if [[ "$#" -ne 4 ]]; then
  echo "사용법: sudo bash $0 <SERVER_ID> <MASTER_IP> <MASTER_LOG_FILE> <MASTER_LOG_POS>"
  exit 1
fi

SERVER_ID="$1"
MASTER_IP="$2"
MASTER_LOG_FILE="$3"
MASTER_LOG_POS="$4"

if [[ "$EUID" -ne 0 ]]; then
  echo "이 스크립트는 root 권한으로 실행해야 합니다. (sudo bash ...)"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON_DIR="${SCRIPT_DIR}/common"
# shellcheck source=/dev/null
source "${COMMON_DIR}/mysql_env.sh"

echo "[1/5] Slave(server-id=${SERVER_ID})용 replication 설정 파일 생성 (/etc/mysql/mysql.conf.d/99-replication.cnf)..."

cat >/etc/mysql/mysql.conf.d/99-replication.cnf <<EOF
[mysqld]
server-id = ${SERVER_ID}
relay-log = /var/log/mysql/mysql-relay-bin.log
read_only = ON
super_read_only = ON
bind-address = 0.0.0.0
EOF

mkdir -p /var/log/mysql
chown mysql:mysql /var/log/mysql

echo "[2/5] MySQL 재시작..."
systemctl restart mysql

echo "[3/5] 기존 복제 정보 초기화..."
mysql <<EOF
STOP SLAVE;
RESET SLAVE ALL;
EOF

echo "[4/5] Master(${MASTER_IP}) 기준으로 복제 설정..."
mysql <<EOF
CHANGE MASTER TO
  MASTER_HOST='${MASTER_IP}',
  MASTER_USER='${MYSQL_REPL_USER}',
  MASTER_PASSWORD='${MYSQL_REPL_PASSWORD}',
  MASTER_PORT=${MYSQL_PORT},
  MASTER_LOG_FILE='${MASTER_LOG_FILE}',
  MASTER_LOG_POS=${MASTER_LOG_POS};

START SLAVE;
EOF

echo "[5/5] Slave 상태 요약 출력..."
mysql -e "SHOW SLAVE STATUS\G" | egrep 'Master_Host|Slave_IO_Running|Slave_SQL_Running|Last_IO_Error|Last_SQL_Error' || true

echo
echo "=== 03_setup_slave.sh (server-id=${SERVER_ID}) 완료 ==="
