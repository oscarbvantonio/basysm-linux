# BaSysM (Basic System Maintenance)

A Bash script that automates routine maintenance tasks on Linux systems
(Debian, Ubuntu and derivatives) and performs a quick system health check,
with color-coded status output.

## Features

### Automated Maintenance
- Updates package lists and upgrades installed packages (`apt`)
- Cleans the `apt` cache and removes orphaned dependencies
- Updates Flatpak packages and removes unused ones (if Flatpak is installed)

### System Diagnostics
- **Disk usage:** checks the root partition; warns above 80% (critical above 90%)
- **Thermal monitoring:** reads CPU temperature sensors; warns above 70°C (critical above 85°C)
- **Log analysis:** counts errors (priority `err` or higher) in the current boot via `journalctl`
- **Service status:** detects failed `systemd` services

## Requirements
- Debian, Ubuntu or a derivative distribution
- `sudo` privileges (used internally for `apt` and `journalctl`)
- `lm-sensors` for temperature readings (the script prints install instructions if missing)
- Flatpak (optional)

## Usage
1. Clone this repository or download `basysm.sh`:
   ```bash
   git clone https://github.com/<your-username>/BaSysM.git
   cd BaSysM
   ```
2. Grant execute permissions:
   ```bash
   chmod +x basysm.sh
   ```
3. Run it:
   ```bash
   ./basysm.sh
   ```

## Example output
```text
[OK] Disk at 42% - Healthy space :D
[!] WARNING: 74.0°C - Improve airflow :/
[OK] No errors this boot :D
[OK] All services started successfully
```

## Tips
- Run it after logging in for accurate sensor and session readings.
- Inspect boot errors in detail with: `sudo journalctl -b -p err`
