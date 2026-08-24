#!/bin/bash
# Cleanup old screenshots
# Usage: bash cleanup-screenshots.sh [max_age_minutes]

set -e

# Configuration
HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
SCREENSHOT_DIRS=(
    "${PLAYWRIGHT_MCP_OUTPUT_DIR:-/tmp/cloakbrowser-artifacts}"
    "${HERMES_HOME}/.playwright-mcp"
)
DEFAULT_MAX_AGE=300  # 5 minutes in seconds

# Get max age from argument or default
MAX_AGE_SECONDS="${1:-$DEFAULT_MAX_AGE}"
MAX_AGE_MINUTES=$((MAX_AGE_SECONDS / 60))

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# Main cleanup
main() {
    local total_before=0
    local total_after=0
    
    for screenshot_dir in "${SCREENSHOT_DIRS[@]}"; do
        if [ ! -d "$screenshot_dir" ]; then
            continue
        fi
        
        # Count files before cleanup
        local before=$(find "$screenshot_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpeg" -o -name "*.jpg" \) | wc -l)
        total_before=$((total_before + before))
        
        if [ "$before" -eq 0 ]; then
            continue
        fi
        
        log_info "Found $before screenshots in $screenshot_dir older than $MAX_AGE_MINUTES minutes"
        
        # Delete old files
        find "$screenshot_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpeg" -o -name "*.jpg" \) -mmin +$MAX_AGE_MINUTES -delete 2>/dev/null
        
        # Count files after cleanup
        local after=$(find "$screenshot_dir" -maxdepth 1 -type f \( -name "*.png" -o -name "*.jpeg" -o -name "*.jpg" \) | wc -l)
        total_after=$((total_after + after))
    done
    
    if [ "$total_before" -eq 0 ]; then
        log_info "No screenshots to cleanup"
        exit 0
    fi
    
    local deleted=$((total_before - total_after))
    log_info "Cleanup complete: deleted $deleted screenshots, $total_after remaining"
}

main