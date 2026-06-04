@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 启动前端服务
echo ========================================
echo.

echo 检查依赖是否已安装...
if not exist node_modules (
    echo 依赖未安装，正在安装...
    call npm install
    if %ERRORLEVEL% NEQ 0 (
        echo 依赖安装失败！
        pause
        exit /b 1
    )
)

echo.
echo 正在启动前端服务...
call npm run serve

pause




