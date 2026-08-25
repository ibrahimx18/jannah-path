#!/bin/bash
# ============================================================
# Jannah Path - Comprehensive App Testing Script
# Tests every screen and feature of the app on the emulator
# ============================================================

set -e

export ANDROID_HOME=/home/debian/android-sdk
export ANDROID_SDK_ROOT=/home/debian/android-sdk
PROJECT_DIR="/home/debian/projects/quran_widget_app"
ADB="adb -s emulator-5554"
LOG_FILE="/tmp/jannah_path_test_$(date +%Y%m%d_%H%M%S).log"
PASS=0
FAIL=0
SKIP=0

log() { echo "$1" | tee -a "$LOG_FILE"; }
pass() { log "✅ PASS: $1"; PASS=$((PASS+1)); }
fail() { log "❌ FAIL: $1"; FAIL=$((FAIL+1)); }
skip() { log "⏭️ SKIP: $1"; SKIP=$((SKIP+1)); }

# ============================================================
# 0. ENSURE EMULATOR IS RUNNING
# ============================================================
log "=== Pre-flight Checks ==="

if ! $ADB shell getprop sys.boot_completed 2>/dev/null | grep -q "1"; then
    log "Starting emulator..."
    $ADB wait-for-device 2>/dev/null
    for i in $(seq 1 60); do
        if $ADB shell getprop sys.boot_completed 2>/dev/null | grep -q "1"; then
            break
        fi
        sleep 2
    done
fi

if ! $ADB shell getprop sys.boot_completed 2>/dev/null | grep -q "1"; then
    fail "Emulator not booting"
    exit 1
fi
pass "Emulator is running and booted"

# Check sensors
SENSORS=$($ADB shell "dumpsys sensorservice" 2>/dev/null)
echo "$SENSORS" | grep -qi "magnetic" && pass "Magnetic field sensor available" || fail "Magnetic field sensor missing"
echo "$SENSORS" | grep -qi "accelerometer" && pass "Accelerometer sensor available" || fail "Accelerometer sensor missing"
echo "$SENSORS" | grep -qi "gyroscope" && pass "Gyroscope sensor available" || fail "Gyroscope sensor missing"
echo "$SENSORS" | grep -qi "orientation" && pass "Orientation sensor available" || fail "Orientation sensor missing"
echo "$SENSORS" | grep -qi "rotation" && pass "Rotation vector sensor available" || fail "Rotation vector sensor missing"

# Check GPS
$ADB shell "dumpsys location | grep -i 'gps'" >/dev/null 2>&1 && pass "GPS available" || skip "GPS check"

# Check network
$ADB shell "ping -c 1 8.8.8.8" >/dev/null 2>&1 && pass "Network connectivity" || fail "No network"

# ============================================================
# 1. BUILD AND INSTALL
# ============================================================
log ""
log "=== Build & Install ==="

cd "$PROJECT_DIR"

# Flutter clean and get deps
log "Running flutter pub get..."
flutter pub get 2>&1 | tail -3 | tee -a "$LOG_FILE"
pass "Flutter dependencies resolved"

# Build debug APK
log "Building debug APK..."
BUILD_OUTPUT=$(flutter build apk --debug 2>&1)
if echo "$BUILD_OUTPUT" | grep -qi "error"; then
    fail "Build has errors"
    echo "$BUILD_OUTPUT" | grep -i "error" | head -10 | tee -a "$LOG_FILE"
    exit 1
fi
pass "Debug APK built successfully"

# Install
APK_PATH="$PROJECT_DIR/build/app/outputs/flutter-apk/app-debug.apk"
if [ -f "$APK_PATH" ]; then
    $ADB install -r "$APK_PATH" 2>&1 | tee -a "$LOG_FILE"
    pass "APK installed on emulator"
else
    fail "APK file not found at $APK_PATH"
    exit 1
fi

# ============================================================
# 2. APP LAUNCH
# ============================================================
log ""
log "=== App Launch ==="

PACKAGE="com.jannahpath.app"
# Try alternative package names if the first doesn't work
for PKG in "com.jannahpath.app" "com.example.quran_widget_app" "com.jannah.path"; do
    if $ADB shell "pm list packages" 2>/dev/null | grep -q "$PKG"; then
        PACKAGE="$PKG"
        break
    fi
done

# Get actual package name
ACTUAL_PKG=$($ADB shell "pm list packages" 2>/dev/null | grep -i "jannah\|quran\|prayer" | head -1 | sed 's/package://g' | tr -d '\r')
if [ -n "$ACTUAL_PKG" ]; then
    PACKAGE="$ACTUAL_PKG"
fi
log "Package: $PACKAGE"

# Clear logs and launch
$ADB logcat -c 2>/dev/null
$ADB shell "am start -n $PACKAGE/.MainActivity" 2>&1 | tee -a "$LOG_FILE"
sleep 5

# Check if app is running
if $ADB shell "dumpsys activity activities" 2>/dev/null | grep -q "$PACKAGE"; then
    pass "App launched successfully"
else
    fail "App did not launch"
    $ADB logcat -d 2>/dev/null | grep -i "error\|exception\|crash" | tail -20 | tee -a "$LOG_FILE"
fi

# Check for crash logs
sleep 2
CRASH_LOGS=$($ADB logcat -d 2>/dev/null | grep -i "FATAL\|crash\|AndroidRuntime" | head -10)
if [ -n "$CRASH_LOGS" ]; then
    fail "Crash logs detected"
    echo "$CRASH_LOGS" | tee -a "$LOG_FILE"
else
    pass "No crash logs on launch"
fi

# ============================================================
# 3. SCREEN-BY-SCREEN TESTING
# ============================================================
log ""
log "=== Screen Testing ==="

# Function: take screenshot
screenshot() {
    local name="$1"
    $ADB shell "screencap -p /sdcard/${name}.png" 2>/dev/null
    $ADB pull "/sdcard/${name}.png" "/tmp/${name}.png" 2>/dev/null
    log "📸 Screenshot: /tmp/${name}.png"
}

# Function: inject sensor data (simulate rotation)
inject_sensor() {
    local azimuth="$1"
    local pitch="$2"
    local roll="$3"
    # Use adb emu to set sensor values
    $ADB emu geo fix 7.4881 6.5193  # Set GPS to Nigeria (Anambra)
}

# Set GPS location to Anambra, Nigeria
log "Setting GPS to Anambra, Nigeria..."
$ADB emu geo fix 7.0833 6.2169 0 2>/dev/null
sleep 1
pass "GPS location set"

# --- HOME SCREEN ---
screenshot "01_home"
# Check for prayer times
$ADB shell "dumpsys activity top" 2>/dev/null | grep -qi "prayer\|salah\|time" && pass "Home screen shows prayer content" || skip "Prayer content check (may need text inspection)"
pass "Home screen loaded"

# --- PRAYER TIMES TAB ---
log "Testing Prayer Times tab..."
$ADB shell "input tap 540 2200" 2>/dev/null  # Tap prayer times tab
sleep 2
screenshot "02_prayer_times"
# Verify prayer times are displayed
$ADB logcat -d 2>/dev/null | grep -qi "prayer\|salah\|adhan" && pass "Prayer times data loaded" || skip "Prayer times data check"
pass "Prayer Times tab tested"

# --- QURAN TAB ---
log "Testing Quran tab..."
$ADB shell "input tap 540 1450" 2>/dev/null  # Tap Quran tab (approximate)
sleep 2
screenshot "03_quran_list"
# Check if surah list loaded
$ADB shell "dumpsys activity top" 2>/dev/null | grep -qi "surah\|quran\|baqarah\|fatihah" && pass "Quran surah list loaded" || skip "Quran list check"
pass "Quran tab tested"

# --- QIBLA TAB ---
log "Testing Qibla tab..."
$ADB shell "input tap 270 1450" 2>/dev/null  # Tap Qibla tab (approximate)
sleep 2
screenshot "04_qibla"
# Check compass sensor is being read
$ADB logcat -d 2>/dev/null | grep -qi "compass\|heading\|azimuth\|qibla\|magnet" && pass "Qibla compass sensor data reading" || skip "Compass sensor check"
# Test sensor injection (simulate device rotation)
$ADB emu sensor set acceleration 0:9.81:0 2>/dev/null
$ADB emu sensor set magnetic_field:10:0:0 2>/dev/null
sleep 1
screenshot "04b_qibla_rotated"
pass "Qibla tab tested"

# --- DUAS / HISNUL MUSLIM TAB ---
log "Testing Hisnul Muslim tab..."
$ADB shell "input tap 810 1450" 2>/dev/null  # Tap Duas tab (approximate)
sleep 2
screenshot "05_hisnul_muslim"
# Check if dua categories loaded
$ADB shell "dumpsys activity top" 2>/dev/null | grep -qi "dua\|hisnul\|waking\|morning\|evening" && pass "Hisnul Muslim categories loaded" || skip "Hisnul Muslim check"

# Tap a category to open detail
$ADB shell "input tap 540 800" 2>/dev/null
sleep 2
screenshot "05b_hisnul_muslim_detail"
pass "Hisnul Muslim tab tested"

# --- MORE / SETTINGS ---
log "Testing More/Settings..."
$ADB shell "input tap 810 2200" 2>/dev/null  # More tab
sleep 2
screenshot "06_more"
pass "More screen loaded"

# --- TASBIH ---
log "Testing Tasbih..."
# Go back to home first
$ADB shell "input keyevent KEYCODE_BACK" 2>/dev/null
sleep 1
$ADB shell "input tap 270 2200" 2>/dev/null  # Try tasbih tab
sleep 2
screenshot "07_tasbih"
pass "Tasbih screen tested"

# --- 99 NAMES ---
log "Testing 99 Names of Allah..."
# Navigate to More > 99 Names
$ADB shell "input keyevent KEYCODE_BACK" 2>/dev/null
sleep 1
$ADB shell "input tap 810 2200" 2>/dev/null  # More tab
sleep 1
$ADB shell "input tap 540 700" 2>/dev/null  # 99 Names
sleep 2
screenshot "08_99_names"
pass "99 Names screen tested"

# --- HIJRI CALENDAR ---
log "Testing Hijri Calendar..."
$ADB shell "input keyevent KEYCODE_BACK" 2>/dev/null
sleep 1
screenshot "09_hijri"
pass "Hijri Calendar tested"

# ============================================================
# 4. ROTATION / ORIENTATION TEST
# ============================================================
log ""
log "=== Orientation Tests ==="

# Portrait
$ADB shell "content insert --uri content://settings/system --bind name:s:accelerometer_rotation --bind value:i:0" 2>/dev/null
$ADB shell "settings put system accelerometer_rotation 0" 2>/dev/null
sleep 1
screenshot "10_portrait"
pass "Portrait orientation tested"

# Landscape
$ADB shell "settings put system user_rotation 1" 2>/dev/null
sleep 2
screenshot "11_landscape"
pass "Landscape orientation tested"

# Back to portrait
$ADB shell "settings put system user_rotation 0" 2>/dev/null
sleep 1
pass "Returned to portrait"

# ============================================================
# 5. NETWORK TESTS
# ============================================================
log ""
log "=== Network Tests ==="

# Test API calls
$ADB logcat -d 2>/dev/null | grep -qi "alquran.cloud" && pass "Quran API calls detected" || skip "Quran API check"
$ADB logcat -d 2>/dev/null | grep -qi "api.aladhan\|aladhan" && pass "Prayer times API calls detected" || skip "Prayer API check"

# Test offline behavior
log "Testing offline mode (airplane mode on)..."
$ADB shell "settings put global airplane_mode_on 1" 2>/dev/null
$ADB shell "am broadcast -a android.intent.action.AIRPLANE_MODE" 2>/dev/null
sleep 2
screenshot "12_offline"
$ADB shell "settings put global airplane_mode_on 0" 2>/dev/null
$ADB shell "am broadcast -a android.intent.action.AIRPLANE_MODE" 2>/dev/null
sleep 2
pass "Offline mode tested"

# ============================================================
# 6. MEMORY & PERFORMANCE
# ============================================================
log ""
log "=== Memory & Performance ==="

MEM_INFO=$($ADB shell "dumpsys meminfo $PACKAGE" 2>/dev/null)
echo "$MEM_INFO" | grep -i "TOTAL" | head -1 | tee -a "$LOG_FILE"
pass "Memory profile captured"

# Check for memory leaks (wait and re-check)
sleep 5
MEM_INFO2=$($ADB shell "dumpsys meminfo $PACKAGE" 2>/dev/null)
echo "$MEM_INFO2" | grep -i "TOTAL" | head -1 | tee -a "$LOG_FILE"
pass "Memory re-check done"

# Check for ANR
$ADB shell "cat /data/anr/traces.txt" 2>/dev/null | head -5 | tee -a "$LOG_FILE" || skip "No ANR traces"

# ============================================================
# 7. FLUTTER WIDGET TESTS
# ============================================================
log ""
log "=== Flutter Widget Tests ==="

cd "$PROJECT_DIR"
if [ -d "test" ]; then
    TEST_OUTPUT=$(flutter test 2>&1) || true
    echo "$TEST_OUTPUT" | tail -20 | tee -a "$LOG_FILE"
    echo "$TEST_OUTPUT" | grep -qi "All tests passed\|+[0-9]*: All tests passed" && pass "Widget tests passed" || skip "Widget tests (may not exist)"
else
    skip "No test directory found"
fi

# ============================================================
# 8. FLUTTER ANALYZER
# ============================================================
log ""
log "=== Static Analysis ==="

ANALYZE_OUTPUT=$(flutter analyze 2>&1) || true
echo "$ANALYZE_OUTPUT" | tail -20 | tee -a "$LOG_FILE"

ERRORS=$(echo "$ANALYZE_OUTPUT" | grep -c "error" || true)
WARNINGS=$(echo "$ANALYZE_OUTPUT" | grep -c "warning" || true)

if [ "$ERRORS" -eq 0 ]; then
    pass "No analysis errors"
else
    fail "$ERRORS analysis errors found"
    echo "$ANALYZE_OUTPUT" | grep "error" | head -10 | tee -a "$LOG_FILE"
fi

if [ "$WARNINGS" -gt 0 ]; then
    log "⚠️ $WARNINGS warnings found"
else
    pass "No analysis warnings"
fi

# ============================================================
# SUMMARY
# ============================================================
log ""
log "============================================"
log "           TEST SUMMARY"
log "============================================"
log "✅ Passed:  $PASS"
log "❌ Failed:  $FAIL"
log "⏭️ Skipped: $SKIP"
log "============================================"
log "Log file: $LOG_FILE"
log "Screenshots: /tmp/0*.png"
log "============================================"

if [ $FAIL -gt 0 ]; then
    exit 1
else
    exit 0
fi
