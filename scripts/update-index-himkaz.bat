@echo off
chcp 65001 >nul
setlocal

REM ============================================================
REM BSL Atlas — выгрузка HIMKAZ и переиндексация
REM ============================================================

set "V8=C:\Program Files\1cv8\8.3.24.1548\bin\1cv8.exe"
set "DB=D:\Bases\HIMKAZ"
set "DUMP_DIR=D:\1cProject\himkaz\conf"
set "LOG_DIR=D:\1cProject\logs"
set "ATLAS_URL=http://localhost:8100"

if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

for /f "tokens=2 delims==" %%a in ('wmic os get localdatetime /value') do set "dt=%%a"
set "TIMESTAMP=%dt:~0,4%-%dt:~4,2%-%dt:~6,2% %dt:~8,2%:%dt:~10,2%:%dt:~12,2%"

echo [%TIMESTAMP%] Начало обновления индекса BSL Atlas (HIMKAZ)
echo.

echo [Шаг 1/2] Выгрузка конфигурации из %DB%...
"%V8%" DESIGNER /F "%DB%" /DumpConfigToFiles "%DUMP_DIR%" /Out "%LOG_DIR%\dump-himkaz.log" -NoTruncate

if %ERRORLEVEL% NEQ 0 (
    echo [ОШИБКА] Выгрузка завершилась с ошибкой. Смотри лог: %LOG_DIR%\dump-himkaz.log
    type "%LOG_DIR%\dump-himkaz.log"
    pause
    exit /b 1
)

echo [OK] Выгрузка завершена.
echo.

echo [Шаг 2/2] Переиндексация BSL Atlas (HIMKAZ)...
curl -s -X POST "%ATLAS_URL%/reindex" -H "Content-Type: application/json" -d "{\"force\": false}" >nul 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo [ОШИБКА] Не удалось подключиться к BSL Atlas на %ATLAS_URL%
    pause
    exit /b 1
)

echo [OK] Переиндексация запущена.
echo.
echo Статус:
curl -s "%ATLAS_URL%/health"
echo.

pause
