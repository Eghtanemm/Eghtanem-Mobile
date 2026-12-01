@echo off
cd /d "%~dp0"
echo Building PROD release APK...
call flutter build apk --flavor prod --release > build_prod_log.txt 2>&1
echo EXIT=%ERRORLEVEL% >> build_prod_log.txt
type build_prod_log.txt
