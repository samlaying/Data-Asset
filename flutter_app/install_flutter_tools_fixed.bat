@echo off
chcp 65001 >nul
echo ================================================
echo Flutter Windows 工具安装脚本 (修复版)
echo ================================================
echo.

echo 步骤1：清理环境...
taskkill /F /IM flutter.bat /T 2>nul
taskkill /F /IM dart.exe /T 2>nul
timeout /t 2 /nobreak >nul

echo 步骤2：验证下载文件...
dir "D:\weianzhaung\windows-x64-flutter.zip"
echo.

echo 步骤3：创建目标目录 (分步创建)...
mkdir "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937" 2>nul
mkdir "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug" 2>nul

echo 步骤4：复制文件到Flutter缓存目录...
echo 源文件: D:\weianzhaung\windows-x64-flutter.zip
echo 目标: D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\windows-x64-flutter.zip
echo.

copy /Y "D:\weianzhaung\windows-x64-flutter.zip" "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\windows-x64-flutter.zip"

if errorlevel 1 (
    echo [错误] 文件复制失败！
    pause
    exit /b 1
)

echo.
echo [成功] 文件已成功复制！
echo.

echo 步骤5：验证复制结果...
dir "D:\weianzhaung\flutter\bin\cache\downloads\storage.flutter-io.cn\flutter_infra_release\flutter\42d3d75a56efe1a2e9902f52dc8006099c45d937\windows-x64-debug\windows-x64-flutter.zip"
echo.

echo ================================================
echo 安装完成！现在启动Flutter应用...
echo ================================================
echo.

cd /d F:\Data-Asset\flutter_app
echo 当前目录：%CD%
echo.

echo 正在清理Flutter缓存...
flutter clean

echo.
echo 正在启动Flutter应用...
echo.

set PUB_HOSTED_URL=https://mirrors.tuna.tsinghua.edu.cn/dart-pub
set FLUTTER_STORAGE_BASE_URL=https://mirrors.tuna.tsinghua.edu.cn/flutter

flutter run -d windows

echo.
pause
