#!/bin/bash
# Screenshot to Telegram - Send latest screenshot to Telegram chat
# Usage: bash screenshot-to-telegram.sh [chat_id]

set -e

# Configuration
HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
SCREENSHOT_DIRS=(
    "${PLAYWRIGHT_MCP_OUTPUT_DIR:-/tmp/cloakbrowser-artifacts}"
    "${HERMES_HOME}/.playwright-mcp"
)
CLEANUP_INTERVAL=300  # 5 minutes

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check dependencies
check_dependencies() {
    local missing=()
    command -v curl >/dev/null 2>&1 || missing+=("curl")
    command -v jq >/dev/null 2>&1 || missing+=("jq")
    
    if [ ${#missing[@]} -gt 0 ]; then
        log_error "Missing dependencies: ${missing[*]}"
        log_info "Install with: sudo apt-get install ${missing[*]}"
        exit 1
    fi
}

# Get Telegram Bot Token
get_bot_token() {
    # Try from .env file
    local env_file="${HERMES_HOME}/.env"
    if [ -f "$env_file" ]; then
        local token=$(grep -E "^TELEGRAM_BOT_TOKEN=" "$env_file" | head -1 | cut -d'=' -f2 | tr -d '\n\r')
        if [ -n "$token" ]; then
            echo "$token"
            return 0
        fi
    fi
    
    # Try from environment
    if [ -n "$TELEGRAM_BOT_TOKEN" ]; then
        echo "$TELEGRAM_BOT_TOKEN"
        return 0
    fi
    
    log_error "TELEGRAM_BOT_TOKEN not found in .env or environment"
    exit 1
}

# Get Chat ID
get_chat_id() {
    # Use provided chat_id argument
    if [ -n "$1" ]; then
        echo "$1"
        return 0
    fi
    
    # Try from environment (set by Hermes session)
    if [ -n "$TELEGRAM_CHAT_ID" ]; then
        echo "$TELEGRAM_CHAT_ID"
        return 0
    fi
    
    # Try from session context file
    local session_file="${HERMES_HOME}/state/current_session.json"
    if [ -f "$session_file" ]; then
        local chat_id=$(jq -r '.chat_id // empty' "$session_file" 2>/dev/null)
        if [ -n "$chat_id" ]; then
            echo "$chat_id"
            return 0
        fi
    fi
    
    log_warn "Chat ID not found. Using updates API to get latest chat..."
    
    # Get latest chat from Telegram updates
    local bot_token=$(get_bot_token)
    local updates=$(curl -s "https://api.telegram.org/bot${bot_token}/getUpdates?limit=1")
    local chat_id=$(echo "$updates" | jq -r '.result[-1].message.chat.id // empty' 2>/dev/null)
    
    if [ -n "$chat_id" ]; then
        echo "$chat_id"
        return 0
    fi
    
    log_error "Could not determine chat ID"
    exit 1
}

# Find latest screenshot
find_latest_screenshot() {
    local screenshot_dirs=("$@")
    local latest=""
    local latest_time=0
    
    for screenshot_dir in "${screenshot_dirs[@]}"; do
        if [ ! -d "$screenshot_dir" ]; then
            continue
        fi
        
        # Find latest PNG/JPEG file
        local file=$(find "$screenshot_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpeg" -o -name "*.jpg" \) -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)
        
        if [ -n "$file" ] && [ -f "$file" ]; then
            local file_time=$(stat -c %Y "$file" 2>/dev/null || stat -f %m "$file" 2>/dev/null)
            if [ "$file_time" -gt "$latest_time" ]; then
                latest_time=$file_time
                latest=$file
            fi
        fi
    done
    
    if [ -z "$latest" ] || [ ! -f "$latest" ]; then
        log_error "No screenshots found in any directory"
        exit 1
    fi
    
    echo "$latest"
}

# Cleanup old screenshots
cleanup_old_screenshots() {
    local screenshot_dirs=("$@")
    local interval="$1"
    
    for screenshot_dir in "${screenshot_dirs[@]}"; do
        if [ -d "$screenshot_dir" ]; then
            find "$screenshot_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpeg" -o -name "*.jpg" \) -mmin +$((interval/60)) -delete 2>/dev/null || true
        fi
    done
}

# Send photo to Telegram
send_to_telegram() {
    local bot_token="$1"
    local chat_id="$2"
    local photo_path="$3"
    local caption="$4"
    
    log_info "Sending screenshot to Telegram..."
    
    local response=$(curl -s -X POST "https://api.telegram.org/bot${bot_token}/sendPhoto" \
        -F "chat_id=${chat_id}" \
        -F "photo=@${photo_path}" \
        -F "caption=${caption:-Screenshot}" \
        -F "parse_mode=Markdown")
    
    local success=$(echo "$response" | jq -r '.ok' 2>/dev/null)
    
    if [ "$success" = "true" ]; then
        log_info "Screenshot sent successfully!"
        return 0
    else
        local error=$(echo "$response" | jq -r '.description // "Unknown error"' 2>/dev/null)
        log_error "Failed to send screenshot: $error"
        return 1
    fi
}

# Main execution
main() {
    local chat_id_arg="${1:-}"
    
    log_info "Starting screenshot to Telegram..."
    
    # Check dependencies
    check_dependencies
    
    # Get bot token
    local bot_token=$(get_bot_token)
    log_info "Bot token found"
    
    # Get chat ID
    local chat_id=$(get_chat_id "$chat_id_arg")
    log_info "Chat ID: $chat_id"
    
    # Find latest screenshot
    local screenshot=$(find_latest_screenshot "${SCREENSHOT_DIRS[@]}")
    log_info "Latest screenshot: $screenshot"
    
    # Get file info
    local file_size=$(stat -f%z "$screenshot" 2>/dev/null || stat -c%s "$screenshot" 2>/dev/null)
    local file_size_mb=$((file_size / 1024 / 1024))
    
    if [ "$file_size_mb" -gt 10 ]; then
        log_warn "Screenshot is ${file_size_mb}MB, which exceeds Telegram's 10MB limit"
        log_info "Compressing image..."
        
        # Create compressed version
        local compressed="${screenshot%.png}_compressed.jpg"
        if command -v convert &>/dev/null; then
            convert "$screenshot" -quality 85 "$compressed"
            screenshot="$compressed"
        else
            log_error "ImageMagick not installed. Cannot compress image."
            log_info "Install with: sudo apt-get install imagemagick"
        fi
    fi
    
    # Send to Telegram
    if send_to_telegram "$bot_token" "$chat_id" "$screenshot"; then
        # Cleanup old screenshots
        cleanup_old_screenshots "$CLEANUP_INTERVAL" "${SCREENSHOT_DIRS[@]}"
        log_info "Done!"
    else
        exit 1
    fi
}

# Run main function with all arguments
main "$@"