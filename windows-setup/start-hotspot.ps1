# Evil Twin - Windows Hotspot Script
# Run as Administrator: Right-click PowerShell -> Run as Administrator
# Requires: netsh hosted network support (some adapters have this deprecated)

$SSID = "VIT 4.0"
$Password = "vit4portal"   # Clients need this to connect

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Evil Twin - VIT 4.0 Windows Setup" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Check if running as admin
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "ERROR: Run this script as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell -> Run as administrator" -ForegroundColor Yellow
    exit 1
}

# Check hosted network support
$drivers = netsh wlan show drivers 2>$null
if ($drivers -notmatch "Hosted network supported\s*:\s*Yes") {
    Write-Host ""
    Write-Host "Your WiFi adapter does not support 'Hosted network' (Microsoft deprecated this)." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "ALTERNATIVE - Use Windows Mobile Hotspot:" -ForegroundColor Cyan
    Write-Host "1. Open Settings -> Network & Internet -> Mobile hotspot" -ForegroundColor White
    Write-Host "2. Set Network name to: VIT 4.0" -ForegroundColor White
    Write-Host "3. Set Network password (any password)" -ForegroundColor White
    Write-Host "4. Turn ON Mobile hotspot" -ForegroundColor White
    Write-Host "5. In another terminal run: npm start" -ForegroundColor White
    Write-Host ""
    Write-Host "After connecting, open: http://192.168.137.1 (or check Settings for gateway IP)" -ForegroundColor Yellow
    exit 0
}

# Configure hosted network
Write-Host "[1/3] Configuring hotspot SSID: $SSID"
netsh wlan set hostednetwork mode=allow ssid="$SSID" key=$Password keyUsage=persistent
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to configure hosted network" -ForegroundColor Red
    exit 1
}

# Start hosted network
Write-Host "[2/3] Starting VIT 4.0 hotspot..."
netsh wlan start hostednetwork
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to start. Try: netsh wlan stop hostednetwork, then run this again" -ForegroundColor Red
    exit 1
}

Write-Host "[3/3] Hotspot is broadcasting!" -ForegroundColor Green
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  VIT 4.0 is now visible!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. In a NEW terminal: cd to project folder" -ForegroundColor White
Write-Host "2. Run: npm start  (or: node server.js)" -ForegroundColor White
Write-Host "3. Connect phone/laptop to 'VIT 4.0' (password: $Password)" -ForegroundColor White
Write-Host "4. Open: http://192.168.173.1 or http://192.168.137.1" -ForegroundColor White
Write-Host ""
Write-Host "Admin credentials: http://localhost/admin/credentials" -ForegroundColor Cyan
Write-Host ""
