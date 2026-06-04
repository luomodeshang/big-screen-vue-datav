@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 修复前端依赖问题
echo ========================================
echo.

echo [步骤 1] 删除旧的依赖文件夹...
if exist node_modules (
    echo 正在删除 node_modules，这可能需要一些时间...
    rmdir /s /q node_modules
    echo ✓ node_modules 已删除
) else (
    echo ✓ node_modules 不存在
)

echo.
echo [步骤 2] 删除锁定文件...
if exist package-lock.json del /f /q package-lock.json
if exist pnpm-lock.yaml del /f /q pnpm-lock.yaml
echo ✓ 锁定文件已删除

echo.
echo [步骤 3] 清除 npm 缓存...
call npm cache clean --force
echo ✓ 缓存已清除

echo.
echo [步骤 4] 安装缺失的模块 @vue/cli-shared-utils...
call npm install @vue/cli-shared-utils@^4.5.19 --save-dev --legacy-peer-deps
if %ERRORLEVEL% NEQ 0 (
    echo ⚠ 单独安装失败，将进行完整安装
)

echo.
echo [步骤 5] 完整安装所有依赖（这可能需要几分钟）...
call npm install --legacy-peer-deps

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo ✓ 依赖安装成功！
    echo ========================================
    echo.
    echo 验证安装...
    if exist "node_modules\@vue\cli-shared-utils" (
        echo ✓ @vue/cli-shared-utils 已安装
    ) else (
        echo ✗ @vue/cli-shared-utils 未找到，尝试手动安装...
        call npm install @vue/cli-shared-utils@4.5.19 --save-dev --legacy-peer-deps
    )
    echo.
    echo 现在可以运行: npm run serve
) else (
    echo.
    echo ========================================
    echo ✗ 安装失败
    echo ========================================
    echo.
    echo 请尝试：
    echo 1. 检查网络连接
    echo 2. 使用管理员权限运行
    echo 3. 尝试使用 yarn: yarn install
)

echo.
pause




