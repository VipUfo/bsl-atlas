@echo off
chcp 65001 >nul

REM ============================================================
REM BSL Atlas — только переиндексация (без выгрузки из 1С)
REM ============================================================

set "ATLAS_URL=http://localhost:8000"

echo Переиндексация BSL Atlas...

curl -s -X POST "%ATLAS_URL%/reindex" -H "Content-Type: application/json" -d "{\"force\": false}"
echo.
echo.

echo Статус:
curl -s "%ATLAS_URL%/health"
echo.

pause
