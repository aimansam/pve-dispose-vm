# ============================================================
# Step 1: Run this on the Windows VM (Admin PowerShell)
# Enables OpenSSH Server, firewall rule, sets PowerShell as default shell
# ============================================================

Write-Host "[*] Installing OpenSSH Server..." -ForegroundColor Cyan
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction SilentlyContinue

Write-Host "[*] Starting SSH service..." -ForegroundColor Cyan
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic

Write-Host "[*] Setting default shell to PowerShell..." -ForegroundColor Cyan
New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell `
    -Value "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
    -PropertyType String -Force | Out-Null

Write-Host "[*] Adding firewall rule for SSH..." -ForegroundColor Cyan
netsh advfirewall firewall add rule name=sshd dir=in action=allow protocol=TCP localport=22

Write-Host "[*] Disabling firewall (lab VM only)..." -ForegroundColor Yellow
netsh advfirewall set allprofiles state off

$ip = (Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.InterfaceAlias -notlike "*Loopback*" -and $_.IPAddress -ne "127.0.0.1" } |
    Select-Object -First 1).IPAddress

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host " SSH READY" -ForegroundColor Green
Write-Host " IP:   $ip" -ForegroundColor Green
Write-Host " User: $env:USERNAME" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "Now run from your host:" -ForegroundColor Cyan
Write-Host "  ./windows/setup.sh $ip $env:USERNAME <password>" -ForegroundColor White
