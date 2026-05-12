#pragma once

#include <windows.h>

/* 备份开始屏幕布局：导出 CloudStore 注册表 + 复制 DefaultLayouts.xml 到指定目录 */
BOOL BeiFen_BuJu(const wchar_t* ShuChu_MuLu);

/* 恢复开始屏幕布局：删除 CloudStore 键 → 导入 .reg → 覆盖 DefaultLayouts.xml */
BOOL HuiFu_BuJu(const wchar_t* BeiFen_MuLu);

/* 旧策略方式：写入组策略注册表（仅用于兼容可选模式） */
BOOL YingYong_BuJu(const wchar_t* XmlLuJing);

/* 移除布局策略 */
BOOL YiChu_CeLue();
