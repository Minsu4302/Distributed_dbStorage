#!/usr/bin/env bash
set -e

echo "[+] Configuring Sharded Cluster via mongos (127.0.0.1:27020)..."

mongosh --port 27020 << 'EOF'
// 1) Shard 추가
print("[*] Adding shards...")
sh.addShard("shard1Repl/192.168.0.226:27018")
sh.addShard("shard2Repl/192.168.0.106:27018")

// 2) appdb 샤딩 예제
print("[*] Enabling sharding on appdb and appdb.users...")
sh.enableSharding("appdb")
sh.shardCollection("appdb.users", { user_id: "hashed" })

// 샘플 데이터
use appdb
for (let i = 0; i < 1000; i++) {
  db.users.insertOne({
    user_id: i,
    name: "user-" + i,
    created_at: new Date()
  })
}

// 3) labdb 샤딩 예제
print("[*] Enabling sharding on labdb and labdb.orders...")
sh.enableSharding("labdb")
sh.shardCollection("labdb.orders", { user_id: "hashed" })

use labdb
for (let i = 0; i < 1000; i++) {
  db.orders.insertOne({
    user_id: i,
    item: "item-" + (i % 10),
    price: (i % 10) * 1000,
    created_at: new Date()
  })
}

print("[*] Sample counts:")
print("appdb.users:", db.getSiblingDB("appdb").users.countDocuments())
print("labdb.orders:", db.orders.countDocuments())

print("[*] Sharding status:")
use admin
db.printShardingStatus()
EOF

echo "[+] Sharded cluster metadata init complete."
