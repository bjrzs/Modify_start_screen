import 'dart:io';
import 'package:xml/xml.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../models/CiTie_MoXing.dart';
import '../models/FenZu_MoXing.dart';
import '../models/BuJu_MoXing.dart';

/// XML 命名空间常量
class _MingMingKongJian {
  static const String buJu = 'http://schemas.microsoft.com/Start/2014/LayoutModification';
  static const String moRen = 'http://schemas.microsoft.com/Start/2014/FullDefaultLayout';
  static const String start = 'http://schemas.microsoft.com/Start/2014/StartLayout';
}

/// 布局读写服务：负责调用 PowerShell 导出布局、解析/生成 XML
class BuJu_DuXie_FuWu {
  /// 调用 PowerShell Export-StartLayout 导出当前开始屏幕布局到临时 XML 文件
  Future<String?> daoChu_BuJu_Xml() async {
    final linShiMuLu = await getTemporaryDirectory();
    final xmlLuJing = path.join(linShiMuLu.path, 'KaiShi_BuJu_${DateTime.now().millisecondsSinceEpoch}.xml');

    // 将路径中的单引号转义后拼入 PowerShell 命令
    final anQuanLuJing = xmlLuJing.replaceAll("'", "''");
    final jieGuo = await Process.run(
      'powershell.exe',
      ['-NoProfile', '-Command', "Export-StartLayout -Path '$anQuanLuJing'"],
    );

    if (jieGuo.exitCode == 0 && await File(xmlLuJing).exists()) {
      return xmlLuJing;
    }

    return null;
  }

  /// 从 XML 文件路径读取并解析为布局模型
  Future<BuJu_MoXing?> duQu_BuJu(String xmlLuJing) async {
    try {
      final wenJian = File(xmlLuJing);
      if (!await wenJian.exists()) return null;
      final xmlNeiRong = await wenJian.readAsString();
      return jieXi_Xml(xmlNeiRong);
    } catch (e) {
      return null;
    }
  }

  /// 导出当前系统布局并解析为数据模型
  Future<BuJu_MoXing?> daoChu_BingJieXi() async {
    final xmlLuJing = await daoChu_BuJu_Xml();
    if (xmlLuJing == null) return null;
    final buJu = await duQu_BuJu(xmlLuJing);
    // 清理临时文件
    try {
      await File(xmlLuJing).delete();
    } catch (_) {}
    return buJu;
  }

  /// 解析 XML 字符串为布局数据模型
  BuJu_MoXing? jieXi_Xml(String xmlNeiRong) {
    try {
      final wenDang = XmlDocument.parse(xmlNeiRong);
      final genJieDian = wenDang.rootElement;

      int zuKuanDu = 6;

      final buJu = BuJu_MoXing(zuKuanDu: zuKuanDu);

      // 遍历所有子节点查找 StartLayout
      final suoYou_StartLayout = _chaZhao_JieDian(genJieDian, 'StartLayout');

      for (final startLayout in suoYou_StartLayout) {
        final kuanDuZhi = startLayout.getAttribute('GroupCellWidth');
        if (kuanDuZhi != null) {
          zuKuanDu = int.tryParse(kuanDuZhi) ?? 6;
          buJu.zuKuanDu = zuKuanDu;
        }

        // 查找所有 Group 节点
        final suoYou_Group = _chaZhao_JieDian(startLayout, 'Group');
        for (final groupJieDian in suoYou_Group) {
          final fenZu = _jieXi_FenZu(groupJieDian);
          buJu.fenZu_LieBiao.add(fenZu);
        }
      }

      return buJu;
    } catch (e) {
      return null;
    }
  }

  /// 递归查找指定本地名称的所有子节点
  List<XmlElement> _chaZhao_JieDian(XmlElement fuJieDian, String benDiMing) {
    final jieGuo = <XmlElement>[];
    for (final ziJieDian in fuJieDian.childElements) {
      if (ziJieDian.localName == benDiMing) {
        jieGuo.add(ziJieDian);
      }
      jieGuo.addAll(_chaZhao_JieDian(ziJieDian, benDiMing));
    }
    return jieGuo;
  }

  /// 解析单个分组节点
  FenZu_MoXing _jieXi_FenZu(XmlElement groupJieDian) {
    final mingCheng = groupJieDian.getAttribute('Name') ?? '';
    final fenZu = FenZu_MoXing(mingCheng: mingCheng);

    for (final ziJieDian in groupJieDian.childElements) {
      final ciTie = _jieXi_CiTie(ziJieDian);
      if (ciTie != null) {
        fenZu.ciTie_LieBiao.add(ciTie);
      }
    }

    return fenZu;
  }

  /// 解析单个磁贴节点
  CiTie_MoXing? _jieXi_CiTie(XmlElement jieDian) {
    final benDiMing = jieDian.localName;

    CiTie_LeiXing? leiXing;
    String? yingYong_ID;
    String? zhuoMian_LuJing;
    String? zhuoMian_YingYongID;
    String xianShiMing = '';

    switch (benDiMing) {
      case 'Tile':
        leiXing = CiTie_LeiXing.uwpYingYong;
        yingYong_ID = jieDian.getAttribute('AppUserModelID');
        xianShiMing = _tiQu_YingYongMing(yingYong_ID ?? '');
        break;
      case 'DesktopApplicationTile':
        final luJing = jieDian.getAttribute('DesktopApplicationLinkPath');
        final appId = jieDian.getAttribute('DesktopApplicationID');
        if (luJing != null && luJing.isNotEmpty) {
          leiXing = CiTie_LeiXing.zhuoMian_YingYong;
          zhuoMian_LuJing = luJing;
          xianShiMing = _tiQu_WenJianMing(luJing);
        } else if (appId != null && appId.isNotEmpty) {
          leiXing = CiTie_LeiXing.zhuoMian_YingYongID;
          zhuoMian_YingYongID = appId;
          xianShiMing = _tiQu_YingYongMing(appId);
        }
        break;
      case 'Folder':
        leiXing = CiTie_LeiXing.wenJianJia;
        xianShiMing = '文件夹';
        break;
      case 'SecondaryTile':
        leiXing = CiTie_LeiXing.fuZhu_CiTie;
        xianShiMing = jieDian.getAttribute('DisplayName') ?? '辅助磁贴';
        yingYong_ID = jieDian.getAttribute('AppUserModelID');
        break;
      default:
        return null;
    }

    if (leiXing == null) return null;

    final daXiaoStr = jieDian.getAttribute('Size') ?? '2x2';
    final lieStr = jieDian.getAttribute('Column') ?? '0';
    final hangStr = jieDian.getAttribute('Row') ?? '0';

    return CiTie_MoXing(
      xianShiMing: xianShiMing,
      yingYong_ID: yingYong_ID,
      zhuoMian_LuJing: zhuoMian_LuJing,
      zhuoMian_YingYongID: zhuoMian_YingYongID,
      leiXing: leiXing,
      daXiao: CiTie_DaXiao_KuoZhan.congXml(daXiaoStr),
      lie: int.tryParse(lieStr) ?? 0,
      hang: int.tryParse(hangStr) ?? 0,
    );
  }

  /// 从 AppUserModelID 中提取友好名称
  String _tiQu_YingYongMing(String appId) {
    if (appId.isEmpty) return '未知应用';
    final buFen = appId.split('_').first.split('.').last;
    return buFen.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
  }

  /// 从快捷方式路径提取文件名（不含扩展名）
  String _tiQu_WenJianMing(String luJing) {
    final wenJianMing = path.basenameWithoutExtension(luJing);
    return wenJianMing.isEmpty ? '未知' : wenJianMing;
  }

  /// 将布局数据模型生成为 LayoutModification XML 字符串
  String shengCheng_Xml(BuJu_MoXing buJu) {
    final huanChong = StringBuffer();
    huanChong.writeln('<?xml version="1.0" encoding="utf-8"?>');
    huanChong.writeln('<LayoutModificationTemplate '
        'xmlns:defaultlayout="${_MingMingKongJian.moRen}" '
        'xmlns:start="${_MingMingKongJian.start}" '
        'Version="1" '
        'xmlns="${_MingMingKongJian.buJu}">');
    huanChong.writeln('  <LayoutOptions StartTileGroupCellWidth="${buJu.zuKuanDu}" />');
    huanChong.writeln('  <DefaultLayoutOverride>');
    huanChong.writeln('    <StartLayoutCollection>');
    huanChong.writeln('      <defaultlayout:StartLayout GroupCellWidth="${buJu.zuKuanDu}">');

    for (final fenZu in buJu.fenZu_LieBiao) {
      huanChong.writeln('        <start:Group Name="${_zhuanYi_Xml(fenZu.mingCheng)}">');

      for (final ciTie in fenZu.ciTie_LieBiao) {
        huanChong.write('          ');
        huanChong.writeln(_shengCheng_CiTie_Xml(ciTie));
      }

      huanChong.writeln('        </start:Group>');
    }

    huanChong.writeln('      </defaultlayout:StartLayout>');
    huanChong.writeln('    </StartLayoutCollection>');
    huanChong.writeln('  </DefaultLayoutOverride>');
    huanChong.writeln('</LayoutModificationTemplate>');

    return huanChong.toString();
  }

  /// 生成单个磁贴的 XML 元素
  String _shengCheng_CiTie_Xml(CiTie_MoXing ciTie) {
    final gonGong = 'Size="${ciTie.daXiao.xmlZhi}" Column="${ciTie.lie}" Row="${ciTie.hang}"';

    switch (ciTie.leiXing) {
      case CiTie_LeiXing.uwpYingYong:
        return '<start:Tile $gonGong AppUserModelID="${_zhuanYi_Xml(ciTie.yingYong_ID ?? '')}" />';
      case CiTie_LeiXing.zhuoMian_YingYong:
        return '<start:DesktopApplicationTile $gonGong DesktopApplicationLinkPath="${_zhuanYi_Xml(ciTie.zhuoMian_LuJing ?? '')}" />';
      case CiTie_LeiXing.zhuoMian_YingYongID:
        return '<start:DesktopApplicationTile $gonGong DesktopApplicationID="${_zhuanYi_Xml(ciTie.zhuoMian_YingYongID ?? '')}" />';
      case CiTie_LeiXing.wenJianJia:
        return '<start:Folder $gonGong />';
      case CiTie_LeiXing.fuZhu_CiTie:
        return '<start:SecondaryTile $gonGong AppUserModelID="${_zhuanYi_Xml(ciTie.yingYong_ID ?? '')}" />';
    }
  }

  /// XML 特殊字符转义
  String _zhuanYi_Xml(String yuanShi) {
    return yuanShi
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  /// 保存 XML 到指定文件
  Future<void> baoCun_Xml(String xmlNeiRong, String baoCun_LuJing) async {
    await File(baoCun_LuJing).writeAsString(xmlNeiRong, flush: true);
  }
}
