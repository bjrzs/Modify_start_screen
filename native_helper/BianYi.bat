@echo off
chcp 65001 >nul
echo ========================================
echo   编译 BuJu_GongJu.exe (布局辅助工具)
echo ========================================

REM 查找 Visual Studio 的 vcvarsall.bat（使用 vswhere 自动定位）
set "VCVARS="

REM 先用 vswhere 查找
for /f "tokens=*" %%i in ('"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -property installationPath 2^>nul') do (
    set "VCVARS=%%i\VC\Auxiliary\Build\vcvarsall.bat"
)

REM 如果 vswhere 没找到，尝试常见路径
if not defined VCVARS (
    for %%d in (
        "D:\Tools\Microsoft\Visual_Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat"
        "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat"
        "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvarsall.bat"
        "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvarsall.bat"
        "C:\Program Files\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat"
    ) do (
        if exist %%d (
            set "VCVARS=%%~d"
            goto :found
        )
    )
)

echo 错误: 找不到 Visual Studio 2022 的 vcvarsall.bat
echo 请确保安装了 Visual Studio 2022 或 Build Tools。
pause
exit /b 1

:found
echo 使用: %VCVARS%
call "%VCVARS%" x64

echo.
echo 正在编译...
cl.exe /utf-8 /O2 /MT /W3 /EHsc /DWIN32 /DNDEBUG /D_CONSOLE ^
    BuJu_GongJu.cpp CeLue_CaoZuo.cpp Explorer_ChongQi.cpp TuBiao_TiQu.cpp ^
    /Fe:BuJu_GongJu.exe ^
    /link shell32.lib advapi32.lib user32.lib gdi32.lib ole32.lib

if %ERRORLEVEL% EQU 0 (
    echo.
    echo 编译成功! 输出: BuJu_GongJu.exe
    REM 清理中间文件
    del /q *.obj 2>nul
) else (
    echo.
    echo 编译失败!
)

pause
