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
