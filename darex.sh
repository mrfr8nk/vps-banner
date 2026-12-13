
cat > /root/install-mrfrank-dashboard.sh <<'INSTALLER'
#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
    echo "Run this installer as root."
    exit 1
fi

DIR="/etc/update-motd.d"
SCRIPT="$DIR/99-mrfrank-dashboard"

echo "Installing MR FRANK VPS dashboard..."

# Back up existing MOTD
cp -a /etc/motd "/etc/motd.backup.$(date +%Y%m%d%H%M%S)" 2>/dev/null || true

# Disable Ubuntu's default MOTD scripts
for f in "$DIR"/*; do
    [ -e "$f" ] || continue
    [ "$(basename "$f")" = "99-mrfrank-dashboard" ] && continue
    chmod -x "$f" 2>/dev/null || true
done

# Remove static Ubuntu/Solare welcome messages
: > /etc/motd

# Create custom dashboard
cat > "$SCRIPT" <<'DASHBOARD'
#!/bin/bash

GREEN='\033[0;32m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
YELLOW='\033[1;33m'
RESET='\033[0m'

HOST=$(hostname)
OS=$(. /etc/os-release && echo "$PRETTY_NAME")
UPTIME=$(uptime -p)
CPU=$(lscpu | awk -F: '/Model name/ {sub(/^[ \t]+/, "", $2); print $2; exit}')
CORES=$(nproc)
LOAD=$(awk '{print $1 " / " $2 " / " $3}' /proc/loadavg)

read RAM_USED RAM_TOTAL RAM_PERCENT < <(
    free -m | awk '/Mem:/ {printf "%.1fG %.1fG %.0f", $3/1024, $2/1024, $3/$2*100}'
)

read DISK_USED DISK_TOTAL DISK_PERCENT < <(
    df -hP / | awk 'NR==2 {printf "%s %s %s", $3, $2, $5}'
)

# Detect public IP with a short timeout
PUBLIC_IP=$(curl -4 -s --max-time 2 https://api.ipify.org 2>/dev/null || true)
[ -z "$PUBLIC_IP" ] && PUBLIC_IP="Unavailable"

make_bar() {
    local percent=${1%\%}
    [[ "$percent" =~ ^[0-9]+$ ]] || percent=0
    (( percent > 100 )) && percent=100
    local filled=$((percent / 5))
    local empty=$((20 - filled))
    printf "["
    for ((i=0; i<filled; i++)); do printf "#"; done
    for ((i=0; i<empty; i++)); do printf "-"; done
    printf "] %s%%" "$percent"
}

echo -e "${CYAN}"
cat <<'ART'
 __  __ ____      ______ ____    _    _   _ _  __
|  \/  |  _ \    |  ____|  _ \  / \  | \ | | |/ /
| |\/| | |_) |   | |__  | |_) |/ _ \ |  \| | ' /
| |  | |  _ <    |  __| |  _ </ ___ \| |\  | . \
|_|  |_|_| \_\   |_|    |_| \_/_/   \_\_| \_|_|\_\
ART

echo -e "${RESET}"
echo -e "${GREEN}          M R   F R A N K   V P S${RESET}"
echo -e "${WHITE}======================================================${RESET}"
echo -e "${GREEN}  SERVER STATUS:${RESET} ONLINE"
echo -e "${CYAN}  HOSTNAME:${RESET}      $HOST"
echo -e "${CYAN}  OPERATING SYS:${RESET} $OS"
echo -e "${CYAN}  PUBLIC IP:${RESET}     $PUBLIC_IP"
echo -e "${CYAN}  DATE:${RESET}          $(date '+%d %B %Y | %H:%M:%S %Z')"
echo -e "${CYAN}  UPTIME:${RESET}        $UPTIME"
echo -e "${WHITE}------------------------------------------------------${RESET}"
echo -e "${YELLOW}  CPU:${RESET}           $CPU"
echo -e "${YELLOW}  CPU CORES:${RESET}     $CORES"
echo -e "${YELLOW}  SYSTEM LOAD:${RESET}   $LOAD"
echo -e "${WHITE}------------------------------------------------------${RESET}"
echo -e "${CYAN}  RAM USAGE:${RESET}     $RAM_USED / $RAM_TOTAL"
echo -e "  $(make_bar "$RAM_PERCENT")"
echo -e "${CYAN}  DISK USAGE:${RESET}    $DISK_USED / $DISK_TOTAL"
echo -e "  $(make_bar "$DISK_PERCENT")"
echo -e "${WHITE}======================================================${RESET}"
echo -e "${GREEN}          POWERED BY MR FRANK OFC${RESET}"
echo -e "${CYAN}       YOUR SERVER. YOUR INFRASTRUCTURE.${RESET}"
echo -e "${WHITE}======================================================${RESET}"
echo
DASHBOARD

chmod 755 "$SCRIPT"

echo
echo "Testing dashboard..."
bash "$SCRIPT"

echo
echo "Installation complete!"
echo "Reconnect to SSH to see your MR FRANK VPS dashboard."
INSTALLER

chmod +x /root/install-mrfrank-dashboard.sh
bash /root/install-mrfrank-dashboard.sh
