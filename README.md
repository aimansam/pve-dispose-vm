# pve-dispose-vm

Disposable VM provisioning scripts for Proxmox VE. Spin up a clean VM, run the setup script, do your work, destroy it.

## Platforms

| Folder | OS | Use Case |
|---|---|---|
| `windows/` | Windows 10/11 | Office RE, binary analysis, malware lab |

## Usage

### Windows VM

1. Create a Windows VM in Proxmox
2. Enable OpenSSH on the VM:
   ```powershell
   # Run as Admin on the Windows VM
   powershell -ExecutionPolicy Bypass -File .\windows\01-enable-ssh.ps1
   ```
3. From your host, provision everything over SSH:
   ```bash
   ./windows/setup.sh <IP> <USER> <PASSWORD>
   ```

4. Install Office (M365 dev tenant or existing license)
5. Snapshot Office DLLs for patch diffing:
   ```powershell
   powershell -File C:\BugBounty\office\tools\scripts\snapshot-dlls.ps1 -Label baseline
   ```

### What Gets Installed

- **RE Tools**: Ghidra, x64dbg, Sysinternals Suite, 7-Zip
- **Dev**: Python 3.12 (oletools, python-docx, openpyxl, pefile), Git, VS Build Tools
- **Config**: Microsoft symbol server, page heap for Office processes, WER crash dump collection
- **Workspace**: `C:\BugBounty\office\` with snapshots, crashdumps, targets, writeups
