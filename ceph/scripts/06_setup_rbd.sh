#!/bin/bash
# 06_setup_rbd.sh
# ceph1에서 root로 실행

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

POOL="rbdpool"
IMAGE="testimg"
SIZE_MB=1024

echo "[*] RBD pool '${POOL}' 생성 (pg_num=32)"
cephadm shell -- ceph osd pool create "${POOL}" 32 32 || echo "이미 존재할 수 있습니다."
cephadm shell -- rbd pool init "${POOL}" || echo "이미 초기화 되었을 수 있습니다."

echo "[*] RBD image '${POOL}/${IMAGE}' (${SIZE_MB}MB) 생성"
cephadm shell -- rbd create "${POOL}/${IMAGE}" --size "${SIZE_MB}" || echo "이미 존재할 수 있습니다."

echo "[*] 호스트에서 RBD 이미지 map"
DEVICE=$(rbd map "${POOL}/${IMAGE}" --id admin --keyring /etc/ceph/ceph.client.admin.keyring)
echo "    mapped device: ${DEVICE}"

echo "[*] 디바이스 확인:"
lsblk | grep -E 'rbd|NAME'

echo "[*] ${DEVICE} 에 ext4 파일시스템 생성 (처음 한 번만 필요)"
mkfs.ext4 -F "${DEVICE}"

echo "[*] /mnt/rbdtest 마운트 포인트 생성 및 마운트"
mkdir -p /mnt/rbdtest
mount "${DEVICE}" /mnt/rbdtest

echo "[*] 마운트/IO 테스트"
df -h | grep rbd
cd /mnt/rbdtest
echo "hello from rbd" > rbd.txt
dd if=/dev/zero of=bigfile_rbd.bin bs=1M count=50
ls -al

echo "[*] RBD 설정/테스트 완료."
