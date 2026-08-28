@echo off
rem lean-ctx-mcp.cmd - Windows launcher for the lean-ctx MCP wrapper.
rem Freebuff / most MCP clients spawn stdio servers without a shell, so the
rem entry must be a real executable: this .cmd is invoked via cmd.exe.
rem It delegates to lean-ctx-mcp.sh in the same directory, which resolves the active
rem project root and execs the real lean-ctx binary there.
setlocal
set "BASH="
if defined OMO_CODEX_GIT_BASH_PATH set "BASH=%OMO_CODEX_GIT_BASH_PATH%"
if not defined BASH for /f "delims=" %%i in ('where bash.exe 2^>nul') do if not defined BASH set "BASH=%%i"
if not defined BASH for /f "delims=" %%i in ('where bash 2^>nul') do if not defined BASH set "BASH=%%i"
if not defined BASH for /f "delims=" %%i in ('where git.exe 2^>nul') do (
  if not defined BASH if exist "%%~dpi..\bin\bash.exe" set "BASH=%%~dpi..\bin\bash.exe"
  if not defined BASH if exist "%%~dpi..\usr\bin\bash.exe" set "BASH=%%~dpi..\usr\bin\bash.exe"
)
if not defined BASH if defined ProgramFiles if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined BASH for /f "tokens=2*" %%a in ('set localapp 2^>nul') do if exist "%%b\Programs\Git\bin\bash.exe" set "BASH=%%b\Programs\Git\bin\bash.exe"
if not defined BASH (
  echo lean-ctx-mcp: Git Bash not found. Set OMO_CODEX_GIT_BASH_PATH or install Git for Windows. 1>&2
  exit /b 127
)
if not exist "%BASH%" (
  echo lean-ctx-mcp: Git Bash not found at "%BASH%". Set OMO_CODEX_GIT_BASH_PATH. 1>&2
  exit /b 127
)
"%BASH%" "%~dp0lean-ctx-mcp.sh" %*
exit /b %ERRORLEVEL%
