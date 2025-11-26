#!/usr/bin/env bash
set -e

echo "[+] Initiating configReplSet on rs1 (192.168.0.42:27019)..."

mongosh --port 27019 << 'EOF'
rs.initiate({
  _id: "configReplSet",
  configsvr: true,
  members: [
    { _id: 0, host: "192.168.0.42:27019" }
  ]
})

print("[*] Waiting for config RS to become PRIMARY...")
sleep(5000)

printjson(rs.status())
EOF

echo "[+] configReplSet initiation complete."
