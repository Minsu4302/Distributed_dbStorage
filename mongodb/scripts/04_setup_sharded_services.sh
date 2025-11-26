#!/usr/bin/env bash
set -e

HOSTNAME="$(hostname)"
echo "[+] Detected hostname: ${HOSTNAME}"

sudo mkdir -p /var/log/mongodb
sudo chown -R mongodb:mongodb /var/log/mongodb

case "$HOSTNAME" in
  rs1-32217755)
    echo "[+] Setting up Config Server and mongos on rs1..."

    # Config Server
    sudo mkdir -p /data/configdb
    sudo chown -R mongodb:mongodb /data/configdb

    echo "[+] Writing /etc/mongod-config.conf ..."
    sudo tee /etc/mongod-config.conf >/dev/null << 'EOF'
systemLog:
  destination: file
  path: /var/log/mongodb/mongod-config.log
  logAppend: true

storage:
  dbPath: /data/configdb

net:
  port: 27019
  bindIp: 0.0.0.0

replication:
  replSetName: configReplSet

sharding:
  clusterRole: configsvr
EOF

    echo "[+] Creating systemd unit /etc/systemd/system/mongod-config.service ..."
    sudo tee /etc/systemd/system/mongod-config.service >/dev/null << 'EOF'
[Unit]
Description=MongoDB Config Server (configReplSet)
After=network.target

[Service]
User=mongodb
Group=mongodb
ExecStart=/usr/bin/mongod --config /etc/mongod-config.conf
Restart=on-failure
LimitNOFILE=64000

[Install]
WantedBy=multi-user.target
EOF

    # mongos
    echo "[+] Writing /etc/mongos.conf ..."
    sudo tee /etc/mongos.conf >/dev/null << 'EOF'
systemLog:
  destination: file
  path: /var/log/mongodb/mongos.log
  logAppend: true

net:
  port: 27020
  bindIp: 0.0.0.0

sharding:
  configDB: configReplSet/192.168.0.42:27019
EOF

    echo "[+] Creating systemd unit /etc/systemd/system/mongos.service ..."
    sudo tee /etc/systemd/system/mongos.service >/dev/null << 'EOF'
[Unit]
Description=MongoDB Router (mongos)
After=network.target

[Service]
User=mongodb
Group=mongodb
ExecStart=/usr/bin/mongos --config /etc/mongos.conf
Restart=on-failure
LimitNOFILE=64000

[Install]
WantedBy=multi-user.target
EOF

    echo "[+] Enabling and starting mongod-config and mongos..."
    sudo systemctl daemon-reload
    sudo systemctl enable mongod-config mongos
    sudo systemctl start mongod-config mongos

    sudo systemctl --no-pager --full status mongod-config || true
    sudo systemctl --no-pager --full status mongos || true
    ;;

  rs2-32217755)
    echo "[+] Setting up Shard1 on rs2..."

    sudo mkdir -p /data/shard1
    sudo chown -R mongodb:mongodb /data/shard1

    echo "[+] Writing /etc/mongod-shard1.conf ..."
    sudo tee /etc/mongod-shard1.conf >/dev/null << 'EOF'
systemLog:
  destination: file
  path: /var/log/mongodb/mongod-shard1.log
  logAppend: true

storage:
  dbPath: /data/shard1

net:
  port: 27018
  bindIp: 0.0.0.0

replication:
  replSetName: shard1Repl

sharding:
  clusterRole: shardsvr
EOF

    echo "[+] Creating systemd unit /etc/systemd/system/mongod-shard1.service ..."
    sudo tee /etc/systemd/system/mongod-shard1.service >/dev/null << 'EOF'
[Unit]
Description=MongoDB Shard1 (shard1Repl)
After=network.target

[Service]
User=mongodb
Group=mongodb
ExecStart=/usr/bin/mongod --config /etc/mongod-shard1.conf
Restart=on-failure
LimitNOFILE=64000

[Install]
WantedBy=multi-user.target
EOF

    echo "[+] Enabling and starting mongod-shard1..."
    sudo systemctl daemon-reload
    sudo systemctl enable mongod-shard1
    sudo systemctl start mongod-shard1

    sudo systemctl --no-pager --full status mongod-shard1 || true
    ;;

  rs3-32217755)
    echo "[+] Setting up Shard2 on rs3..."

    sudo mkdir -p /data/shard2
    sudo chown -R mongodb:mongodb /data/shard2

    echo "[+] Writing /etc/mongod-shard2.conf ..."
    sudo tee /etc/mongod-shard2.conf >/dev/null << 'EOF'
systemLog:
  destination: file
  path: /var/log/mongodb/mongod-shard2.log
  logAppend: true

storage:
  dbPath: /data/shard2

net:
  port: 27018
  bindIp: 0.0.0.0

replication:
  replSetName: shard2Repl

sharding:
  clusterRole: shardsvr
EOF

    echo "[+] Creating systemd unit /etc/systemd/system/mongod-shard2.service ..."
    sudo tee /etc/systemd/system/mongod-shard2.service >/dev/null << 'EOF'
[Unit]
Description=MongoDB Shard2 (shard2Repl)
After=network.target

[Service]
User=mongodb
Group=mongodb
ExecStart=/usr/bin/mongod --config /etc/mongod-shard2.conf
Restart=on-failure
LimitNOFILE=64000

[Install]
WantedBy=multi-user.target
EOF

    echo "[+] Enabling and starting mongod-shard2..."
    sudo systemctl daemon-reload
    sudo systemctl enable mongod-shard2
    sudo systemctl start mongod-shard2

    sudo systemctl --no-pager --full status mongod-shard2 || true
    ;;

  *)
    echo "[!] Unknown hostname: ${HOSTNAME}. Please adjust script for your hostnames."
    exit 1
    ;;
esac

echo "[+] Sharded services setup completed on ${HOSTNAME}."
