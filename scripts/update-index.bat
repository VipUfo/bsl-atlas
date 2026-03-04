@echo off
chcp 65001 >nul
setlocal

REM ============================================================
REM BSL Atlas — выгрузка конфигурации 1С и переиндексация
REM ============================================================

REM --- Настройки ---
set "V8=C:\Program Files\1cv8\8.3.24.1548\bin\1cv8.exe"
set "DB=D:\Bases\SmakDev"
set "DUMP_DIR=D:\1cProject\Smak\conf"
set "LOG_DIR=D:\1cProject\logs"
set "ATLAS_URL=http://localhost:8000"

REM --- Создаём папку для логов ---
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

REM --- Метка времени ---
for /f "tokens=2 delims==" %%a in ('wmic os get localdatetime /value') do set "dt=%%a"
set "TIMESTAMP=%dt:~0,4%-%dt:~4,2%-%dt:~6,2% %dt:~8,2%:%dt:~10,2%:%dt:~12,2%"

echo [%TIMESTAMP%] Начало обновления индекса BSL Atlas
echo.

REM ============================================================
REM Шаг 1: Выгрузка конфигурации из 1С
REM ============================================================
echo [Шаг 1/2] Выгрузка конфигурации из %DB%...
echo            Это может занять 5-15 минут.

"%V8%" DESIGNER /F "%DB%" /DumpConfigToFiles "%DUMP_DIR%" /Out "%LOG_DIR%\dump.log" -NoTruncate

if %ERRORLEVEL% NEQ 0 (
    echo [ОШИБКА] Выгрузка завершилась с ошибкой. Смотри лог: %LOG_DIR%\dump.log
    type "%LOG_DIR%\dump.log"
    pause
    exit /b 1
)

echo [OK] Выгрузка завершена успешно.
echo.

REM ============================================================
REM Шаг 2: Переиндексация BSL Atlas
REM ============================================================
echo [Шаг 2/2] Переиндексация BSL Atlas...

curl -s -X POST "%ATLAS_URL%/reindex" -H "Content-Type: application/json" -d "{\"force\": false}" >nul 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo [ОШИБКА] Не удалось подключиться к BSL Atlas на %ATLAS_URL%
    echo          Убедись, что сервер запущен.
    pause
    exit /b 1
)

echo [OK] Переиндексация запущена в фоне.
echo.

REM --- Проверка статуса ---
echo Статус сервера:
curl -s "%ATLAS_URL%/health"
echo.
echo.

for /f "tokens=2 delims==" %%a in ('wmic os get localdatetime /value') do set "dt=%%a"
set "TIMESTAMP2=%dt:~0,4%-%dt:~4,2%-%dt:~6,2% %dt:~8,2%:%dt:~10,2%:%dt:~12,2%"
echo [%TIMESTAMP2%] Готово!

pause
