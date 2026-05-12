/*
 * Explorer_ChongQi.cpp - 重启 explorer.exe 进程
 *
 * 终止当前 explorer.exe 后等待系统自动重启，
 * 若超时未重启则手动创建 explorer 进程。
 */

#include <windows.h>
#include <tlhelp32.h>
#include <cstdio>
#include "Explorer_ChongQi.h"

/* 通过任务栏窗口获取 explorer 进程 ID */
static DWORD HuoQu_Explorer_PID()
{
    HWND hRenWuLan = FindWindowW(L"Shell_TrayWnd", nullptr);
    if (!hRenWuLan) return 0;

    DWORD JinCheng_ID = 0;
    GetWindowThreadProcessId(hRenWuLan, &JinCheng_ID);
    return JinCheng_ID;
}

BOOL ChongQi_Explorer()
{
    wprintf(L"\n[重启 explorer.exe]\n");

    DWORD ExplorerPID = HuoQu_Explorer_PID();
    if (!ExplorerPID)
    {
        wprintf(L"  警告: 找不到 explorer 进程，尝试直接启动...\n");
        STARTUPINFOW Si_QiDong = { sizeof(STARTUPINFOW) };    // 启动信息
        PROCESS_INFORMATION Pi_JinCheng = {};                   // 进程信息
        wchar_t MingLing[] = L"explorer.exe";
        CreateProcessW(nullptr, MingLing, nullptr, nullptr, FALSE, 0, nullptr, nullptr, &Si_QiDong, &Pi_JinCheng);
        CloseHandle(Pi_JinCheng.hThread);
        CloseHandle(Pi_JinCheng.hProcess);
        return TRUE;
    }

    /* 终止 explorer */
    HANDLE hExplorer = OpenProcess(PROCESS_TERMINATE, FALSE, ExplorerPID);
    if (!hExplorer)
    {
        wprintf(L"  错误: 无法打开 explorer 进程 (PID=%lu)\n", ExplorerPID);
        return FALSE;
    }

    TerminateProcess(hExplorer, 0);
    CloseHandle(hExplorer);
    wprintf(L"  explorer 已终止 (PID=%lu)，等待重启...\n", ExplorerPID);

    /* 等待最多 5 秒让系统自动重启 explorer */
    for (int i = 0; i < 10; i++)
    {
        Sleep(500);
        DWORD XinPID = HuoQu_Explorer_PID();
        if (XinPID != 0 && XinPID != ExplorerPID)
        {
            wprintf(L"  explorer 已自动重启 (新 PID=%lu)。\n", XinPID);
            return TRUE;
        }
    }

    /* 超时未自动重启，手动启动 */
    wprintf(L"  自动重启超时，手动启动 explorer...\n");
    STARTUPINFOW Si_QiDong = { sizeof(STARTUPINFOW) };
    PROCESS_INFORMATION Pi_JinCheng = {};
    wchar_t MingLing[] = L"explorer.exe";
    CreateProcessW(nullptr, MingLing, nullptr, nullptr, FALSE, 0, nullptr, nullptr, &Si_QiDong, &Pi_JinCheng);
    CloseHandle(Pi_JinCheng.hThread);
    CloseHandle(Pi_JinCheng.hProcess);

    Sleep(2000);
    wprintf(L"  explorer 已手动重启。\n");
    return TRUE;
}
