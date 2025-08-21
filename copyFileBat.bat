@echo off
REM 设置命令行活动代码页为 UTF-8
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ===================================================
REM 初始化变量及路径
REM ===================================================
set "SCRIPT_DIR=%~dp0"
set "TARGET_DIR=%SCRIPT_DIR%scriptBuildFile"
set "RUN_SCRIPT_DIR=%SCRIPT_DIR%runScriptFile"
set "ENTRY_BUILD_DIR=%SCRIPT_DIR%entry\build"
set "LOG_FILE=%TARGET_DIR%\copy_log.txt"

REM ===================================================
REM 检查 scriptBuildFile 文件夹：存在则清空，否则创建
REM ===================================================
if exist "%TARGET_DIR%" (
    echo Deleting folder "%TARGET_DIR%"...
    rmdir /s /q "%TARGET_DIR%"
    echo Folder deleted.
) else (
    echo Folder "%TARGET_DIR%" does not exist.
)
if exist "%TARGET_DIR%" (
    echo 清空 "%TARGET_DIR%" 文件夹...
    del /f /q "%TARGET_DIR%\*.*" 2>nul
) else (
    mkdir "%TARGET_DIR%"
)

REM ===================================================
REM 初始化日志文件及计数变量
REM ===================================================
if exist "%LOG_FILE%" del "%LOG_FILE%"
echo 操作开始时间: %date% %time% > "%LOG_FILE%"
echo ------------------------------- >> "%LOG_FILE%"
echo 开始复制 hsp 文件... >> "%LOG_FILE%"
set /a FILE_COUNT=0

REM ===================================================
REM 递归查找所有 .hsp 文件
REM 排除路径中包含 "oh_modules" 的文件夹，
REM 仅处理路径包含 "\build\"，
REM 排除文件名中包含 "unsigned" 的 .hsp，
REM 仅复制文件名中包含 "signed" 的 .hsp，
REM 并记录日志
REM ===================================================
for /r %%f in (*.hsp) do (
    REM 跳过 oh_modules 目录
    echo %%f | findstr /i "\\oh_modules\\" >nul
    if !errorlevel! == 0 (
        rem skip
    ) else (
        REM 仅处理包含 \build\ 路径
        echo %%f | findstr /i "\\build\\" >nul
        if !errorlevel! == 0 (
            REM 排除文件名含 unsigned
            echo %%~nxf | findstr /i "unsigned" >nul
            if !errorlevel! == 1 (
                REM 仅复制文件名含 signed
                echo %%~nxf | findstr /i "signed" >nul
                if !errorlevel! == 0 (
                    set "FILENAME=%%~nxf"
                    set "DEST_FILE=%TARGET_DIR%\!FILENAME!"
                    
                    REM 删除目标同名文件（若存在）
                    if exist "!DEST_FILE!" del /f /q "!DEST_FILE!"
                    
                    REM 执行复制
                    copy "%%f" "!DEST_FILE!" >nul
                    echo Copied: %%f → !DEST_FILE!
                    
                    REM 计数与日志
                    set /a FILE_COUNT+=1
                    set "REL_PATH=%%f"
                    set "REL_PATH=!REL_PATH:%SCRIPT_DIR%=!"
                    echo 复制文件: !REL_PATH! >> "%LOG_FILE%"
                )
            )
        )
    )
)
REM ===================================================
REM 复制 runScriptFile 文件夹下所有文件到 TARGET_DIR
REM ===================================================
echo ------------------------------- >> "%LOG_FILE%"
echo 开始复制 runScriptFile 文件夹中的文件... >> "%LOG_FILE%"
if exist "%RUN_SCRIPT_DIR%" (
    for %%g in ("%RUN_SCRIPT_DIR%\*.*") do (
        copy "%%g" "%TARGET_DIR%" >nul
        echo Copied: %%g → %TARGET_DIR%
        
        set /a FILE_COUNT+=1
        
        set "REL_PATH=%%g"
        set "REL_PATH=!REL_PATH:%SCRIPT_DIR%=!"
        echo 复制文件: !REL_PATH! >> "%LOG_FILE%"
    )
) else (
    echo runScriptFile 文件夹不存在. >> "%LOG_FILE%"
)

REM ===================================================
REM 复制 entry\build 文件夹下的 .hap 文件
REM 排除路径中包含 "oh_modules" 且文件名中包含 "unsigned" 的文件
REM ===================================================
echo ------------------------------- >> "%LOG_FILE%"
echo 开始复制 entry\build 文件夹中的 .hap 文件... >> "%LOG_FILE%"
if exist "%ENTRY_BUILD_DIR%" (
    for /r "%ENTRY_BUILD_DIR%" %%h in (*.hap) do (
        REM 检查路径中是否包含 "\oh_modules\"
        echo %%h | findstr /i "\\oh_modules\\" >nul
        if !errorlevel! == 0 (
            REM 若路径中包含 oh_modules，则跳过，并记录日志
            set "REL_PATH=%%h"
            set "REL_PATH=!REL_PATH:%SCRIPT_DIR%=!"
            echo 跳过文件（路径含 oh_modules）：!REL_PATH! >> "%LOG_FILE%"
        ) else (
            REM 检查文件名是否包含 "unsigned"
            echo %%~nxh | findstr /i "unsigned" >nul
            if !errorlevel! == 0 (
                REM 文件名中包含 unsigned，不复制，记录日志
                set "REL_PATH=%%h"
                set "REL_PATH=!REL_PATH:%SCRIPT_DIR%=!"
                echo 跳过文件（文件名含 unsigned）：!REL_PATH! >> "%LOG_FILE%"
            ) else (
                set "FILENAME=%%~nxh"
                set "DEST_FILE=%TARGET_DIR%\!FILENAME!"
                
                REM 如目标中存在同名文件，则先删除
                if exist "!DEST_FILE!" (
                    del /f /q "!DEST_FILE!" >nul
                )
                
                REM 复制 .hap 文件
                copy "%%h" "!DEST_FILE!" >nul
                echo Copied: %%h → !DEST_FILE!
                
                set /a FILE_COUNT+=1
                
                set "REL_PATH=%%h"
                set "REL_PATH=!REL_PATH:%SCRIPT_DIR%=!"
                echo 复制文件: !REL_PATH! >> "%LOG_FILE%"
            )
        )
    )
) else (
    echo entry\build 文件夹不存在. >> "%LOG_FILE%"
)
REM ===================================================
REM 创建时间戳文件夹并备份文件（修复部分）
REM ===================================================
REM 使用WMIC获取标准时间戳
for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value ^| find "="') do set "datetime=%%I"
set "YYYY=!datetime:~0,4!"
set "MM=!datetime:~4,2!"
set "DD=!datetime:~6,2!"
set "HH=!datetime:~8,2!"
set "Min=!datetime:~10,2!"
set "Sec=!datetime:~12,2!"
set "TIMESTAMP=!YYYY!-!MM!-!DD!_!HH!-!Min!-!Sec!"
set "TIMESTAMP_FOLDER=!TIMESTAMP!_test_package"

REM 创建文件夹并复制文件
mkdir "!TARGET_DIR!\!TIMESTAMP_FOLDER!" 2>nul
if exist "!TARGET_DIR!\!TIMESTAMP_FOLDER!" (
    REM 关键修复：使用正确的xcopy参数
    xcopy /y "!TARGET_DIR!\*" "!TARGET_DIR!\!TIMESTAMP_FOLDER!\" >nul

    REM 统计备份文件数量
    set /a BACKUP_COUNT=0
    for /f %%a in ('dir /a-d /b "!TARGET_DIR!\!TIMESTAMP_FOLDER!" ^| find /c /v ""') do set /a BACKUP_COUNT=%%a

    echo ------------------------------- >> "!LOG_FILE!"
    echo 已创建备份文件夹: !TIMESTAMP_FOLDER! >> "!LOG_FILE!"
    echo 备份文件数: !BACKUP_COUNT! >> "!LOG_FILE!"
) else (
    echo ------------------------------- >> "!LOG_FILE!"
    echo 错误: 无法创建备份文件夹! >> "!LOG_FILE!"
)
REM ===================================================
REM 记录操作结束时间及复制文件统计
REM ===================================================
echo ------------------------------- >> "%LOG_FILE%"
echo 操作结束时间: %date% %time% >> "%LOG_FILE%"
echo 总共复制文件数: !FILE_COUNT! >> "%LOG_FILE%"
echo 所有操作完成，详情请查看日志文件: %LOG_FILE%

echo.
echo ================================================================================================================
echo  运行脚本后存在问题及时和辉鑫沟通，优先查看输出的日志copy_log.txt，所有的安装文件在项目根目录的scriptFileBuildFile中
echo ================================================================================================================
echo.

pause
