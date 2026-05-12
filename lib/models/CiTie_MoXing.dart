import 'dart:io';
import 'dart:typed_data';

/// 磁贴大小枚举，对应 Windows 10 开始屏幕的四种尺寸
enum CiTie_DaXiao {
  xiao1x1, // 小磁贴 1×1
  zhong2x2, // 中磁贴 2×2
  kuan4x2, // 宽磁贴 4×2
  da4x4, // 大磁贴 4×4
}

/// 磁贴类型：UWP 应用 / 桌面应用快捷方式 / 文件夹
enum CiTie_LeiXing {
  uwpYingYong, // start:Tile (AppUserModelID)
  zhuoMian_YingYong, // start:DesktopApplicationTile (DesktopApplicationLinkPath)
  zhuoMian_YingYongID, // start:DesktopApplicationTile (DesktopApplicationID)
  wenJianJia, // start:Folder
  fuZhu_CiTie, // start:SecondaryTile
}

/// 磁贴大小工具方法
extension CiTie_DaXiao_KuoZhan on CiTie_DaXiao {
  /// 获取 XML 中的 Size 字符串
  String get xmlZhi {
    switch (this) {
      case CiTie_DaXiao.xiao1x1:
        return '1x1';
      case CiTie_DaXiao.zhong2x2:
        return '2x2';
      case CiTie_DaXiao.kuan4x2:
        return '4x2';
      case CiTie_DaXiao.da4x4:
        return '4x4';
    }
  }

  /// 占用的列数（宽度，以小磁贴为单位）
  int get lieKuan {
    switch (this) {
      case CiTie_DaXiao.xiao1x1:
        return 1;
      case CiTie_DaXiao.zhong2x2:
        return 2;
      case CiTie_DaXiao.kuan4x2:
        return 4;
      case CiTie_DaXiao.da4x4:
        return 4;
    }
  }

  /// 占用的行数（高度，以小磁贴为单位）
  int get hangGao {
    switch (this) {
      case CiTie_DaXiao.xiao1x1:
        return 1;
      case CiTie_DaXiao.zhong2x2:
        return 2;
      case CiTie_DaXiao.kuan4x2:
        return 2;
      case CiTie_DaXiao.da4x4:
        return 4;
    }
  }

  /// 中文显示名称
  String get xianShiMing {
    switch (this) {
      case CiTie_DaXiao.xiao1x1:
        return '小';
      case CiTie_DaXiao.zhong2x2:
        return '中';
      case CiTie_DaXiao.kuan4x2:
        return '宽';
      case CiTie_DaXiao.da4x4:
        return '大';
    }
  }

  /// 从 XML Size 字符串解析
  static CiTie_DaXiao congXml(String xmlZhi) {
    switch (xmlZhi) {
      case '1x1':
        return CiTie_DaXiao.xiao1x1;
      case '2x2':
        return CiTie_DaXiao.zhong2x2;
      case '4x2':
        return CiTie_DaXiao.kuan4x2;
      case '4x4':
        return CiTie_DaXiao.da4x4;
      default:
        return CiTie_DaXiao.zhong2x2;
    }
  }
}

/// 单个磁贴的数据模型
class CiTie_MoXing {
  /// 磁贴显示名称（从应用信息中提取，可能为空）
  String xianShiMing;

  /// 应用标识符（UWP 的 AppUserModelID）
  String? yingYong_ID;

  /// 桌面应用快捷方式路径（DesktopApplicationLinkPath）
  String? zhuoMian_LuJing;

  /// 桌面应用 ID（DesktopApplicationID）
  String? zhuoMian_YingYongID;

  /// 磁贴类型
  CiTie_LeiXing leiXing;

  /// 磁贴大小
  CiTie_DaXiao daXiao;

  /// 在分组内的列坐标（左上角，0开始）
  int lie;

  /// 在分组内的行坐标（左上角，0开始）
  int hang;

  /// 图标 PNG 数据（由 C++ 辅助程序提取）
  Uint8List? tuBiao_ShuJu;

  /// 磁贴背景色（ARGB 值）
  int? beiJingSe;

  CiTie_MoXing({
    this.xianShiMing = '',
    this.yingYong_ID,
    this.zhuoMian_LuJing,
    this.zhuoMian_YingYongID,
    this.leiXing = CiTie_LeiXing.zhuoMian_YingYong,
    this.daXiao = CiTie_DaXiao.zhong2x2,
    this.lie = 0,
    this.hang = 0,
    this.tuBiao_ShuJu,
    this.beiJingSe,
  });

  /// 展开路径中的环境变量（%APPDATA% 等）
  static String zhanKai_HuanJing(String luJing) {
    return luJing.replaceAllMapped(
      RegExp(r'%([^%]+)%'),
      (m) {
        final ming = m.group(1)!;
        return Platform.environment[ming] ??
            Platform.environment[ming.toUpperCase()] ??
            Platform.environment[ming.toLowerCase()] ??
            m.group(0)!;
      },
    );
  }

  /// 获取用于图标提取的文件路径或应用 ID（环境变量已展开）
  String get tiQu_BiaoShi {
    if (zhuoMian_LuJing != null && zhuoMian_LuJing!.isNotEmpty) {
      return zhanKai_HuanJing(zhuoMian_LuJing!);
    }
    if (zhuoMian_YingYongID != null && zhuoMian_YingYongID!.isNotEmpty) {
      return zhuoMian_YingYongID!;
    }
    return yingYong_ID ?? '';
  }

  /// 深拷贝
  CiTie_MoXing fuZhi() {
    return CiTie_MoXing(
      xianShiMing: xianShiMing,
      yingYong_ID: yingYong_ID,
      zhuoMian_LuJing: zhuoMian_LuJing,
      zhuoMian_YingYongID: zhuoMian_YingYongID,
      leiXing: leiXing,
      daXiao: daXiao,
      lie: lie,
      hang: hang,
      tuBiao_ShuJu: tuBiao_ShuJu != null ? Uint8List.fromList(tuBiao_ShuJu!) : null,
      beiJingSe: beiJingSe,
    );
  }
}
