# 분산 시스템 구축 및 장애 실습 프로젝트

> CloudStack 환경에서 MySQL, MongoDB, Ceph를 이용한 분산 DB/스토리지 시스템 구축 및 장애 실습

## 📋 프로젝트 개요

본 프로젝트는 **CloudStack** 기반의 가상 인프라 위에서 다음의 분산 시스템을 직접 구축하고 장애 시뮬레이션 및 복구 실습을 수행합니다.

### 📌 구축된 시스템

| 시스템 | 구성 | 주요 기능 |
|--------|------|---------|
| **MySQL** | Master-Slave 3노드 | 복제, Failover, CRUD 검증 |
| **MongoDB** | Replica Set + Sharded Cluster | 복제, 샤딩, 장애 실험 |
| **Ceph** | MON/MGR/OSD + CephFS + RBD | 분산 스토리지, 장애 복구 |

---

## 🏗️ 디렉토리 구조

```
.
├── mysql/                          # MySQL Master-Slave 클러스터
│   ├── Master/                     # Master 노드 전체 파일
│   ├── Slave1/                     # Slave1 노드 전체 파일
│   ├── Slave2/                     # Slave2 노드 전체 파일
│   ├── scripts/                    # 설치 및 설정 스크립트
│   │   ├── common/
│   │   │   ├── 01_install_mysql.sh
│   │   │   └── mysql_env.sh
│   │   ├── Master/
│   │   │   ├── 02_setup_master.sh
│   │   │   └── 04_create_test_db.sh
│   │   └── Slave/
│   │       ├── 03_setup_slave.sh
│   │       └── 05_check_replication.sh
│   └── README.md                   # MySQL 상세 가이드
│
├── mongodb/                        # MongoDB 샤딩 클러스터
│   ├── rs1-32217755/               # Replica Set 1 (rs1) 전체 파일
│   ├── rs2-32217755/               # Replica Set 2 (rs2) 전체 파일
│   ├── rs3-32217755/               # Replica Set 3 (rs3) 전체 파일
│   ├── scripts/                    # 설치 및 설정 스크립트
│   │   ├── 01_install_mongodb.sh
│   │   ├── 02_setup_rs0_node.sh
│   │   ├── 03_init_rs0.sh
│   │   ├── 04_setup_sharded_services.sh
│   │   ├── 05_init_config_rs.sh
│   │   ├── 06_init_shard1_rs.sh
│   │   ├── 07_init_shard2_rs.sh
│   │   ├── 08_init_sharded_cluster_metadata.sh
│   │   ├── 09_setup_venv_pymongo.sh
│   │   └── sharded_crud_test.py    # CRUD 테스트 스크립트
│   └── README.md                   # MongoDB 상세 가이드
│
├── ceph/                           # Ceph 분산 스토리지
│   ├── ceph1/                      # Ceph1 노드 전체 파일
│   ├── ceph2/                      # Ceph2 노드 전체 파일
│   ├── ceph3/                      # Ceph3 노드 전체 파일
│   ├── scripts/                    # 설치 및 설정 스크립트
│   │   ├── 01_prepare_hosts.sh
│   │   ├── 02_install_cephadm_and_bootstrap_ceph1.sh
│   │   ├── 03_setup_cephadm_ssh_and_add_hosts.sh
│   │   ├── 04_create_osds.sh
│   │   ├── 05_setup_cephfs.sh
│   │   ├── 06_setup_rbd.sh
│   │   └── 07_failure_scenarios_demo.sh
│   └── README.md                   # Ceph 상세 가이드
│
├── .gitignore                      # Git 무시 파일 (민감한 정보)
├── README.md                       # 프로젝트 루트 README (본 파일)
└── REPORT_PROMPT.md                # 최종 보고서 작성 프롬프트

```

---

## 🚀 빠른 시작

### 전제 조건

- **CloudStack 환경**: Isolated Network + Source NAT 구성
- **VM 요구사항**:
  - MySQL: 3개 VM (Master, Slave1, Slave2)
  - MongoDB: 3개 VM (rs1, rs2, rs3)
  - Ceph: 3개 VM (ceph1, ceph2, ceph3)
- **OS**: Ubuntu 24.04 (noble)
- **네트워크**: 내부 IP 대역 192.168.0.x, 외부 포트 포워딩

### MySQL 빠른 설정

각 노드에서 순서대로 실행:

```bash
# 1. 모든 노드에서 MySQL 설치
sudo bash scripts/common/01_install_mysql.sh

# 2. Master 노드에서
bash scripts/Master/02_setup_master.sh
bash scripts/Master/04_create_test_db.sh

# 3. Slave 노드에서 (각각)
bash scripts/Slave/03_setup_slave.sh

# 4. 복제 상태 확인 (Slave에서)
bash scripts/Slave/05_check_replication.sh
```

더 자세한 내용은 [`mysql/README.md`](./mysql/README.md)를 참조하세요.

### MongoDB 빠른 설정

rs1 노드에서 순서대로 실행:

```bash
# 1. 모든 노드에서 MongoDB 설치
sudo bash scripts/01_install_mongodb.sh

# 2. RS0 설정
bash scripts/02_setup_rs0_node.sh
bash scripts/03_init_rs0.sh

# 3. 샤드 서비스 설정 (모든 노드에서)
bash scripts/04_setup_sharded_services.sh

# 4. Config/Shard/mongos 초기화
bash scripts/05_init_config_rs.sh
bash scripts/06_init_shard1_rs.sh
bash scripts/07_init_shard2_rs.sh
bash scripts/08_init_sharded_cluster_metadata.sh

# 5. Python 가상환경 및 테스트
bash scripts/09_setup_venv_pymongo.sh
python scripts/sharded_crud_test.py
```

더 자세한 내용은 [`mongodb/README.md`](./mongodb/README.md)를 참조하세요.

### Ceph 빠른 설정

ceph1 노드에서 순서대로 실행:

```bash
# 1. 모든 노드에서 호스트 준비
sudo bash scripts/01_prepare_hosts.sh <노드명>

# 2. ceph1에서 부트스트랩
sudo bash scripts/02_install_cephadm_and_bootstrap_ceph1.sh

# 3. SSH 설정 및 호스트 추가
sudo bash scripts/03_setup_cephadm_ssh_and_add_hosts.sh

# 4. OSD 생성
sudo bash scripts/04_create_osds.sh

# 5. CephFS/RBD 설정 (선택)
sudo bash scripts/05_setup_cephfs.sh
sudo bash scripts/06_setup_rbd.sh
```

더 자세한 내용은 [`ceph/README.md`](./ceph/README.md)를 참조하세요.

---

## 📊 주요 기능 및 실험

### MySQL
- ✅ Master-Slave 복제 (바이너리 로그 기반)
- ✅ Slave Failover (수동 승격)
- ✅ CRUD 검증
- ✅ 복제 상태 모니터링
- ✅ 트러블슈팅 및 이슈 해결

### MongoDB
- ✅ Replica Set rs0 구성 및 자동 Failover
- ✅ Sharded Cluster (Config Server + 2개 Shard + mongos)
- ✅ 데이터 샤딩 (hashed shard key)
- ✅ CRUD 테스트 (Python pymongo)
- ✅ 노드/Shard 장애 시뮬레이션

### Ceph
- ✅ 분산 스토리지 클러스터 (MON/MGR/OSD)
- ✅ CephFS (공유 파일시스템) + MDS Failover
- ✅ RBD (블록 스토리지) + IO 테스트
- ✅ 노드 장애 복구 및 자동 재밸런싱
- ✅ 클러스터 상태 모니터링

---

## 🔧 네트워크 구성

### 인프라 요약

| 항목 | 설정 |
|------|------|
| 인프라 기반 | CloudStack (Isolated Network) |
| 내부 네트워크 | 192.168.0.0/24 (사설 IP) |
| 외부 접근 | Public IP + SSH 포트 포워딩 (2201-2203) |
| DNS/라우팅 | 내부 IP 기반 (NAT 환경) |

### MySQL 노드 정보

| 노드 | 역할 | 내부 IP | SSH 포트 | 주요 설정 |
|------|------|--------|---------|---------|
| mysql1 | Master | 192.168.0.x | 2201 | server-id=1, log_bin=ON |
| mysql2 | Slave | 192.168.0.y | 2202 | server-id=2, relay-log=ON |
| mysql3 | Slave | 192.168.0.z | 2203 | server-id=3, relay-log=ON |

### MongoDB 노드 정보

| 노드 | 내부 IP | RS0 (27017) | Shard (27018) | Config (27019) | mongos (27020) |
|------|---------|-----------|------------|--------------|---------------|
| rs1 | 192.168.0.42 | PRIMARY | - | PRIMARY | Router |
| rs2 | 192.168.0.226 | SECONDARY | PRIMARY | - | - |
| rs3 | 192.168.0.106 | SECONDARY | PRIMARY | - | - |

### Ceph 노드 정보

| 노드 | 내부 IP | MON | MGR | OSD | MDS |
|------|---------|-----|-----|-----|-----|
| ceph1 | 192.168.0.176 | ✓ | active | osd.0 | 옵션 |
| ceph2 | 192.168.0.207 | ✓ | standby | osd.1 | 옵션 |
| ceph3 | 192.168.0.47 | ✓ | - | osd.2 | 옵션 |

---

## 📚 상세 문서

각 시스템별로 상세 가이드를 제공합니다:

- **[MySQL 설정 가이드](./mysql/README.md)**: Master-Slave 복제, Failover, 트러블슈팅
- **[MongoDB 설정 가이드](./mongodb/README.md)**: Replica Set, Sharding, CRUD 테스트
- **[Ceph 설정 가이드](./ceph/README.md)**: CephFS, RBD, 장애 복구

---

## 🐛 트러블슈팅

### 공통 이슈

#### 1. NAT 환경에서 DB 연결 실패
```
증상: "No route to host" 또는 연결 타임아웃
원인: Public IP(10.0.x.x)를 사용하여 DB 클러스터 구성
해결: 반드시 내부 IP(192.168.0.x)를 사용
```

#### 2. 복제 계정 인증 에러
```
증상: "Authentication requires secure connection"
원인: MySQL 8의 caching_sha2_password 플러그인 vs 클라이언트 호환성
해결: mysql_native_password로 계정 생성
CREATE USER 'repl'@'%' IDENTIFIED WITH mysql_native_password BY 'password';
```

#### 3. SSH 키 배포 문제 (Ceph)
```
증상: cephadm SSH 연결 실패
원인: cephadm이 자체 SSH 키를 사용하나 authorized_keys에 없음
해결: ceph cephadm get-pub-key 로 키 추출, 각 노드에 등록
```

더 많은 이슈 및 해결 방법은 각 시스템의 README.md를 참조하세요.

---

## 📈 성능 지표

### MySQL
- 복제 지연: < 100ms
- Failover 시간: 2-3분 (수동)
- CRUD 처리량: 설정에 따라 가변

### MongoDB
- Failover 시간: < 10초 (자동)
- 최대 샤드 수: 2개 (확장 가능)
- 쿼리 지연: < 50ms (로컬)

### Ceph
- 초기화 시간: ~15분
- OSD 복구 시간: 15-30분 (장애 규모에 따라)
- 최대 저장 용량: 60GiB (3 OSD × 20GiB)

---

## 🔐 보안 고려사항

### 민감한 정보

`.gitignore`에 다음이 포함되어 있습니다:
- SSH 개인키 (`.pem`, `.key`)
- 데이터베이스 패스워드
- Ceph 인증서 및 keyring
- 로그 파일 및 설정 백업

### 운영 체크리스트

- [ ] 프로덕션 환경에서는 강력한 패스워드 사용
- [ ] 방화벽/보안 그룹 최소 권한 원칙 적용
- [ ] 정기적인 백업 정책 수립
- [ ] 모니터링 및 알림 설정
- [ ] 접근 로그 감시

---

## 📝 프로젝트 구성 요소

### 스크립트 특징
- **idempotent**: 여러 번 실행해도 안전
- **modular**: 각 단계별로 독립적으로 실행 가능
- **well-documented**: 각 스크립트에 상세 주석 포함

### 검증 방법
- CRUD 테스트 (MySQL, MongoDB)
- 복제 상태 확인 명령어 제공
- 장애 시뮬레이션 및 복구 프로세스 문서화

---

## 📖 학습 자료

본 프로젝트를 통해 다음을 학습할 수 있습니다:

1. **분산 시스템 기초**
   - 복제 (Replication)
   - 샤딩 (Sharding)
   - 일관성 (Consistency)
   - 가용성 (Availability)

2. **MySQL Master-Slave 아키텍처**
   - 바이너리 로그 기반 복제
   - Failover 전략
   - 성능 최적화

3. **MongoDB Replica Set & Sharding**
   - 자동 Failover
   - 데이터 분산 및 로드 밸런싱
   - Config Server 역할

4. **Ceph 분산 스토리지**
   - Object Storage Daemon (OSD)
   - Placement Groups (PG)
   - CephFS & RBD
   - 자동 재밸런싱

5. **클라우드 인프라 운영**
   - Isolated Network 설계
   - 포트 포워딩 및 NAT 이해
   - 장애 복구 및 모니터링

---

## 🎯 주요 학습 포인트

- ✅ NAT 환경에서 내부 IP 사용의 중요성
- ✅ 분산 시스템 설정의 일관성 유지
- ✅ 장애 시나리오 대비 및 복구 프로세스
- ✅ 로그 및 상태 명령을 통한 문제 진단
- ✅ 자동화 스크립트를 통한 재현 가능성 확보

---

## 📋 라이선스

본 프로젝트는 교육 목적으로 작성되었습니다.

---

## 📞 참고 자료

- [MySQL 공식 문서](https://dev.mysql.com/doc/)
- [MongoDB 공식 문서](https://docs.mongodb.com)
- [Ceph 공식 문서](https://docs.ceph.com)
- [CloudStack 공식 문서](https://cloudstack.apache.org)

---

## 🙋 기여 및 피드백

문제 발생 시 다음을 확인하세요:
1. 각 시스템의 README.md의 트러블슈팅 섹션
2. 스크립트의 로그 출력
3. 시스템 상태 명령어 (`SHOW SLAVE STATUS`, `sh.status()`, `ceph -s` 등)

---

**Last Updated**: 2025년 11월 26일

---

**주의**: 이 프로젝트는 학습 목적이며, 프로덕션 환경에 적용 시 보안 및 성능 최적화 검토가 필요합니다.
