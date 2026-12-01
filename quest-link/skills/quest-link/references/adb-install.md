# Installing adb (Android platform-tools)

`adb` ships in the **Android SDK Platform-Tools** bundle. The agent should check
`adb version` first and only install if it's missing. Pick the user's OS.

## Quick install (package managers)

| OS | Command |
|----|---------|
| **Windows** | `winget install --id Google.PlatformTools -e` &nbsp;·&nbsp; or `choco install adb` &nbsp;·&nbsp; or `scoop install adb` |
| **macOS** | `brew install android-platform-tools` |
| **Linux (Debian/Ubuntu)** | `sudo apt update && sudo apt install -y android-tools-adb` |
| **Linux (Fedora)** | `sudo dnf install android-tools` |
| **Linux (Arch)** | `sudo pacman -S android-tools` |

After installing, confirm with `adb version`.

## Manual install (official zip — works everywhere, no admin needed)

Download the platform-tools zip from Google, unzip, and either add the folder to `PATH`
or point the skill at it with `export ADB=/full/path/to/platform-tools/adb`.

- Landing page: https://developer.android.com/tools/releases/platform-tools
- Direct downloads:
  - Windows: https://dl.google.com/android/repository/platform-tools-latest-windows.zip
  - macOS: https://dl.google.com/android/repository/platform-tools-latest-darwin.zip
  - Linux: https://dl.google.com/android/repository/platform-tools-latest-linux.zip

Example (macOS/Linux):

```bash
cd ~ && curl -LO https://dl.google.com/android/repository/platform-tools-latest-linux.zip
unzip -o platform-tools-latest-linux.zip
export ADB="$HOME/platform-tools/adb"
"$ADB" version
```

Example (Windows PowerShell):

```powershell
Invoke-WebRequest https://dl.google.com/android/repository/platform-tools-latest-windows.zip -OutFile "$env:USERPROFILE\platform-tools.zip"
Expand-Archive "$env:USERPROFILE\platform-tools.zip" -DestinationPath "$env:USERPROFILE" -Force
& "$env:USERPROFILE\platform-tools\adb.exe" version
```

## Already have Android Studio / Unity?

`adb` is probably already on disk — `quest.sh doctor` auto-checks these:

- `~/Android/Sdk/platform-tools/adb` (Linux)
- `~/Library/Android/sdk/platform-tools/adb` (macOS)
- `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe` (Windows)

Set `export ADB=<that path>` to use it without a separate install.

## Optional: ffmpeg (only for the `clip` feature)

Recording clips (`quest.sh clip`) pulls an mp4; splitting it into viewable frames needs
**ffmpeg**. Everything else works without it.

| OS | Command |
|----|---------|
| **Windows** | `winget install Gyan.FFmpeg` &nbsp;·&nbsp; or `choco install ffmpeg` &nbsp;·&nbsp; or `scoop install ffmpeg` |
| **macOS** | `brew install ffmpeg` |
| **Linux** | `sudo apt install -y ffmpeg` (or your distro's package) |

Confirm with `ffmpeg -version`. (On Windows, a fresh winget install adds it to PATH for new
shells; the current shell may need to restart first.)

## Turning on Developer Mode (one time, and it's easy)

Developer Mode is what lets adb talk to the headset. It's free and only takes a few minutes.
Walk the person through it:

1. **Make a Meta developer account.** Go to the Meta Horizon developer dashboard
   (https://developers.meta.com) and sign in with the same Meta account that's on the headset.
2. **Create an organization.** Developer Mode won't turn on until the account has one. The
   dashboard will ask you to create an organization (sometimes called a team). You can name
   it anything sensible, it doesn't have to be a real company, and it's accepted straight
   away. There's nothing to verify.
3. **Flip the switch in the phone app.** Open the **Meta Horizon** app on your phone (the one
   paired with the headset). Go to **Menu → Devices**, pick your headset, open **Headset
   Settings → Developer Mode**, and turn it **On**.
4. **Restart the headset** so the change takes effect.
5. **Plug in over USB**, put the headset on, and when it asks, **Allow USB debugging** (tick
   "Always allow from this computer"). You only do this part the first time.
6. Run `adb devices`. The headset's serial should show up as `device`. You're set, and from
   here you can switch to wireless (see the main skill).
