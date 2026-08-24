# Screenshot to Telegram - PowerShell Version for Windows
# Usage: .\screenshot-to-telegram.ps1 [chat_id]

param(
    [string]$ChatId
)

# Configuration
$ErrorActionPreference = "Stop"

$HERMES_HOME = if ($env:HERMES_HOME) { $env:HERMES_HOME } else { "$env:USERPROFILE\.hermes" }
$SCREENSHOT_DIRS = @(
    if ($env:PLAYWRIGHT_MCP_OUTPUT_DIR) { $env:PLAYWRIGHT_MCP_OUTPUT_DIR } else { "/tmp/cloakbrowser-artifacts" }
    "$HERMES_HOME\.playwright-mcp"
)

# Functions
function Write-Info { param([string]$Message) Write-Host "[INFO] $Message" -ForegroundColor Green }
function Write-Warn { param([string]$Message) Write-Host "[WARN] $Message" -ForegroundColor Yellow }
function Write-Error { param([string]$Message) Write-Host "[ERROR] $Message" -ForegroundColor Red }

# Check dependencies
function Test-Dependencies {
    $missing = @()
    if (-not (Get-Command curl -ErrorAction SilentlyContinue)) { $missing += "curl" }
    if (-not (Get-Command jq -ErrorAction SilentlyContinue)) { 
        Write-Warn "jq not found - JSON parsing may be limited"
    }
    if ($missing.Count -gt 0) {
        Write-Error "Missing dependencies: $($missing -join ', ')"
        Write-Info "Install with: choco install $($missing -join ' ')"
        exit 1
    }
}

# Get Telegram Bot Token
function Get-BotToken {
    $envFile = "$HERMES_HOME\.env"
    if (Test-Path $envFile) {
        $content = Get-Content $envFile
        $tokenLine = $content | Where-Object { $_ -match "^TELEGRAM_BOT_TOKEN=" } | Select-Object -First 1
        if ($tokenLine) {
            return ($tokenLine -split "=", 2)[1].Trim()
        }
    }
    
    if ($env:TELEGRAM_BOT_TOKEN) {
        return $env:TELEGRAM_BOT_TOKEN
    }
    
    Write-Error "TELEGRAM_BOT_TOKEN not found in .env or environment"
    exit 1
}

# Get Chat ID
function Get-ChatId {
    param([string]$ProvidedChatId)
    
    if ($ProvidedChatId) { return $ProvidedChatId }
    if ($env:TELEGRAM_CHAT_ID) { return $env:TELEGRAM_CHAT_ID }
    
    # Try to get from session context
    $sessionFile = "$HERMES_HOME\state\current_session.json"
    if (Test-Path $sessionFile) {
        $session = Get-Content $sessionFile | ConvertFrom-Json
        if ($session.chat_id) { return $session.chat_id }
    }
    
    Write-Error "Could not determine chat ID"
    exit 1
}

# Find latest screenshot
function Find-LatestScreenshot {
    $latest = $null
    $latestTime = [DateTime]::MinValue
    
    foreach ($dir in $SCREENSHOT_DIRS) {
        if (-not (Test-Path $dir)) { continue }
        
        $files = Get-ChildItem -Path $dir -Filter "*.png" -File | 
                 Where-Object { $_.Extension -in @(".png", ".jpg", ".jpeg") } |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
        
        if ($files -and $files[0].LastWriteTime -gt $latestTime) {
            $latestTime = $files[0].LastWriteTime
            $latest = $files[0].FullName
        }
    }
    
    if (-not $latest) {
        Write-Error "No screenshots found in any directory"
        exit 1
    }
    
    return $latest
}

# Send photo to Telegram
function Send-ToTelegram {
    param(
        [string]$BotToken,
        [string]$ChatId,
        [string]$PhotoPath,
        [string]$Caption = "Screenshot"
    )
    
    Write-Info "Sending screenshot to Telegram..."
    
    $uri = "https://api.telegram.org/bot$BotToken/sendPhoto"
    $form = @{
        chat_id = $ChatId
        caption = $Caption
        parse_mode = "Markdown"
    }
    
    # Upload file
    $photoData = Get-Item $PhotoPath
    $form.photo = $photoData
    
    try {
        $response = Invoke-RestMethod -Uri $uri -Method Post -Form $form
        if ($response.ok) {
            Write-Info "Screenshot sent successfully!"
            return $true
        } else {
            Write-Error "Failed to send: $($response.description)"
            return $false
        }
    } catch {
        Write-Error "Failed to send screenshot: $_"
        return $false
    }
}

# Main execution
function Main {
    Write-Info "Starting screenshot to Telegram..."
    
    Test-Dependencies
    
    $botToken = Get-BotToken
    Write-Info "Bot token found"
    
    $chatId = Get-ChatId -ProvidedChatId $ChatId
    Write-Info "Chat ID: $chatId"
    
    $screenshot = Find-LatestScreenshot
    Write-Info "Latest screenshot: $screenshot"
    
    # Check file size
    $fileSize = (Get-Item $screenshot).Length / 1MB
    if ($fileSize -gt 10) {
        Write-Warn "Screenshot is $([math]::Round($fileSize))MB, which exceeds Telegram's 10MB limit"
        Write-Info "Consider installing ImageMagick for auto-compression"
    }
    
    if (Send-ToTelegram -BotToken $botToken -ChatId $chatId -PhotoPath $screenshot) {
        Write-Info "Done!"
    } else {
        exit 1
    }
}

# Run main function
Main