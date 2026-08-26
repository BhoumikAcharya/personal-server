#!/usr/bin/env bash
# ==============================================================================
# Script Name: init_server.sh
# Description: Baseline setup and power management configuration for Ubuntu Home Server
# ==============================================================================

set -euo pipefail

echo "========================================================"
echo "🚀 Initializing Ubuntu Home Server Base Configuration"
echo "========================================================"

# 1. Update and Upgrade Apt Repositories
echo "==> [1/4] Updating system packages..."
sudo apt update && sudo apt upgrade -y

# 2. Install Core Utility Packages
echo "==> [2/4] Installing foundational CLI tools..."
sudo apt install -y curl wget git ufw lsof vim net-tools htop cifs-utils samba

# 3. Configure Power Management: Disable Lid Close Sleep
echo "==> [3/4] Configuring logind to ignore laptop lid closing..."
LOGIND_CONF="/etc/systemd/logind.conf"
if [ -f "$LOGIND_CONF" ]; then
    sudo sed -i 's/^#*HandleLidSwitch=.*/HandleLidSwitch=ignore/' "$LOGIND_CONF"
    sudo sed -i 's/^#*HandleLidSwitchExternalPower=.*/HandleLidSwitchExternalPower=ignore/' "$LOGIND_CONF"
    sudo sed -i 's/^#*HandleLidSwitchDocked=.*/HandleLidSwitchDocked=ignore/' "$LOGIND_CONF"
    sudo systemctl restart systemd-logind
    echo "    ✔ Lid power switch policy applied successfully."
else
    echo "    ⚠️ Warning: $LOGIND_CONF not found. Skipping lid configuration."
fi

# 4. Configure Baseline UFW Firewall
echo "==> [4/4] Applying baseline firewall rules..."
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp comment "SSH"
sudo ufw allow 8080/tcp comment "CasaOS Web UI"
sudo ufw allow 8096/tcp comment "Jellyfin Media Server"
sudo ufw allow 1883/tcp comment "Mosquitto MQTT"
sudo ufw allow 2283/tcp comment "Immich Photo Server"
sudo ufw allow 53 comment "DNS Service"

sudo ufw --force enable
sudo ufw status verbose

echo "========================================================"
echo "✅ Server baseline configuration complete!"
echo "Next steps: Install CasaOS via 'curl -fsSL https://get.casaos.io | sudo bash'"
echo "========================================================"
