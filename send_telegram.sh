#!/bin/bash

# Telegram Bot Message Sender
# Usage: ./send_telegram.sh "chat_id" "message" [--env-required]
# Required environment variables: TELEGRAM_BOT_TOKEN

# Function to load environment variables
load_env() {
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ -f "$SCRIPT_DIR/.env" ]; then
        export $(cat "$SCRIPT_DIR/.env" | grep -v '^#' | xargs)
    elif [ "$ENV_REQUIRED" = true ]; then
        echo "Error: .env file not found in script directory (required by --env-required flag)"
        exit 1
    fi
}

# Check for --env-required flag
ENV_REQUIRED=false
if [[ "$*" =~ --env-required ]]; then
    ENV_REQUIRED=true
    # Remove flag from arguments
    set -- "${@/--env-required/}"
fi

# Load environment variables
load_env

CHAT_ID="$1"
MESSAGE="$2"

# Check if required parameters are provided
if [ -z "$CHAT_ID" ] || [ -z "$MESSAGE" ]; then
    echo "Usage: $0 <chat_id> <message>"
    echo "Example: $0 \"123456789\" \"Hello from bot!\""
    exit 1
fi

# Check if bot token is set
if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
    echo "Error: TELEGRAM_BOT_TOKEN environment variable is not set"
    echo "Set it with: export TELEGRAM_BOT_TOKEN=\"your_bot_token_here\""
    exit 1
fi

# Send message via Telegram Bot API
curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "text=${MESSAGE}" \
    -d "parse_mode=HTML" \
    | jq -r '.result.message_id // "Error: " + .description'