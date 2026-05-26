$ErrorActionPreference = "Stop"

$sdkPath = "C:\src"
$zipPath = "$sdkPath\flutter.zip"
$flutterBin = "$sdkPath\flutter\bin"

# 1. Create directory if not exists
if (!(Test-Path $sdkPath)) {
    Write-Host "Creating directory $sdkPath..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $sdkPath | Out-Null
}

# 2. Download Flutter stable SDK (Version 3.22.2 stable)
$url = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.2-stable.zip"
Write-Host "Downloading Flutter SDK from $url..." -ForegroundColor Cyan
Write-Host "This will take a few minutes (approx. 900 MB)..." -ForegroundColor Yellow

# Use a WebClient with progress indication
$webClient = New-Object System.Net.WebClient
$webClient.DownloadFile($url, $zipPath)

# 3. Extract SDK
Write-Host "Extracting Flutter SDK to $sdkPath..." -ForegroundColor Cyan
Expand-Archive -Path $zipPath -DestinationPath $sdkPath -Force

# 4. Remove Zip
Write-Host "Cleaning up ZIP file..." -ForegroundColor Cyan
Remove-Item -Path $zipPath -Force

# 5. Add to PATH
Write-Host "Adding Flutter to User Path..." -ForegroundColor Cyan
$oldPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
if ($oldPath -notlike "*flutter\bin*") {
    $newPath = "$oldPath;$flutterBin"
    [System.Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    $env:Path = "$env:Path;$flutterBin"
    Write-Host "Flutter added to User PATH environment variable successfully!" -ForegroundColor Green
} else {
    Write-Host "Flutter already present in PATH." -ForegroundColor Yellow
}

# 6. Run doctor
Write-Host "Running flutter doctor to verify..." -ForegroundColor Cyan
& flutter doctor

Write-Host "--------------------------------------------------------" -ForegroundColor Green
Write-Host "Setup Completed! Please restart your terminal/IDE." -ForegroundColor Green
Write-Host "Then run: flutter create . --org com.fideltranslate.app" -ForegroundColor Green
Write-Host "--------------------------------------------------------" -ForegroundColor Green
