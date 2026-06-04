@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 快速修复 @vue/cli-shared-utils 缺失问题
echo ========================================
echo.

echo 检查当前 @vue/cli-service 版本...
if exist "node_modules\@vue\cli-service\package.json" (
    for /f "tokens=2 delims=:," %%a in ('findstr /C:"\"version\"" "node_modules\@vue\cli-service\package.json"') do (
        set VERSION=%%a
        set VERSION=!VERSION:"=!
        set VERSION=!VERSION: =!
        echo 当前版本: !VERSION!
    )
)

echo.
echo [方案1] 尝试直接安装缺失的模块...
echo 如果 @vue/cli-service 是 5.x 版本，安装 5.x 的 cli-shared-utils
call npm install @vue/cli-shared-utils@^5.0.9 --save-dev --legacy-peer-deps

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ 安装成功！现在尝试启动...
    echo.
    call npm run serve
) else (
    echo.
    echo [方案2] 方案1失败，尝试安装 4.x 版本...
    call npm install @vue/cli-shared-utils@^4.5.19 --save-dev --legacy-peer-deps
    
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo ✓ 安装成功！现在尝试启动...
        echo.
        call npm run serve
    ) else (
        echo.
        echo [方案3] 需要完全重新安装...
        echo 请运行: .\强制修复.bat
    )
)

pause




