#!/usr/bin/env bash
# Take a full-screen screenshot and send it to Telegram.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/config.env"

if [[ "$BOT_TOKEN" == PASTE_* || "$CHAT_ID" == PASTE_* ]]; then
  echo "config.env is not filled in yet (BOT_TOKEN / CHAT_ID)." >&2
  exit 1
fi

# grim needs to know the Wayland display when run from a timer/cron.
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

IMG="$(mktemp /tmp/vscode-shot-XXXXXX.png)"
trap 'rm -f "$IMG"' EXIT

# Capture: a specific output if set, otherwise the whole desktop.
if [[ -n "${OUTPUT:-}" ]]; then
  grim -o "$OUTPUT" "$IMG"
else
  grim "$IMG"
fi

CAPTION="🖥️ Screenshot — $(date '+%Y-%m-%d %H:%M:%S')"

curl -sf -X POST \
  -F chat_id="$CHAT_ID" \
  -F caption="$CAPTION" \
  -F photo=@"$IMG" \
  "https://api.telegram.org/bot${BOT_TOKEN}/sendPhoto" >/dev/null \
  && echo "Sent screenshot to Telegram ($CAPTION)" \
  || { echo "Failed to send screenshot" >&2; exit 1; }
