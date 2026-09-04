@echo off
rem lean-ctx-mcp.cmd - Windows launcher for the lean-ctx MCP wrapper.
rem Freebuff / most MCP clients spawn stdio servers without a shell, so the
rem entry must be a real executable: this .cmd is invoked via cmd.exe.
rem
rem Mode 1 (preferred): delegates to lean-ctx-mcp.sh (same directory), which
rem resolves the active project root and execs the real lean-ctx binary there.
rem Requires Git Bash, auto-detected below (override: OMO_CODEX_GIT_BASH_PATH).
rem
rem Mode 2 (fallback): Git Bash not found -> launches lean-ctx directly via
rem LEAN_CTX_BIN or PATH lookup. No project-root detection / watchdog; set
rem LEAN_CTX_PROJECT_ROOT yourself if the client spawns from $HOME.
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

rem --- Mode 1: Git Bash tersedia -> delegate ke wrapper .sh ---
if defined BASH if exist "%BASH%" (
  "%BASH%" "%~dp0lean-ctx-mcp.sh" %*
  exit /b
)

rem --- Mode 2: fallback tanpa Git Bash -> jalankan lean-ctx langsung ---
echo lean-ctx-mcp: Git Bash not found. Launching lean-ctx directly ^(no project-root detection / watchdog^). 1>&2
echo lean-ctx-mcp: Set LEAN_CTX_PROJECT_ROOT atau OMO_CODEX_GIT_BASH_PATH untuk mode penuh. 1>&2
set "LEAN="
rem 2a. LEAN_CTX_BIN sebagai file
if defined LEAN_CTX_BIN if exist "%LEAN_CTX_BIN%" set "LEAN=%LEAN_CTX_BIN%"
rem 2b. LEAN_CTX_BIN sebagai direktori (scan lokasi umum)
if not defined LEAN if defined LEAN_CTX_BIN if exist "%LEAN_CTX_BIN%\" (
  if exist "%LEAN_CTX_BIN%\bin\lean-ctx.exe" set "LEAN=%LEAN_CTX_BIN%\bin\lean-ctx.exe"
  if not defined LEAN if exist "%LEAN_CTX_BIN%\lean-ctx.exe" set "LEAN=%LEAN_CTX_BIN%\lean-ctx.exe"
  if not defined LEAN if exist "%LEAN_CTX_BIN%\bin\lean-ctx.js" set "LEAN=%LEAN_CTX_BIN%\bin\lean-ctx.js"
  if not defined LEAN if exist "%LEAN_CTX_BIN%\lean-ctx.js" set "LEAN=%LEAN_CTX_BIN%\lean-ctx.js"
)
rem 2c. PATH lookup (prioritas .exe, lalu shim .cmd, lalu nama polos)
if not defined LEAN for /f "delims=" %%i in ('where lean-ctx.exe 2^>nul') do if not defined LEAN set "LEAN=%%i"
if not defined LEAN for /f "delims=" %%i in ('where lean-ctx.cmd 2^>nul') do if not defined LEAN set "LEAN=%%i"
if not defined LEAN for /f "delims=" %%i in ('where lean-ctx 2^>nul') do if not defined LEAN set "LEAN=%%i"

if not defined LEAN (
  echo lean-ctx-mcp: lean-ctx not found. Install it ^(npm i -g lean-ctx-bin^) atau set LEAN_CTX_BIN. 1>&2
  exit /b 127
)

rem 2d. Jalankan: .js via node, lainnya via call (menangani shim .cmd/.bat)
if /i "%~xLEAN%"==".js" (
  node "%LEAN%" %*
  exit /b
)
call "%LEAN%" %*
exit /b
