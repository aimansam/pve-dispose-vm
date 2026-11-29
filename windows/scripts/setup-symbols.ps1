# ============================================================
# Configure Microsoft Symbol Server for WinDbg / debugging
# ============================================================

$symPath = "C:\Symbols"
New-Item -ItemType Directory -Force -Path $symPath | Out-Null

# Set environment variable for symbol path
$symSrv = "srv*$symPath*https://msdl.microsoft.com/download/symbols"
[Environment]::SetEnvironmentVariable("_NT_SYMBOL_PATH", $symSrv, "Machine")
$env:_NT_SYMBOL_PATH = $symSrv

Write-Host "[*] Symbol path set: $symSrv" -ForegroundColor Cyan

# Enable page heap for Office processes (crash analysis)
$officeProcs = @("winword", "excel", "powerpnt", "outlook", "msaccess")
foreach ($proc in $officeProcs) {
    $regPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$proc.exe"
    New-Item -Path $regPath -Force | Out-Null
    New-ItemProperty -Path $regPath -Name "GlobalFlag" -Value 0x02000000 -PropertyType DWord -Force | Out-Null
    Write-Host "  [+] Page heap enabled for $proc.exe" -ForegroundColor Green
}

# Configure WER (Windows Error Reporting) to save crash dumps locally
$werPath = "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\LocalDumps"
New-Item -Path $werPath -Force | Out-Null
New-ItemProperty -Path $werPath -Name "DumpFolder" -Value "C:\BugBounty\office\crashdumps" -PropertyType ExpandString -Force | Out-Null
New-ItemProperty -Path $werPath -Name "DumpCount" -Value 50 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $werPath -Name "DumpType" -Value 2 -PropertyType DWord -Force | Out-Null
New-Item -ItemType Directory -Force -Path "C:\BugBounty\office\crashdumps" | Out-Null

Write-Host "[*] WER configured to save full dumps to C:\BugBounty\office\crashdumps" -ForegroundColor Cyan
Write-Host "[*] Done. Reboot recommended for page heap to take effect." -ForegroundColor Green
