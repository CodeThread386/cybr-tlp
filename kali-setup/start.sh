#!/bin/bash
# Evil Twin - Kali VM Startup Script
# Run with: sudo ./start.sh
#
# BEFORE RUNNING: Edit these variables to match your setup
# Run 'iwconfig' to find AP interface (USB adapter)
# Run 'ip link show' to find internet interface (usually eth0 or ens33)

AP_INTERFACE="wlan0"      # USB WiFi adapter (for VIT 4.0)
INTERNET_INTERFACE="eth0" # VM's connection to host (usually eth0 or ens33)
GATEWAY_IP="10.0.0.1"

echo "=========================================="
echo "  Evil Twin - VIT 4.0 Setup"
echo "=========================================="

# Verify interfaces exist
if ! ip link show "$AP_INTERFACE" &>/dev/null; then
    echo "ERROR: AP interface '$AP_INTERFACE' not found!"
    echo "Run 'iwconfig' or 'ip link show' to find your USB WiFi adapter name."
    echo "Common names: wlan0, wlan1, wlp2s0"
    exit 1
fi
if ! ip link show "$INTERNET_INTERFACE" &>/dev/null; then
    echo "WARNING: Internet interface '$INTERNET_INTERFACE' not found."
    echo "If using bridged/NAT, try: eth0, ens33, enp0s3"
fi

echo "AP Interface: $AP_INTERFACE (OK)"
echo "Internet Interface: $INTERNET_INTERFACE"
echo "Gateway IP: $GATEWAY_IP"
echo "=========================================="

# Stop services that may interfere
echo "[1/6] Stopping NetworkManager..."
systemctl stop NetworkManager 2>/dev/null || true
systemctl stop wpa_supplicant 2>/dev/null || true
sleep 1

# Configure AP interface
echo "[2/6] Configuring $AP_INTERFACE..."
ip addr flush dev $AP_INTERFACE 2>/dev/null
ip addr add $GATEWAY_IP/24 dev $AP_INTERFACE
ip link set $AP_INTERFACE up
sleep 1

# Enable IP forwarding
echo "[3/6] Enabling IP forwarding..."
sysctl -w net.ipv4.ip_forward=1 2>/dev/null || true

# NAT for internet sharing
echo "[4/6] Setting up NAT..."
iptables -t nat -F 2>/dev/null
iptables -t nat -A POSTROUTING -o $INTERNET_INTERFACE -j MASQUERADE 2>/dev/null

# Start hostapd (run in background)
echo "[5/6] Starting hostapd (VIT 4.0 AP)..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hostapd -B "$SCRIPT_DIR/hostapd.conf"
if [ $? -ne 0 ]; then
    echo "ERROR: hostapd failed to start!"
    echo "Check: 1) USB adapter supports AP mode: iw list | grep -A5 'Supported interface modes'"
    echo "       2) No other process is using $AP_INTERFACE"
    exit 1
fi
sleep 2

# Start dnsmasq
echo "[6/6] Starting dnsmasq..."
dnsmasq -C "$SCRIPT_DIR/dnsmasq.conf" --no-daemon &
DNSMASQ_PID=$!

echo ""
echo "=========================================="
echo "  VIT 4.0 is now broadcasting!"
echo "  Run the Node server in another terminal:"
echo "  cd /path/to/project && sudo node server.js"
echo ""
echo "  Admin: http://$GATEWAY_IP/admin/credentials"
echo "=========================================="
echo ""
echo "Press Ctrl+C to stop hostapd and dnsmasq..."

# Wait and cleanup on exit
cleanup() {
    echo ""
    echo "Stopping hostapd and dnsmasq..."
    pkill -f "hostapd.*hostapd.conf" 2>/dev/null
    kill $DNSMASQ_PID 2>/dev/null
    exit 0
}
trap cleanup INT TERM
wait
