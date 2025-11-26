#!/bin/bash
# 05_setup_cephfs.sh
# ceph1에서 root로 실행

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

echo "[*] CephFS cephfs 생성 (data/meta pool 자동 생성)"
cephadm shell -- ceph fs volume create cephfs || echo "이미 존재할 수 있습니다."

echo "[*] CephFS 상태 확인:"
cephadm shell -- ceph fs status cephfs

echo "[*] /mnt/cephfs 마운트 포인트 생성"
mkdir -p /mnt/cephfs

echo "[*] admin 계정으로 CephFS 마운트 (keyring: /etc/ceph/ceph.client.admin.keyring 사용)"
mount -t ceph 192.168.0.176,192.168.0.207,192.168.0.47:/ /mnt/cephfs \
  -o name=admin

echo "[*] 마운트 확인:"
df -h | grep ceph || echo "경고: df -h 에 cephfs가 표시되지 않으면 마운트 상태를 점검하세요."

echo "[*] CephFS IO 테스트 파일 생성"
echo "hello from cephfs" > /mnt/cephfs/hello_cephfs.txt
ls -al /mnt/cephfs

echo "[*] CephFS 설정 완료."
