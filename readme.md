# 开始屏幕磁贴编辑器

Windows 10 开始屏幕磁贴可视化编辑器。读取当前布局，拖拽编辑磁贴位置和大小，一键应用到系统。
解决重装系统后需要重复设置开始屏幕的痛点。

## 功能

- **读取布局** — 调用 PowerShell `Export-StartLayout` 导出当前开始屏幕布局
- **可视化编辑** — 网格视图展示磁贴，支持：
  - 拖拽移动磁贴（同组内/跨组）
  - 右键调整大小（小 1×1 / 中 2×2 / 宽 4×2 / 大 4×4）
  - 右键取消固定
  - 添加/删除/重命名/排序分组
- **应用布局** — 通过组策略注册表 + 重启 explorer 生效
- **导入/导出** — 备份布局为 XML 文件，重装系统后一键恢复
- **图标提取** — 自动从 exe/lnk 文件提取应用图标

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| F5 | 读取当前布局 |
| Ctrl+S | 应用布局 |
| Ctrl+O | 导入备份 |
| Ctrl+E | 导出备份 |
| Ctrl+Z | 撤销修改 |
| Esc | 退出 |

## 项目结构

```
修改开始屏幕/
├── lib/
│   ├── main.dart                         入口
│   ├── models/                           数据模型
│   │   ├── CiTie_MoXing.dart             磁贴模型 (类型/大小/位置/图标)
│   │   ├── FenZu_MoXing.dart             分组模型
│   │   └── BuJu_MoXing.dart              完整布局模型
│   ├── services/                         业务服务
│   │   ├── BuJu_DuXie_FuWu.dart          布局读写 (XML 解析/生成)
│   │   ├── TuBiao_FuWu.dart              图标提取服务
│   │   └── CeLue_FuWu.dart               策略应用服务
│   ├── widgets/                          UI 组件
│   │   ├── CiTie_WangGe.dart             磁贴网格编辑器
│   │   ├── CiTie_KaPian.dart             磁贴卡片
│   │   ├── FenZu_BiaoTi.dart             分组标题栏
│   │   └── GongJu_Lan.dart               工具栏
│   └── pages/
│       └── ZhuYe.dart                    主页面
├── native_helper/                        C++ 辅助程序
│   ├── BuJu_GongJu.cpp                  主入口
│   ├── CeLue_CaoZuo.cpp/h               注册表策略操作
│   ├── Explorer_ChongQi.cpp/h           explorer 重启
│   ├── TuBiao_TiQu.cpp/h               图标提取
│   └── BianYi.bat                       编译脚本
├── windows/                             Flutter Windows 平台
└── pubspec.yaml
```

## 构建

### 前置条件

- Flutter SDK 3.x+ (已测试 3.41.9)
- Visual Studio 2022+ (C++ 桌面开发工作负载)
- Windows 10

### 编译 Flutter 应用

由于项目路径包含中文，需通过英文路径编译：
```batch
mklink /J F:\CiTie_BianJiQi "f:\flutter项目\修改开始屏幕"
cd /d F:\CiTie_BianJiQi
flutter build windows --release
rmdir F:\CiTie_BianJiQi
```

输出目录：`build\windows\x64\runner\Release\`

### 编译 C++ 辅助程序

进入 `native_helper` 目录，双击 `BianYi.bat` 或手动：
```batch
cl.exe /utf-8 /O2 /MT /W3 /EHsc BuJu_GongJu.cpp CeLue_CaoZuo.cpp Explorer_ChongQi.cpp TuBiao_TiQu.cpp /Fe:BuJu_GongJu.exe /link shell32.lib advapi32.lib user32.lib gdi32.lib
```

编译后将 `BuJu_GongJu.exe` 复制到 Flutter 输出目录（与主程序同目录）。

## 技术原理

### 布局读取
调用 PowerShell `Export-StartLayout` 导出为 LayoutModification XML，解析 `start:Group`、`start:Tile`、`start:DesktopApplicationTile` 等节点。

### 布局应用
通过组策略方式：
1. 生成修改后的 XML 文件
2. 写入 `HKCU\Software\Policies\Microsoft\Windows\Explorer\StartLayoutFile` 和 `LockedStartLayout`
3. 重启 explorer 使布局生效
4. 自动移除策略锁定（允许用户后续手动修改）

### 磁贴坐标系
以小磁贴 (1×1) 为单位，每个分组宽 6 个单位。Column/Row 表示磁贴左上角在分组内的坐标。

## 参考项目

本项目基于 [win10任务和开始菜单](../win10任务和开始菜单/readme.md) 项目的技术基础构建。


还是会出错，出错的问题 在于点击 应用按钮 的时候
会突然减少或自动删除大量的图标，再导出 就会弹出说 快捷方式不存在（但实际上 在点击 应用按钮之前 它们是存在的）
