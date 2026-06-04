@echo off
chcp 65001 >nul 2>&1
echo ========================================
echo 强制修复前端依赖
echo ========================================
echo.

echo [1] 强制删除 node_modules...
if exist node_modules (
    echo 正在删除，请稍候...
    rmdir /s /q node_modules
    echo ✓ 已删除
)

echo.
echo [2] 删除所有锁定文件...
del /f /q package-lock.json 2>nul
del /f /q pnpm-lock.yaml 2>nul
del /f /q yarn.lock 2>nul
echo ✓ 已删除

echo.
echo [3] 清除 npm 缓存...
call npm cache clean --force
echo ✓ 缓存已清除

echo.
echo [4] 安装指定版本的依赖（强制使用 package.json 中的版本）...
call npm install --no-save --legacy-peer-deps
call npm install @vue/cli-service@4.5.19 @vue/cli-plugin-babel@4.5.19 @vue/cli-plugin-eslint@4.5.19 @vue/cli-shared-utils@4.5.19 --save-dev --legacy-peer-deps --force

echo.
echo [5] 完整安装所有依赖...
call npm install --legacy-peer-deps

echo.
echo ========================================
echo 验证安装结果...
echo ========================================
if exist "node_modules\@vue\cli-service" (
    echo 检查 @vue/cli-service 版本...
    for /f "tokens=*" %%i in ('type "node_modules\@vue\cli-service\package.json" ^| findstr "version"') do echo %%i
)

if exist "node_modules\@vue\cli-shared-utils" (
    echo ✓ @vue/cli-shared-utils 已安装
) else (
    echo ✗ @vue/cli-shared-utils 未找到
    echo 尝试单独安装...
    call npm install @vue/cli-shared-utils@4.5.19 --save-dev --legacy-peer-deps
)

echo.
echo ========================================
echo 修复完成！
echo ========================================
echo.
echo 现在可以尝试运行: npm run serve
echo.
pause




