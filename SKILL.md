---
name: screenshot-to-telegram
description: "Take screenshots and send them to Telegram chat."
version: 1.0.0
author: Your Name
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [screenshot, telegram, browser, automation, communication]
    related_skills: []
---

# Screenshot to Telegram

This skill captures browser screenshots using Playwright/CloakBrowser MCP and sends them directly to the current Telegram chat.

## When to Use

- User requests a screenshot of a webpage
- User asks to capture what's currently displayed in the browser
- User uses `/screenshot` command
- User says "screenshot", "capture", "SS" in Telegram

## Prerequisites

1. **Playwright MCP or CloakBrowser MCP** must be enabled in `config.yaml`
2. **Telegram Bot Token** must be configured in `.env` (TELEGRAM_BOT_TOKEN)
3. **curl** must be installed for sending files to Telegram
4. **jq** (optional) for JSON parsing

### Platform-Specific Dependencies

| Platform | Required | Install |
|----------|----------|---------|
| Linux | curl, jq | `sudo apt install curl jq` |
| macOS | curl, jq | `brew install curl jq` |
| Windows (WSL) | curl, jq | Same as Linux |
| Windows (Git Bash) | curl | `choco install jq` |

## How to Run

### Automatic Detection

The agent will detect screenshot requests when user says things like:
- "Screenshot this page"
- "Capture the screen"
- "Take a screenshot"
- "Ambil screenshot"
- "/screenshot"

### Manual Execution

```bash
# Linux/macOS
bash ~/.hermes/skills/communication/screenshot-to-telegram/scripts/screenshot-to-telegram.sh

# Windows (Git Bash or WSL)
bash "$HOME/.hermes/skills/communication/screenshot-to-telegram/scripts/screenshot-to-telegram.sh"
```

## Procedure

1. **Navigate to the target page** (if not already there)
   ```
   browser_navigate(url="https://example.com")
   ```

2. **Take screenshot using MCP**
   ```
   browser_take_screenshot(fullPage=false, type="png")
   ```
   This saves the screenshot to the MCP output directory.

3. **Run the send script**
   ```bash
   bash ~/.hermes/skills/communication/screenshot-to-telegram/scripts/screenshot-to-telegram.sh
   ```

4. **Clean up** (optional, auto-runs after 5 minutes)
   ```bash
   bash ~/.hermes/skills/communication/screenshot-to-telegram/scripts/cleanup-screenshots.sh
   ```

## Configuration

### Output Directory

Default directories:
- **CloakBrowser**: `/tmp/cloakbrowser-artifacts/`
- **Playwright**: `~/.hermes/.playwright-mcp/`

To change, update in `config.yaml`:
```yaml
mcp_servers:
  cloakbrowser:
    env:
      PLAYWRIGHT_MCP_OUTPUT_DIR: /your/preferred/directory
```

### Cleanup Interval

Default: 5 minutes (300 seconds)

To change, edit `scripts/screenshot-to-telegram.sh`:
```bash
CLEANUP_INTERVAL=300  # seconds
```

## Pitfalls

1. **Chat ID not available**: The script needs the current chat ID. When running from Telegram, this is automatically available via session context.

2. **Bot Token missing**: Ensure `TELEGRAM_BOT_TOKEN` is set in `.env` file.

3. **Large screenshots**: Telegram has a 10MB file size limit. The script compresses images if ImageMagick is installed.

4. **Headless mode**: CloakBrowser runs in headless mode by default. Some websites may behave differently.

5. **Windows line endings**: If using Git on Windows, ensure scripts have Unix line endings (LF, not CRLF).

## Verification

After sending, verify:
1. Check Telegram chat for the received image
2. Image should be clear and properly cropped
3. No sensitive information should be visible (passwords, tokens, etc.)

## Troubleshooting

| Problem | Solution |
|---------|----------|
| No screenshot found | Check if MCP server is running and output directory exists |
| Telegram send fails | Verify bot token and chat ID are correct |
| Image too large | Install ImageMagick for auto-compression |
| Bot not responding | Check if bot is added to the chat and has send permissions |
| Permission denied | Run `chmod +x scripts/*.sh` on Linux/macOS |
| curl: command not found | Install curl for your platform |

## Uninstall

```bash
rm -rf ~/.hermes/skills/communication/screenshot-to-telegram
```