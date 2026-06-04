@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 安装前端依赖
echo ========================================
echo.

echo 正在删除旧的 node_modules...
if exist node_modules (
    rmdir /s /q node_modules
    echo node_modules 已删除
)

echo.
echo 正在删除旧的 package-lock.json...
if exist package-lock.json (
    del /f /q package-lock.json
    echo package-lock.json 已删除
)

echo.
echo 正在安装依赖（这可能需要几分钟）...
call npm install

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo 依赖安装成功！
    echo ========================================
    echo.
    echo 现在可以运行: npm run serve
) else (
    echo.
    echo ========================================
    echo 依赖安装失败，请检查错误信息
    echo ========================================
)

pause




