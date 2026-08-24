#!/bin/bash
# Install script for screenshot-to-telegram skill
set -e

echo "Installing screenshot-to-telegram skill..."

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo "Please do not run as root"
    exit 1
fi

# Check dependencies
echo "Checking dependencies..."
missing=()

if ! command -v curl &> /dev/null; then
    missing+=("curl")
fi

if ! command -v jq &> /dev/null; then
    missing+=("jq")
fi

if [ ${#missing[@]} -gt 0 ]; then
    echo "Missing dependencies: ${missing[*]}"
    echo "Install with: sudo apt-get install ${missing[*]}"
    exit 1
fi

# Create skill directory
SKILL_DIR="${HERMES_HOME:-$HOME/.hermes}/skills/communication/screenshot-to-telegram"
mkdir -p "$SKILL_DIR/scripts"

# Copy files
echo "Copying skill files..."
cp -r scripts/* "$SKILL_DIR/scripts/"

# Make scripts executable
chmod +x "$SKILL_DIR/scripts/"*.sh

# Create screenshot directory
SCREENSHOT_DIR="${PLAYWRIGHT_MCP_OUTPUT_DIR:-/tmp/cloakbrowser-artifacts}"
mkdir -p "$SCREENSHOT_DIR"

echo "Installation complete!"
echo ""
echo "Skill installed to: $SKILL_DIR"
echo "Screenshot directory: $SCREENSHOT_DIR"
echo ""
echo "To use:"
echo "1. Ensure Playwright/CloakBrowser MCP is enabled"
echo "2. Ensure TELEGRAM_BOT_TOKEN is set in .env"
echo "3. Use /screenshot command or ask for a screenshot"