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



# 为什么我们自己程序做不到"编辑后直接应用"，只能走"整体备份/恢复"这条路

下面详细解释为什么我们自己程序做不到"编辑后直接应用"，只能走"整体备份/恢复"这条路：

**核心原因是 CloudStore 注册表数据是一个不透明的二进制 blob，微软没有公开其格式。**

看你备份的 `CloudStore.reg`（368KB，2297 行），关键数据结构是这样的：

```
29:[...tilecollectioncontainer\Current]
"Data"=hex:02,00,00,00,d8,28,ae,d5,...
```

每个注册表键下面都是一个 `"Data"=hex:` 的巨大二进制值。这里面编码了磁贴的全部信息——分组名称、磁贴位置（行/列）、大小、AppUserModelID、内部 GUID 索引等等，但它用的是**微软私有的 protobuf 类似编码**（CloudStore Binary Format），特征包括：

- 变长整数编码（varint），如 `0a,05,af,9b,a3,89,01`
- 嵌套的 tag-length-value 结构
- 各种内部 GUID 交叉引用（分组 ID 引用磁贴 ID，磁贴 ID 引用集合 ID）
- 时间戳字段（同步用的版本号）

这些都不是文档化的格式。即使有人做过部分逆向（有一些开源项目尝试过），这个格式**在不同 Windows 10 版本之间会变化**，而且各字段之间存在**校验和/一致性约束**——你改了一个磁贴的位置，可能需要同时更新多个键下的 binary data（至少涉及 `tilecollection`、`localstarttilepropertiesmap`、`unifiedtile.localstartglobalproperties` 等），并且内部的时间戳/版本号也得对得上，否则 explorer 加载时检测到数据不一致就会丢弃修改甚至重置。

与之对比，**XML 策略方式**（`LayoutModificationTemplate`）虽然格式公开，但它本质上是给 OEM/企业部署**全新用户配置文件**用的，对已有用户只能"覆盖"，且 Windows 会严格校验每个 `.lnk` 是否存在，不存在的直接丢弃——这就是你之前遇到"18个只恢复了3个"的原因。

所以现状是：

| 方式                       | 能否精确恢复       | 为什么                                                       |
| -------------------------- | ------------------ | ------------------------------------------------------------ |
| XML 策略                   | 不能               | 会丢弃不存在的 .lnk，且不支持 UWP 应用的完整状态             |
| 自己生成 CloudStore binary | 理论上能，但不现实 | 私有二进制格式未公开，多键交叉引用+版本校验，逆向工作量巨大且随 Windows 更新会失效 |
| **整体备份/恢复 reg**      | **可以**           | 直接搬运原始数据，不需要理解格式，Windows 自己认自己的数据   |

简单说就是：**我们没法"造"出 Windows 认可的磁贴数据，但可以原封不动地"搬"回去。** 这就好比你不知道保险箱密码，但你可以把整个保险箱搬走再搬回来。

所以"备份+恢复"是唯一可靠的方式，虽然需要先做一次备份，但恢复是精确无损的。
