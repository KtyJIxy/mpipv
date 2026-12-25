#!/usr/bin/env bash
# Behaviour test on the emulator: are the choices made for a video remembered when it is
# opened again, also when it was played to the end, and are deleted videos dropped from the list?
set -uo pipefail
APK="$1"; OUT=showcase-out; PKG=io.github.ktyjixy.mpipv
mkdir -p "$OUT"
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
press() { adb shell input swipe "$1" "$2" "$1" "$2" 90; }
hold() { adb shell input swipe "$1" "$2" "$1" "$2" 900; }
open() { adb shell am start -W -a android.intent.action.VIEW -d "file://$1" -t video/x-matroska -n $PKG/is.xyz.mpv.MPVActivity >/dev/null; }
settle() { sleep 7; }
controls() { press 1170 540; sleep 0.7; }

adb wait-for-device; adb root >/dev/null 2>&1 || true; adb wait-for-device
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
adb install -r -g "$APK"
adb shell mkdir -p /sdcard/Movies/Sample
adb push .github/showcase/sample.mkv /sdcard/Movies/Sample/one.mkv
adb push .github/showcase/short.mkv /sdcard/Movies/Sample/two.mkv
sleep 2

# A: change picture fit and turn the subtitles off, leave with Back, open again
open /sdcard/Movies/Sample/one.mkv; settle
controls; press 1660 1008          # fit: Fit -> Crop
sleep 0.5; controls; hold 905 1008 # subtitles: cycle (to off)
sleep 1; controls; shot A1-changed
sleep 6
adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell dumpsys shared_prefs 2>/dev/null | head -0
adb shell "run-as $PKG cat shared_prefs/${PKG}_preferences.xml" > "$OUT/A-prefs.txt" 2>&1 || \
  adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/A-prefs.txt" 2>&1 || true
open /sdcard/Movies/Sample/one.mkv; settle
controls; shot A2-reopened

# B: same on a short video that is played to the end
adb shell input keyevent KEYCODE_BACK; sleep 3
open /sdcard/Movies/Sample/two.mkv; settle
controls; press 1660 1008
sleep 0.5; controls; hold 905 1008
sleep 1; controls; shot B1-changed
sleep 25                           # the short video ends and the player closes
adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/B-prefs.txt" 2>&1 || true
open /sdcard/Movies/Sample/two.mkv; settle
controls; shot B2-reopened
adb shell input keyevent KEYCODE_BACK; sleep 3

# C: a deleted video must not stay in the list
adb shell rm /sdcard/Movies/Sample/two.mkv
adb shell am force-stop $PKG
adb shell settings put system user_rotation 0
sleep 2
adb shell am start -n $PKG/is.xyz.mpv.MainActivity >/dev/null; sleep 5
shot C-start-screen
adb logcat -d -t 500 > "$OUT/logcat.txt" || true
