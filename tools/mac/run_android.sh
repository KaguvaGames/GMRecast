#!/bin/bash
# Runs the autotest APK (tools/windows/rc_apk.ps1 -Autotest) on the Mac mini's Android emulator, to its last line
# (RESULT=...), and prints the log. Takes the same lock as ~/tools/emu_run.sh: one app at a time.
#     bash run_android.sh <apk> [seconds]
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk
A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"; P=com.kaguva.gmrecast; O=~/emu/$P; L=~/emu/.lock
for i in $(seq 1 240); do
  mkdir $L 2>/dev/null && { echo $$ > $L/pid; break; }
  P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 "$P0" 2>/dev/null && rm -rf $L
  sleep 5
done
[ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap 'rm -rf $L' EXIT
bash ~/tools/emu_start.sh </dev/null >/dev/null 2>&1
rm -rf "$O"; mkdir -p "$O"
$A uninstall $P >/dev/null 2>&1; $A install -r -g "$1" 2>&1 | tail -1
$A logcat -c
$A shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
E=$(($(date +%s) + ${2:-240})); END="time limit"; SHOT=0
while [ "$(date +%s)" -lt $E ]; do
  sleep 3
  $A logcat -d > "$O/log.txt" 2>/dev/null
  # a picture of each page while it is open
  N=$(grep -c "autotest\] page " "$O/log.txt")
  grep -q "async build started" "$O/log.txt" && { $A exec-out screencap -p > "$O/page_${N}_$SHOT.png"; SHOT=$(((SHOT + 1) % 3)); }
  grep -q "RESULT=" "$O/log.txt" && { END=result; break; }
  $A shell pidof $P >/dev/null || { END="app gone"; break; }
done
$A logcat -d > "$O/log.txt"
echo "end: $END"
grep -E 'FATAL|signal [0-9]+ \(SIG|UnsatisfiedLink|dlopen failed' "$O/log.txt" | head -8
grep "GMRecast autotest" "$O/log.txt" | sed 's/.*autotest\] //'
$A shell am force-stop $P; $A uninstall $P >/dev/null
