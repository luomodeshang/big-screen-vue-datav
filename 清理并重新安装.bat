@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 清理并重新安装前端依赖
echo ========================================
echo.

echo [1/4] 正在删除 node_modules 文件夹...
if exist node_modules (
    rmdir /s /q node_modules
    echo     ✓ node_modules 已删除
) else (
    echo     ✓ node_modules 不存在，跳过
)

echo.
echo [2/4] 正在删除 package-lock.json...
if exist package-lock.json (
    del /f /q package-lock.json
    echo     ✓ package-lock.json 已删除
) else (
    echo     ✓ package-lock.json 不存在，跳过
)

echo.
echo [3/4] 正在删除 pnpm-lock.yaml...
if exist pnpm-lock.yaml (
    del /f /q pnpm-lock.yaml
    echo     ✓ pnpm-lock.yaml 已删除
) else (
    echo     ✓ pnpm-lock.yaml 不存在，跳过
)

echo.
echo [4/4] 正在重新安装依赖（这可能需要几分钟，请耐心等待）...
echo.
call npm install --legacy-peer-deps

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo ✓ 依赖安装成功！
    echo ========================================
    echo.
    echo 现在可以运行: npm run serve
) else (
    echo.
    echo ========================================
    echo ✗ 依赖安装失败，请检查上面的错误信息
    echo ========================================
    echo.
    echo 如果仍然失败，可以尝试：
    echo 1. 检查网络连接
    echo 2. 清除 npm 缓存: npm cache clean --force
    echo 3. 使用 yarn: yarn install
)

echo.
pause




