# Scripts

This directory contains the main scripts for the Screenshot to Telegram skill.

## Files

### screenshot-to-telegram.sh (Linux/macOS)

The main script that finds the latest screenshot and sends it to Telegram.

**Usage:**
```bash
bash screenshot-to-telegram.sh [chat_id]
```

**Requirements:**
- bash
- curl
- jq (optional, for better JSON parsing)

### screenshot-to-telegram.ps1 (Windows)

PowerShell version for Windows users.

**Usage:**
```powershell
.\screenshot-to-telegram.ps1 [-ChatId <string>]
```

**Requirements:**
- PowerShell 5.1+
- curl (included in Windows 10+)

### cleanup-screenshots.sh

Cleanup old screenshots to save disk space.

**Usage:**
```bash
bash cleanup-screenshots.sh [max_age_minutes]
```

**Default:** Removes screenshots older than 5 minutes.

### install.sh

Installation script for Linux/macOS.

**Usage:**
```bash
bash install.sh
```

## Platform Notes

### Linux

All scripts work out of the box. Install dependencies:
```bash
sudo apt install curl jq
```

### macOS

All scripts work with bash (pre-installed). Install dependencies:
```bash
brew install curl jq
```

### Windows

**Option 1: WSL (Recommended)**
Use bash scripts via WSL.

**Option 2: Git Bash**
Use bash scripts via Git Bash.

**Option 3: PowerShell**
Use the PowerShell script.

## Troubleshooting

### Permission Denied

Make scripts executable:
```bash
chmod +x *.sh
```

### Line Ending Issues (Windows)

If scripts fail on Windows, convert line endings:
```bash
dos2unix *.sh
```

Or set Git to handle line endings:
```bash
git config --global core.autocrlf input
```