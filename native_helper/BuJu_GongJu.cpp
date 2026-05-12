/*
 * BuJu_GongJu.cpp - 开始屏幕布局辅助工具 主入口
 *
 * 命令行接口：
 *   --backup <输出目录>                  备份布局（导出注册表+文件）
 *   --restore <备份目录>                 恢复布局（导入注册表+文件+重启explorer）
 *   --apply <XML路径>                    策略方式应用布局（兼容，仅对已存在 .lnk 有效）
 *   --remove                             移除策略
 *   --restart-explorer                    重启 explorer
 *   --extract-icon <应用路径> <输出路径>    提取单个图标
 *   --extract-icons <清单文件> <输出目录>   批量提取图标
 *
 * 需要管理员权限的操作会通过 UAC 自动提升。
 */

#include <windows.h>
#include <shellapi.h>
#include <cstdio>
#include <io.h>
#include <fcntl.h>
#include "CeLue_CaoZuo.h"
#include "Explorer_ChongQi.h"
#include "TuBiao_TiQu.h"

/* ======================== 辅助：检查是否有管理员权限 ======================== */

static BOOL ShiFou_GuanLiYuan()
{
    BOOL JieGuo = FALSE;
    SID_IDENTIFIER_AUTHORITY NtAuthority = SECURITY_NT_AUTHORITY;
    PSID GuanLiYuan_Zu = nullptr;

    if (AllocateAndInitializeSid(&NtAuthority, 2,
        SECURITY_BUILTIN_DOMAIN_RID, DOMAIN_ALIAS_RID_ADMINS,
        0, 0, 0, 0, 0, 0, &GuanLiYuan_Zu))
    {
        CheckTokenMembership(nullptr, GuanLiYuan_Zu, &JieGuo);
        FreeSid(GuanLiYuan_Zu);
    }
    return JieGuo;
}

/* 以管理员身份重新运行自身（同参数） */
static int TiSheng_QuanXian(int CanShu_ShuLiang, wchar_t* CanShu_LieBiao[])
{
    wchar_t ExeLuJing[MAX_PATH] = {};
    GetModuleFileNameW(nullptr, ExeLuJing, MAX_PATH);

    wchar_t CanShu_ZiFu[4096] = {};
    for (int i = 1; i < CanShu_ShuLiang; i++)
    {
        if (i > 1) wcscat_s(CanShu_ZiFu, L" ");
        if (wcschr(CanShu_LieBiao[i], L' '))
        {
            wcscat_s(CanShu_ZiFu, L"\"");
            wcscat_s(CanShu_ZiFu, CanShu_LieBiao[i]);
            wcscat_s(CanShu_ZiFu, L"\"");
        }
        else
        {
            wcscat_s(CanShu_ZiFu, CanShu_LieBiao[i]);
        }
    }

    SHELLEXECUTEINFOW ShellZhiXing = { sizeof(SHELLEXECUTEINFOW) };
    ShellZhiXing.lpVerb = L"runas";
    ShellZhiXing.lpFile = ExeLuJing;
    ShellZhiXing.lpParameters = CanShu_ZiFu;
    ShellZhiXing.nShow = SW_HIDE;
    ShellZhiXing.fMask = SEE_MASK_NOCLOSEPROCESS;

    if (ShellExecuteExW(&ShellZhiXing))
    {
        if (ShellZhiXing.hProcess)
        {
            WaitForSingleObject(ShellZhiXing.hProcess, 60000);
            DWORD TuiChuMa = 1;
            GetExitCodeProcess(ShellZhiXing.hProcess, &TuiChuMa);
            CloseHandle(ShellZhiXing.hProcess);
            return static_cast<int>(TuiChuMa);
        }
        return 0;
    }

    return 1;
}

/* ======================== 主入口 ======================== */

int wmain(int argc, wchar_t* argv[])
{
    _setmode(_fileno(stdout), _O_U16TEXT);

    if (argc < 2)
    {
        wprintf(L"用法:\n");
        wprintf(L"  BuJu_GongJu.exe --backup <输出目录>                  备份布局\n");
        wprintf(L"  BuJu_GongJu.exe --restore <备份目录>                 恢复布局\n");
        wprintf(L"  BuJu_GongJu.exe --apply <XML路径>                    策略方式应用\n");
        wprintf(L"  BuJu_GongJu.exe --remove                             移除策略\n");
        wprintf(L"  BuJu_GongJu.exe --restart-explorer                    重启explorer\n");
        wprintf(L"  BuJu_GongJu.exe --extract-icon <应用> <输出>           提取图标\n");
        wprintf(L"  BuJu_GongJu.exe --extract-icons <清单> <目录>          批量提取\n");
        return 1;
    }

    const wchar_t* CaoZuo = argv[1];

    /* --backup：备份布局（不需要管理员权限） */
    if (_wcsicmp(CaoZuo, L"--backup") == 0)
    {
        if (argc < 3) { wprintf(L"错误: --backup 需要输出目录参数\n"); return 1; }
        return BeiFen_BuJu(argv[2]) ? 0 : 1;
    }

    /* --restore：恢复布局（不需要管理员，但需重启 explorer） */
    if (_wcsicmp(CaoZuo, L"--restore") == 0)
    {
        if (argc < 3) { wprintf(L"错误: --restore 需要备份目录参数\n"); return 1; }

        if (!HuiFu_BuJu(argv[2]))
            return 1;

        wprintf(L"\n  正在重启 explorer 使布局生效...\n");
        ChongQi_Explorer();

        wprintf(L"\n  布局恢复完毕。\n");
        return 0;
    }

    /* --apply：策略方式应用布局（兼容模式） */
    if (_wcsicmp(CaoZuo, L"--apply") == 0)
    {
        if (argc < 3) { wprintf(L"错误: --apply 需要 XML 文件路径参数\n"); return 1; }

        if (!YingYong_BuJu(argv[2]))
        {
            if (!ShiFou_GuanLiYuan())
                return TiSheng_QuanXian(argc, argv);
            return 1;
        }

        wprintf(L"\n  第一步: 重启 explorer 应用锁定布局...\n");
        ChongQi_Explorer();
        Sleep(8000);

        wprintf(L"  第二步: 移除策略锁定...\n");
        YiChu_CeLue();

        wprintf(L"  第三步: 重启 explorer 解除锁定...\n");
        ChongQi_Explorer();

        wprintf(L"\n  布局已应用完毕。\n");
        return 0;
    }

    /* --remove：移除策略 */
    if (_wcsicmp(CaoZuo, L"--remove") == 0)
    {
        return YiChu_CeLue() ? 0 : 1;
    }

    /* --restart-explorer：重启 explorer */
    if (_wcsicmp(CaoZuo, L"--restart-explorer") == 0)
    {
        return ChongQi_Explorer() ? 0 : 1;
    }

    /* --extract-icon：提取单个图标 */
    if (_wcsicmp(CaoZuo, L"--extract-icon") == 0)
    {
        if (argc < 4) { wprintf(L"错误: --extract-icon 需要 <应用路径> <输出路径> 两个参数\n"); return 1; }
        return TiQu_TuBiao(argv[2], argv[3]) ? 0 : 1;
    }

    /* --extract-icons：批量提取图标 */
    if (_wcsicmp(CaoZuo, L"--extract-icons") == 0)
    {
        if (argc < 4) { wprintf(L"错误: --extract-icons 需要 <清单文件> <输出目录> 两个参数\n"); return 1; }
        return PiLiang_TiQu(argv[2], argv[3]) ? 0 : 1;
    }

    wprintf(L"未知命令: %s\n", CaoZuo);
    return 1;
}
