@echo off
setlocal enabledelayedexpansion

REM === 脚本所在目录 ===
set "script_dir=%~dp0"

REM === 计算清理起始目录：脚本目录的上一级 ===
for %%I in ("%script_dir%..") do set "base_dir=%%~fI"

REM === 日志目录 & 文件 ===
set "log_dir=%script_dir%clean_log"
if not exist "!log_dir!" mkdir "!log_dir!"

for /f %%i in ('powershell -Command "Get-Date -Format yyyy-MM-dd_HHmmss"') do set "timestamp=%%i"
set "log_file=!log_dir!\log_!timestamp!.txt"

REM === 调用 PowerShell 脚本，传入 BaseDir 和 LogFile 参数 ===
powershell -NoProfile -ExecutionPolicy Bypass -File "%script_dir%clean_targets.ps1" -BaseDir "!base_dir!" -LogFile "!log_file!"

echo ----------------------------------------
echo 操作完成，日志文件位于：
echo !log_file!
pause
endlocal
