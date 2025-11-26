# MongoDB Sharded Cluster Setup

## 개요

이 디렉토리는 MongoDB 샤딩 클러스터를 구축하기 위한 스크립트, 설정 파일 및 각 복제셋(Replica Set) 노드의 전체 데이터를 포함합니다.

## 디렉토리 구조

```
mongodb/
├── rs1-32217755/               # Replica Set 1 (rs1) 노드의 전체 파일
│   ├── mongodb/                # MongoDB 데이터 디렉토리
│   │   └── scripts/
│   │       └── sharded_crud_test.py
│   └── venv-mongo/             # Python 가상환경 (pymongo)
│       ├── bin/
│       ├── include/
│       └── lib/
├── rs2-32217755/               # Replica Set 2 (rs2) 노드의 전체 파일
├── rs3-32217755/               # Replica Set 3 (rs3) 노드의 전체 파일
└── scripts/                    # 설정 및 배포 스크립트
    ├── 01_install_mongodb.sh
    ├── 02_setup_rs0_node.sh
    ├── 03_init_rs0.sh
    ├── 04_setup_sharded_services.sh
    ├── 05_init_config_rs.sh
    ├── 06_init_shard1_rs.sh
    ├── 07_init_shard2_rs.sh
    ├── 08_init_sharded_cluster_metadata.sh
    ├── 09_setup_venv_pymongo.sh
    └── sharded_crud_test.py
```

## 노드 정보

### Replica Sets

| 노드명 | 내부 IP | 외부 IP | SSH 포트 |
|--------|---------|---------|---------|
| rs1-32217755 | 192.168.0.42 | 10.0.1.104 | 2201 |
| rs2-32217755 | 192.168.0.226 | 10.0.1.104 | 2202 |
| rs3-32217755 | 192.168.0.106 | 10.0.1.104 | 2203 |

### 서비스 포트

| 서비스 | 포트 | 설명 |
|--------|------|------|
| MongoDB mongod (각 노드) | 27017 | 개별 mongod 프로세스 |
| MongoDB mongos | 27020 | 샤딩 클러스터 진입점 (rs1에서 운영) |
| Config Replica Set | 27019 | 설정 서버 (rs0) |

### Python 가상환경

- **위치**: `~/venv-mongo` (각 노드)
- **주요 패키지**:
  - pymongo: 4.10.1
  - dnspython: 2.8.0

## 설정 순서

### 전제 조건

모든 스크립트는 실행 가능하도록 설정해야 합니다:
```bash
chmod +x scripts/*.sh
```

### 1단계: MongoDB 설치 (모든 노드)

```bash
# rs1에서:
sudo bash scripts/01_install_mongodb.sh

# rs2에서:
sudo bash scripts/01_install_mongodb.sh

# rs3에서:
sudo bash scripts/01_install_mongodb.sh
```

**작업 내용:**
- MongoDB 7.0 설치
- mongosh 설치
- 기본 mongod 서비스 비활성화

### 2단계: RS0(설정 복제셋) 노드 설정 (rs1에서)

```bash
bash scripts/02_setup_rs0_node.sh
```

**작업 내용:**
- RS0 설정 서버 디렉토리 생성
- mongod 설정 파일 생성
- mongod 프로세스 시작

### 3단계: RS0 초기화 (rs1에서)

```bash
bash scripts/03_init_rs0.sh
```

**작업 내용:**
- RS0 복제셋 초기화
- 복제 상태 확인

### 4단계: 샤드 서비스 설정 (모든 노드)

각 노드에서:
```bash
bash scripts/04_setup_sharded_services.sh
```

**작업 내용:**
- shard0, shard1 데이터 디렉토리 생성
- mongod 설정 파일 생성
- mongod 프로세스 시작

### 5단계: Config Replica Set 초기화 (rs1에서)

```bash
bash scripts/05_init_config_rs.sh
```

**작업 내용:**
- Config RS 초기화
- Shard 메타데이터 저장소 설정

### 6단계: Shard1 Replica Set 초기화 (rs1에서)

```bash
bash scripts/06_init_shard1_rs.sh
```

**작업 내용:**
- Shard1 복제셋 초기화

### 7단계: Shard2 Replica Set 초기화 (rs1에서)

```bash
bash scripts/07_init_shard2_rs.sh
```

**작업 내용:**
- Shard2 복제셋 초기화

### 8단계: 샤딩 클러스터 메타데이터 초기화 (rs1에서)

```bash
bash scripts/08_init_sharded_cluster_metadata.sh
```

**작업 내용:**
- mongos 시작
- Shard1, Shard2를 클러스터에 추가
- 데이터베이스 및 컬렉션 샤딩 설정

### 9단계: Python 가상환경 설정 (rs1에서)

```bash
bash scripts/09_setup_venv_pymongo.sh
```

**작업 내용:**
- Python 3.12 가상환경 생성
- pymongo 및 dnspython 설치

## 테스트

### 클러스터 상태 확인

```bash
# mongos에 연결
mongosh --host localhost:27020

# 클러스터 상태 확인
sh.status()

# Shard 정보 확인
sh.shards()

# 데이터베이스 목록
show databases
```

### CRUD 테스트 실행

```bash
# Python 가상환경 활성화
source ~/venv-mongo/bin/activate

# 테스트 스크립트 실행
python scripts/sharded_crud_test.py

# 또는 rs1 노드의 MongoDB 디렉토리에서
cd mongodb && python scripts/sharded_crud_test.py
```

**테스트 내용:**
- Insert: 샤딩된 데이터 삽입
- Read: 데이터 조회
- Update: 데이터 수정
- Delete: 데이터 삭제
- Aggregate: 샤드 간 집계 작업

## 자주 사용되는 명령어

```bash
# mongos에 연결
mongosh --host localhost:27020

# 각 서비스 상태 확인
mongosh --port 27019  # Config RS
mongosh --port 27017  # Shard 데이터

# 복제셋 상태
rs.status()

# 샤딩 상태
sh.status()

# 컬렉션 샤딩 정보
db.printShardingStatus()
```

## 주의사항

1. **설정 순서**: 반드시 위의 단계별 순서대로 실행해야 합니다
2. **네트워크**: 세 노드 간 네트워크 연결이 정상이어야 합니다
3. **포트 개방**: 27017, 27019, 27020 포트가 열려있어야 합니다
4. **가상환경**: 테스트 스크립트 실행 시 Python 가상환경을 활성화해야 합니다

## 복제셋 확인

```bash
# 각 RS 상태 확인
mongosh --port 27019  # Config RS

# 또는 mongos를 통해
mongosh --host localhost:27020
sh.status()
```

## 장애 시뮬레이션

```bash
# Primary를 Secondary로 강등
rs.stepDown()

# 복제셋 멤버 제거
rs.remove("hostname:port")

# 복제셋 재설정
rs.reconfig(<new_config>, {force: true})
```

## 추가 정보

- [MongoDB 공식 문서](https://docs.mongodb.com)
- [MongoDB 샤딩 가이드](https://docs.mongodb.com/manual/sharding/)
- [MongoDB 복제셋 가이드](https://docs.mongodb.com/manual/replication/)
- [PyMongo 문서](https://pymongo.readthedocs.io)
