#!/usr/bin/env bash
# 01_install_mysql.sh
# 모든 노드(Master, Slave1, Slave2)에서 실행
# MySQL 서버 설치 + 기본 준비

set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
  echo "이 스크립트는 root 권한으로 실행해야 합니다. (sudo bash ...)"
  exit 1
fi

echo "[1/3] 패키지 인덱스 갱신..."
apt-get update -y

echo "[2/3] mysql-server 설치..."
DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-server

echo "[3/3] MySQL 서비스 활성화 및 시작..."
systemctl enable mysql
systemctl restart mysql

echo
echo "=== 01_install_mysql.sh 완료 ==="
mysql --version || true
