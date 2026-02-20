# Complete Setup Guide — Evil Twin Captive Portal

This document describes the full process to download, install, and run the Evil Twin WiFi captive portal project on your local machine.

---

## What This Project Does

This is a **campus WiFi portal replica** for cybersecurity demos. It:

- Broadcasts a WiFi network named **VIT 4.0**
- Presents a fake login page when devices connect
- Captures credentials (username/password) submitted through the form
- Redirects users to a fake “Access Granted” page after login

**Important:** Use only for authorized security workshops and demos.

---

## Prerequisites

| Requirement | Details |
|-------------|---------|
| **Node.js** | v14 or later ([nodejs.org](https://nodejs.org)) |
| **npm** | Comes with Node.js |
| **WiFi adapter** | For Kali: USB WiFi adapter that supports AP (access point) mode |

---

## Step 1: Download the Project

### Option A: Clone with Git

```bash
git clone https://github.com/CodeThread386/cyber-tlp-pro.git
cd cyber-tlp-pro
```

### Option B: Download ZIP

1. Go to the project’s GitHub page
2. Click **Code** → **Download ZIP**
3. Extract the ZIP
4. Open a terminal in the extracted folder

---

## Step 2: Install Dependencies

From the project root:

```bash
npm install
```

This installs Express, body-parser, and other dependencies from `package.json`.

---

## Step 3: Choose Your Setup

Choose based on your OS and hardware:

- **Windows** → Section A (no Kali VM)
- **Kali Linux** (VM or live USB) with USB WiFi adapter → Section B

---

## Section A: Running on Windows

On Windows, the Node server runs on your PC and you use **Windows Mobile Hotspot** to create the “VIT 4.0” WiFi.

### A1. Create the WiFi Hotspot

1. Open **Settings** (Win + I)
2. Go to **Network & Internet** → **Mobile hotspot**
3. Click **Edit**
4. Set:
   - **Network name:** `VIT 4.0`
   - **Network password:** Any password (e.g. `vit4portal`)
5. Turn the Mobile hotspot **ON**

### A2. Start the Server

**Option 1 — Port 80 (recommended for captive portal behavior)**  
Run as Administrator:

1. Right-click **Command Prompt** or **PowerShell**
2. Choose **Run as administrator**
3. Navigate to the project folder and run:

```bash
cd path\to\cyber-tlp-pro
npm install
npm start
```

**Option 2 — Port 8080 (no admin rights)**

```bash
cd path\to\cyber-tlp-pro
npm install
PORT=8080 npm start
```

If using port 8080, clients must use `http://<gateway-ip>:8080` to reach the portal.

### A3. Connect and Test

1. Connect your phone (or another device) to **VIT 4.0**
2. Open a browser and go to one of:
   - `http://192.168.137.1`
   - `http://192.168.173.1` (some Windows versions)

To find the exact gateway IP: run `ipconfig` and check the hotspot/adapter’s “Default Gateway”.

3. The Pronto-style login page should load
4. Enter any username and password and click **Login**
5. You should see the “Access Granted” page

### A4. View Captured Credentials (Windows)

From a browser on the same PC as the server:

```
http://localhost/admin/credentials
```

Or from another device on the hotspot:

```
http://192.168.137.1/admin/credentials
```

---

## Section B: Running on Kali Linux (Full Setup)

On Kali, hostapd and dnsmasq create the WiFi AP and DNS hijacking, so the captive portal can open automatically on connected devices.

### B1. Requirements

- Kali Linux (VM or live USB)
- USB WiFi adapter connected and passed through to Kali
- Host connected to the internet (for VM NAT/bridged networking)

### B2. Install Tools

```bash
sudo apt update
sudo apt install -y hostapd dnsmasq nodejs npm
```

### B3. Find Interface Names

```bash
ip link show
iwconfig
```

Typical values:

- **AP interface:** `wlan0` or `wlan1` (USB WiFi adapter)
- **Internet interface:** `eth0` or `ens33` (VM’s main NIC)

### B4. Configure the Script

Edit `kali-setup/start.sh` and set:

```bash
AP_INTERFACE="wlan0"      # Your USB adapter
INTERNET_INTERFACE="eth0" # Your internet-facing NIC
```

If your AP interface is different (e.g. `wlan1`), also update `hostapd.conf` and `dnsmasq.conf` accordingly.

### B5. Start the WiFi Access Point

```bash
cd kali-setup
chmod +x start.sh
sudo ./start.sh
```

Leave this running. You should see “VIT 4.0 is now broadcasting!”.

### B6. Start the Node Server

Open a **second terminal**:

```bash
cd /path/to/cyber-tlp-pro
npm install
sudo node server.js
```

`sudo` is needed for port 80 on most Linux setups.

### B7. Test

1. Connect your phone to **VIT 4.0**
2. The captive portal should open in the browser automatically
3. The URL should look like:  
   `http://phc.prontonetworks.com/cgi-bin/authlogin?URI=http://detectportal.brave-http-only.com/`
4. Enter any username/password and submit
5. After “login”, you should see the success page with a Pronto-style URL

### B8. View Captured Credentials (Kali)

From the Kali machine:

```
http://10.0.0.1/admin/credentials
```

From another device on the VIT 4.0 network:

```
http://10.0.0.1/admin/credentials
```

---

## URLs You Will See

| Stage   | URL |
|---------|-----|
| **Login page**  | `http://phc.prontonetworks.com/cgi-bin/authlogin?URI=http://detectportal.brave-http-only.com/` |
| **Success page**| `http://phc.prontonetworks.com/cgi-bin/authlogin?URI=http://example.com` |
| **Admin** (credentials) | `http://<gateway-ip>/admin/credentials` |

On Kali, the gateway is `10.0.0.1`. On Windows hotspot, it is usually `192.168.137.1` or `192.168.173.1`.

---

## Troubleshooting

| Issue | What to try |
|-------|--------------|
| **Port 80 permission denied** | Run Node with `sudo`: `sudo node server.js` |
| **VIT 4.0 not visible (Kali)** | Check USB passthrough; run `iwconfig`; set `AP_INTERFACE` correctly in `start.sh` |
| **hostapd fails (Kali)** | Put interface in managed mode: `iwconfig wlan0 mode managed`, then retry; kill other WiFi processes (NetworkManager, wpa_supplicant) |
| **Captive portal doesn’t auto-open on Windows** | Open `http://192.168.137.1` manually in the browser |
| **Assets not loading (images, CSS)** | Ensure you’re using the gateway IP and that DNS/hijacking is working as intended (Kali setup) |

---

## Quick Reference

| Platform | Create hotspot | Start server |
|----------|----------------|--------------|
| **Windows** | Settings → Mobile hotspot → Name: VIT 4.0 | `npm start` (Admin for port 80) |
| **Kali**   | `cd kali-setup && sudo ./start.sh` | `sudo node server.js` (in another terminal) |

---

## Project Structure (Reference)

```
cyber-tlp-pro/
├── server.js              # Express server (captive portal + credential capture)
├── package.json           # Dependencies
├── public/
│   ├── index.html         # Login page
│   ├── success.html       # Access Granted page
│   └── WiFi Login Portal initial_files/   # Assets
├── kali-setup/            # Kali hostapd + dnsmasq configs
│   ├── start.sh           # AP startup script
│   ├── hostapd.conf
│   └── dnsmasq.conf
└── windows-setup/         # Windows hotspot scripts
```

---

**End of Setup Guide**
