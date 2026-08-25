#!/bin/bash
# Start emulator, wait for boot, install app, run tests — all in one process
export ANDROID_HOME=/home/debian/android-sdk
export ANDROID_SDK_ROOT=/home/debian/android-sdk
ADB="/home/debian/android-sdk/platform-tools/adb -s emulator-5554"
export PATH="$PATH:/home/debian/android-sdk/platform-tools:/home/debian/android-sdk/emulator:/home/debian/flutter/bin"
ADB_CMD="/home/debian/android-sdk/platform-tools/adb"
PROJECT_DIR="/home/debian/projects/quran_widget_app"
LOG="/tmp/jannah_emu_test.log"

echo "" > "$LOG"

# Kill old instances
pkill -9 -f "qemu-system" 2>/dev/null
sleep 2
/home/debian/android-sdk/platform-tools/adb kill-server 2>/dev/null; sleep 1

# Start emulator
echo "[$(date)] Starting emulator..." | tee -a "$LOG"
$ANDROID_HOME/emulator/emulator -avd test_device -no-window -no-audio -gpu swiftshader_indirect -no-snapshot -no-boot-anim -port 5554 -no-metrics >> "$LOG" 2>&1 &
EMU_PID=$!
echo "Emulator PID: $EMU_PID" | tee -a "$LOG"

# Wait for boot
echo "[$(date)] Waiting for boot..." | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb wait-for-device 2>&1 | tee -a "$LOG"
for i in $(seq 1 60); do
    BOOTED=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    if [ "$BOOTED" = "1" ]; then
        echo "[$(date)] Boot complete at attempt $i" | tee -a "$LOG"
        break
    fi
    sleep 3
done

# Verify sensors
echo "=== Sensor Check ===" | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "dumpsys sensorservice" 2>/dev/null | grep -i "magnetic\|orientation\|rotation\|accelerometer\|gyroscope" | head -10 | tee -a "$LOG"

# Install app (uninstall first to avoid version downgrade error)
echo "=== Installing App ===" | tee -a "$LOG"
APK="$PROJECT_DIR/build/app/outputs/flutter-apk/app-debug.apk"
if [ ! -f "$APK" ]; then
    echo "Building APK first..." | tee -a "$LOG"
    cd "$PROJECT_DIR"
    flutter build apk --debug 2>&1 | tail -5 | tee -a "$LOG"
fi
# Uninstall any existing version first
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 uninstall com.example.quran_widget_app 2>/dev/null | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 install "$APK" 2>&1 | tee -a "$LOG"

# Get package name
PKG=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "pm list packages" 2>/dev/null | grep -i "jannah\|quran\|prayer\|islam" | head -1 | sed 's/package://g' | tr -d '\r')
if [ -z "$PKG" ]; then
    PKG=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "pm list packages" 2>/dev/null | grep -i "com.example\|com.jannah" | head -1 | sed 's/package://g' | tr -d '\r')
fi
echo "Package: $PKG" | tee -a "$LOG"

# Set GPS to Anambra, Nigeria
echo "=== Setting GPS ===" | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 emu geo fix 7.0833 6.2169 0 2>/dev/null
sleep 1

# Launch app
echo "=== Launching App ===" | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 logcat -c 2>/dev/null
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "am start -n $PKG/.MainActivity" 2>&1 | tee -a "$LOG"
sleep 8

# Check if running
if /home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "dumpsys activity activities" 2>/dev/null | grep -q "$PKG"; then
    echo "✅ App is running" | tee -a "$LOG"
else
    echo "❌ App not running" | tee -a "$LOG"
fi

# Check for crashes
CRASHES=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 logcat -d 2>/dev/null | grep -i "FATAL\|AndroidRuntime.*Exception\|flutter.*error" | head -20)
if [ -n "$CRASHES" ]; then
    echo "❌ Crash logs:" | tee -a "$LOG"
    echo "$CRASHES" | tee -a "$LOG"
else
    echo "✅ No crashes detected" | tee -a "$LOG"
fi

# Check sensor-specific logs (compass)
COMPASS_LOGS=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 logcat -d 2>/dev/null | grep -i "compass\|heading\|azimuth\|magnet\|qibla\|sensor" | head -20)
echo "=== Sensor/Compass Logs ===" | tee -a "$LOG"
if [ -n "$COMPASS_LOGS" ]; then
    echo "$COMPASS_LOGS" | tee -a "$LOG"
else
    echo "(no compass/sensor logs yet)" | tee -a "$LOG"
fi

# Check network logs (API calls)
API_LOGS=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 logcat -d 2>/dev/null | grep -i "alquran\|aladhan\|http\|api\|socket" | head -20)
echo "=== Network/API Logs ===" | tee -a "$LOG"
if [ -n "$API_LOGS" ]; then
    echo "$API_LOGS" | tee -a "$LOG"
else
    echo "(no API logs yet)" | tee -a "$LOG"
fi

# Take screenshots of each tab
echo "=== Taking Screenshots ===" | tee -a "$LOG"
SCREENSHOTS_DIR="/tmp/jannah_screens"
mkdir -p "$SCREENSHOTS_DIR"

# Home screen
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "screencap -p /sdcard/home.png" 2>/dev/null
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 pull /sdcard/home.png "$SCREENSHOTS_DIR/01_home.png" 2>/dev/null
echo "📸 Home screenshot saved" | tee -a "$LOG"

# Swipe through tabs (bottom navigation)
for tab in "prayer" "quran" "qibla" "dua" "more"; do
    case $tab in
        prayer) X=180; Y=2200 ;;
        quran) X=360; Y=2200 ;;
        qibla) X=540; Y=2200 ;;
        dua) X=720; Y=2200 ;;
        more) X=900; Y=2200 ;;
    esac
    /home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "input tap $X $Y" 2>/dev/null
    sleep 3
    /home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "screencap -p /sdcard/${tab}.png" 2>/dev/null
    /home/debian/android-sdk/platform-tools/adb -s emulator-5554 pull /sdcard/${tab}.png "$SCREENSHOTS_DIR/02_${tab}.png" 2>/dev/null
    echo "📸 $tab screenshot saved" | tee -a "$LOG"
done

# Check Flutter error logs
FLUTTER_ERRORS=$(/home/debian/android-sdk/platform-tools/adb -s emulator-5554 logcat -d 2>/dev/null | grep -i "flutter.*error\|Dart.*error\|Unhandled Exception" | head -20)
echo "=== Flutter Errors ===" | tee -a "$LOG"
if [ -n "$FLUTTER_ERRORS" ]; then
    echo "❌ Flutter errors found:" | tee -a "$LOG"
    echo "$FLUTTER_ERRORS" | tee -a "$LOG"
else
    echo "✅ No Flutter errors" | tee -a "$LOG"
fi

# Memory check
echo "=== Memory ===" | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 shell "dumpsys meminfo $PKG" 2>/dev/null | grep "TOTAL" | head -1 | tee -a "$LOG"

# Flutter analyze
echo "=== Flutter Analyze ===" | tee -a "$LOG"
cd "$PROJECT_DIR"
flutter analyze 2>&1 | tail -5 | tee -a "$LOG"

# Summary
echo "" | tee -a "$LOG"
echo "========================================" | tee -a "$LOG"
echo "Test complete. Log: $LOG" | tee -a "$LOG"
echo "Screenshots: $SCREENSHOTS_DIR/" | tee -a "$LOG"
echo "========================================" | tee -a "$LOG"

# Keep emulator alive for a bit for manual inspection
sleep 10

# Kill emulator
echo "[$(date)] Shutting down emulator..." | tee -a "$LOG"
/home/debian/android-sdk/platform-tools/adb -s emulator-5554 emu kill 2>/dev/null
sleep 2
kill $EMU_PID 2>/dev/null
echo "Done" | tee -a "$LOG"
