@echo off
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto done
call flutter run -d chrome --web-port=53781
:done
pause
