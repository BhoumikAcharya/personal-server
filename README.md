# 🏠 Ubuntu Home Server & Distributed Lab Environment

[![Status](https://img.shields.io/badge/Status-Active-brightgreen)](https://github.com/)
[![OS](https://img.shields.io/badge/OS-Ubuntu_24.04_LTS-orange)](https://ubuntu.com/)
[![UI](https://img.shields.io/badge/Dashboard-CasaOS-blue)](https://casaos.io/)
[![VPN](https://img.shields.io/badge/Network-Tailscale-blueviolet)](https://tailscale.com/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A production-grade, reproducible blueprint for transforming a resource-constrained legacy laptop into a dedicated headless home server, NAS, and IoT logging hub. This machine acts as the persistent storage layer for a distributed AI assistant architecture paired with a Mac Mini.

> **New here?** Start with the full walkthrough in [docs/SETUP.md](docs/SETUP.md) — a step-by-step guide to reproducing this build from scratch.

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

> For the detailed, reproducible walkthrough (drive formatting, Samba, per-service setup), see [docs/SETUP.md](docs/SETUP.md). The steps below are the condensed path.

### 1. Initialize Base Server
Clone this repository on your Ubuntu server and run the initial setup script:
```bash
git clone https://github.com/YOUR_USERNAME/ubuntu-homelab-server.git ~/homelab
cd ~/homelab
chmod +x scripts/*.sh
./scripts/init_server.sh
```

### 2. Deploy CasaOS
```bash
curl -fsSL https://get.casaos.io | sudo bash
```
*Note: CasaOS Web UI is mapped to `http://<server-ip>:8080` to prevent port collisions.*

### 3. Join Tailscale Mesh VPN
```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
```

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
```text
├── .gitignore              # Security and temp file exclusions
├── CLAUDE.md               # Context & guidelines for AI coding agents
├── README.md               # Project overview and quick start guide
├── ARCHITECTURE.md         # Comprehensive system manual & network topology
├── LICENSE                 # MIT license
├── docker-compose.example.yml # Standalone Docker compose template
├── docs/
│   ├── SETUP.md            # Step-by-step reproducible setup guide
│   └── appendix-original-spec.md # Original AI generation spec (provenance)
└── scripts/
    ├── init_server.sh      # Baseline bootstrap and power management script
    └── verify_health.sh    # Server ports, mounts, and service verification
```
