clear
exit
clear
hostnamectl set-hostname ceph1
cat <<'EOF' >> /etc/hosts
192.168.0.176 ceph1
192.168.0.207 ceph2
192.168.0.47  ceph3
EOF

clear
sudo -i
cat /etc/hosts
clear
hostnamectl set-hostname ceph1
clear
apt update -y
clear
sudo -i
clear
sudo apt update -y
clear
sudo apt install -y curl lvm2 podman chrony
timedatectl set-ntp true || true
sudo i
sudo -i
clear
sudo -i
clear
cephadm shell
clear
sudo -i
clear
sudo -i
clear
sudo -i
clear
ls -R ~/ceph1
ls -l ~/ceph1
