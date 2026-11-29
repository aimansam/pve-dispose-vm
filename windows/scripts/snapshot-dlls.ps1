# ============================================================
# Snapshot Office DLLs for Patch Tuesday diffing
# Run BEFORE and AFTER applying Office updates
# Usage: .\snapshot-dlls.ps1 [-Label "pre-patch-2024-12"]
# ============================================================
param(
    [string]$Label = (Get-Date -Format "yyyy-MM-dd"),
    [string]$OutDir = "C:\BugBounty\office\snapshots"
)

$targetDlls = @(
    # Word
    "wwlib.dll",
    # Excel
    "excel.exe",
    # Shared Office
    "mso.dll",
    "mso20win32client.dll",
    "mso30win32client.dll",
    "mso40uiwin32client.dll",
    # RTF rendering
    "riched20.dll",
    # Outlook
    "outlook.exe",
    "olmapi32.dll",
    # PowerPoint
    "powerpnt.exe",
    # Graphics/rendering
    "ogl.dll",
    "oart.dll",
    "oartconv.dll",
    # VBA
    "vbe7.dll",
    # Equation editor (if present)
    "eqnedt32.exe"
)

$officePaths = @(
    "${env:ProgramFiles}\Microsoft Office\root\Office16",
    "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16",
    "${env:ProgramFiles}\Microsoft Office\Office16",
    "${env:CommonProgramFiles}\Microsoft Shared\Office16"
)

$snapshotDir = Join-Path $OutDir $Label
New-Item -ItemType Directory -Force -Path $snapshotDir | Out-Null

Write-Host "[*] Snapshotting Office DLLs to: $snapshotDir" -ForegroundColor Cyan
Write-Host ""

$found = 0
foreach ($dll in $targetDlls) {
    foreach ($path in $officePaths) {
        $fullPath = Join-Path $path $dll
        if (Test-Path $fullPath) {
            $dest = Join-Path $snapshotDir $dll
            Copy-Item $fullPath $dest -Force
            $ver = (Get-Item $fullPath).VersionInfo.FileVersion
            $size = [math]::Round((Get-Item $fullPath).Length / 1MB, 1)
            Write-Host "  [+] $dll ($ver, ${size}MB)" -ForegroundColor Green
            $found++
            break
        }
    }
}

# Also save version info to a text file
$infoFile = Join-Path $snapshotDir "_versions.txt"
"Snapshot: $Label" | Out-File $infoFile
"Date: $(Get-Date)" | Out-File $infoFile -Append
"" | Out-File $infoFile -Append

foreach ($f in (Get-ChildItem $snapshotDir -File | Where-Object Name -ne "_versions.txt")) {
    $ver = $f.VersionInfo.FileVersion
    $hash = (Get-FileHash $f.FullName -Algorithm SHA256).Hash.Substring(0, 16)
    "$($f.Name) | $ver | $hash" | Out-File $infoFile -Append
}

Write-Host ""
Write-Host "[*] Done. $found files snapshotted to $snapshotDir" -ForegroundColor Green
Write-Host "[*] Version info saved to _versions.txt" -ForegroundColor Green
