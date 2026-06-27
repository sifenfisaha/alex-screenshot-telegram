#!/usr/bin/env bash
# Print your Telegram chat id. Send your bot a message first ("hi"), then run this.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/config.env"

if [[ "$BOT_TOKEN" == PASTE_* ]]; then
  echo "Fill in BOT_TOKEN in config.env first." >&2
  exit 1
fi

echo "Make sure you've sent your bot a message, then look for your chat id below:"
curl -s "https://api.telegram.org/bot${BOT_TOKEN}/getUpdates" \
  | grep -oE '"chat":\{"id":[0-9-]+' \
  | grep -oE '[0-9-]+$' \
  | sort -u
echo "(If nothing printed: message the bot, wait 5s, run again.)"
