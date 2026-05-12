/*
 * CeLue_CaoZuo.cpp - 开始屏幕布局 备份/恢复
 *
 * 备份：reg export CloudStore\DefaultAccount → .reg + 复制 DefaultLayouts.xml
 * 恢复：reg delete → reg import .reg + 覆盖 DefaultLayouts.xml → 重启 explorer
 */

#include <windows.h>
#include <shlobj.h>
#include <cstdio>
#include <cstdlib>
#include "CeLue_CaoZuo.h"

/* CloudStore 注册表路径 */
static const wchar_t* YunCunChu_JianLuJing =
    L"HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\CloudStore\\Store\\Cache\\DefaultAccount";

/* ==================== 辅助函数 ==================== */

/* 获取 %LOCALAPPDATA%\Microsoft\Windows\Shell\DefaultLayouts.xml 的完整路径 */
static BOOL HuoQu_BuJu_WenJian_LuJing(wchar_t* ShuChu, DWORD DaXiao)
{
    wchar_t LocalAppData[MAX_PATH] = {};
    if (FAILED(SHGetFolderPathW(nullptr, CSIDL_LOCAL_APPDATA, nullptr, 0, LocalAppData)))
        return FALSE;
    _snwprintf_s(ShuChu, DaXiao, _TRUNCATE,
        L"%s\\Microsoft\\Windows\\Shell\\DefaultLayouts.xml", LocalAppData);
    return TRUE;
}

/* 执行外部命令并等待完成，返回退出码（0=成功） */
static DWORD ZhiXing_MingLing(const wchar_t* MingLing)
{
    STARTUPINFOW Si = { sizeof(STARTUPINFOW) };
    PROCESS_INFORMATION Pi = {};

    wchar_t MingLing_FuBen[8192] = {};
    wcsncpy_s(MingLing_FuBen, MingLing, _TRUNCATE);

    if (!CreateProcessW(nullptr, MingLing_FuBen, nullptr, nullptr, FALSE,
        CREATE_NO_WINDOW, nullptr, nullptr, &Si, &Pi))
    {
        wprintf(L"  错误: 无法执行命令 (错误码: %lu)\n", GetLastError());
        return 1;
    }

    WaitForSingleObject(Pi.hProcess, 30000);
    DWORD TuiChuMa = 1;
    GetExitCodeProcess(Pi.hProcess, &TuiChuMa);
    CloseHandle(Pi.hThread);
    CloseHandle(Pi.hProcess);
    return TuiChuMa;
}

/* 确保目录存在（递归创建） */
static BOOL QueBao_MuLu_CunZai(const wchar_t* MuLu)
{
    DWORD ShuXing = GetFileAttributesW(MuLu);
    if (ShuXing != INVALID_FILE_ATTRIBUTES && (ShuXing & FILE_ATTRIBUTE_DIRECTORY))
        return TRUE;
    return SHCreateDirectoryExW(nullptr, MuLu, nullptr) == ERROR_SUCCESS
        || GetLastError() == ERROR_ALREADY_EXISTS;
}

/* ==================== 备份功能 ==================== */

BOOL BeiFen_BuJu(const wchar_t* ShuChu_MuLu)
{
    wprintf(L"\n[备份开始屏幕布局]\n");
    wprintf(L"  输出目录: %s\n", ShuChu_MuLu);

    if (!QueBao_MuLu_CunZai(ShuChu_MuLu))
    {
        wprintf(L"  错误: 无法创建输出目录。\n");
        return FALSE;
    }

    wchar_t RegLuJing[MAX_PATH] = {};
    _snwprintf_s(RegLuJing, _TRUNCATE, L"%s\\CloudStore.reg", ShuChu_MuLu);

    wchar_t MingLing[8192] = {};
    _snwprintf_s(MingLing, _TRUNCATE,
        L"reg.exe export \"%s\" \"%s\" /y", YunCunChu_JianLuJing, RegLuJing);

    wprintf(L"  正在导出 CloudStore 注册表...\n");
    DWORD JieGuo = ZhiXing_MingLing(MingLing);
    if (JieGuo != 0)
    {
        wprintf(L"  错误: reg export 失败 (退出码: %lu)\n", JieGuo);
        return FALSE;
    }

    if (GetFileAttributesW(RegLuJing) == INVALID_FILE_ATTRIBUTES)
    {
        wprintf(L"  错误: .reg 文件未生成。\n");
        return FALSE;
    }
    wprintf(L"  CloudStore 注册表已导出。\n");

    wchar_t YuanWenJian[MAX_PATH] = {};
    if (!HuoQu_BuJu_WenJian_LuJing(YuanWenJian, MAX_PATH))
    {
        wprintf(L"  警告: 无法获取 DefaultLayouts.xml 路径，跳过该文件。\n");
        goto WanCheng;
    }

    if (GetFileAttributesW(YuanWenJian) != INVALID_FILE_ATTRIBUTES)
    {
        wchar_t MuBiao_WenJian[MAX_PATH] = {};
        _snwprintf_s(MuBiao_WenJian, _TRUNCATE, L"%s\\DefaultLayouts.xml", ShuChu_MuLu);

        if (!CopyFileW(YuanWenJian, MuBiao_WenJian, FALSE))
            wprintf(L"  警告: 复制 DefaultLayouts.xml 失败 (错误码: %lu)\n", GetLastError());
        else
            wprintf(L"  DefaultLayouts.xml 已复制。\n");
    }
    else
    {
        wprintf(L"  信息: DefaultLayouts.xml 不存在，跳过。\n");
    }

WanCheng:
    wprintf(L"\n  备份完成。\n");
    return TRUE;
}

/* ==================== 恢复功能 ==================== */

BOOL HuiFu_BuJu(const wchar_t* BeiFen_MuLu)
{
    wprintf(L"\n[恢复开始屏幕布局]\n");
    wprintf(L"  备份目录: %s\n", BeiFen_MuLu);

    DWORD ShuXing = GetFileAttributesW(BeiFen_MuLu);
    if (ShuXing == INVALID_FILE_ATTRIBUTES || !(ShuXing & FILE_ATTRIBUTE_DIRECTORY))
    {
        wprintf(L"  错误: 备份目录不存在。\n");
        return FALSE;
    }

    wchar_t RegLuJing[MAX_PATH] = {};
    _snwprintf_s(RegLuJing, _TRUNCATE, L"%s\\CloudStore.reg", BeiFen_MuLu);

    if (GetFileAttributesW(RegLuJing) == INVALID_FILE_ATTRIBUTES)
    {
        wprintf(L"  错误: 找不到 CloudStore.reg 备份文件。\n");
        return FALSE;
    }

    wprintf(L"  正在删除当前 CloudStore 数据...\n");
    wchar_t ShanChu_MingLing[8192] = {};
    _snwprintf_s(ShanChu_MingLing, _TRUNCATE,
        L"reg.exe delete \"%s\" /f", YunCunChu_JianLuJing);

    DWORD JieGuo = ZhiXing_MingLing(ShanChu_MingLing);
    if (JieGuo != 0)
        wprintf(L"  警告: reg delete 返回非零 (退出码: %lu)，继续导入...\n", JieGuo);
    else
        wprintf(L"  CloudStore 数据已清除。\n");

    wprintf(L"  正在导入 CloudStore 注册表...\n");
    wchar_t DaoRu_MingLing[8192] = {};
    _snwprintf_s(DaoRu_MingLing, _TRUNCATE,
        L"reg.exe import \"%s\"", RegLuJing);

    JieGuo = ZhiXing_MingLing(DaoRu_MingLing);
    if (JieGuo != 0)
    {
        wprintf(L"  错误: reg import 失败 (退出码: %lu)\n", JieGuo);
        return FALSE;
    }
    wprintf(L"  CloudStore 注册表已恢复。\n");

    wchar_t BeiFen_Xml[MAX_PATH] = {};
    _snwprintf_s(BeiFen_Xml, _TRUNCATE, L"%s\\DefaultLayouts.xml", BeiFen_MuLu);

    if (GetFileAttributesW(BeiFen_Xml) != INVALID_FILE_ATTRIBUTES)
    {
        wchar_t MuBiao_Xml[MAX_PATH] = {};
        if (HuoQu_BuJu_WenJian_LuJing(MuBiao_Xml, MAX_PATH))
        {
            if (CopyFileW(BeiFen_Xml, MuBiao_Xml, FALSE))
                wprintf(L"  DefaultLayouts.xml 已恢复。\n");
            else
                wprintf(L"  警告: 恢复 DefaultLayouts.xml 失败 (错误码: %lu)\n", GetLastError());
        }
    }
    else
    {
        wprintf(L"  信息: 备份中无 DefaultLayouts.xml，跳过。\n");
    }

    wprintf(L"\n  注册表恢复完成，需重启 explorer 使布局生效。\n");
    return TRUE;
}
