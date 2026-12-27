#!/bin/bash
# Migration bridge agent bootstrap — run on UCloud as root.
# Usage: bash agent.sh
set -e
BASE="https://raw.githubusercontent.com/Daligulu/migration-bridge-agent/main"
T=$(printf '%s' "$(cat /root/.ssh/u2s.pub)" | sha256sum | cut -c1-24)
mkdir -p /root/.bridge
curl -sS -m 60 "$BASE/bridge_agent.sh" -o /root/bridge_agent.sh
chmod +x /root/bridge_agent.sh
# 杀掉已有实例避免重复
pkill -f bridge_agent.sh 2>/dev/null || true
sleep 1
nohup bash /root/bridge_agent.sh "$T" >/root/.bridge/agent.out 2>&1 &
sleep 3
echo "agent pid: $(pgrep -f bridge_agent.sh | head -1)"
tail -2 /root/.bridge/agent.log 2>/dev/null || tail -2 /root/.bridge/agent.out
