# ============================================================
#  pull_db.ps1 — Pulls the live expenses.db from the emulator
#  and saves it to this db/ folder.
#
#  Usage:
#    1. Make sure emulator is running  (flutter run OR just start AVD)
#    2. Open terminal in this folder
#    3. Run:  .\pull_db.ps1
#
#  Then open expenses.db with:
#    "DB Browser for SQLite"  https://sqlitebrowser.org/
# ============================================================

$pkg    = "com.example.expense_tracker_app"
$remote = "databases/expenses.db"
$tmp    = "/sdcard/expenses_pull.db"
$local  = "$PSScriptRoot\expenses.db"

Write-Host "📱 Copying DB from app sandbox to /sdcard..." -ForegroundColor Cyan
adb shell "run-as $pkg cp $remote $tmp"

Write-Host "⬇️  Pulling to: $local" -ForegroundColor Cyan
adb pull $tmp $local

Write-Host "🧹 Cleaning up temp file..." -ForegroundColor Cyan
adb shell "rm $tmp"

if (Test-Path $local) {
    Write-Host "✅ Done! expenses.db saved to db\" -ForegroundColor Green
    Write-Host "   Open it with DB Browser for SQLite to view users & expenses." -ForegroundColor Green
} else {
    Write-Host "❌ Pull failed. Make sure the emulator is running and the app has been launched at least once." -ForegroundColor Red
}
