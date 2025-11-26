#!/usr/bin/env bash
set -e

echo "[+] Initiating shard1Repl on rs2 (192.168.0.226:27018)..."

mongosh --port 27018 << 'EOF'
rs.initiate({
  _id: "shard1Repl",
  members: [
    { _id: 0, host: "192.168.0.226:27018" }
  ]
})

print("[*] Waiting for shard1Repl to become PRIMARY...")
sleep(5000)

printjson(rs.status())
EOF

echo "[+] shard1Repl initiation complete."
