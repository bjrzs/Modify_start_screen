/*
 * TuBiao_TiQu.cpp - 从应用程序文件提取图标并保存为 BMP/PNG
 *
 * 使用 SHGetFileInfo / ExtractIconEx 获取 HICON，
 * 通过 GDI 转为 BMP 格式写入文件。
 * （避免引入 GDI+ 依赖，输出 32 位 BGRA BMP 文件，Flutter 可直接读取）
 */

#include <windows.h>
#include <shellapi.h>
#include <shlobj.h>
#include <strsafe.h>
#include <cstdio>
#include "TuBiao_TiQu.h"

#pragma comment(lib, "Shell32.lib")

/* 将 HICON 保存为 BMP 文件（含 alpha 通道的 32 位 BMP） */
static BOOL BaoCun_Icon_Wei_BMP(HICON hTuBiao, const wchar_t* ShuChu_LuJing)
{
    if (!hTuBiao) return FALSE;

    ICONINFO TuBiao_XinXi = {};   // 图标信息结构
    if (!GetIconInfo(hTuBiao, &TuBiao_XinXi))
        return FALSE;

    BITMAP WeiTu_XinXi = {};     // 位图信息
    GetObject(TuBiao_XinXi.hbmColor ? TuBiao_XinXi.hbmColor : TuBiao_XinXi.hbmMask,
              sizeof(BITMAP), &WeiTu_XinXi);

    int KuanDu = WeiTu_XinXi.bmWidth;    // 图标宽度
    int GaoDu = WeiTu_XinXi.bmHeight;     // 图标高度
    if (KuanDu <= 0 || GaoDu <= 0)
    {
        if (TuBiao_XinXi.hbmColor) DeleteObject(TuBiao_XinXi.hbmColor);
        if (TuBiao_XinXi.hbmMask)  DeleteObject(TuBiao_XinXi.hbmMask);
        return FALSE;
    }

    /* 创建兼容 DC 和 32 位 DIB */
    HDC hPingMu_DC = GetDC(nullptr);
    HDC hJianRong_DC = CreateCompatibleDC(hPingMu_DC);

    BITMAPINFO WeiTu_GeShiXinXi = {};       // BMP 格式信息
    WeiTu_GeShiXinXi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    WeiTu_GeShiXinXi.bmiHeader.biWidth = KuanDu;
    WeiTu_GeShiXinXi.bmiHeader.biHeight = -GaoDu;  // 自上而下
    WeiTu_GeShiXinXi.bmiHeader.biPlanes = 1;
    WeiTu_GeShiXinXi.bmiHeader.biBitCount = 32;
    WeiTu_GeShiXinXi.bmiHeader.biCompression = BI_RGB;

    void* pXiangSu_ShuJu = nullptr;         // 像素数据指针
    HBITMAP hDIB = CreateDIBSection(hJianRong_DC, &WeiTu_GeShiXinXi, DIB_RGB_COLORS, &pXiangSu_ShuJu, nullptr, 0);

    if (!hDIB || !pXiangSu_ShuJu)
    {
        DeleteDC(hJianRong_DC);
        ReleaseDC(nullptr, hPingMu_DC);
        if (TuBiao_XinXi.hbmColor) DeleteObject(TuBiao_XinXi.hbmColor);
        if (TuBiao_XinXi.hbmMask)  DeleteObject(TuBiao_XinXi.hbmMask);
        return FALSE;
    }

    HGDIOBJ hJiu_WeiTu = SelectObject(hJianRong_DC, hDIB);

    /* 先填充透明背景，再绘制图标 */
    RECT TianChong_QuYu = { 0, 0, KuanDu, GaoDu };
    HBRUSH hTouMing_ShuaZi = CreateSolidBrush(RGB(0, 0, 0));
    FillRect(hJianRong_DC, &TianChong_QuYu, hTouMing_ShuaZi);
    DeleteObject(hTouMing_ShuaZi);

    DrawIconEx(hJianRong_DC, 0, 0, hTuBiao, KuanDu, GaoDu, 0, nullptr, DI_NORMAL);

    SelectObject(hJianRong_DC, hJiu_WeiTu);

    /* 写入 BMP 文件 */
    DWORD HangZiJie = KuanDu * 4;                  // 每行字节数
    DWORD ShuJu_DaXiao = HangZiJie * GaoDu;        // 像素数据总大小

    BITMAPFILEHEADER WenJian_Tou = {};              // BMP 文件头
    WenJian_Tou.bfType = 0x4D42;                    // "BM"
    WenJian_Tou.bfSize = sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER) + ShuJu_DaXiao;
    WenJian_Tou.bfOffBits = sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER);

    HANDLE hWenJian = CreateFileW(ShuChu_LuJing, GENERIC_WRITE, 0, nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    BOOL XieRu_ChengGong = FALSE;

    if (hWenJian != INVALID_HANDLE_VALUE)
    {
        DWORD YiXie = 0;
        WriteFile(hWenJian, &WenJian_Tou, sizeof(BITMAPFILEHEADER), &YiXie, nullptr);
        WriteFile(hWenJian, &WeiTu_GeShiXinXi.bmiHeader, sizeof(BITMAPINFOHEADER), &YiXie, nullptr);
        WriteFile(hWenJian, pXiangSu_ShuJu, ShuJu_DaXiao, &YiXie, nullptr);
        CloseHandle(hWenJian);
        XieRu_ChengGong = TRUE;
    }

    /* 清理 */
    DeleteObject(hDIB);
    DeleteDC(hJianRong_DC);
    ReleaseDC(nullptr, hPingMu_DC);
    if (TuBiao_XinXi.hbmColor) DeleteObject(TuBiao_XinXi.hbmColor);
    if (TuBiao_XinXi.hbmMask)  DeleteObject(TuBiao_XinXi.hbmMask);

    return XieRu_ChengGong;
}

/* ========== 公共接口 ========== */

BOOL TiQu_TuBiao(const wchar_t* YingYong_LuJing, const wchar_t* ShuChu_LuJing)
{
    /* 先展开路径中的环境变量（%APPDATA% 等） */
    wchar_t ZhanKai_LuJing[MAX_PATH * 2] = {};
    DWORD ZhanKai_ChangDu = ExpandEnvironmentStringsW(YingYong_LuJing, ZhanKai_LuJing, MAX_PATH * 2);
    const wchar_t* ShiJi_LuJing = (ZhanKai_ChangDu > 0 && ZhanKai_ChangDu < MAX_PATH * 2)
        ? ZhanKai_LuJing : YingYong_LuJing;

    /* 初始化 COM（IShellLink 需要） */
    CoInitialize(nullptr);

    /* 尝试用 SHGetFileInfo 获取大图标 */
    SHFILEINFOW WenJian_XinXi = {};
    DWORD_PTR JieGuo = SHGetFileInfoW(
        ShiJi_LuJing, 0, &WenJian_XinXi, sizeof(SHFILEINFOW),
        SHGFI_ICON | SHGFI_LARGEICON
    );

    if (JieGuo && WenJian_XinXi.hIcon)
    {
        BOOL ChengGong = BaoCun_Icon_Wei_BMP(WenJian_XinXi.hIcon, ShuChu_LuJing);
        DestroyIcon(WenJian_XinXi.hIcon);
        if (ChengGong) { CoUninitialize(); return TRUE; }
    }

    /* 降级：用 ExtractIconEx 提取 */
    HICON hDaTuBiao = nullptr;
    UINT ShuLiang = ExtractIconExW(ShiJi_LuJing, 0, &hDaTuBiao, nullptr, 1);

    if (ShuLiang > 0 && hDaTuBiao)
    {
        BOOL ChengGong = BaoCun_Icon_Wei_BMP(hDaTuBiao, ShuChu_LuJing);
        DestroyIcon(hDaTuBiao);
        CoUninitialize();
        return ChengGong;
    }

    CoUninitialize();
    return FALSE;
}

BOOL PiLiang_TiQu(const wchar_t* QingDan_LuJing, const wchar_t* ShuChu_MuLu)
{
    /* 简易实现：逐行读取清单文件（每行一个路径），提取图标 */
    FILE* pWenJian = nullptr;
    _wfopen_s(&pWenJian, QingDan_LuJing, L"r,ccs=UTF-8");
    if (!pWenJian)
    {
        wprintf(L"  错误: 无法打开清单文件 %s\n", QingDan_LuJing);
        return FALSE;
    }

    int ChengGong_ShuLiang = 0;    // 成功提取数量
    int ZongShu = 0;                // 总条目数
    wchar_t Hang_HuanChong[1024] = {};

    while (fgetws(Hang_HuanChong, 1024, pWenJian))
    {
        /* 去除换行符 */
        size_t ChangDu = wcslen(Hang_HuanChong);
        while (ChangDu > 0 && (Hang_HuanChong[ChangDu - 1] == L'\n' || Hang_HuanChong[ChangDu - 1] == L'\r'))
            Hang_HuanChong[--ChangDu] = L'\0';

        if (ChangDu == 0) continue;
        ZongShu++;

        /* 生成输出文件名：将路径中的特殊字符替换为下划线 */
        wchar_t AnQuan_WenJianMing[MAX_PATH] = {};
        StringCchCopyW(AnQuan_WenJianMing, MAX_PATH, Hang_HuanChong);
        for (wchar_t* p = AnQuan_WenJianMing; *p; p++)
        {
            if (*p == L'\\' || *p == L'/' || *p == L':' || *p == L'*' ||
                *p == L'?' || *p == L'"' || *p == L'<' || *p == L'>' ||
                *p == L'|' || *p == L'%')
                *p = L'_';
        }

        wchar_t ShuChu_LuJing[MAX_PATH * 2] = {};
        StringCchPrintfW(ShuChu_LuJing, MAX_PATH * 2, L"%s\\%s.bmp", ShuChu_MuLu, AnQuan_WenJianMing);

        if (TiQu_TuBiao(Hang_HuanChong, ShuChu_LuJing))
            ChengGong_ShuLiang++;
    }

    fclose(pWenJian);
    wprintf(L"  批量提取完成: %d/%d 成功\n", ChengGong_ShuLiang, ZongShu);
    return (ChengGong_ShuLiang > 0);
}
