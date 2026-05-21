@echo off
REM ====================================================================
REM   بناء نسخة منصَّبة من «نظام إدارة التمارين»
REM   1) يُجمّع التطبيق إلى dist\LF_TrainingEvaluation عبر PyInstaller
REM   2) يُولّد ملف dist_installer\LF_TrainingEvaluation_Setup_*.exe
REM      عبر Inno Setup إن كان مثبَّتاً (ISCC.exe)
REM ====================================================================
chcp 65001 >NUL
setlocal ENABLEDELAYEDEXPANSION

cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] .venv غير موجود. شغّل أولاً: python -m venv .venv && .venv\Scripts\pip install -r requirements.txt
    pause
    exit /b 1
)

echo.
echo === [1/3] تنظيف مجلدات البناء السابقة ===
if exist "build"          rd /S /Q "build"
if exist "dist"           rd /S /Q "dist"

echo.
echo === [2/3] تنفيذ PyInstaller ===
".venv\Scripts\python.exe" -m PyInstaller LF_TrainingEvaluation.spec --noconfirm
if errorlevel 1 (
    echo [ERROR] فشل PyInstaller.
    pause
    exit /b 1
)

if not exist "dist\LF_TrainingEvaluation\LF_TrainingEvaluation.exe" (
    echo [ERROR] لم يُنتَج LF_TrainingEvaluation.exe.
    pause
    exit /b 1
)

echo.
echo === [3/3] توليد المنصِّب (Inno Setup) ===

set "ISCC="
for %%P in (
    "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
    "%ProgramFiles%\Inno Setup 6\ISCC.exe"
    "%ProgramFiles(x86)%\Inno Setup 5\ISCC.exe"
) do (
    if exist %%~P (
        set "ISCC=%%~P"
        goto :found_iscc
    )
)

:found_iscc
if not defined ISCC (
    echo [WARN] لم يُعثر على Inno Setup ISCC.exe.
    echo        ثبّت Inno Setup من https://jrsoftware.org/isinfo.php
    echo        أو وزّع مجلد dist\LF_TrainingEvaluation كما هو.
    echo.
    echo بقي عندك مجلد جاهز للنسخ:
    echo    %CD%\dist\LF_TrainingEvaluation
    pause
    exit /b 0
)

if not exist "dist_installer" mkdir "dist_installer"
"%ISCC%" installer.iss
if errorlevel 1 (
    echo [ERROR] فشل توليد ملف التنصيب.
    pause
    exit /b 1
)

echo.
echo ====================================================================
echo  اكتمل البناء بنجاح.
echo  ملف التنصيب موجود في:
echo     %CD%\dist_installer\
echo  وزّع ملف LF_TrainingEvaluation_Setup_*.exe على جهاز الخادم.
echo ====================================================================
echo.
pause
endlocal
