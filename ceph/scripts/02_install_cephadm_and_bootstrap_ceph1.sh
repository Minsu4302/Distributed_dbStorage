#!/bin/bash
# 02_install_cephadm_and_bootstrap_ceph1.sh
# ceph1에서만 root로 실행

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

MON_IP="192.168.0.176"
DASH_USER="admin"
DASH_PASS="Ceph@1234"

echo "[*] Ceph APT keyring 설정 (/etc/apt/keyrings/ceph.gpg)"
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.ceph.com/keys/release.asc \
  | gpg --dearmor -o /etc/apt/keyrings/ceph.gpg

echo "[*] Ceph Reef (jammy) 저장소 등록 (Ubuntu 24.04 + jammy repo)"
cat <<EOF > /etc/apt/sources.list.d/ceph.list
deb [signed-by=/etc/apt/keyrings/ceph.gpg] https://download.ceph.com/debian-reef jammy main
EOF

apt update -y
apt install -y cephadm ceph-common

echo "[*] cephadm bootstrap 실행 (MON IP: ${MON_IP})"
cephadm bootstrap \
  --mon-ip "${MON_IP}" \
  --initial-dashboard-user "${DASH_USER}" \
  --initial-dashboard-password "${DASH_PASS}"

echo
echo "[*] bootstrap 후 클러스터 상태 확인 명령:"
echo "    cephadm shell -- ceph -s"
echo
echo "[*] Ceph Dashboard:"
echo "    URL: https://<PublicIP>:8443  (예: https://10.0.1.104:8443)"
echo "    ID : ${DASH_USER}"
echo "    PW : ${DASH_PASS}"
