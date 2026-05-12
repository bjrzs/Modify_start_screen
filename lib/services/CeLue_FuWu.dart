import 'dart:io';
import 'package:path/path.dart' as p;

/// 布局操作服务：调用 C++ 辅助程序执行备份/恢复
class CeLue_FuWu {
  String? _gongJu_LuJing;

  Future<String> _huoQu_GongJu_LuJing() async {
    if (_gongJu_LuJing != null) return _gongJu_LuJing!;
    final exeMuLu = p.dirname(Platform.resolvedExecutable);
    _gongJu_LuJing = p.join(exeMuLu, 'BuJu_GongJu.exe');
    return _gongJu_LuJing!;
  }

  Future<CaoZuo_JieGuo> _jianCha_GongJu() async {
    final luJing = await _huoQu_GongJu_LuJing();
    if (!await File(luJing).exists()) {
      return CaoZuo_JieGuo(
        chengGong: false,
        cuoWu_XinXi: '找不到辅助程序 BuJu_GongJu.exe\n路径: $luJing',
      );
    }
    return CaoZuo_JieGuo(chengGong: true);
  }

  /// 备份当前布局到指定目录（注册表 + DefaultLayouts.xml）
  Future<CaoZuo_JieGuo> beiFen_BuJu(String shuChuMuLu) async {
    try {
      final jianCha = await _jianCha_GongJu();
      if (!jianCha.chengGong) return jianCha;

      await Directory(shuChuMuLu).create(recursive: true);

      final jieGuo = await Process.run(
        await _huoQu_GongJu_LuJing(),
        ['--backup', shuChuMuLu],
      );

      if (jieGuo.exitCode == 0) {
        final regWenJian = File(p.join(shuChuMuLu, 'CloudStore.reg'));
        if (await regWenJian.exists()) {
          return CaoZuo_JieGuo(chengGong: true);
        }
        return CaoZuo_JieGuo(
          chengGong: false,
          cuoWu_XinXi: '备份命令执行成功但 CloudStore.reg 文件未生成',
        );
      }

      return CaoZuo_JieGuo(
        chengGong: false,
        cuoWu_XinXi: '备份失败 (退出码: ${jieGuo.exitCode})\n${jieGuo.stderr}',
      );
    } catch (e) {
      return CaoZuo_JieGuo(chengGong: false, cuoWu_XinXi: '备份异常: $e');
    }
  }

  /// 从备份目录恢复布局（导入注册表 + 覆盖文件 + 重启 explorer）
  Future<CaoZuo_JieGuo> huiFu_BuJu(String beiFenMuLu) async {
    try {
      final jianCha = await _jianCha_GongJu();
      if (!jianCha.chengGong) return jianCha;

      final regWenJian = File(p.join(beiFenMuLu, 'CloudStore.reg'));
      if (!await regWenJian.exists()) {
        return CaoZuo_JieGuo(
          chengGong: false,
          cuoWu_XinXi: '备份目录中找不到 CloudStore.reg 文件\n目录: $beiFenMuLu',
        );
      }

      final jieGuo = await Process.run(
        await _huoQu_GongJu_LuJing(),
        ['--restore', beiFenMuLu],
      );

      if (jieGuo.exitCode == 0) {
        return CaoZuo_JieGuo(chengGong: true);
      }

      return CaoZuo_JieGuo(
        chengGong: false,
        cuoWu_XinXi: '恢复失败 (退出码: ${jieGuo.exitCode})\n${jieGuo.stderr}',
      );
    } catch (e) {
      return CaoZuo_JieGuo(chengGong: false, cuoWu_XinXi: '恢复异常: $e');
    }
  }

  /// 检查指定目录是否是有效备份
  Future<bool> shiFou_YouXiao_BeiFen(String muLu) async {
    return await File(p.join(muLu, 'CloudStore.reg')).exists();
  }

  /// 重启 explorer
  Future<CaoZuo_JieGuo> chongQi_Explorer() async {
    try {
      final jianCha = await _jianCha_GongJu();
      if (!jianCha.chengGong) {
        await Process.run('taskkill', ['/f', '/im', 'explorer.exe']);
        await Future.delayed(const Duration(seconds: 2));
        await Process.run('explorer.exe', []);
        return CaoZuo_JieGuo(chengGong: true);
      }

      final jieGuo = await Process.run(
        await _huoQu_GongJu_LuJing(),
        ['--restart-explorer'],
      );
      return CaoZuo_JieGuo(chengGong: jieGuo.exitCode == 0);
    } catch (e) {
      return CaoZuo_JieGuo(chengGong: false, cuoWu_XinXi: '$e');
    }
  }
}

/// 操作结果封装
class CaoZuo_JieGuo {
  final bool chengGong;
  final String? cuoWu_XinXi;

  CaoZuo_JieGuo({required this.chengGong, this.cuoWu_XinXi});
}
