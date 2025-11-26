#!/bin/bash
# 03_setup_cephadm_ssh_and_add_hosts.sh
# ceph1에서 root로 실행

set -e

if [ "$EUID" -ne 0 ]; then
  echo "이 스크립트는 root로 실행해야 합니다." >&2
  exit 1
fi

echo "[*] cephadm 클러스터 SSH 공개키 추출 -> /root/ceph.pub"
cephadm shell -- ceph cephadm get-pub-key > /root/ceph.pub

echo "[*] (1/3) ceph1 root authorized_keys 에 추가"
mkdir -p /root/.ssh
cat /root/ceph.pub >> /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys

echo "[*] (2/3) ceph2/ceph3 로 ceph.pub 복사 (ubuntu 계정 사용)"
scp /root/ceph.pub ubuntu@ceph2:/tmp/ceph.pub
scp /root/ceph.pub ubuntu@ceph3:/tmp/ceph.pub

echo "[*] 이제 ceph2/ceph3에서 root authorized_keys 에 ceph.pub 를 추가해야 합니다."
echo "    (각 노드에서 다음 명령 실행 - 수동)"
cat <<'EOF_MANUAL'

# === ceph2 ===
ssh -p 2202 ubuntu@<PublicIP>   # 예: 10.0.1.104
sudo -i
mkdir -p /root/.ssh
cat /tmp/ceph.pub >> /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys
systemctl restart ssh
exit
exit

# === ceph3 ===
ssh -p 2203 ubuntu@<PublicIP>
sudo -i
mkdir -p /root/.ssh
cat /tmp/ceph.pub >> /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys
systemctl restart ssh
exit
exit

EOF_MANUAL

echo
read -p "[!] 위 수동 단계(ceph2/3 authorized_keys 추가, ssh 재시작)를 완료했으면 Enter를 누르세요."

echo "[*] cephadm용 SSH 설정/키 추출 (디버깅 및 검증용)"
cephadm shell -- ceph cephadm get-ssh-config > /root/cephadm-ssh-config
cephadm shell -- ceph config-key get mgr/cephadm/ssh_identity_key > /root/cephadm-ssh-key
chmod 600 /root/cephadm-ssh-key

echo "[*] ssh -F /root/cephadm-ssh-config -i /root/cephadm-ssh-key 로 root@ceph[1-3] 접속 테스트"
ssh -F /root/cephadm-ssh-config -i /root/cephadm-ssh-key root@ceph1 hostname
ssh -F /root/cephadm-ssh-config -i /root/cephadm-ssh-key root@ceph2 hostname
ssh -F /root/cephadm-ssh-config -i /root/cephadm-ssh-key root@ceph3 hostname

echo "[*] ceph2, ceph3 를 클러스터 호스트로 추가"
cephadm shell -- ceph orch host add ceph2 192.168.0.207
cephadm shell -- ceph orch host add ceph3 192.168.0.47

echo "[*] 호스트 목록 확인:"
cephadm shell -- ceph orch host ls
