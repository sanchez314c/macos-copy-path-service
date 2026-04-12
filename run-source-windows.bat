@echo off
setlocal

echo === Running macOS Copy Path Service from source (Windows) ===

REM This is a macOS-only service - display compatibility notice
echo NOTICE: This service is designed for macOS only.
echo.
echo On macOS, use: ./run-source-mac.sh
echo.
echo Available commands:
echo   scripts\install_copy_path_service.sh  - Install Copy Path service
echo   scripts\install_run_script_service.sh  - Install Run Script service
echo   scripts\build-universal.sh             - Build distribution package

pause
