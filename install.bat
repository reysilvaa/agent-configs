@echo off
setlocal
echo ==================================================
echo    Unified AI Agent Configuration Installer
echo ==================================================
echo Launching PowerShell installer...

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*

if %ERRORLEVEL% NEQ 0 (
    echo [X] Installation failed with error code %ERRORLEVEL%.
) else (
    echo [V] Installation finished successfully.
)

pause
endlocal
