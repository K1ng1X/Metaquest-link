# quest-link

This lets an AI assistant work with your Meta Quest over Wi-Fi. It can install and open
apps, close them, send files back and forth, read the logs, and show what's on the headset
while you test. Once it's set up you don't need a cable.

It only talks to the headset. It sends finished apps and controls them. It doesn't build
anything, so it works whatever engine you use.

It can't play the game for you, though. You can't fake head and hand tracking, so you're
the one wearing the headset and riding. The assistant handles the rest, like getting builds
on, opening and closing them, watching, and reading the logs.

## What it can do

- Install or update an app over Wi-Fi, with no cable after the first setup.
- Send files to or from the headset.
- Open and close apps whenever you ask.
- Grab a picture of what's on the headset, so the assistant can check how things look or spot a bug.
- Record a short clip using the headset's own video chip (so it barely touches the frame rate) and pull it back as frames to watch.
- Read recent logs, filtered down to crashes and your app.
- Set itself up. If adb isn't installed, it tells the assistant how to get it.

## Install (Claude Code)

```
/plugin marketplace add K1ng1X/Metaquest-link
/plugin install quest-link
```

Then just ask for something like "connect to my Quest wirelessly and reinstall the build",
and the skill takes over.

If you'd rather use it as a plain skill, copy `quest-link/skills/quest-link/` into your
project's `.claude/skills/` folder.

## Using it by hand

Everything is also one line through the helper script:

```bash
export QUEST_SERIAL=192.168.0.100:5555     # your headset's IP once it's wireless
quest.sh doctor                            # find adb, list devices
quest.sh wifi                              # turn on wireless (USB plugged in)
quest.sh install app.apk com.your.app
quest.sh launch  com.your.app
quest.sh push    level.json /sdcard/Download/
quest.sh clip    6                         # record 6 seconds and pull the frames
quest.sh shot    frame.png
quest.sh logs    com.your.app
```

Run `quest.sh help` for the full list.

## What you need

- adb (the Android platform-tools). If it's missing, the skill walks the assistant through
  installing it. The links are in [`adb-install.md`](quest-link/skills/quest-link/references/adb-install.md).
- Developer Mode turned on for the headset. That's a one-time switch in the Meta Horizon
  phone app, and you allow USB debugging the first time you plug in.

## How it's laid out

```
.claude-plugin/marketplace.json        the file that lets /plugin marketplace add find it
quest-link/
  .claude-plugin/plugin.json           the plugin's details
  skills/quest-link/
    SKILL.md                           what the assistant reads and follows
    scripts/quest.sh                   the adb helper (connect, install, launch, push, clip, logs)
    references/adb-install.md          how to install adb, per system
```

## License

MIT. Do whatever you like with it.
