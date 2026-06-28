$jdkZip = "$env:TEMP\jdk21.zip"
$jbrPath = "$env:LOCALAPPDATA\Android\Sdk\jbr"

Write-Host "Downloading Java 21..."
curl.exe -fL "https://aka.ms/download-jdk/microsoft-jdk-21.0.3-windows-x64.zip" -o $jdkZip

Write-Host "Extracting..."
if (Test-Path $jbrPath) {
    Remove-Item -Recurse -Force $jbrPath
}
New-Item -ItemType Directory -Force -Path $jbrPath | Out-Null
Expand-Archive -Path $jdkZip -DestinationPath $env:TEMP -Force

Write-Host "Moving files..."
Move-Item -Path "$env:TEMP\jdk-21.0.3+9\*" -Destination $jbrPath -Force

Write-Host "Cleaning up..."
Remove-Item $jdkZip -Force
Remove-Item "$env:TEMP\jdk-21.0.3+9" -Recurse -Force

Write-Host "Done! Java 21 is ready."
