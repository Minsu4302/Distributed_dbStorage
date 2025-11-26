#!/usr/bin/env bash
set -e

# Public IP & SSH 포트 (네 환경에 맞게 박아둠)
PUBLIC_IP="10.0.1.104"
SSH_RS1_PORT=2201
SSH_RS2_PORT=2202
SSH_RS3_PORT=2203

RS1_SSH="ubuntu@${PUBLIC_IP}"
RS2_SSH="ubuntu@${PUBLIC_IP}"
RS3_SSH="ubuntu@${PUBLIC_IP}"

echo "[+] Sharded cluster failover demo (Shard1 down/up + CRUD test)"

echo
echo "=== STEP 1: Normal CRUD via mongos (rs1) ==="
ssh -p ${SSH_RS1_PORT} ${RS1_SSH} "source ~/venv-mongo/bin/activate && ~/mongodb/scripts/sharded_crud_test.py || true"

echo
echo "=== STEP 2: Stop Shard1 (mongod-shard1 on rs2) ==="
ssh -p ${SSH_RS2_PORT} ${RS2_SSH} "sudo systemctl stop mongod-shard1 && sudo systemctl status mongod-shard1 --no-pager || true"

echo
echo "=== STEP 3: CRUD via mongos while Shard1 is DOWN (expect some errors) ==="
ssh -p ${SSH_RS1_PORT} ${RS1_SSH} "source ~/venv-mongo/bin/activate && ~/mongodb/scripts/sharded_crud_test.py || true"

echo
echo "=== STEP 4: Start Shard1 again ==="
ssh -p ${SSH_RS2_PORT} ${RS2_SSH} "sudo systemctl start mongod-shard1 && sudo systemctl status mongod-shard1 --no-pager || true"

echo
echo "=== STEP 5: CRUD via mongos after Shard1 recovery ==="
ssh -p ${SSH_RS1_PORT} ${RS1_SSH} "source ~/venv-mongo/bin/activate && ~/mongodb/scripts/sharded_crud_test.py || true"

echo
echo "[+] Demo complete. Check outputs above for error messages during STEP 3."
