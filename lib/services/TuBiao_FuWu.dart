import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../models/BuJu_MoXing.dart';

/// 图标提取服务：调用 C++ 辅助程序从应用中提取图标 PNG
class TuBiao_FuWu {
  /// C++ 辅助程序路径（与 Flutter exe 同目录）
  String? _gongJu_LuJing;

  /// 图标缓存目录
  String? _huanCun_MuLu;

  /// 获取辅助程序路径
  Future<String> _huoQu_GongJu_LuJing() async {
    if (_gongJu_LuJing != null) return _gongJu_LuJing!;
    final exeMuLu = path.dirname(Platform.resolvedExecutable);
    _gongJu_LuJing = path.join(exeMuLu, 'BuJu_GongJu.exe');
    return _gongJu_LuJing!;
  }

  /// 获取图标缓存目录
  Future<String> _huoQu_HuanCun_MuLu() async {
    if (_huanCun_MuLu != null) return _huanCun_MuLu!;
    final linShi = await getTemporaryDirectory();
    _huanCun_MuLu = path.join(linShi.path, 'CiTie_TuBiao');
    await Directory(_huanCun_MuLu!).create(recursive: true);
    return _huanCun_MuLu!;
  }

  /// 提取单个应用的图标
  Future<Uint8List?> tiQu_DanGe(String yingYong_BiaoShi) async {
    try {
      final gongJuLuJing = await _huoQu_GongJu_LuJing();
      if (!await File(gongJuLuJing).exists()) return null;

      final huanCunMuLu = await _huoQu_HuanCun_MuLu();
      final anQuanMing = yingYong_BiaoShi.replaceAll(RegExp(r'[\\/:*?"<>|%]'), '_');
      final shuChuLuJing = path.join(huanCunMuLu, '$anQuanMing.bmp');

      // 如果缓存中已有，直接返回
      final huanCunWenJian = File(shuChuLuJing);
      if (await huanCunWenJian.exists()) {
        return await huanCunWenJian.readAsBytes();
      }

      final jieGuo = await Process.run(
        gongJuLuJing,
        ['--extract-icon', yingYong_BiaoShi, shuChuLuJing],
      );

      if (jieGuo.exitCode == 0 && await huanCunWenJian.exists()) {
        return await huanCunWenJian.readAsBytes();
      }
    } catch (_) {}
    return null;
  }

  /// 批量提取布局中所有磁贴的图标
  Future<void> piLiang_TiQu(BuJu_MoXing buJu) async {
    for (final fenZu in buJu.fenZu_LieBiao) {
      for (final ciTie in fenZu.ciTie_LieBiao) {
        if (ciTie.tuBiao_ShuJu != null) continue;
        final biaoShi = ciTie.tiQu_BiaoShi;
        if (biaoShi.isEmpty) continue;
        final shuJu = await tiQu_DanGe(biaoShi);
        if (shuJu != null) {
          ciTie.tuBiao_ShuJu = shuJu;
        }
      }
    }
  }

  /// 清理图标缓存
  Future<void> qingLi_HuanCun() async {
    try {
      final huanCunMuLu = await _huoQu_HuanCun_MuLu();
      final muLu = Directory(huanCunMuLu);
      if (await muLu.exists()) {
        await muLu.delete(recursive: true);
      }
    } catch (_) {}
  }
}
