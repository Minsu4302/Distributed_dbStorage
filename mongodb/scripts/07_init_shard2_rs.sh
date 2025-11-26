#!/usr/bin/env bash
set -e

echo "[+] Initiating shard2Repl on rs3 (192.168.0.106:27018)..."

mongosh --port 27018 << 'EOF'
rs.initiate({
  _id: "shard2Repl",
  members: [
    { _id: 0, host: "192.168.0.106:27018" }
  ]
})

print("[*] Waiting for shard2Repl to become PRIMARY...")
sleep(5000)

printjson(rs.status())
EOF

echo "[+] shard2Repl initiation complete."
