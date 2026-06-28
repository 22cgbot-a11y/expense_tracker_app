@echo off
echo ============================================================
echo  🛠️  Flutter Expense Tracker - APK Builder
echo ============================================================
echo.
echo This script will build the release APK for your app.
echo Please make sure Flutter is installed and added to your PATH.
echo.
pause

echo.
echo 🧹 Step 1: Stopping running Gradle daemons to apply memory settings...
cd android
call gradlew --stop
cd ..
call flutter clean

echo.
echo 📦 Step 2: Fetching dependencies...
call flutter pub get

echo.
echo 🏗️  Step 3: Building Release APK...
call flutter build apk --release

echo.
echo ============================================================
if exist build\app\outputs\flutter-apk\app-release.apk (
    echo 🎉 SUCCESS! Release APK built successfully.
    echo.
    echo 📂 Output Location:
    echo d:\Project_ios\expense_tracker_app\build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo You can transfer this app-release.apk file to your Android phone to install it!
) else (
    echo ❌ ERROR: APK build failed. Please check the logs above for errors.
)
echo ============================================================
echo.
pause
