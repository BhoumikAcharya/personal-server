# 🏛️ System Architecture & Configuration Manual

This document provides the exhaustive technical specification, network topography, storage design, and disaster recovery protocol for the Ubuntu Home Server & Lab.

---

## 1. Operating System & Power Policy

### 1.1 Headless Conversion & Lid Policy
Laptops automatically trigger hardware ACPI suspend signals when the display lid is closed. To enforce 24/7 uptime:
1. Target configuration file: `/etc/systemd/logind.conf`
2. Setting applied:
   ```ini
   [Login]
   HandleLidSwitch=ignore
   HandleLidSwitchExternalPower=ignore
   HandleLidSwitchDocked=ignore
   ```
3. Reload systemd daemon:
   ```bash
   sudo systemctl restart systemd-logind
   ```

---

## 2. Storage Hierarchy & Network Sharing

### 2.1 Filesystem Formatting
External mass storage is formatted with the **Ext4** journaling filesystem for POSIX permission preservation, reduced fragmentation, and high I/O throughput under Linux.

### 2.2 Directory Layout
```text
/DATA/AppData/ExternalDrive/
├── Media/
│   ├── Movies/            # Target for Jellyfin media library
│   └── TV_Shows/
├── Projects/              # Private SMB share (e.g., embedded/ESP32 project code)
└── Jarvis_Data/           # Document store for Mac Mini RAG embeddings
```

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
```bash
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
```

---

## 5. Cold Boot & Recovery Protocol (Long Downtime Runbook)

When reviving the server after an extended shutdown:
1. **Physical Connect:** Connect Ethernet, External HDD (USB 3.0 blue port), and Power Adapter. Power on with lid **open** to bypass any BIOS warnings.
2. **Mount Verification:** Verify the storage path is active:
   ```bash
   df -h | grep ExternalDrive
   ```
3. **Check Core Daemons:**
   ```bash
   sudo systemctl status docker
   tailscale status
   ```
4. **Execute System Health Verification:**
   ```bash
   ./scripts/verify_health.sh
   ```
