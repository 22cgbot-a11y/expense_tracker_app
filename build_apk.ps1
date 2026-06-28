# ============================================================
#  🛠️  Flutter Expense Tracker - APK Builder (PowerShell)
# ============================================================

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " 🛠️  Flutter Expense Tracker - APK Builder" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Read-Host "Press Enter to start building the release APK..."

Write-Host ""
Write-Host "🧹 Step 1: Stopping running Gradle daemons to apply memory settings..." -ForegroundColor Yellow
Push-Location android
.\gradlew --stop
Pop-Location
flutter clean

Write-Host ""
Write-Host "📦 Step 2: Fetching dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "🏗️  Step 3: Building Release APK..." -ForegroundColor Yellow
flutter build apk --release

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan

$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
    Write-Host "🎉 SUCCESS! Release APK built successfully." -ForegroundColor Green
    Write-Host ""
    Write-Host "📂 Output Location:" -ForegroundColor Green
    Write-Host "   d:\Project_ios\expense_tracker_app\$apkPath" -ForegroundColor White
    Write-Host ""
    Write-Host "You can transfer this app-release.apk file to your Android phone to install it!" -ForegroundColor Green
} else {
    Write-Host "❌ ERROR: APK build failed. Please check the logs above for errors." -ForegroundColor Red
}
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Read-Host "Press Enter to exit..."
