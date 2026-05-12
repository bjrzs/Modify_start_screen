#pragma once

#include <windows.h>

/* 从应用文件（exe/lnk 等）提取图标，保存为 PNG */
BOOL TiQu_TuBiao(const wchar_t* YingYong_LuJing, const wchar_t* ShuChu_LuJing);

/* 批量提取图标：从 JSON 清单文件读取列表，输出到指定目录 */
BOOL PiLiang_TiQu(const wchar_t* QingDan_LuJing, const wchar_t* ShuChu_MuLu);
