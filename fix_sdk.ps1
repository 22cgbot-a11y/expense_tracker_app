$sdkPath = "$env:LOCALAPPDATA\Android\Sdk"
$cmdlineToolsPath = "$sdkPath\cmdline-tools"
$latestPath = "$cmdlineToolsPath\latest"
$zipPath = "$env:TEMP\cmdline-tools.zip"

Write-Host "Downloading Android Command-line Tools..."
Invoke-WebRequest -Uri "https://dl.google.com/android/repository/commandlinetools-win-11479570_latest.zip" -OutFile $zipPath

Write-Host "Extracting..."
Expand-Archive -Path $zipPath -DestinationPath $env:TEMP -Force

Write-Host "Moving to correct location..."
if (Test-Path $latestPath) {
    Remove-Item -Recurse -Force $latestPath
}
New-Item -ItemType Directory -Force -Path $cmdlineToolsPath | Out-Null
Move-Item -Path "$env:TEMP\cmdline-tools" -Destination $latestPath -Force

Write-Host "Cleaning up..."
Remove-Item $zipPath -Force

Write-Host "Done! You can now run flutter doctor --android-licenses"
