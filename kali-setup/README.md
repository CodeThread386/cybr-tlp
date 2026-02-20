# Kali VM Setup - Evil Twin VIT 4.0

Config files and startup script for running the Evil Twin attack from Kali Linux (VM or Live USB).

## Prerequisites

1. **Kali VM** with USB WiFi adapter passed through
2. **Host** connected to internet (VM gets internet via NAT/bridged)
3. **Install tools** in Kali:
   ```bash
   sudo apt update
   sudo apt install -y hostapd dnsmasq nodejs npm
   ```

## Step 1: Find Your Interface Names

```bash
# List all interfaces
ip link show
iwconfig
```

- **AP interface** (USB adapter): Usually `wlan0` or `wlan1`
- **Internet interface** (VM's connection to host): Usually `eth0` or `ens33`

## Step 2: Edit Config Files

Edit `hostapd.conf` and `dnsmasq.conf` - change `wlan0` if your USB adapter has a different name.

Edit `start.sh` - set `AP_INTERFACE` and `INTERNET_INTERFACE` at the top.

## Step 3: Run the Setup

```bash
cd kali-setup
chmod +x start.sh
sudo ./start.sh
```

Leave this running. Open a **new terminal** and start the Node server:

```bash
cd /path/to/evil-twin-project
npm install
sudo node server.js
```

## Step 4: Test

1. Connect your phone to **VIT 4.0**
2. Captive portal should open automatically
3. Enter credentials
4. View captured data at: http://10.0.0.1/admin/credentials

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `wlan0` not found | Run `iwconfig` to find your USB adapter's interface name |
| No internet for clients | Check `INTERNET_INTERFACE` - use the VM's NIC that has internet |
| hostapd fails | Ensure USB adapter supports AP mode: `iw list \| grep "Supported interface modes"` |
| Port 80 permission denied | Run Node with `sudo`: `sudo node server.js` |
