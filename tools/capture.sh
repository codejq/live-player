#!/usr/bin/env bash
# Store screenshots + foreground-service demo video, run on a CI emulator.
set -x
PKG=com.streamplayer.app
OUT=screenshots; mkdir -p $OUT
APK=$(ls app/build/outputs/apk/debug/*.apk | head -1)
adb install -r -g "$APK"
adb shell settings put global window_animation_scale 0
tap_id() { # tap the view with resource-id $1
  for i in 1 2 3; do
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
    b=$(adb exec-out cat /sdcard/ui.xml | tr '>' '\n' | grep "resource-id=\"$PKG:id/$1\"" | grep -o 'bounds="[^"]*"' | head -1 | grep -o '[0-9]\+')
    if [ -n "$b" ]; then set -- $b; adb shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 )); return 0; fi
    sleep 2
  done; echo "no $1"; return 1; }
shot() { adb exec-out screencap -p > $OUT/$1.png; }

# Video: open the app, playback starts, go home, notification controls, stop, play.
adb shell screenrecord --time-limit 90 --bit-rate 4000000 /sdcard/fgs.mp4 &
REC=$!
sleep 2
adb shell am start -n $PKG/.MainActivity
sleep 4
# battery dialog (if shown): skip
adb shell uiautomator dump /sdcard/ui.xml >/dev/null; adb exec-out cat /sdcard/ui.xml | grep -q 'Skip' && { b=$(adb exec-out cat /sdcard/ui.xml | tr '>' '\n' | grep 'text="Skip"' | grep -o '[0-9]\+' | tail -4); set -- $b; adb shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 )); }
sleep 14
shot 01_playing
adb shell dumpsys media_session | grep -i "state=" | head -5
adb shell input keyevent KEYCODE_HOME
sleep 3
adb shell cmd statusbar expand-notifications
sleep 6
shot 03_notification
sleep 4
adb shell cmd statusbar collapse
sleep 3
adb shell am start -n $PKG/.MainActivity
sleep 3
tap_id btnStop; sleep 4; shot 04_stopped
tap_id btnPlay; sleep 12
tap_id btnSettings; sleep 4; shot 02_settings
adb shell input swipe 500 1600 500 600 400; sleep 2; shot 05_settings_more
adb shell input keyevent KEYCODE_BACK; sleep 3
wait $REC
adb pull /sdcard/fgs.mp4 $OUT/fgs-demo.mp4
adb shell dumpsys activity services $PKG | grep -i "isForeground\|foregroundServiceType" | head
ls -la $OUT
