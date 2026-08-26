#!/usr/bin/env bash
# ==============================================================================
# Script Name: verify_health.sh
# Description: Health and port auditing script for the homelab server
# ==============================================================================

set -euo pipefail

echo "========================================================"
echo "🔍 Starting Homelab System Health Audit"
echo "========================================================"

# 1. Check System Memory
echo "==> Memory Utilization:"
free -h

# 2. Check System Storage
echo -e "\n==> Storage Utilization:"
df -h --total -x tmpfs -x devtmpfs

# 3. Audit Active Listening Ports
echo -e "\n==> Auditing Critical Service Ports:"
PORTS=(22 53 8080 8096 1883 2283)

for PORT in "${PORTS[@]}"; do
    if sudo lsof -i :"$PORT" > /dev/null 2>&1; then
        PROCESS=$(sudo lsof -i :"$PORT" | awk 'NR==2 {print $1}')
        echo "  [✔] Port $PORT is OPEN (Process: $PROCESS)"
    else
        echo "  [✖] Port $PORT is NOT listening"
    fi
done

# 4. Check Tailscale Connection
echo -e "\n==> Tailscale VPN Status:"
if command -v tailscale > /dev/null 2>&1; then
    tailscale status || echo "  ⚠️ Tailscale daemon is not running."
else
    echo "  ⚠️ Tailscale is not installed on this host."
fi

echo "========================================================"
echo "✅ Audit completed."
echo "========================================================"
