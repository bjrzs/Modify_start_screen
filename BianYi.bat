@echo off
chcp 936 >nul
setlocal enabledelayedexpansion

echo ========================================
echo   KaiShi PingMu CiTie BianJiQi - BianYi
echo ========================================
echo.

REM Ji Lu XiangMu Gen MuLu
set "XiangMu_MuLu=%~dp0"
if "%XiangMu_MuLu:~-1%"=="\" set "XiangMu_MuLu=%XiangMu_MuLu:~0,-1%"

REM YingWen junction LuJing (RaoGuo Flutter ZhongWen LuJing WenTi)
set "YingWen_LuJing=F:\CiTie_BianJiQi"
REM ShuChu MuLu
set "ShuChu_MuLu=%XiangMu_MuLu%\build\windows\x64\runner\Release"

echo [1/4] ChaZhao Visual Studio ...
echo.

REM === Yong vswhere ZiDong DingWei VS ===
set "VCVARS="
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "!VSWHERE!" (
    for /f "tokens=*" %%i in ('"!VSWHERE!" -latest -property installationPath 2^>nul') do (
        set "VCVARS=%%i\VC\Auxiliary\Build\vcvarsall.bat"
    )
)

if not defined VCVARS (
    echo   CuoWu: ZhaobuDao Visual Studio, Qing AnZhuang VS 2022+ Han C++ ZhuoMian KaiFa.
    goto :ShiBai
)

if not exist "!VCVARS!" (
    echo   CuoWu: vcvarsall.bat BuCunZai: !VCVARS!
    goto :ShiBai
)

echo   ZhaoDao: !VCVARS!
call "!VCVARS!" x64 >nul 2>&1
echo   x64 BianYi HuanJing Yi JiaZai.
echo.

REM === BianYi C++ FuZhu ChengXu ===
echo [2/4] BianYi C++ FuZhu ChengXu BuJu_GongJu.exe ...
echo.

pushd "%XiangMu_MuLu%\native_helper"

cl.exe /nologo /utf-8 /O2 /MT /W3 /EHsc /DWIN32 /DNDEBUG /D_CONSOLE ^
    BuJu_GongJu.cpp CeLue_CaoZuo.cpp Explorer_ChongQi.cpp TuBiao_TiQu.cpp ^
    /Fe:BuJu_GongJu.exe ^
    /link /NOLOGO shell32.lib advapi32.lib user32.lib gdi32.lib ole32.lib

if !ERRORLEVEL! NEQ 0 (
    echo.
    echo   C++ BianYi ShiBai!
    popd
    goto :ShiBai
)

del /q *.obj 2>nul
echo   C++ BianYi ChengGong: native_helper\BuJu_GongJu.exe
popd
echo.

REM === ChuangJian junction LianJie ===
echo [3/4] BianYi Flutter Windows YingYong ...
echo.

if exist "%YingWen_LuJing%" (
    rmdir "%YingWen_LuJing%" 2>nul
)

echo   ChuangJian LinShi YingWen LuJing: %YingWen_LuJing%
mklink /J "%YingWen_LuJing%" "%XiangMu_MuLu%" >nul 2>&1

if not exist "%YingWen_LuJing%\pubspec.yaml" (
    echo   CuoWu: Junction ChuangJian ShiBai, Qing Yi GuanLiYuan ShenFen YunXing.
    goto :ShiBai
)

pushd "%YingWen_LuJing%"

echo   ZhengZai flutter build windows --release ...
echo   (ShouCi BianYi KeNeng XuYao Ji FenZhong, Qing NaiXin DengDai)
echo.

call flutter build windows --release

set "FLUTTER_JIEGUO=!ERRORLEVEL!"
popd

rmdir "%YingWen_LuJing%" 2>nul

if !FLUTTER_JIEGUO! NEQ 0 (
    echo.
    echo   Flutter BianYi ShiBai!
    goto :ShiBai
)

echo   Flutter BianYi ChengGong.
echo.

REM === FuZhi FuZhu ChengXu Dao ShuChu MuLu ===
echo [4/4] ZuZhuang ShuChu ...
echo.

copy /y "%XiangMu_MuLu%\native_helper\BuJu_GongJu.exe" "%ShuChu_MuLu%\" >nul

echo   Yi FuZhi BuJu_GongJu.exe Dao ShuChu MuLu.
echo.

REM === WanCheng ===
echo ========================================
echo   BianYi QuanBu WanCheng!
echo ========================================
echo.
echo   ShuChu MuLu: %ShuChu_MuLu%
echo.
echo   WenJian LieBiao:
dir /b "%ShuChu_MuLu%\*.exe" "%ShuChu_MuLu%\*.dll" 2>nul
echo.
echo   ShuangJi xiu_gai_kai_shi_ping_mu.exe JiKe YunXing.
echo.

exit /b 0

:ShiBai
echo.
echo ========================================
echo   BianYi ShiBai, Qing JianCha ShangFang CuoWu XinXi.
echo ========================================
echo.

exit /b 1
