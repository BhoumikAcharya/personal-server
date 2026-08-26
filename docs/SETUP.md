# Step-by-Step Setup Guide

A reproducible walkthrough for turning a legacy laptop into a headless Ubuntu home server, NAS, and IoT hub.

> **Scope note:** This guide documents the steps captured in the project spec. Where the original notes reference an action but did not record the exact commands, the step is marked **`TODO`** so it can be filled in from your own run. Do not treat `TODO` steps as verified.

**Target platform:** Ubuntu 24.04 LTS · Legacy x86 laptop · 4GB RAM · External Ext4 HDD

---

## Prerequisites

- A laptop that can run Ubuntu 24.04 LTS (x86 64-bit).
- An external HDD for the storage/media vault.
- Wired Ethernet (recommended) or 802.11ac Wi-Fi.
- A second machine on your network to SSH in from once the laptop goes headless.
- A [Tailscale](https://tailscale.com/) account for remote access.

---

## 1. Install Ubuntu 24.04 LTS

> **TODO:** Record the exact install path you used (Ubuntu Server ISO vs. Desktop converted to headless). The spec notes the OS was *"Converted from Desktop to Headless"* but does not capture the installer steps.

High level:
1. Flash the Ubuntu 24.04 LTS installer to a USB stick.
2. Install to the laptop's internal disk, creating a user account and enabling OpenSSH during setup (or install it afterward with `sudo apt install -y openssh-server`).
3. Confirm you can reach the machine over SSH from another computer before continuing.

---

## 2. Run the baseline bootstrap script

Clone this repo onto the server and run the init script. It updates packages, installs core tooling, applies the lid-close power policy, and configures the firewall.

```bash
git clone https://github.com/YOUR_USERNAME/ubuntu-homelab-server.git ~/homelab
cd ~/homelab
chmod +x scripts/*.sh
./scripts/init_server.sh
```

What `init_server.sh` does:
- Installs `curl wget git ufw lsof vim net-tools htop cifs-utils samba`.
- Sets `HandleLidSwitch=ignore` (and the docked/external-power variants) in `/etc/systemd/logind.conf`, then restarts `systemd-logind`.
- Applies the baseline UFW rules (ports 22, 8080, 8096, 1883, 2283, 53) and enables the firewall.

See [ARCHITECTURE.md](../ARCHITECTURE.md) §1 and §4 for the reasoning behind each setting.

---

## 3. Enforce the headless lid policy (verify)

The bootstrap script applies this, but confirm `/etc/systemd/logind.conf` contains:

```ini
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
```

Then reload the daemon and test by closing the lid — the machine should stay reachable over SSH:

```bash
sudo systemctl restart systemd-logind
```

---

## 4. Prepare the external storage drive (Ext4)

The external HDD is formatted **Ext4** for POSIX permissions and throughput (ARCHITECTURE.md §2.1).

> **TODO:** The spec documents the *filesystem choice and directory layout* but not the formatting/mounting commands. Fill in the exact `mkfs.ext4`, mount point, and `/etc/fstab` entry you used. A typical sequence looks like:
> ```bash
> # Identify the disk (e.g. /dev/sdb) — DOUBLE-CHECK before formatting, this erases data
> lsblk
> # sudo mkfs.ext4 /dev/sdX1
> # sudo mkdir -p /DATA/AppData/ExternalDrive
> # Add a UUID-based entry to /etc/fstab so it mounts on boot, then:
> # sudo mount -a
> ```

Target directory layout on the drive (ARCHITECTURE.md §2.2):

```text
/DATA/AppData/ExternalDrive/
├── Media/
│   ├── Movies/            # Jellyfin media library
│   └── TV_Shows/
├── Projects/              # Private SMB share (e.g., embedded/ESP32 project code)
└── Jarvis_Data/           # Document store for Mac Mini RAG embeddings
```

---

## 5. Share storage over Samba (SMB)

Large files (>1.3GB) fail through browser-based uploaders on a 4GB machine because uploads buffer in RAM. Samba streams them with no such overhead (ARCHITECTURE.md §2.3). `samba` was installed in Step 2.

> **TODO:** The spec establishes *that* Samba is used and the Windows-client fix, but does not record the `/etc/samba/smb.conf` share definition or the `smbpasswd` steps. Fill in your actual share config here (share name, path, guest/valid-users policy), then restart the service:
> ```bash
> # Edit /etc/samba/smb.conf to add your [share] block, then:
> # sudo systemctl restart smbd
> ```

**Windows 11 clients** that get "Access Denied" on an unauthenticated guest share need this registry change on the *client* (ARCHITECTURE.md §2.3):
- Key: `HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation`
- DWORD: `AllowInsecureGuestAuth` = `1`

---

## 6. Install CasaOS (Docker dashboard)

CasaOS provides the Docker abstraction/dashboard, remapped to port **8080** to avoid port-80 collisions.

```bash
curl -fsSL https://get.casaos.io | sudo bash
```

Access the dashboard at `http://<server-ip>:8080`.

> **TODO:** If you performed the port-80 → 8080 remap manually (rather than it being the default), record the exact steps here.

---

## 7. Join the Tailscale mesh VPN

Tailscale gives encrypted remote access with MagicDNS and no port forwarding, even across CGNAT.

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
```

Follow the printed auth URL to add the machine to your tailnet, then confirm with `tailscale status`.

---

## 8. Deploy services

All services are sized for the 4GB RAM ceiling. See [ARCHITECTURE.md](../ARCHITECTURE.md) §3 for the per-service rationale. A reference stack for Mosquitto + Jellyfin is provided in [docker-compose.example.yml](../docker-compose.example.yml).

### 8.1 Jellyfin (port 8096)
- Deploy via CasaOS or the example compose file.
- **Configure Direct Play only** — transcoding is offloaded to client hardware to keep host CPU under 5%.
- Point the media library at `/DATA/AppData/ExternalDrive/Media`.

> **TODO:** Record where exactly Direct Play is enforced in the Jellyfin UI for your version.

### 8.2 Immich (port 2283)
- Deploy the Immich photo vault.
- **Disable Machine Learning** under `Administration → Settings → Machine Learning` (CLIP + facial recognition) to protect RAM.

> **TODO:** Record your Immich deployment method (CasaOS app store vs. official compose) since the spec does not capture it.

### 8.3 Mosquitto MQTT broker (ports 1883 / 9001)
- Deploy from [docker-compose.example.yml](../docker-compose.example.yml) — `eclipse-mosquitto:2`, ~50MB RAM.
- Acts as the pub/sub hub for ESP32 / IoT telemetry.

> **TODO:** Add your `mosquitto.conf` (listener config, auth/anonymous policy) if you customized it.

### 8.4 Pi-hole (optional / historical)
The spec lists Pi-hole as *tested/historical*: network-wide DNS sinkhole on port 53 with "permit all origins" and the UFW port-53 rules already applied in Step 2. Include only if you want DNS filtering.

---

## 9. Verify the whole system

Run the health audit script — it checks memory, storage, listening ports (22, 53, 8080, 8096, 1883, 2283), and Tailscale status:

```bash
./scripts/verify_health.sh
```

---

## 10. Cold boot & recovery runbook

After an extended shutdown (from ARCHITECTURE.md §5):

1. Connect Ethernet, external HDD (USB 3.0 blue port), and power. Boot with the lid **open**.
2. Verify the drive mounted: `df -h | grep ExternalDrive`
3. Check core daemons: `sudo systemctl status docker` and `tailscale status`
4. Run `./scripts/verify_health.sh`

---

## Firewall reference

The full UFW rule set (applied by `init_server.sh`):

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp      # SSH
sudo ufw allow 8080/tcp    # CasaOS
sudo ufw allow 8096/tcp    # Jellyfin
sudo ufw allow 1883/tcp    # Mosquitto MQTT
sudo ufw allow 2283/tcp    # Immich
sudo ufw allow 53/tcp      # DNS
sudo ufw allow 53/udp      # DNS
sudo ufw enable
```
