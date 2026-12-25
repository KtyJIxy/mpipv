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
adb shell settings put secure immersive_mode_confirmations confirmed
adb install -r -g "$APK"
adb shell mkdir -p /sdcard/Movies/Sample
adb push .github/showcase/sample.mkv /sdcard/Movies/Sample/one.mkv
adb push .github/showcase/short.mkv /sdcard/Movies/Sample/two.mkv
sleep 2

prefs() { adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/$1-prefs.txt" 2>&1 || true; }

prefs() { adb shell "cat /data/data/$PKG/shared_prefs/${PKG}_preferences.xml" > "$OUT/$1-prefs.txt" 2>&1 || true; }

# A: the app is given a saved video with choices that differ from the defaults
# (subtitles off, picture cropped, subtitle delay 0.5 s); they must be applied when it opens.
adb shell am force-stop $PKG
cat > "$OUT/seed.xml" <<'XML'
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
    <string name="recent_videos">[{&quot;p&quot;:&quot;file:\/\/\/sdcard\/Movies\/Sample\/one.mkv&quot;,&quot;n&quot;:&quot;one.mkv&quot;,&quot;t&quot;:0,&quot;d&quot;:100,&quot;v&quot;:{&quot;a&quot;:1,&quot;s&quot;:-1,&quot;sd&quot;:0.5,&quot;ad&quot;:0,&quot;pz&quot;:1.0,&quot;ka&quot;:&quot;yes&quot;,&quot;va&quot;:&quot;-2.000000&quot;,&quot;x&quot;:[]}}]</string>
</map>
XML
UID_APP=$(adb shell stat -c %u /data/data/$PKG | tr -d '\r')
adb push "$OUT/seed.xml" /data/local/tmp/seed.xml
adb shell "mkdir -p /data/data/$PKG/shared_prefs && cp /data/local/tmp/seed.xml /data/data/$PKG/shared_prefs/${PKG}_preferences.xml && chown $UID_APP:$UID_APP /data/data/$PKG/shared_prefs/${PKG}_preferences.xml && chmod 660 /data/data/$PKG/shared_prefs/${PKG}_preferences.xml && restorecon -R /data/data/$PKG/shared_prefs"
prefs A-seeded
open /sdcard/Movies/Sample/one.mkv; settle
controls; shot A1-restored
adb shell dumpsys activity activities | grep -c "MPVActivity" > "$OUT/A-activity.txt" || true
sleep 2

# B: leave with Back; the choices must still be what they were
adb shell input keyevent KEYCODE_BACK; sleep 3
prefs B-after
adb shell am start -n $PKG/is.xyz.mpv.MainActivity >/dev/null; sleep 1

# B2: a second video is opened while the first is still in the player
open /sdcard/Movies/Sample/one.mkv; settle
open /sdcard/Movies/Sample/two.mkv; settle
controls; shot B2-second
prefs B2
adb shell input keyevent KEYCODE_BACK; sleep 3

# C: a deleted video must not stay in the list
adb shell rm /sdcard/Movies/Sample/two.mkv
adb shell am force-stop $PKG
adb shell settings put system user_rotation 0
sleep 2
adb shell am start -n $PKG/is.xyz.mpv.MainActivity >/dev/null; sleep 5
shot C-start-screen
adb logcat -d -s mPiPv:V > "$OUT/logcat.txt" || true
