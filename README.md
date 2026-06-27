# Alex — Screen-to-Telegram

Take a screenshot of your screen and send it to yourself on Telegram — on demand or
automatically every N minutes. Built for Wayland (Hyprland/Arch) using `grim` + `curl`,
scheduled with a systemd user timer.

## Features

- 📸 Full-screen capture with [`grim`](https://sr.ht/~emersion/grim/) (Wayland-native)
- 🤖 Sends the image to a Telegram bot chat via the Bot API
- ⏱️ Scheduled sending via a systemd **user** timer (survives reboots)
- 🧰 Simple global commands: `alex-start`, `alex-stop`, `alex-now`, `alex-status`

## Requirements

- A Wayland session (tested on Hyprland / Arch Linux)
- `grim` and `curl`

```bash
sudo pacman -S grim curl
```

## Setup

### 1. Create a Telegram bot

Message [@BotFather](https://t.me/BotFather), send `/newbot`, and copy the **token** it gives you.

### 2. Configure

```bash
cp config.env.example config.env
```

Edit `config.env` and paste your `BOT_TOKEN`.

### 3. Get your chat ID

Send your new bot any message (e.g. `hi`), then:

```bash
./get-chat-id.sh
```

Paste the number it prints into `config.env` as `CHAT_ID`.

### 4. Test

```bash
./send-screenshot.sh
```

A screenshot should land in your Telegram chat within a second.

## Scheduling

Install and start the every-10-minute timer:

```bash
./install-timer.sh
```

Change the interval by editing `OnUnitActiveSec=10min` in
`telegram-screenshot.timer` (e.g. `5min`, `30min`, `1h`), then re-run `./install-timer.sh`.

Stop it:

```bash
systemctl --user disable --now telegram-screenshot.timer
```

> A `--user` timer only fires while you're logged in. To keep it running when logged out:
> `sudo loginctl enable-linger $USER`

## Optional: global shortcut commands

Drop small wrappers into `~/.local/bin` (must be on your `PATH`):

| Command | Action |
|---------|--------|
| `alex-start` | Start sending a screenshot every 10 min |
| `alex-stop` | Stop the scheduled screenshots |
| `alex-now` | Send one screenshot immediately |
| `alex-status` | Show whether it's running + next send time |

Example wrapper (`~/.local/bin/alex-now`):

```bash
#!/usr/bin/env bash
exec "$HOME/Documents/code_repo/ss/send-screenshot.sh"
```

`chmod +x` the wrappers and they're usable from any terminal.

## Files

| File | Purpose |
|------|---------|
| `send-screenshot.sh` | Capture full screen and send to Telegram |
| `get-chat-id.sh` | Helper to find your Telegram chat ID |
| `install-timer.sh` | Install & start the systemd user timer |
| `telegram-screenshot.service` / `.timer` | systemd unit + schedule |
| `config.env.example` | Config template (copy to `config.env`) |

## Security

`config.env` holds your bot token and is **gitignored** — never commit it. Anyone with the
token can control your bot. If it leaks, revoke it via @BotFather (`/revoke`).

## How it works

This tool captures your **entire screen** and sends it to Telegram's servers. Be mindful of
what's visible when running it on a schedule.

## License

MIT
