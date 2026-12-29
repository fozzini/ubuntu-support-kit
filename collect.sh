#!/bin/bash
# Collects the information a support engineer asks for first. Read-only.
# Usage: ./collect.sh [folder]     Creates support-<machine>-<date>.tar.gz there (default: current folder).
# Run with sudo to get the disk health and the complete logs.
set -uo pipefail
export LC_ALL=C
umask 077   # the report is private: only its owner can read it
out=${1:-.}
name=support-$(uname -n)-$(date +%Y%m%d-%H%M%S)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/$name"

run() { # file, command...
    local file=$work/$name/$1
    shift
    {
        printf '### %s\n' "$*"
        if command -v "$1" >/dev/null; then timeout 30 "$@" 2>&1 || echo "(exit code $?)"; else echo "(not installed)"; fi
        echo
    } >> "$file"
}

echo "[1/6] System"
run system.txt cat /etc/os-release
run system.txt uname -a
run system.txt uptime
run system.txt free -h
run system.txt lscpu
if [ -f /var/run/reboot-required ]; then echo "Restart needed to finish an update" >> "$work/$name/system.txt"; fi

echo "[2/6] Network"
run network.txt ip address
run network.txt ip route
run network.txt ip neighbour
run network.txt resolvectl status
run network.txt ss -tuln
gateway=$(ip route show default 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "via") {print $(i + 1); exit}}')
if [ -n "$gateway" ]; then run network.txt ping -c 4 "$gateway"; fi
run network.txt getent hosts ubuntu.com

echo "[3/6] Disks"
run disks.txt df -hT
run disks.txt lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
if [ "$(id -u)" -eq 0 ]; then
    while read -r disk; do run disks.txt smartctl -H -A "$disk"; done \
        < <(lsblk -dnpo NAME,TYPE | awk '$2 == "disk" && $1 !~ /zram/ {print $1}')
fi

echo "[4/6] Hardware and drivers"
run hardware.txt lspci -k
run hardware.txt lsusb
run hardware.txt lsmod

echo "[5/6] Services and updates"
run services.txt systemctl --failed --no-pager
run services.txt systemctl list-timers --no-pager
run updates.txt apt list --upgradable
run updates.txt tail -n 40 /var/log/apt/history.log

echo "[6/6] Errors of the last 7 days"
run errors.txt journalctl -p err --since "7 days ago" -n 500 --no-pager
run errors.txt dmesg --level=err,warn

if ! mkdir -p "$out" || ! tar -czf "$out/$name.tar.gz" -C "$work" "$name"; then
    echo "Cannot write in $out" >&2
    exit 1
fi
# With sudo, give the report to the person who ran it
if [ -n "${SUDO_UID:-}" ]; then chown "$SUDO_UID:${SUDO_GID:-}" "$out/$name.tar.gz"; fi
echo "Done: $out/$name.tar.gz"
echo "Read the files before you send them: they contain the machine name, user names and IP addresses."
