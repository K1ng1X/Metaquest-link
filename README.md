# quest-link

A small **Claude Code / AI-agent plugin** for driving a **Meta Quest** (or any
Android-based XR headset) from the terminal over **USB or Wi-Fi** — so an AI assistant can
deploy builds, open and close apps, read logs, and *see* the headset view while you test.

It's device-only: it ships finished APKs and controls apps. It does **not** build anything,
so it stays useful no matter what engine you use.

## What it gives the agent

- **Wireless deploy** — install/update an APK over Wi-Fi, no cable after first setup.
- **Send files** — push/pull any file to or from the headset over the same link.
- **Open / close apps** — launch, force-stop, relaunch on command.
- **See the screen** — capture the current headset frame as an image to check looks / spot bugs.
- **Record clips** — low-lag on-device recording (hardware encoder) pulled back as frames to watch.
- **Live logs** — pull recent logcat, filtered to crashes and your package.
- **Self-setup** — if `adb` isn't installed, the skill tells the agent how to install it
  (see [`adb-install.md`](quest-link/skills/quest-link/references/adb-install.md)).

> It **cannot** play a VR game for you — there's no supported way to inject head/hand
> tracking. You wear the headset; the agent drives everything around the session.

## Install (Claude Code)

```
/plugin marketplace add K1ng1X/Metaquest-link
/plugin install quest-link
```

Then just ask, e.g. *"connect to my Quest wirelessly and reinstall the build"* — the
`quest-link` skill triggers automatically.

Prefer plain skills? Copy `quest-link/skills/quest-link/` into your project's
`.claude/skills/` (or any skills directory your agent reads).

## Manual use

Everything is also a one-liner via the helper script:

```bash
export QUEST_SERIAL=192.168.0.100:5555     # your headset's IP after going wireless
quest-link/skills/quest-link/scripts/quest.sh doctor      # find adb, list devices
quest-link/skills/quest-link/scripts/quest.sh wifi        # enable wireless (USB attached)
quest-link/skills/quest-link/scripts/quest.sh install app.apk com.your.pkg
quest-link/skills/quest-link/scripts/quest.sh launch  com.your.pkg
quest-link/skills/quest-link/scripts/quest.sh push    level.json /sdcard/Download/
quest-link/skills/quest-link/scripts/quest.sh shot    frame.png
quest-link/skills/quest-link/scripts/quest.sh logs    com.your.pkg
```

Run `quest.sh help` for the full list.

## Requirements

- `adb` (Android platform-tools). If missing, the skill installs it — links and per-OS
  commands are in [`adb-install.md`](quest-link/skills/quest-link/references/adb-install.md).
- The headset in **Developer Mode** (one-time toggle in the Meta Horizon phone app), with
  **USB debugging allowed** for the first USB connection.

## Layout

```
.claude-plugin/marketplace.json        # lets `/plugin marketplace add` find it
quest-link/
  .claude-plugin/plugin.json           # the plugin manifest
  skills/quest-link/
    SKILL.md                           # the instructions the agent follows
    scripts/quest.sh                   # adb wrapper (connect, install, launch, stop, shot, logs)
    references/adb-install.md          # how to install adb, per OS, with download links
```

## License

MIT — do whatever you like.
