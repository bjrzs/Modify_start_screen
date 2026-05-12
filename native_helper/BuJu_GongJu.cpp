/*
 * BuJu_GongJu.cpp - 开始屏幕布局辅助工具 主入口
 *
 * 命令行接口：
 *   --backup <输出目录>                  备份布局（导出注册表+文件）
 *   --restore <备份目录>                 恢复布局（导入注册表+文件+重启explorer）
 *   --restart-explorer                    重启 explorer
 *   --extract-icon <应用路径> <输出路径>    提取单个图标
 *   --extract-icons <清单文件> <输出目录>   批量提取图标
 */

#include <windows.h>
#include <shellapi.h>
#include <cstdio>
#include <io.h>
#include <fcntl.h>
#include "CeLue_CaoZuo.h"
#include "Explorer_ChongQi.h"
#include "TuBiao_TiQu.h"

/* ======================== 主入口 ======================== */

int wmain(int argc, wchar_t* argv[])
{
    _setmode(_fileno(stdout), _O_U16TEXT);

    if (argc < 2)
    {
        wprintf(L"用法:\n");
        wprintf(L"  BuJu_GongJu.exe --backup <输出目录>                  备份布局\n");
        wprintf(L"  BuJu_GongJu.exe --restore <备份目录>                 恢复布局\n");
        wprintf(L"  BuJu_GongJu.exe --restart-explorer                    重启explorer\n");
        wprintf(L"  BuJu_GongJu.exe --extract-icon <应用> <输出>           提取图标\n");
        wprintf(L"  BuJu_GongJu.exe --extract-icons <清单> <目录>          批量提取\n");
        return 1;
    }

    const wchar_t* CaoZuo = argv[1];

    /* --backup：备份布局 */
    if (_wcsicmp(CaoZuo, L"--backup") == 0)
    {
        if (argc < 3) { wprintf(L"错误: --backup 需要输出目录参数\n"); return 1; }
        return BeiFen_BuJu(argv[2]) ? 0 : 1;
    }

    /* --restore：恢复布局 + 重启 explorer */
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
