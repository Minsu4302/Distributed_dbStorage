#!/bin/bash
# 04_create_osds.sh
# ceph1에서 root로 실행

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

echo "[*] 각 노드의 /dev/vdb 를 OSD로 등록합니다."
echo "    이미 사용 중인 디스크가 아니어야 합니다 (데이터 삭제됨)."

cephadm shell -- ceph orch daemon add osd ceph1:/dev/vdb
cephadm shell -- ceph orch daemon add osd ceph2:/dev/vdb
cephadm shell -- ceph orch daemon add osd ceph3:/dev/vdb

echo "[*] OSD 상태 확인 (몇 초 후):"
cephadm shell -- ceph -s
cephadm shell -- ceph osd tree
