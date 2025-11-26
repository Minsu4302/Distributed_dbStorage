# MySQL Master-Slave Replication Setup

## 개요

이 디렉토리는 MySQL Master-Slave 복제 아키텍처를 구축하기 위한 스크립트, 설정 파일 및 각 노드의 전체 데이터를 포함합니다.

## 디렉토리 구조

```
mysql/
├── Master/                     # Master 노드의 전체 파일
│   └── vscode/
├── Slave1/                     # Slave1 노드의 전체 파일
│   └── vscode/
├── Slave2/                     # Slave2 노드의 전체 파일
│   └── vscode/
└── scripts/                    # 설정 및 배포 스크립트
    ├── common/
    │   ├── 01_install_mysql.sh      # 모든 노드 공통
    │   └── mysql_env.sh             # 공통 환경 변수 (자동 로드)
    ├── Master/
    │   ├── 02_setup_master.sh
    │   └── 04_create_test_db.sh
    └── Slave/
        ├── 03_setup_slave.sh
        └── 05_check_replication.sh
```

## 공통 환경 설정

### `mysql_env.sh`

모든 노드에서 자동으로 불러오는 공통 환경 변수 파일입니다.

```bash
# 복제 계정 정보 (Master에서 생성)
MYSQL_REPL_USER="repl"
MYSQL_REPL_PASSWORD="repl123!"
MYSQL_REPL_PLUGIN="mysql_native_password"

# MySQL 기본 포트
MYSQL_PORT="3306"
```

**주의**: 이 파일은 각 스크립트에서 자동으로 source되므로 별도의 설정이 필요 없습니다.

## 노드 정보

| 노드명 | 내부 IP | 역할 | 포트 |
|--------|---------|------|------|
| Master | 192.168.x.x | Master | 3306 |
| Slave1 | 192.168.x.x | Slave | 3306 |
| Slave2 | 192.168.x.x | Slave | 3306 |

## 설정 순서

### 전제 조건

모든 스크립트는 실행 가능하도록 설정해야 합니다:
```bash
chmod +x scripts/common/*.sh
chmod +x scripts/Master/*.sh
chmod +x scripts/Slave/*.sh
```

### 1단계: MySQL 설치 (모든 노드)

각 노드(Master, Slave1, Slave2)에서:
```bash
sudo bash scripts/common/01_install_mysql.sh
```

**작업 내용:**
- MySQL 서버 설치
- mysqld 및 관련 도구 설정
- 기본 데이터베이스 초기화

### 2단계: Master 설정 (Master 노드)

Master 노드에서:
```bash
bash scripts/Master/02_setup_master.sh
```

**작업 내용:**
- `my.cnf` 설정 파일 수정
  - `server-id = 1`
  - `log_bin` 활성화 (바이너리 로그)
  - `binlog_format = row`
- MySQL 재시작
- 복제 계정 생성

### 3단계: Slave 설정 (Slave1, Slave2)

각 Slave 노드에서:
```bash
# server-id는 고유해야 하므로 아래 명령 전에 확인
bash scripts/Slave/03_setup_slave.sh
```

**작업 내용:**
- `my.cnf` 설정 파일 수정
  - `server-id` 설정 (Slave1=2, Slave2=3)
  - `relay-log` 설정
  - `skip-slave-start` 옵션
- MySQL 재시작
- Master 정보 설정

### 4단계: 테스트 데이터베이스 생성 (Master 노드)

```bash
bash scripts/Master/04_create_test_db.sh
```

**작업 내용:**
- 테스트 데이터베이스 생성
- 샘플 테이블 및 데이터 생성

### 5단계: 복제 상태 확인 (Slave 노드)

각 Slave 노드에서:
```bash
bash scripts/Slave/05_check_replication.sh
```

**작업 내용:**
- 복제 상태 확인
- Seconds_Behind_Master 확인
- 동기화 검증

## 복제 상태 확인 명령어

### Master에서
```bash
# MySQL 접속
mysql -u root -p

# Master 상태 확인
SHOW MASTER STATUS;
```

### Slave에서
```bash
# MySQL 접속
mysql -u root -p

# Slave 상태 확인
SHOW SLAVE STATUS\G

# 복제 시작 (필요시)
START SLAVE;

# 복제 중지 (필요시)
STOP SLAVE;
```

## 수동 설정 단계 (스크립트 실패 시)

### Master 설정

```bash
# MySQL 접속
mysql -u root -p

# 복제 계정 생성
CREATE USER 'repl'@'%' IDENTIFIED BY 'repl123!' REQUIRE SSL;
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%';
FLUSH PRIVILEGES;

# Master 상태 확인 (Log_File과 File_Position 기록)
SHOW MASTER STATUS;
```

### Slave 설정

```bash
# MySQL 접속
mysql -u root -p

# Master 정보 설정
CHANGE MASTER TO
  MASTER_HOST='<Master_IP>',
  MASTER_USER='repl',
  MASTER_PASSWORD='repl123!',
  MASTER_LOG_FILE='<Log_File>',
  MASTER_LOG_POS=<File_Position>;

# 복제 시작
START SLAVE;

# 복제 상태 확인
SHOW SLAVE STATUS\G
```

## 자주 사용되는 명령어

```bash
# MySQL 접속
mysql -u root -p

# 서버 정보
SHOW VARIABLES LIKE 'server_id';
SHOW VARIABLES LIKE 'log_bin%';

# 복제 계정 확인
SELECT user, host FROM mysql.user WHERE user='repl';

# 복제 권한 확인
SHOW GRANTS FOR 'repl'@'%';

# 바이너리 로그 파일 목록
SHOW BINARY LOGS;

# 바이너리 로그 내용 확인
SHOW BINLOG EVENTS IN 'mysql-bin.000001';
```

## 테스트 데이터베이스

### 생성되는 데이터베이스
- **test_replication**: 복제 테스트용 데이터베이스

### 생성되는 테이블
- **users**: 사용자 정보 테이블
  - id (INT, PK)
  - name (VARCHAR)
  - email (VARCHAR)
  - created_at (TIMESTAMP)

### 샘플 데이터
```sql
INSERT INTO users (name, email) VALUES 
('user1', 'user1@example.com'),
('user2', 'user2@example.com'),
('user3', 'user3@example.com');
```

## 주의사항

1. **Root 권한**: 스크립트 실행 시 `sudo` 또는 root로 실행해야 합니다
2. **설정 순서**: 반드시 위의 단계별 순서대로 실행해야 합니다
3. **Server ID**: 각 노드의 server_id는 고유해야 합니다
   - Master: 1
   - Slave1: 2
   - Slave2: 3
4. **네트워크**: Master와 Slave 간 3306 포트 통신이 가능해야 합니다
5. **환경 변수**: `mysql_env.sh`의 복제 계정 정보는 자동으로 로드됩니다

## 복제 동작 확인

### Master에서 데이터 삽입
```sql
USE test_replication;
INSERT INTO users (name, email) VALUES ('test_user', 'test@example.com');
```

### Slave에서 데이터 확인
```sql
USE test_replication;
SELECT * FROM users;
```

복제가 정상 작동하면 Master에서 삽입한 데이터가 자동으로 Slave에 나타나야 합니다.

## 장애 시뮬레이션

### Master 장애
1. Master 서비스 중지: `systemctl stop mysql`
2. Slave1을 새로운 Master로 승격
3. Master 복구 후 다시 추가

### Slave 장애
1. Slave 서비스 중지: `systemctl stop mysql`
2. Slave 재시작 및 복제 상태 확인
3. 필요시 이진 로그 위치 재설정

## 트러블슈팅

### 복제 오류
```sql
SHOW SLAVE STATUS\G
-- Last_Error 확인

-- 오류 스킵 (주의: 데이터 불일치 가능)
SET GLOBAL SQL_SLAVE_SKIP_COUNTER = 1;
START SLAVE;
```

### Slave가 Master를 따라오지 못함
```sql
-- Slave 상태 확인
SHOW SLAVE STATUS\G
-- Seconds_Behind_Master 확인

-- 필요시 Slave 재시작
STOP SLAVE;
START SLAVE;
```

## 추가 정보

- [MySQL 공식 문서](https://dev.mysql.com/doc/)
- [MySQL 복제 가이드](https://dev.mysql.com/doc/refman/8.0/en/replication.html)
- [MySQL 설정 가이드](https://dev.mysql.com/doc/refman/8.0/en/optimization.html)
