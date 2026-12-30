#!/bin/bash

# BaSysM - SYSTEM MAINTENANCE AND DIAGNOSTICS SCRIPT
# Description: Updates packages, cleans cache and removes orphaned dependencies

#-----------------------------------------------------------------------------#

RED='\033[0;31m'
YELLOW='\033[0;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo "================================"
echo "=== SECTION 1: MAINTENANCE ==="
echo "================================"
echo ""
echo "Starting system maintenance..."
echo ""

# 1. Update package lists
echo "[1/6] Updating package lists..."
sudo apt update -y
echo ""

# 2. Upgrade installed packages
echo "[2/6] Upgrading packages..."
sudo apt upgrade -y
echo ""

# 3. Clean old package cache
echo "[3/6] Cleaning package cache..."
sudo apt autoclean -y
echo ""

# 4. Remove orphaned dependencies
echo "[4/6] Removing unused dependencies..."
sudo apt autoremove -y
echo ""

# 5. Update installed Flatpak packages
echo "[5/6] Updating Flatpak packages..."
flatpak update -y
echo ""

# 6. Remove unused Flatpak packages
echo "[6/6] Removing unused Flatpak packages..."
flatpak uninstall --unused -y
echo ""
echo ""

echo "=============================="
echo "=== SECTION 2: DIAGNOSTICS ==="
echo "=============================="
echo ""

# 1. Disk space
echo "(DISK) Checking available disk space..."
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 90 ]; then
    echo -e "[${RED}X${NC}] CRITICAL ALERT: Disk at ${DISK_USAGE}% - You need to free up disk space!"
elif [ "$DISK_USAGE" -gt 80 ]; then
    echo -e "[${YELLOW}!${NC}] WARNING: Disk at ${DISK_USAGE}% - Consider cleaning up large files :/"
else
    echo -e "[${GREEN}OK${NC}] Disk at ${DISK_USAGE}% - Healthy space :D"
fi
echo ""

# 2. Temperature
echo "(TEMPERATURE) Checking thermal sensors..."
if command -v sensors &> /dev/null; then
    MAX_TEMP=$(sensors 2>/dev/null | grep -E "Core|Tctl|Package" | awk '{print $3}' | sed 's/+//;s/°C//' | sort -n | tail -1)
    if [ -n "$MAX_TEMP" ]; then
        TEMP_INT=${MAX_TEMP%.*}
        if [ "$TEMP_INT" -gt 85 ]; then
            echo -e "[${RED}X${NC}] CRITICAL: ${MAX_TEMP}°C - Clean the dust or replace the thermal paste!"
        elif [ "$TEMP_INT" -gt 70 ]; then
            echo -e "[${YELLOW}!${NC}] WARNING: ${MAX_TEMP}°C - Improve airflow :/"
        else
            echo -e "[${GREEN}OK${NC}] ${MAX_TEMP}°C - Safe range :D"
        fi
    else
        echo -e "[${YELLOW}!${NC}] Could not read sensors :("
    fi
else
    echo -e "[${YELLOW}!${NC}] Install: <sudo apt install lm-sensors>, then run: <sensors-detect>"
fi
echo ""

# 3. Errors from the current boot
echo "(LOGS) Checking errors in the current session..."
BOOT_ERRORS=$(sudo journalctl -b -p err --no-pager 2>/dev/null | wc -l)
if [ "$BOOT_ERRORS" -gt 20 ]; then
    echo -e "[${RED}X${NC}] WARNING: $BOOT_ERRORS errors this boot"
    echo "Check with: sudo journalctl -b -p err"
elif [ "$BOOT_ERRORS" -gt 0 ]; then
    echo -e "[${GREEN}OK${NC}] Only $BOOT_ERRORS errors (probably minor)"
    echo "Check with: sudo journalctl -b -p err"
else
    echo -e "[${GREEN}OK${NC}] No errors this boot :D"
fi
echo ""

# 4. Failed services
echo "(SERVICES) Checking service status..."
FAILED_SERVICES=$(systemctl --failed --no-legend 2>/dev/null | wc -l)
if [ "$FAILED_SERVICES" -gt 0 ]; then
    echo -e "[${YELLOW}!${NC}] WARNING: $FAILED_SERVICES failed services:"
    systemctl --failed --no-pager
else
    echo -e "[${GREEN}OK${NC}] All services started successfully"
fi
echo ""
