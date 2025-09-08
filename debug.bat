@echo off
:: Quick debug script - builds and launches RemedyBG in one step

set CHAPTER=%1
if "%CHAPTER%"=="" set CHAPTER=T3DIICHAP01

echo ==========================================
echo  Quick Debug: %CHAPTER%
echo ==========================================

:: Build debug version
call build.bat Debug %CHAPTER%

if %errorlevel% neq 0 (
    echo Build failed! Cannot debug.
    pause
    exit /b 1
)

:: Launch RemedyBG
if exist "Build\Debug\%CHAPTER%.exe" (
    echo Launching RemedyBG with %CHAPTER%.exe...
    start "" "Misc\Debug\remedybg\remedybg.exe" "Build\Debug\%CHAPTER%.exe"
) else (
    echo ERROR: Executable not found: Build\Debug\%CHAPTER%.exe
    pause
    exit /b 1
)

echo Debug session started!