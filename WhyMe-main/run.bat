@echo off
echo Starting WhyMe Flutter App (Optimized)...
echo.
echo Edge/Local: http://localhost:8081
echo Mobile/Network: http://10.84.82.32:8080
echo.

REM Kill any existing Flutter processes
taskkill /f /im dart.exe >nul 2>&1
taskkill /f /im flutter.exe >nul 2>&1

REM Start optimized web-server for faster mobile response
start "Mobile Server" flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0 --release
start "Edge Browser" flutter run -d edge --web-port=8081

echo Servers starting with optimizations...
echo Edge: http://localhost:8081
echo Mobile: http://10.84.82.32:8080
pause