@echo off
echo ================================================
echo Flutter Windows 工具安装脚本
echo ================================================
echo.

echo 步骤1：清理环境...
taskkill /F /IM flutter.bat /T 2>nul
taskkill /F /IM dart.exe /T 2>nul
taskkill /F /IM FlutterPlugins.exe /T 2>nul
timeout /t 2 /nobreak >nul

echo 步骤2：验证下载文件大小...
for %%A in ("D:\weianzhaung\windows-x64-flutter.zip") do set size=%%~zA
echo 下载文件大小：%%size% 字节
echo 期望文件大小：84472059 字节 (80.55MB)

if %%size% LSS 80000000 (
    echo [警告] 文件大小可能不正确，请确保下载完整！
    pause
    exit /b 1
)

echo 步骤3：创建目标目录...
if not exist "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\" mkdir "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\"

echo 步骤4：复制文件到Flutter缓存目录...
copy /Y "D:\weianzhaung\windows-x64-flutter.zip" "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\windows-x64-flutter.zip"

if errorlevel 1 (
    echo [错误] 文件复制失败！
    pause
    exit /b 1
)

echo 步骤5：验证复制结果...
if exist "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\windows-x64-flutter.zip" (
    echo [成功] 文件已成功复制到Flutter缓存目录！
) else (
    echo [错误] 文件复制后找不到目标文件！
    pause
    exit /b 1
)

echo.
echo ================================================
echo 安装完成！现在准备运行Flutter应用...
echo ================================================
echo.

echo 步骤6：切换到应用目录并运行...
cd /d F:\Data-Asset\flutter_app
echo 当前目录：%CD%
echo.
echo 正在启动Flutter应用...
echo.

set PUB_HOSTED_URL=https://mirrors.tuna.tsinghua.edu.cn/dart-pub
set FLUTTER_STORAGE_BASE_URL=https://mirrors.tuna.tsinghua.edu.cn/flutter

flutter run -d windows

echo.
echo 如果应用启动失败，请手动执行以下命令：
echo cd F:\Data-Asset\flutter_app
echo flutter run -d windows
echo.

pause
