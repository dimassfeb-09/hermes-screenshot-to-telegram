# Screenshot to Telegram Skill for Hermes Agent

Take screenshots from your browser and send them directly to your Telegram chat. Perfect for capturing web pages, dashboards, or any browser content on-demand.

## Features

- 📸 Capture screenshots via Playwright or CloakBrowser MCP
- 📱 Send directly to Telegram chat (same chat where you request)
- 🔄 Auto-cleanup of old screenshots
- 🗜️ Auto-compression for large images (>10MB)
- 🌐 Cross-platform: Linux, macOS, Windows

## Prerequisites

1. **Hermes Agent** installed and running
2. **Playwright MCP** or **CloakBrowser MCP** enabled in `config.yaml`
3. **Telegram Bot Token** configured in `.env`

## Installation

### Method 1: Git Clone (Recommended)

```bash
# Clone to Hermes skills directory
git clone https://github.com/dimassfeb-09/hermes-screenshot-to-telegram.git ~/.hermes/skills/communication/screenshot-to-telegram

# Make scripts executable (Linux/macOS)
chmod +x ~/.hermes/skills/communication/screenshot-to-telegram/scripts/*.sh
```

### Method 2: Hermes Skills Tap

```bash
# Add your repo as a tap
hermes skills tap add dimassfeb-09/hermes-screenshot-to-telegram

# Install the skill
hermes skills install dimassfeb-09/hermes-screenshot-to-telegram/screenshot-to-telegram
```

### Method 3: Manual Download

1. Download this repository
2. Extract to `~/.hermes/skills/communication/screenshot-to-telegram/`
3. Make scripts executable (Linux/macOS):
   ```bash
   chmod +x ~/.hermes/skills/communication/screenshot-to-telegram/scripts/*.sh
   ```

## Configuration

### 1. Enable MCP Server

Add to your `~/.hermes/config.yaml`:

```yaml
mcp_servers:
  playwright:
    command: npx
    args: ["-y", "@playwright/mcp@latest"]
    enabled: true
    
  # OR use CloakBrowser
  cloakbrowser:
    command: npx
    args: ["-y", "cloakbrowser-mcp@latest"]
    enabled: true
    env:
      PLAYWRIGHT_MCP_HEADLESS: "true"
      PLAYWRIGHT_MCP_OUTPUT_DIR: /tmp/cloakbrowser-artifacts
```

### 2. Set Telegram Bot Token

Add to `~/.hermes/.env`:

```
TELEGRAM_BOT_TOKEN=your_bot_token_here
```

Get a bot token from [@BotFather](https://t.me/BotFather).

## Usage

### Via Telegram

Simply ask Hermes to take a screenshot:

- `/screenshot`
- "Screenshot this page"
- "Capture the screen"
- "Ambil screenshot"
- "SS page ini"

### Via CLI

```bash
# Manual screenshot send
bash ~/.hermes/skills/communication/screenshot-to-telegram/scripts/screenshot-to-telegram.sh

# Cleanup old screenshots
bash ~/.hermes/skills/communication/screenshot-to-telegram/scripts/cleanup-screenshots.sh
```

## Platform-Specific Notes

### Linux

Scripts work out of the box with bash. Dependencies:
- `curl` (usually pre-installed)
- `jq` (install via `sudo apt install jq` or `sudo dnf install jq`)

### macOS

Scripts work with bash (pre-installed). Dependencies:
- `curl` (pre-installed)
- `jq` (install via `brew install jq`)

### Windows

For Windows users, you have two options:

**Option 1: WSL (Recommended)**
- Install WSL (Windows Subsystem for Linux)
- Follow Linux instructions above

**Option 2: Git Bash**
- Install [Git for Windows](https://git-scm.com/download/win)
- Use Git Bash to run scripts
- Dependencies: `curl` (included), `jq` (install via `choco install jq`)

**Option 3: PowerShell (Experimental)**
```powershell
# Run the PowerShell version
.\screenshot-to-telegram.ps1
```

## How It Works

1. **Request screenshot** via Telegram or CLI
2. **Hermes navigates** to target page (if needed)
3. **MCP captures screenshot** and saves to output directory
4. **Script finds latest screenshot** and sends via Telegram Bot API
5. **Auto-cleanup** removes old screenshots (default: 5 minutes)

## Output Directories

Screenshots are saved to:

- **CloakBrowser**: `/tmp/cloakbrowser-artifacts/`
- **Playwright**: `~/.hermes/.playwright-mcp/`

To change, update `PLAYWRIGHT_MCP_OUTPUT_DIR` in `config.yaml`.

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "No screenshots found" | Check if MCP server is running |
| "TELEGRAM_BOT_TOKEN not found" | Add token to `.env` file |
| "Chat ID not found" | Ensure bot is added to the chat |
| "Image too large" | Script auto-compresses; check ImageMagick |
| "curl: command not found" | Install curl for your platform |

## Uninstall

```bash
rm -rf ~/.hermes/skills/communication/screenshot-to-telegram
```

## Contributing

1. Fork this repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Credits

- [Hermes Agent](https://github.com/NousResearch/hermes-agent) by NousResearch
- [Playwright MCP](https://github.com/microsoft/playwright-mcp) by Microsoft
- [CloakBrowser MCP](https://github.com/swimmwatch/cloakbrowser-mcp) by SwimmWatch

## Support

- [Hermes Discord](https://discord.gg/hermes) - Community support
- [GitHub Issues](https://github.com/dimassfeb-09/hermes-screenshot-to-telegram/issues) - Bug reports
