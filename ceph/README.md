# Ceph Distributed Storage Cluster Setup

## 개요

이 디렉토리는 Ceph 분산 스토리지 클러스터를 구축하기 위한 스크립트와 설정 파일들을 포함합니다.

## 디렉토리 구조

```
ceph/
├── ceph1/              # Ceph1 노드의 전체 파일 (SSH에서의 루트 디렉토리)
│   └── ceph1/          # Ceph 부트스트랩 데이터
├── ceph2/              # Ceph2 노드의 전체 파일 (SSH에서의 루트 디렉토리)
├── ceph3/              # Ceph3 노드의 전체 파일 (SSH에서의 루트 디렉토리)
└── scripts/            # 설정 및 배포 스크립트
    ├── 01_prepare_hosts.sh
    ├── 02_install_cephadm_and_bootstrap_ceph1.sh
    ├── 03_setup_cephadm_ssh_and_add_hosts.sh
    ├── 04_create_osds.sh
    ├── 05_setup_cephfs.sh
    ├── 06_setup_rbd.sh
    └── 07_failure_scenarios_demo.sh
```

## 사전 요구사항

- **OS**: Ubuntu 24.04 (noble)
- **Ceph 버전**: Reef (jammy repo 사용)
- **OSD 디스크**: 각 노드에 `/dev/vdb` (20GiB)
- **네트워크**: 내부 IP와 외부 IP 연결 필요

## 노드 정보

| 노드명 | 내부 IP | SSH 포트 |
|--------|---------|---------|
| ceph1  | 192.168.0.176 | 2201 |
| ceph2  | 192.168.0.207 | 2202 |
| ceph3  | 192.168.0.47  | 2203 |

## 설정 순서

### 전제 조건
모든 스크립트는 실행 가능하도록 설정해야 합니다:
```bash
chmod +x scripts/*.sh
```

### 1단계: 호스트 준비 (모든 노드에서)
```bash
# ceph1 노드에서:
sudo bash scripts/01_prepare_hosts.sh ceph1

# ceph2 노드에서:
sudo bash scripts/01_prepare_hosts.sh ceph2

# ceph3 노드에서:
sudo bash scripts/01_prepare_hosts.sh ceph3
```

**작업 내용:**
- 호스트명 설정
- `/etc/hosts` 파일에 노드 정보 추가

### 2단계: Cephadm 설치 및 부트스트랩 (ceph1에서만)
```bash
sudo bash scripts/02_install_cephadm_and_bootstrap_ceph1.sh
```

**작업 내용:**
- Cephadm 설치
- Ceph 클러스터 부트스트랩
- Ceph 대시보드 설정

### 3단계: SSH 설정 및 호스트 추가 (ceph1에서)
```bash
sudo bash scripts/03_setup_cephadm_ssh_and_add_hosts.sh
```

**작업 내용:**
- Cephadm SSH 키 설정
- ceph2, ceph3을 클러스터에 추가

### 4단계: OSD 생성 (ceph1에서)
```bash
sudo bash scripts/04_create_osds.sh
```

**작업 내용:**
- 모든 노드의 `/dev/vdb` 디스크를 OSD로 설정

### 5단계: CephFS 설정 (옵션)
```bash
sudo bash scripts/05_setup_cephfs.sh
```

**작업 내용:**
- 메타데이터 서버(MDS) 배포
- CephFS 파일시스템 생성

### 6단계: RBD 설정 (옵션)
```bash
sudo bash scripts/06_setup_rbd.sh
```

**작업 내용:**
- RBD 풀 생성
- 이미지 관리 설정

### 7단계: 장애 시나리오 데모 (선택적)
```bash
sudo bash scripts/07_failure_scenarios_demo.sh
```

**작업 내용:**
- OSD 다운
- 노드 장애
- 복구 프로세스 검증

## 자주 사용되는 명령어

```bash
# 클러스터 상태 확인
sudo ceph -s

# OSD 상태 확인
sudo ceph osd tree

# 모니터 상태 확인
sudo ceph mon stat

# CephFS 상태 확인
sudo ceph fs status

# 대시보드 접속
# URL: https://<ceph1-ip>:8443
# 기본 사용자명 및 암호는 부트스트랩 후 확인
```

## 주의사항

1. **Root 권한**: 모든 스크립트는 root 권한으로 실행해야 합니다
2. **순서**: 스크립트는 반드시 위의 순서대로 실행해야 합니다
3. **네트워크**: 세 노드 간 네트워크 연결이 정상이어야 합니다
4. **디스크**: `/dev/vdb`가 각 노드에 존재하고 비어있어야 합니다

## 트러블슈팅

### 호스트명 변경 후 연결 문제
```bash
# hosts 파일 확인
cat /etc/hosts

# 호스트명 확인
hostname
```

### OSD 생성 실패
```bash
# 디스크 상태 확인
lsblk

# 기존 파티션 확인
sudo ceph-deploy disk list <hostname>
```

### SSH 연결 문제
```bash
# SSH 키 상태 확인
sudo ceph cephadm get-ssh-config
```

## 추가 정보

- [Ceph 공식 문서](https://docs.ceph.com)
- [Cephadm 가이드](https://docs.ceph.com/en/reef/cephadm)
