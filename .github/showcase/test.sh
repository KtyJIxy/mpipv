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

prefs() { adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/$1-prefs.txt" 2>&1 || true; }

# A: change things in one video, then open a second video into the player that is still running
open /sdcard/Movies/Sample/one.mkv; settle
controls; press 1640 1008; sleep 0.8; shot A0-after-fit
controls; hold 905 1008; sleep 1
controls; shot A1-changed
sleep 4
open /sdcard/Movies/Sample/two.mkv; settle
controls; shot A2-second-video
prefs A
# go back to the first video: it must come back with the choices made above
open /sdcard/Movies/Sample/one.mkv; settle
controls; shot A3-first-again
sleep 3

# B: leave with Back and open the first video again from scratch
adb shell input keyevent KEYCODE_BACK; sleep 3
prefs B
open /sdcard/Movies/Sample/one.mkv; settle
controls; shot B1-fresh-start
adb shell input keyevent KEYCODE_BACK; sleep 3

# C: a deleted video must not stay in the list
adb shell rm /sdcard/Movies/Sample/two.mkv
adb shell am force-stop $PKG
adb shell settings put system user_rotation 0
sleep 2
adb shell am start -n $PKG/is.xyz.mpv.MainActivity >/dev/null; sleep 5
shot C-start-screen
adb logcat -d -t 500 > "$OUT/logcat.txt" || true
