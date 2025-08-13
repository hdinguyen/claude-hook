#!/bin/bash

# Get Telegram bot updates to find chat IDs
# Usage: ./get_updates.sh

# Function to load environment variables
load_env() {
    if [ -f .env ]; then
        export $(cat .env | grep -v '^#' | xargs)
    fi
}

# Load environment variables
load_env

# Check if bot token is set
if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
    echo "Error: TELEGRAM_BOT_TOKEN environment variable is not set"
    echo "Set it with: export TELEGRAM_BOT_TOKEN=\"your_bot_token_here\""
    exit 1
fi

echo "Getting recent messages sent to your bot..."
echo "Send a message to your bot first, then run this script."
echo ""

# Get updates from Telegram Bot API
curl -s "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getUpdates" | jq -r '
.result[] | 
"Message ID: \(.message.message_id)
From: \(.message.from.first_name) \(.message.from.last_name // "")
User ID: \(.message.from.id)
Chat ID: \(.message.chat.id)
Text: \(.message.text)
---"
'