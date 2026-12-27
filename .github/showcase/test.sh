#!/usr/bin/env bash
# Behaviour test: a video opened through a content:// address can be started again from the
# Recent list, and the picture fit chosen last is used for the next new video.
set -uo pipefail
APK="$1"; OUT=showcase-out; PKG=io.github.ktyjixy.mpipv; H=.github/showcase/helper.py
mkdir -p "$OUT"
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
press() { adb shell input swipe "$1" "$2" "$1" "$2" 90; }
settle() { sleep 8; }
controls() { press 1170 540; sleep 0.7; }
prefs() { adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/$1-prefs.txt" 2>&1 || true; }

adb wait-for-device; adb root >/dev/null 2>&1 || true; adb wait-for-device
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
adb shell settings put secure immersive_mode_confirmations confirmed
adb install -r -g "$APK"
adb shell mkdir -p /sdcard/Movies/Sample
adb push .github/showcase/sample.mkv /sdcard/Movies/Sample/one.mkv
adb push .github/showcase/short.mkv /sdcard/Movies/Sample/two.mkv
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Movies/Sample/one.mkv
sleep 5
adb shell content query --uri content://media/external/file --projection _id:_data > "$OUT/media.txt"
ID=$(grep "Sample/one.mkv" "$OUT/media.txt" | sed 's/.*_id=\([0-9]*\).*/\1/' | head -1)
echo "id=$ID" >> "$OUT/media.txt"

# open through a content address, choose Crop, leave
adb shell am start -W -a android.intent.action.VIEW -d "content://media/external/file/$ID" -t video/x-matroska --grant-read-uri-permission -n $PKG/is.xyz.mpv.MPVActivity >/dev/null
settle; sleep 4; press 1170 540; sleep 1.0; adb shell input swipe 1660 1008 1660 1008 900; sleep 2; shot A0-fit-list
P=$(python3 $H "Crop") && press $P || echo "list not found" >> "$OUT/media.txt"
sleep 1; press 1170 540; sleep 0.5; shot A1-fit-chosen
sleep 6; adb shell input keyevent KEYCODE_BACK; sleep 3
prefs A
# start it again from the Recent list
adb shell am force-stop $PKG
adb shell am start -W -n $PKG/is.xyz.mpv.MainActivity >/dev/null; sleep 5
shot A2-start-screen
POS=$(python3 $H one.mkv) && press $POS || echo "entry not found" >> "$OUT/media.txt"
settle; controls; shot A3-from-recent
adb shell input keyevent KEYCODE_BACK; sleep 3
# a video never opened before gets the same fit
adb shell am force-stop $PKG
adb shell am start -W -a android.intent.action.VIEW -d "file:///sdcard/Movies/Sample/two.mkv" -t video/x-matroska -n $PKG/is.xyz.mpv.MPVActivity >/dev/null
sleep 6; controls; shot B1-new-video
prefs B
adb logcat -d -s mPiPv:V mpv:E > "$OUT/logcat.txt" || true
