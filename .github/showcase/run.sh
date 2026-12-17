#!/usr/bin/env bash
# Runs inside the emulator job: installs the app, plays the sample video and records pictures
# and two short screen recordings (full screen, and picture-in-picture).
set -uo pipefail
APK="$1"
OUT=showcase-out
H=.github/showcase/helper.py
PKG=io.github.ktyjixy.mpipv
VID=/sdcard/Movies/Sample/sample.mkv
mkdir -p "$OUT"

shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
tap() { adb shell input swipe "$1" "$2" "$1" "$2" 90; }
tapfind() { # tap the element matching $1, if present
  local p; p=$(python3 $H "$1") && tap $p || echo "not found: $1" >> "$OUT/diag.txt"
}
log() { { echo "== $1"; adb shell dumpsys activity activities | grep -E "mResumedActivity|isInPictureInPictureMode" | head -4; adb logcat -d -b crash | tail -15; } >> "$OUT/diag.txt" 2>&1; }

adb wait-for-device
adb root >/dev/null 2>&1 || true
adb wait-for-device
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
adb shell settings put secure immersive_mode_confirmations confirmed
adb install -r -g "$APK"
adb shell pm grant $PKG android.permission.READ_EXTERNAL_STORAGE || true
adb shell mkdir -p /sdcard/Movies/Sample
adb push .github/showcase/sample.mkv $VID
sleep 3

# Part 1: full screen, subtitles of different lengths, controls, subtitle menu
adb logcat -c
adb shell am start -W -a android.intent.action.VIEW -d "file://$VID" -t video/x-matroska \
  -n $PKG/is.xyz.mpv.MPVActivity
T0=$(date +%s)
adb shell "screenrecord --time-limit 45 /sdcard/full.mp4" &
REC=$!
press() { adb shell input swipe "$1" "$2" "$1" "$2" 90; }   # a plain tap that lasts a moment
wait_until() { while [ $(( $(date +%s) - T0 )) -lt "$1" ]; do sleep 0.5; done; }
dump_ui() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb exec-out cat /sdcard/ui.xml > "$OUT/$1.xml.txt" 2>/dev/null || true; }

wait_until 7
shot a-start
press 1170 540
sleep 0.8
tap 905 1005
sleep 1.5
shot subtitle-menu
log "subtitle-menu"
adb shell input keyevent KEYCODE_BACK
sleep 1
press 1170 540
sleep 0.6
shot controls
for t in 16 20 24 28 32 36; do
  wait_until $t
  shot "t$(printf %02d $t)"
done
wait "$REC" 2>/dev/null || true
adb pull /sdcard/full.mp4 "$OUT/full.mp4" || true

# Part 2: picture-in-picture, normal and wide
press 1170 540
sleep 0.8
tap 2045 55
sleep 4
adb shell "screenrecord --time-limit 40 /sdcard/pip.mp4" &
REC=$!
sleep 4
shot pip-a
sleep 6
shot pip-b
log "pip"
adb shell am broadcast -n $PKG/is.xyz.mpv.NotificationButtonReceiver -a is.xyz.mpv.PIP_SIZE >/dev/null
sleep 5
shot pip-wide-a
sleep 7
shot pip-wide-b
log "pip-wide"
wait "$REC" 2>/dev/null || true
adb pull /sdcard/pip.mp4 "$OUT/pip.mp4" || true

# Part 3: the start screen with the recent list (portrait). The progress and a picture of the
# video were saved when the player left the screen.
# bring the player back from the small window and leave it, so the progress is saved
adb shell am start -n $PKG/is.xyz.mpv.MPVActivity >/dev/null
sleep 4
adb shell input keyevent KEYCODE_BACK
sleep 3
adb shell am force-stop $PKG
adb shell settings put system user_rotation 0
sleep 2
adb shell am start -n $PKG/is.xyz.mpv.MainActivity >/dev/null
sleep 5
shot start-screen
adb logcat -d -t 600 > "$OUT/logcat.txt" || true
ls -la "$OUT"
