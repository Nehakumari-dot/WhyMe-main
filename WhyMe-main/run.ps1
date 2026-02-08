Write-Host "Starting WhyMe Flutter App..." -ForegroundColor Green
Write-Host ""
Write-Host "Edge/Local: http://localhost:8080" -ForegroundColor Yellow
Write-Host "Mobile: http://127.0.0.1:8080" -ForegroundColor Yellow
Write-Host "Live Reload: Enabled" -ForegroundColor Yellow
Write-Host ""

# Kill any existing Flutter processes
Get-Process -Name "dart" -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process -Name "flutter" -ErrorAction SilentlyContinue | Stop-Process -Force

# Start Flutter with Edge as default and fixed port
flutter run -d edge --web-port=8080 --web-hostname=127.0.0.1