@echo off
setlocal enabledelayedexpansion

:: =============================================================================
:: T3D Raylib Port - Build Script
:: Supports Debug/Release builds with MSVC 2022
:: =============================================================================

:: Display banner
echo.
echo ===============================================
echo  T3D Raylib Port - Build System
echo ===============================================
echo.

:: Parse command line arguments
set CONFIG=%1
set CHAPTER=%2

if "%CONFIG%"=="" set CONFIG=Debug
if "%CHAPTER%"=="" set CHAPTER=T3DIICHAP01

echo Building: %CHAPTER% (%CONFIG%)
echo.

:: Find and setup MSVC 2022
echo [1/6] Setting up MSVC 2022...
if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat" -arch=x64 -no_logo >nul
    echo     Found: Visual Studio 2022 Community
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\Tools\VsDevCmd.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\Tools\VsDevCmd.bat" -arch=x64 -no_logo >nul
    echo     Found: Visual Studio 2022 Professional  
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\Common7\Tools\VsDevCmd.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\Common7\Tools\VsDevCmd.bat" -arch=x64 -no_logo >nul
    echo     Found: Visual Studio 2022 Enterprise
) else (
    echo     ERROR: MSVC 2022 not found!
    echo     Please install Visual Studio 2022 with C++ development tools.
    pause
    exit /b 1
)

:: Set up build paths
set SRC_DIR=Dest\%CHAPTER%
set BUILD_DIR=Build\%CONFIG%
set RAYLIB_SRC=Libs\raylib\src

:: Create output directories
echo [2/6] Creating build directories...
if not exist Build mkdir Build
if not exist %BUILD_DIR% mkdir %BUILD_DIR%
if not exist %BUILD_DIR%\obj mkdir %BUILD_DIR%\obj
echo     Created: %BUILD_DIR%

:: Check if source exists
if not exist "%SRC_DIR%" (
    echo [ERROR] Chapter source not found: %SRC_DIR%
    echo         You need to create the ported source first.
    pause
    exit /b 1
)

:: Compile raylib (only if not exists or outdated)
echo [3/6] Building raylib %CONFIG%...
set RAYLIB_LIB=%BUILD_DIR%\raylib.lib

if not exist "%RAYLIB_LIB%" (
    echo     Compiling raylib from source...
    
    :: Set raylib compile flags
    if /I "%CONFIG%"=="Debug" (
        set RAYLIB_CFLAGS=/Od /Zi /MDd /D_DEBUG
    ) else (
        set RAYLIB_CFLAGS=/O2 /MD /DNDEBUG
    )
    
    :: Compile raylib source files including GLFW
    cl /c /nologo /W2 /EHsc !RAYLIB_CFLAGS! ^
       /D_CRT_SECURE_NO_WARNINGS /DPLATFORM_DESKTOP ^
       /I%RAYLIB_SRC% /I%RAYLIB_SRC%\external\glfw\include ^
       %RAYLIB_SRC%\rcore.c ^
       %RAYLIB_SRC%\rshapes.c ^
       %RAYLIB_SRC%\rtextures.c ^
       %RAYLIB_SRC%\rtext.c ^
       %RAYLIB_SRC%\rmodels.c ^
       %RAYLIB_SRC%\utils.c ^
       %RAYLIB_SRC%\raudio.c ^
       %RAYLIB_SRC%\rglfw.c ^
       /Fo%BUILD_DIR%\obj\
    
    if !errorlevel! neq 0 (
        echo     ERROR: Failed to compile raylib
        pause
        exit /b 1
    )
    
    :: Create raylib static library
    lib /nologo /out:%RAYLIB_LIB% %BUILD_DIR%\obj\*.obj
    
    if !errorlevel! neq 0 (
        echo     ERROR: Failed to create raylib.lib
        pause
        exit /b 1
    )
    
    echo     raylib.lib created successfully
) else (
    echo     raylib.lib already exists, skipping...
)

:: Set up T3D project compile flags
echo [4/6] Configuring T3D project...
if /I "%CONFIG%"=="Debug" (
    set T3D_CFLAGS=/Od /Zi /MDd /D_DEBUG /DDEBUG_T3D
    set T3D_LFLAGS=/DEBUG /PDB:%BUILD_DIR%\%CHAPTER%.pdb
    echo     Mode: Debug ^(with PDB and assertions^)
) else (
    set T3D_CFLAGS=/O2 /MD /DNDEBUG
    set T3D_LFLAGS=
    echo     Mode: Release ^(optimized^)
)

:: Compile T3D project
echo [5/6] Building %CHAPTER%...
cl /nologo /W3 /EHsc /std:c++17 !T3D_CFLAGS! ^
   /D_CRT_SECURE_NO_WARNINGS /DPLATFORM_DESKTOP ^
   /I%RAYLIB_SRC% /I%SRC_DIR% ^
   %SRC_DIR%\*.cpp ^
   /Fe%BUILD_DIR%\%CHAPTER%.exe ^
   /Fo%BUILD_DIR%\obj\ ^
   /link !T3D_LFLAGS! ^
   %BUILD_DIR%\raylib.lib ^
   opengl32.lib gdi32.lib winmm.lib kernel32.lib user32.lib shell32.lib

if %errorlevel% neq 0 (
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

:: Success!
echo [6/6] Build completed successfully!
echo.
echo ===============================================
echo  Output: %BUILD_DIR%\%CHAPTER%.exe
if /I "%CONFIG%"=="Debug" (
    echo  Debug:  %BUILD_DIR%\%CHAPTER%.pdb
)
echo ===============================================
echo.

:: Copy assets if they exist
if exist "%SRC_DIR%\assets" (
    echo Copying assets...
    if not exist "%BUILD_DIR%\assets" mkdir "%BUILD_DIR%\assets"
    xcopy "%SRC_DIR%\assets\*" "%BUILD_DIR%\assets\" /Y /Q >nul 2>&1
    echo     Assets copied to build directory
    echo.
)

echo Build completed in: %TIME%
echo Ready for testing or debugging!
echo.