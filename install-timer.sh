#!/usr/bin/env bash
# Install & start the systemd user timer.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$HOME/.config/systemd/user"
ln -sf "$DIR/telegram-screenshot.service" "$HOME/.config/systemd/user/telegram-screenshot.service"
ln -sf "$DIR/telegram-screenshot.timer"   "$HOME/.config/systemd/user/telegram-screenshot.timer"

systemctl --user daemon-reload
systemctl --user enable --now telegram-screenshot.timer

echo "Timer installed and started. Status:"
systemctl --user status telegram-screenshot.timer --no-pager || true
echo
echo "Next runs:"
systemctl --user list-timers telegram-screenshot.timer --no-pager || true
echo
echo "Stop it any time with:  systemctl --user disable --now telegram-screenshot.timer"
