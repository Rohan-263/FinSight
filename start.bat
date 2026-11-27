@echo off
cd /d "%~dp0public"

set DB_HOST=127.0.0.1
set DB_PORT=3306
set DB_NAME=finsight
set DB_USER=root
set DB_PASSWORD=
set COOKIE_SECURE=false

php -S localhost:8000
pause
