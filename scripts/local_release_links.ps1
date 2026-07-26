param(
  [int]$Port = 8080
)

$ErrorActionPreference = "Stop"

Write-Host "Building Flutter web and Android artifacts..."
flutter pub get
flutter build web --release
flutter build apk --release
flutter build appbundle --release

$deployPath = Join-Path $PSScriptRoot "..\deploy_local"
if (Test-Path $deployPath) {
  Remove-Item $deployPath -Recurse -Force
}
New-Item -ItemType Directory -Path $deployPath | Out-Null
New-Item -ItemType Directory -Path (Join-Path $deployPath "downloads") | Out-Null

Copy-Item (Join-Path $PSScriptRoot "..\build\web\*") $deployPath -Recurse -Force
Copy-Item (Join-Path $PSScriptRoot "..\build\app\outputs\flutter-apk\app-release.apk") (Join-Path $deployPath "downloads") -Force
Copy-Item (Join-Path $PSScriptRoot "..\build\app\outputs\bundle\release\app-release.aab") (Join-Path $deployPath "downloads") -Force
Copy-Item (Join-Path $PSScriptRoot "..\deploy_template\index.html") (Join-Path $deployPath "downloads\index.html") -Force

Push-Location $deployPath
Write-Host "Serving at http://localhost:$Port"
Write-Host "Web app link: http://localhost:$Port/"
Write-Host "Download page: http://localhost:$Port/downloads/"
python -m http.server $Port
Pop-Location
