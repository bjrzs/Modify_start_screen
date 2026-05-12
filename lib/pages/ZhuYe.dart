import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../models/BuJu_MoXing.dart';
import '../services/BuJu_DuXie_FuWu.dart';
import '../services/CeLue_FuWu.dart';
import '../services/TuBiao_FuWu.dart';
import '../widgets/GongJu_Lan.dart';
import '../widgets/CiTie_WangGe.dart';

/// 主页面：整合工具栏与磁贴预览器
class ZhuYe extends StatefulWidget {
  const ZhuYe({super.key});

  @override
  State<ZhuYe> createState() => _ZhuYe_ZhuangTai();
}

class _ZhuYe_ZhuangTai extends State<ZhuYe> {
  final BuJu_DuXie_FuWu _duXie_FuWu = BuJu_DuXie_FuWu();
  final CeLue_FuWu _ceLue_FuWu = CeLue_FuWu();
  final TuBiao_FuWu _tuBiao_FuWu = TuBiao_FuWu();

  BuJu_MoXing _dangQian_BuJu = BuJu_MoXing();
  BuJu_MoXing? _yuanShi_BuJu;
  bool _zhengZai_JiaZai = false;
  String? _zhuangTai_XinXi;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), _duQu_BuJu);
  }

  void _sheZhi_ZhuangTai(String xinXi) {
    setState(() => _zhuangTai_XinXi = xinXi);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _zhuangTai_XinXi == xinXi) {
        setState(() => _zhuangTai_XinXi = null);
      }
    });
  }

  /// 读取当前开始屏幕布局
  Future<void> _duQu_BuJu() async {
    setState(() => _zhengZai_JiaZai = true);
    _sheZhi_ZhuangTai('正在读取开始屏幕布局...');

    final buJu = await _duXie_FuWu.daoChu_BingJieXi();

    if (buJu != null) {
      setState(() {
        _dangQian_BuJu = buJu;
        _yuanShi_BuJu = buJu.fuZhi();
        _zhengZai_JiaZai = false;
      });
      _sheZhi_ZhuangTai(
          '读取成功：${buJu.fenZu_LieBiao.length} 个分组，${buJu.ciTie_ZongShu} 个磁贴');

      _tuBiao_FuWu.piLiang_TiQu(buJu).then((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() => _zhengZai_JiaZai = false);
      _sheZhi_ZhuangTai('读取失败：请确保 PowerShell 可用');
    }
  }

  /// 备份当前布局到用户选择的目录
  Future<void> _beiFen_BuJu() async {
    final muLu = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择备份保存位置',
    );
    if (muLu == null) return;

    final now = DateTime.now();
    final shiJianChuo = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final beiFenMuLu = '$muLu${Platform.pathSeparator}KaiShi_BeiFen_$shiJianChuo';

    setState(() => _zhengZai_JiaZai = true);
    _sheZhi_ZhuangTai('正在备份布局...');

    final jieGuo = await _ceLue_FuWu.beiFen_BuJu(beiFenMuLu);

    setState(() => _zhengZai_JiaZai = false);

    if (jieGuo.chengGong) {
      _sheZhi_ZhuangTai('备份成功: $beiFenMuLu');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('布局已备份到:\n$beiFenMuLu'),
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } else {
      _sheZhi_ZhuangTai('备份失败：${jieGuo.cuoWu_XinXi ?? "未知错误"}');
    }
  }

  /// 从备份目录恢复布局
  Future<void> _huiFu_BuJu() async {
    final muLu = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择布局备份目录（包含 CloudStore.reg 的文件夹）',
    );
    if (muLu == null) return;

    if (!await _ceLue_FuWu.shiFou_YouXiao_BeiFen(muLu)) {
      _sheZhi_ZhuangTai('所选目录不是有效的布局备份（缺少 CloudStore.reg）');
      return;
    }

    if (!mounted) return;

    final queRen = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认恢复布局'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('从备份恢复:\n$muLu'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade900.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade700),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('此操作将：',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('1. 替换当前的开始屏幕布局数据',
                        style: TextStyle(fontSize: 13)),
                    Text('2. 重启 explorer（任务栏短暂消失）',
                        style: TextStyle(fontSize: 13)),
                    Text('3. 恢复备份时的磁贴排列和分组',
                        style: TextStyle(fontSize: 13)),
                    SizedBox(height: 8),
                    Text('所有磁贴将被精确恢复，包括没有 .lnk 快捷方式的磁贴。',
                        style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('恢复'),
          ),
        ],
      ),
    );

    if (queRen != true) return;

    setState(() => _zhengZai_JiaZai = true);
    _sheZhi_ZhuangTai('正在恢复布局（explorer 将重启）...');

    final jieGuo = await _ceLue_FuWu.huiFu_BuJu(muLu);

    setState(() => _zhengZai_JiaZai = false);

    if (jieGuo.chengGong) {
      _sheZhi_ZhuangTai('布局恢复成功，请检查开始屏幕');
      Future.delayed(const Duration(seconds: 3), _duQu_BuJu);
    } else {
      _sheZhi_ZhuangTai('恢复失败：${jieGuo.cuoWu_XinXi ?? "未知错误"}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(jieGuo.cuoWu_XinXi ?? '恢复布局失败'),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _quXiao() {
    if (_yuanShi_BuJu == null) return;
    setState(() => _dangQian_BuJu = _yuanShi_BuJu!.fuZhi());
    _sheZhi_ZhuangTai('已恢复到原始布局');
  }

  void _tuiChu() => exit(0);

  @override
  Widget build(BuildContext context) {
    final zhuti = Theme.of(context);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): _duQu_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): _beiFen_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyR, control: true): _huiFu_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _quXiao,
        const SingleActivator(LogicalKeyboardKey.escape): _tuiChu,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Column(
            children: [
              GongJu_Lan(
                anXia_DuQu: _duQu_BuJu,
                anXia_BeiFen: _beiFen_BuJu,
                anXia_HuiFu: _huiFu_BuJu,
                anXia_QuXiao: _quXiao,
                anXia_TuiChu: _tuiChu,
                zhengZai_JiaZai: _zhengZai_JiaZai,
                ciTie_ShuLiang: _dangQian_BuJu.ciTie_ZongShu,
                fenZu_ShuLiang: _dangQian_BuJu.fenZu_LieBiao.length,
              ),

              Expanded(
                child: CiTie_WangGe(
                  buJu: _dangQian_BuJu,
                  buJu_GaiDong: (xinBuJu) {
                    setState(() => _dangQian_BuJu = xinBuJu);
                  },
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: zhuti.colorScheme.surfaceContainerHighest,
                  border: Border(
                    top: BorderSide(color: zhuti.colorScheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _zhuangTai_XinXi ?? '',
                        style: zhuti.textTheme.bodySmall?.copyWith(
                          color: zhuti.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      'F5 读取 · Ctrl+B 备份 · Ctrl+R 恢复 · Ctrl+Z 撤销',
                      style: zhuti.textTheme.bodySmall?.copyWith(
                        color: zhuti.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
