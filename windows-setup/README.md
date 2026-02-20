# Windows Setup - VIT 4.0 Evil Twin

If you're on **Windows** (no Kali VM), use one of these methods to create the "VIT 4.0" WiFi network.

## Method 1: Windows Mobile Hotspot (Recommended)

Most Windows 10/11 PCs support this:

1. **Open Settings** → Network & Internet → Mobile hotspot
2. **Edit** → Set:
   - Network name: `VIT 4.0`
   - Network password: any password (e.g. `vit4portal`)
3. **Turn ON** Mobile hotspot
4. **Run the server** (in project folder):
   ```
   npm start
   ```
   Or with admin (for port 80): Right-click Command Prompt → Run as administrator, then `npm start`
5. **Connect** your phone to "VIT 4.0"
6. **Open captive portal**: Go to `http://192.168.137.1` (common gateway) or check Settings → Mobile hotspot for the IP

**Note:** Captive portal may not auto-popup on Windows hotspot. Manually open the gateway IP in your browser.

## Method 2: netsh Hosted Network (Legacy)

If your adapter supports it:

1. **Run as Administrator**: Right-click PowerShell → Run as administrator
2. Navigate to project: `cd "path\to\New folder"`
3. Run: `.\windows-setup\start-hotspot.ps1`
4. In another terminal: `npm start`

## Gateway IP

When using Windows hotspot, the gateway is typically:
- `192.168.137.1` (most common)
- `192.168.173.1` (alternative)

Check: `ipconfig` and look for the "Local Area Connection*" or hotspot adapter.
