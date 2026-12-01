#!/usr/bin/env bash
# quest.sh — thin adb wrapper to connect to and drive a Meta Quest / Android XR headset.
# No build-system assumptions: it ships finished APKs and controls apps, nothing more.
#
# Env:
#   ADB           path to the adb binary (optional; auto-discovered otherwise)
#   QUEST_SERIAL  default device to target, e.g. 192.168.0.100:5555 (optional)
set -euo pipefail

# On Windows git-bash / MSYS, stop POSIX device paths like /sdcard/... from being
# rewritten to C:\... when passed to adb shell / push / pull.
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'

find_adb() {
  if [[ -n "${ADB:-}" && -x "${ADB}" ]]; then echo "$ADB"; return 0; fi
  if command -v adb >/dev/null 2>&1; then command -v adb; return 0; fi
  local c
  for c in \
    "$HOME/Android/Sdk/platform-tools/adb" \
    "$HOME/Library/Android/sdk/platform-tools/adb" \
    "${LOCALAPPDATA:-}/Android/Sdk/platform-tools/adb.exe" \
    "/usr/local/bin/adb" "/usr/bin/adb" \
    /c/Program\ Files/Unity/Hub/Editor/*/Editor/Data/PlaybackEngines/AndroidPlayer/SDK/platform-tools/adb.exe ; do
    [[ -x "$c" ]] && { echo "$c"; return 0; }
  done
  return 1
}

ADB_BIN="$(find_adb || true)"
if [[ -z "${ADB_BIN:-}" ]]; then
  echo "adb not found. Install it (see references/adb-install.md) or set \$ADB." >&2
  [[ "${1:-}" == "doctor" ]] || exit 127
fi

# Build the adb command with an optional -s <serial> target.
adbc() {
  if [[ -n "${QUEST_SERIAL:-}" ]]; then
    "$ADB_BIN" -s "$QUEST_SERIAL" "$@"
  else
    "$ADB_BIN" "$@"
  fi
}

cmd="${1:-help}"; shift || true

case "$cmd" in
  doctor)
    if [[ -z "${ADB_BIN:-}" ]]; then echo "adb: NOT FOUND — see references/adb-install.md"; exit 127; fi
    echo "adb: $ADB_BIN"; "$ADB_BIN" version | head -1; echo; "$ADB_BIN" devices
    ;;

  wifi)
    # Enable wireless adb using the USB-attached headset, then connect over Wi-Fi.
    "$ADB_BIN" tcpip 5555
    ip="$("$ADB_BIN" shell ip addr show wlan0 2>/dev/null | grep -oE 'inet [0-9.]+' | head -1 | awk '{print $2}')"
    [[ -z "$ip" ]] && { echo "Could not read headset Wi-Fi IP. Is it on Wi-Fi?" >&2; exit 1; }
    "$ADB_BIN" connect "${ip}:5555"
    echo "Wireless. Target it with: QUEST_SERIAL=${ip}:5555  (you can unplug USB now)"
    "$ADB_BIN" devices
    ;;

  connect)
    ip="${1:?usage: quest.sh connect <ip[:port]>}"
    [[ "$ip" == *:* ]] || ip="${ip}:5555"
    "$ADB_BIN" connect "$ip"; "$ADB_BIN" devices
    ;;

  disconnect) "$ADB_BIN" disconnect "${1:-}";;

  devices) "$ADB_BIN" devices;;

  wake) adbc shell input keyevent KEYCODE_WAKEUP; echo "sent WAKEUP";;

  install)
    apk="${1:?usage: quest.sh install <apk> [pkg]}"
    adbc install -r -g "$apk"
    [[ -n "${2:-}" ]] && adbc shell pidof "$2" >/dev/null && echo "(already running: $2)" || true
    ;;

  launch)
    pkg="${1:?usage: quest.sh launch <pkg> [activity]}"; act="${2:-}"
    adbc shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1 || true
    if [[ -n "$act" ]]; then adbc shell am start -n "${pkg}/${act}";
    else adbc shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; fi
    sleep 1; pid="$(adbc shell pidof "$pkg" | tr -d '\r')"
    [[ -n "$pid" ]] && echo "RUNNING pid=$pid" || echo "not up yet (headset may need to be worn)"
    ;;

  stop) adbc shell am force-stop "${1:?usage: quest.sh stop <pkg>}"; echo "stopped ${1}";;

  restart)
    pkg="${1:?usage: quest.sh restart <pkg> [activity]}"; act="${2:-}"
    adbc shell am force-stop "$pkg"
    adbc shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1 || true
    if [[ -n "$act" ]]; then adbc shell am start -n "${pkg}/${act}";
    else adbc shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; fi
    sleep 1; echo "pid=$(adbc shell pidof "$pkg" | tr -d '\r')"
    ;;

  shot)
    out="${1:-frame.png}"
    adbc exec-out screencap -p > "$out"
    echo "wrote $out ($(wc -c < "$out") bytes) — open it to view the headset frame"
    ;;

  clip)
    # Record the headset view to an mp4 using the on-device hardware H.264 encoder
    # (low overhead — minimal framerate impact), then pull it. The capture is the
    # full stereo view (both eyes, lens-distorted); crop to one eye to watch it.
    secs="${1:-6}"; out="${2:-clip.mp4}"; dev="/sdcard/qlclip.mp4"
    echo "recording ${secs}s on the headset..."
    adbc shell screenrecord --time-limit "$secs" --bit-rate 6000000 "$dev"
    adbc pull "$dev" "$out"
    adbc shell rm -f "$dev" >/dev/null 2>&1 || true
    echo "saved $out"
    if command -v ffmpeg >/dev/null 2>&1; then
      dir="${out%.*}_frames"; rm -rf "$dir"; mkdir -p "$dir"
      # left eye, ~3fps, and mpdecimate drops near-duplicate (static) frames
      ffmpeg -hide_banner -loglevel error -y -i "$out" \
        -vf "crop=iw/2:ih:0:0,fps=3,mpdecimate" -fps_mode vfr "$dir/f%03d.png"
      # prune near-solid frames (black loading etc.) — they compress to tiny PNGs
      pruned=0
      for f in "$dir"/*.png; do [ -e "$f" ] || continue
        [ "$(wc -c < "$f")" -lt 40000 ] && { rm -f "$f"; pruned=$((pruned+1)); }
      done
      echo "left-eye frames -> $dir/ ($(ls "$dir" | wc -l) kept, $pruned near-solid dropped)"
    else
      echo "(install ffmpeg to auto-extract frames; see references/adb-install.md)"
    fi
    ;;

  logs)
    pkg="${1:?usage: quest.sh logs <pkg> [lines]}"; n="${2:-200}"
    adbc logcat -d -t "$n" | grep -iE "FATAL|AndroidRuntime|Exception|${pkg}" || echo "(no matching lines)"
    ;;

  push)
    src="${1:?usage: quest.sh push <local-path> [remote-path]}"
    dst="${2:-/sdcard/Download/}"
    adbc push "$src" "$dst"
    ;;

  pull)
    rsrc="${1:?usage: quest.sh pull <remote-path> [local-path]}"
    ldst="${2:-.}"
    adbc pull "$rsrc" "$ldst"
    ;;

  help|*)
    cat <<'EOF'
quest.sh — drive a Quest / Android XR headset over adb

  doctor                      find adb and list devices
  wifi                        enable + connect wireless adb (USB attached)
  connect <ip[:port]>         (re)connect an already-wireless headset
  disconnect [ip]             drop a wireless connection
  devices                     list attached devices
  wake                        wake the headset screen
  install <apk> [pkg]         install -r -g
  launch  <pkg> [activity]    open the app
  stop    <pkg>               close (force-stop) the app
  restart <pkg> [activity]    force-stop then open
  push    <local> [remote]    copy a file TO the headset (default /sdcard/Download/)
  pull    <remote> [local]    copy a file FROM the headset
  shot    [out.png]           capture the current headset frame
  clip    [secs] [out.mp4]    record a clip (hardware encoder, low lag) + extract frames
  logs    <pkg> [lines]       recent crash/package log lines

Env: ADB=/path/to/adb   QUEST_SERIAL=192.168.0.100:5555
EOF
    ;;
esac
