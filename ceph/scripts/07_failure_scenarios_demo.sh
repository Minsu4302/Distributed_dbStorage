#!/bin/bash
# 07_failure_scenarios_demo.sh
# ceph1에서 root로 실행
# 실제 VM shutdown 은 수동으로 하고, 이 스크립트는 상태 확인/데모용 명령 모음입니다.

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

echo "===== [1] 장애 전 클러스터 상태 캡처 ====="
cephadm shell -- ceph -s
cephadm shell -- ceph osd tree
cephadm shell -- ceph fs status cephfs

echo
echo "===== [2] 노드(ceph2) 장애 시나리오 안내 ====="
cat <<'EOF_NODE'
(1) 별도 터미널에서 ceph2 VM 종료:
    ssh -p 2202 ubuntu@<PublicIP>
    sudo -i
    shutdown -h now

(2) 여기서 상태 확인:
EOF_NODE

read -p "ceph2를 shutdown 했다면 Enter를 누르세요."

cephadm shell -- ceph -s
cephadm shell -- ceph health detail
cephadm shell -- ceph osd tree

echo
echo "[*] 장애 중 RBD / CephFS IO 테스트 예시:"
cat <<'EOF_IO'
# RBD
cd /mnt/rbdtest
echo "write during ceph2 down" >> rbd.txt
dd if=/dev/zero of=bigfile_rbd_while_down.bin bs=1M count=20

# CephFS
cd /mnt/cephfs
echo "write during ceph2 down" > during_ceph2_down.txt
EOF_IO

echo
echo "===== [3] ceph2 재기동 후 복구 상태 확인 ====="
cat <<'EOF_REC'
CloudStack 콘솔 또는 ssh 로 ceph2 VM 을 다시 Start 하세요.
부팅 후 몇십 초 기다렸다가, 여기서 Enter:
EOF_REC

read -p "ceph2를 다시 기동했다면 Enter를 누르세요."

cephadm shell -- ceph -s
cephadm shell -- ceph health detail
cephadm shell -- ceph osd tree

echo
echo "===== [4] MDS Failover 시나리오 (active MDS stop) ====="
cephadm shell -- ceph fs status cephfs
echo
echo "[*] 현재 active/standby MDS 확인 후, active MDS 이름을 복사해서 아래 명령에 대입:"
cat <<'EOF_MDS'
# 예시: active MDS 가 mds.cephfs.ceph3.darnam 이라면:
cephadm shell -- ceph orch daemon stop mds.cephfs.ceph3.darnam

# 이후 상태 확인:
cephadm shell -- ceph fs status cephfs
cephadm shell -- ceph orch ps --daemon-type mds

# CephFS IO 테스트:
cd /mnt/cephfs
echo "write during MDS failover" > mds_failover.txt
EOF_MDS

echo
echo "[*] 장애 실습 스크립트 안내 종료. 각 단계 출력/스크린샷을 보고서에 정리하면 됩니다."
