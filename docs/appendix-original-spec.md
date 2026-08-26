<!--
APPENDIX — Original generation spec.

This is the verbatim prompt/specification originally handed to an AI coding agent
to generate this repository. It is preserved for provenance and reference only.
It is NOT the setup guide — for the reproducible walkthrough see docs/SETUP.md.
-->

# APPENDIX: Original Repository Generation Spec

# MISSION SPECIFICATION: Ubuntu Home Server & Lab Repository Generation

You are acting as a Principal Embedded & Systems Infrastructure Engineer. Your task is to generate, structure, and commit a complete, production-grade GitHub repository documenting a headless Ubuntu Home Server, NAS, and distributed AI lab environment.

## 1. Project Background & Architectural Context
- **Hardware Host:** Legacy laptop (Intel x86 CPU, 4GB RAM constraint, Gigabit Ethernet + 802.11ac Wi-Fi).
- **Secondary Compute Unit:** Mac Mini (Connected via Tailscale Mesh VPN; handles heavy compute, local Ollama LLM, n8n automations, and RAG indexing).
- **Core Operating System:** Ubuntu 24.04 LTS (Converted from Desktop to Headless; lid-sleep disabled via systemd-logind).
- **Management & Orchestration:** CasaOS (Docker abstraction layer, remapped to Port 8080 to prevent Port 80 collisions).
- **Storage & File Sharing:** High-capacity external HDD formatted as Ext4. Shared via Samba (SMB) to bypass browser buffer limits for large files (>1.3GB) with Windows 11 `AllowInsecureGuestAuth` compatibility.
- **Networking:** Tailscale MagicDNS for global access without port forwarding; UFW configured for SSH (22), CasaOS (8080), DNS (53), Jellyfin (8096), and MQTT (1883).
- **Services Deployed:**
  - *Jellyfin:* Configured for Direct Play (client-side decoding) to keep laptop CPU < 5% and RAM stable.
  - *Immich:* Multi-user photo vault with ML/CLIP/Facial Recognition disabled to protect 4GB RAM limits.
  - *Mosquitto MQTT Broker:* Low-footprint telemetry broker for ESP32 and embedded IoT projects.
  - *Pi-hole (Historical/Tested):* Network-wide DNS sinkhole configured with "Permit all origins" and UFW Port 53 rules.

---

## 2. Target Directory Structure
Create the following directory layout and files:

.
├── .gitignore
├── CLAUDE.md
├── README.md
├── ARCHITECTURE.md
├── docker-compose.example.yml
└── scripts/
    ├── init_server.sh
    └── verify_health.sh

---

## 3. Exact File Specifications

### File 1: `.gitignore`
Write the file `.gitignore` with the following contents:
```gitignore
# Security and Secrets
*.log
*.env
*.env.*
secrets.txt
auth_tokens/
*.pem
*.key
*.crt

# OS Artifacts
.DS_Store
Thumbs.db

# App State & Temporary Data
data/
media/
backups/
*.tmp
```

### File 2: `CLAUDE.md` (Agent Memory & Guidelines)
Write the file `CLAUDE.md` with the following contents:
```markdown
# Project Context & Agent Operating Rules

## System Role & Persona
You are maintaining an Infrastructure-as-Code and documentation repository for a headless Ubuntu 24.04 Home Server and distributed IoT/AI lab.

## Key Architectural Constraints
1. **4GB RAM Ceiling:** The physical server is an older laptop with strictly 4GB of RAM. Never suggest heavy containerized AI models (LLMs, Whisper, CLIP) to run on this machine.
2. **Compute Split:** 
   - **Laptop:** Low-power storage vault, Samba NAS, Mosquitto MQTT, and Jellyfin (Direct Play only).
   - **Mac Mini:** Heavy compute, Ollama (Llama 3/Mistral), n8n workflow engine, and RAG data processing.
3. **Power Policy:** Always enforce `HandleLidSwitch=ignore` in `/etc/systemd/logind.conf` on the laptop.
4. **Shell Script Standards:** All bash scripts must include `set -euo pipefail`, clear diagnostic logging, and executable permissions (`chmod +x`).

## Git Guidelines
- Use conventional commits: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`.
- Never commit credentials, IP addresses with sensitive tokens, or unredacted Tailscale keys.
```

### File 3: `README.md`
Write the file `README.md` with the following content:
```markdown
# 🏠 Ubuntu Home Server & Distributed Lab Environment

[![Status](https://img.shields.io/badge/Status-Active-brightgreen)](https://github.com/)
[![OS](https://img.shields.io/badge/OS-Ubuntu_24.04_LTS-orange)](https://ubuntu.com/)
[![UI](https://img.shields.io/badge/Dashboard-CasaOS-blue)](https://casaos.io/)
[![VPN](https://img.shields.io/badge/Network-Tailscale-blueviolet)](https://tailscale.com/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A production-grade, reproducible blueprint for transforming a resource-constrained legacy laptop into a dedicated headless home server, NAS, and IoT logging hub. This machine acts as the persistent storage layer for a distributed AI assistant architecture paired with a Mac Mini.

---

## 🚀 Key Highlights

* **Headless Architecture:** Configured with `systemd-logind` power management to run continuously with the laptop lid closed.
* **Storage & NAS Layer:** Ext4-formatted high-capacity storage shared natively via Samba (SMB), eliminating browser upload buffer bottlenecks for large media (>1.3GB).
* **Distributed AI Topology:** Optimized hardware split allocating storage/telemetry (Laptop, 4GB RAM) away from heavy LLM compute (Mac Mini, Ollama/n8n).
* **Zero-Port-Forward Networking:** Tailscale Mesh VPN with MagicDNS integration for encrypted global access across CGNAT boundaries.
* **Lean Media Delivery:** Jellyfin configured for Direct Play client-side decoding, keeping host CPU utilization below 5%.

---

## 🛠 Hardware Specifications

| Component | Specification | Deployment Role |
| :--- | :--- | :--- |
| **Host Machine** | Legacy x86 Laptop | Low-Power Storage & IoT Hub |
| **Processor** | Intel x86 64-bit | Core background services & file routing |
| **Memory** | **4GB DDR3/DDR4** | Strict budget allocation (Low footprint only) |
| **Primary OS** | Ubuntu 24.04 LTS | Headless Server Base |
| **Storage** | External HDD (Ext4) | Media vault, code repositories, and telemetry logs |
| **Compute Peer** | Mac Mini | Ollama LLM, LangChain, n8n automations |

---

## 📖 Quick Start

### 1. Initialize Base Server
Clone this repository on your Ubuntu server and run the initial setup script:
\`\`\`bash
git clone [https://github.com/YOUR_USERNAME/ubuntu-homelab-server.git](https://github.com/YOUR_USERNAME/ubuntu-homelab-server.git) ~/homelab
cd ~/homelab
chmod +x scripts/*.sh
./scripts/init_server.sh
\`\`\`

### 2. Deploy CasaOS
\`\`\`bash
curl -fsSL [https://get.casaos.io](https://get.casaos.io) | sudo bash
\`\`\`
*Note: CasaOS Web UI is mapped to `http://<server-ip>:8080` to prevent port collisions.*

### 3. Join Tailscale Mesh VPN
\`\`\`bash
curl -fsSL [https://tailscale.com/install.sh](https://tailscale.com/install.sh) | sh
sudo tailscale up
\`\`\`

---

## ⚠️ Critical Troubleshooting Reference

| Symptom | Root Cause | Technical Resolution |
| :--- | :--- | :--- |
| **Server sleeps on lid close** | Default ACPI lid-switch policy suspends OS | Updated `/etc/systemd/logind.conf` with `HandleLidSwitch=ignore` and restarted `systemd-logind`. |
| **Web upload timeout (>1.3GB)** | Browser HTTP RAM buffer limits on 4GB memory | Implemented streaming Samba (SMB) network shares for direct file transfers. |
| **Windows SMB Access Denied** | Windows 11 blocks unauthenticated guest shares | Set registry DWORD `AllowInsecureGuestAuth=1` under `HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation`. |
| **Port 80 Collisions** | CasaOS and DNS/Web servers competing for port 80 | Relocated CasaOS dashboard to Port `8080`. |
| **DNS Request Timed Out** | Host UFW firewall dropping Port 53 UDP/TCP traffic | Executed `sudo ufw allow 53/tcp` and `sudo ufw allow 53/udp`. |

---

## 📁 Repository Structure
\`\`\`text
├── .gitignore              # Security and temp file exclusions
├── CLAUDE.md               # Context & guidelines for AI coding agents
├── README.md               # Project overview and quick start guide
├── ARCHITECTURE.md         # Comprehensive system manual & network topology
├── docker-compose.example.yml # Standalone Docker compose template
└── scripts/
    ├── init_server.sh      # Baseline bootstrap and power management script
    └── verify_health.sh    # Server ports, mounts, and service verification
\`\`\`
```

### File 4: `ARCHITECTURE.md`
Write the file `ARCHITECTURE.md` with the following comprehensive system architecture:
```markdown
# 🏛️ System Architecture & Configuration Manual

This document provides the exhaustive technical specification, network topography, storage design, and disaster recovery protocol for the Ubuntu Home Server & Lab.

---

## 1. Operating System & Power Policy

### 1.1 Headless Conversion & Lid Policy
Laptops automatically trigger hardware ACPI suspend signals when the display lid is closed. To enforce 24/7 uptime:
1. Target configuration file: `/etc/systemd/logind.conf`
2. Setting applied:
   \`\`\`ini
   [Login]
   HandleLidSwitch=ignore
   HandleLidSwitchExternalPower=ignore
   HandleLidSwitchDocked=ignore
   \`\`\`
3. Reload systemd daemon:
   \`\`\`bash
   sudo systemctl restart systemd-logind
   \`\`\`

---

## 2. Storage Hierarchy & Network Sharing

### 2.1 Filesystem Formatting
External mass storage is formatted with the **Ext4** journaling filesystem for POSIX permission preservation, reduced fragmentation, and high I/O throughput under Linux.

### 2.2 Directory Layout
\`\`\`text
/DATA/AppData/ExternalDrive/
├── Media/
│   ├── Movies/            # Target for Jellyfin media library
│   └── TV_Shows/
├── Projects/              # Private SMB share (Bangalore Metro, ESP32 code)
└── Jarvis_Data/           # Document store for Mac Mini RAG embeddings
\`\`\`

### 2.3 Large File Transfer (SMB Protocol)
Browser-based file managers buffer uploads in memory. On a 4GB system, 1.3GB+ transfers cause memory starvation or HTTP socket timeouts. Native **Samba (SMB)** handles streaming binary transfers with zero RAM buffering overhead.

#### Windows 11 Compatibility Registry Policy
To permit local guest/unauthenticated network shares on modern Windows clients:
* **Registry Key:** `HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation`
* **DWORD:** `AllowInsecureGuestAuth` = `1`

---

## 3. Service Deployments & 4GB Resource Optimizations

### 3.1 Jellyfin Media Engine
* **Port:** `8096`
* **Transcoding Strategy:** **Direct Play Only**. Transcoding is strictly offloaded to client hardware (Mac Mini / Mobile App), keeping server CPU load under 5%.

### 3.2 Immich Self-Hosted Photo Vault
* **Port:** `2283`
* **Resource Optimization:** Machine Learning microservices (CLIP image vectorization and facial recognition) are **disabled** inside `Administration -> Settings -> Machine Learning` to prevent CPU thermal throttling and RAM exhaustion.

### 3.3 Mosquitto MQTT Broker
* **Port:** `1883` (TCP) / `9001` (WebSockets)
* **Memory Footprint:** ~50MB RAM.
* **Role:** Central pub/sub hub capturing sensor telemetry from ESP32 nodes and industrial controllers.

---

## 4. Network & Security Architecture

### 4.1 Port Allocation Matrix
| Service | Internal Port | Protocol | Purpose |
| :--- | :--- | :--- | :--- |
| **SSH** | 22 | TCP | Remote terminal administration |
| **DNS (Pi-hole)** | 53 | UDP/TCP | Domain resolution sinkhole |
| **CasaOS Web UI** | 8080 | TCP | Container management UI |
| **Jellyfin** | 8096 | TCP | HTTP media streaming |
| **Mosquitto** | 1883 | TCP | MQTT telemetry transport |
| **Immich** | 2283 | TCP | Mobile photo sync API |

### 4.2 UFW Firewall Rules
\`\`\`bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow 8080/tcp
sudo ufw allow 8096/tcp
sudo ufw allow 1883/tcp
sudo ufw allow 2283/tcp
sudo ufw allow 53/tcp
sudo ufw allow 53/udp
sudo ufw enable
\`\`\`

---

## 5. Cold Boot & Recovery Protocol (Long Downtime Runbook)

When reviving the server after an extended shutdown:
1. **Physical Connect:** Connect Ethernet, External HDD (USB 3.0 blue port), and Power Adapter. Power on with lid **open** to bypass any BIOS warnings.
2. **Mount Verification:** Verify the storage path is active:
   \`\`\`bash
   df -h | grep ExternalDrive
   \`\`\`
3. **Check Core Daemons:**
   \`\`\`bash
   sudo systemctl status docker
   tailscale status
   \`\`\`
4. **Execute System Health Verification:**
   \`\`\`bash
   ./scripts/verify_health.sh
   \`\`\`
```

### File 5: `scripts/init_server.sh`
Write the file `scripts/init_server.sh` with the following executable bash code:
```bash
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
echo "Next steps: Install CasaOS via 'curl -fsSL [https://get.casaos.io](https://get.casaos.io) | sudo bash'"
echo "========================================================"
```

### File 6: `scripts/verify_health.sh`
Write the file `scripts/verify_health.sh` with the following diagnostic script:
```bash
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
```

### File 7: `docker-compose.example.yml`
Write the file `docker-compose.example.yml` with the following reference stack:
```yaml
version: "3.8"

services:
  # ----------------------------------------------------------------------------
  # Mosquitto MQTT Broker (Lightweight IoT Hub)
  # ----------------------------------------------------------------------------
  mosquitto:
    image: eclipse-mosquitto:2
    container_name: mosquitto-hub
    restart: unless-stopped
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./mosquitto/config:/mosquitto/config
      - ./mosquitto/data:/mosquitto/data
      - ./mosquitto/log:/mosquitto/log

  # ----------------------------------------------------------------------------
  # Jellyfin Media Server (Direct Play Configured)
  # ----------------------------------------------------------------------------
  jellyfin:
    image: jellyfin/jellyfin:latest
    container_name: jellyfin-media
    restart: unless-stopped
    ports:
      - "8096:8096"
    volumes:
      - ./jellyfin/config:/config
      - ./jellyfin/cache:/cache
      - /DATA/AppData/ExternalDrive/Media:/media:ro
    environment:
      - TZ=Asia/Kolkata
```

---

## 4. Execution Directives
Once all files are generated:
1. Ensure all shell scripts have execution flags: `chmod +x scripts/init_server.sh scripts/verify_health.sh`
2. Stage all files into git: `git add .`
3. Commit all changes: `git commit -m "feat: complete homelab architecture documentation, scripts, and compose templates"`
4. Output a summary confirming all files have been created and committed.