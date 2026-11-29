#!/bin/bash
# ============================================================
# Provision a disposable Windows VM over SSH
# Usage: ./windows/setup.sh <IP> <USER> <PASSWORD>
# ============================================================
set -e

IP="${1:?Usage: $0 <IP> <USER> <PASSWORD>}"
USER="${2:?Usage: $0 <IP> <USER> <PASSWORD>}"
PASS="${3:?Usage: $0 <IP> <USER> <PASSWORD>}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

SSH="sshpass -p ${PASS} ssh -o StrictHostKeyChecking=no ${USER}@${IP}"
SCP="sshpass -p ${PASS} scp -o StrictHostKeyChecking=no"

run() {
    echo "[*] $1"
    shift
    $SSH "$@"
}

echo "============================================"
echo " pve-dispose-vm: Windows provisioner"
echo " Target: ${USER}@${IP}"
echo "============================================"
echo ""

# --- Test connection ---
run "Testing SSH connection..." "whoami"
echo ""

# --- Install Chocolatey ---
run "Installing Chocolatey..." \
    "powershell -Command \"Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))\""

CHOCO='C:\ProgramData\chocolatey\bin\choco'

# --- Install tools ---
run "Installing core tools (7zip, Git, Python 3.12)..." \
    "${CHOCO} install -y --no-progress 7zip python312 git"

run "Installing RE tools (Ghidra, x64dbg, Sysinternals)..." \
    "${CHOCO} install -y --no-progress ghidra x64dbg.portable sysinternals"

run "Installing build tools (VS 2022 C++)..." \
    "${CHOCO} install -y --no-progress visualstudio2022buildtools visualstudio2022-workload-vctools"

# --- Python packages ---
run "Installing Python analysis packages..." \
    "C:\\Python312\\python.exe -m pip install --quiet oletools python-docx openpyxl python-pptx pefile"

# --- Create workspace ---
run "Creating workspace directories..." \
    "mkdir C:\\BugBounty\\office\\tools\\scripts && mkdir C:\\BugBounty\\office\\snapshots && mkdir C:\\BugBounty\\office\\crashdumps && mkdir C:\\BugBounty\\office\\targets && mkdir C:\\BugBounty\\office\\writeups && mkdir C:\\BugBounty\\office\\samples"

# --- Upload scripts ---
echo "[*] Uploading scripts..."
$SCP \
    "${SCRIPT_DIR}/scripts/snapshot-dlls.ps1" \
    "${SCRIPT_DIR}/scripts/setup-symbols.ps1" \
    "${SCRIPT_DIR}/scripts/gen_minimal_docx.py" \
    "${SCRIPT_DIR}/scripts/gen_minimal_xlsx.py" \
    "${USER}@${IP}:C:/BugBounty/office/tools/scripts/"

# --- Configure symbols + page heap + WER ---
run "Configuring symbol server, page heap, and crash dumps..." \
    "powershell -ExecutionPolicy Bypass -File C:\\BugBounty\\office\\tools\\scripts\\setup-symbols.ps1"

# --- Install Office 365 via ODT ---
echo "[*] Installing Office 365 ProPlus..."
$SSH "powershell -Command \"New-Item -ItemType Directory -Force -Path C:\\ODT | Out-Null\""

echo "[*] Uploading Office config..."
$SCP "${SCRIPT_DIR}/scripts/office-config.xml" "${USER}@${IP}:C:/ODT/config.xml"

run "Downloading Office Deployment Tool..." \
    "powershell -Command \"Invoke-WebRequest -Uri 'https://officecdn.microsoft.com/pr/wsus/setup.exe' -OutFile 'C:\\ODT\\setup.exe'\""

run "Downloading Office files (this takes a few minutes)..." \
    "C:\\ODT\\setup.exe /download C:\\ODT\\config.xml"

run "Installing Office (this takes a few minutes)..." \
    "C:\\ODT\\setup.exe /configure C:\\ODT\\config.xml"

# --- Baseline DLL snapshot ---
run "Taking baseline DLL snapshot..." \
    "powershell -ExecutionPolicy Bypass -File C:\\BugBounty\\office\\tools\\scripts\\snapshot-dlls.ps1 -Label baseline"

echo ""
echo "============================================"
echo " SETUP COMPLETE"
echo "============================================"
echo ""
echo " Office:       C:\\Program Files\\Microsoft Office\\root\\Office16\\"
echo " Workspace:    C:\\BugBounty\\office\\"
echo " Snapshots:    C:\\BugBounty\\office\\snapshots\\baseline\\"
echo " Ghidra:       C:\\ProgramData\\chocolatey\\lib\\ghidra\\tools\\"
echo " x64dbg:       C:\\ProgramData\\chocolatey\\lib\\x64dbg.portable\\tools\\"
echo " Python:       C:\\Python312\\python.exe"
echo " Sysinternals: C:\\ProgramData\\chocolatey\\lib\\sysinternals\\tools\\"
echo " Symbols:      C:\\Symbols"
echo " Crash dumps:  C:\\BugBounty\\office\\crashdumps\\"
echo ""
