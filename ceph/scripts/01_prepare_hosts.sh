#!/bin/bash
# 01_prepare_hosts.sh
# 사용법(각 노드에서 root로):
#   ceph1: ./01_prepare_hosts.sh ceph1
#   ceph2: ./01_prepare_hosts.sh ceph2
#   ceph3: ./01_prepare_hosts.sh ceph3

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

NODE_NAME="$1"
if [ -z "$NODE_NAME" ]; then
  echo "Usage: $0 <ceph1|ceph2|ceph3>" >&2
  exit 1
fi

echo "[*] hostname 을 ${NODE_NAME} 로 설정합니다."
hostnamectl set-hostname "$NODE_NAME"

echo "[*] /etc/hosts 에 Ceph 노드 정보를 추가합니다."
if ! grep -q "192.168.0.176 ceph1" /etc/hosts; then
cat <<EOF >> /etc/hosts
192.168.0.176 ceph1
192.168.0.207 ceph2
192.168.0.47  ceph3
EOF
fi

echo "[*] 패키지 업데이트 및 기본 패키지 설치 (curl, lvm2, podman, chrony)"
apt update -y
apt install -y curl lvm2 podman chrony openssh-server

echo "[*] 시간 동기화 활성화"
timedatectl set-ntp true || true

echo "[*] ufw 비활성화 (있으면)"
if command -v ufw >/dev/null 2>&1; then
  ufw disable || true
fi

echo "[*] /dev/vdb 디스크 상태 확인:"
lsblk | grep -E 'vdb|NAME'

echo "[*] 01_prepare_hosts.sh 완료: $(hostname)"
