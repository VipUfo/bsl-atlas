@echo off
chcp 65001 >nul
echo Запуск BSL Atlas — himkaz (порт 8100)...

cd /d C:\Users\User\projects\bsl-atlas

REM Подгружаем .env.himkaz вместо .env
copy /Y .env.himkaz .env.active >nul

REM Запуск с переменными из .env.himkaz
set DOTENV_PATH=.env.himkaz
for /f "usebackq tokens=1,* delims==" %%a in (".env.himkaz") do (
    set "line=%%a"
    if not "!line:~0,1!"=="#" (
        set "%%a=%%b"
    )
)

setlocal enabledelayedexpansion
for /f "usebackq tokens=1,* delims==" %%a in (".env.himkaz") do (
    set "line=%%a"
    if not "!line:~0,1!"=="#" if not "%%a"=="" (
        set "%%a=%%b"
    )
)

python -m src.main
pause
