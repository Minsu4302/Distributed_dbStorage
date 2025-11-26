#!/usr/bin/env bash
set -e

echo "[+] Initiating Replica Set rs0 from rs1 (192.168.0.42:27017)..."

mongosh --port 27017 << 'EOF'
rs.initiate({
  _id: "rs0",
  members: [
    { _id: 0, host: "192.168.0.42:27017", priority: 2 },
    { _id: 1, host: "192.168.0.226:27017", priority: 1 },
    { _id: 2, host: "192.168.0.106:27017", priority: 1 }
  ]
})

print("[*] Waiting a bit for election...")
sleep(5000)

printjson(rs.status())
EOF

echo "[+] rs0 initiation script completed."
