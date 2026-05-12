import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../models/BuJu_MoXing.dart';
import '../models/CiTie_MoXing.dart';
import '../services/BuJu_DuXie_FuWu.dart';
import '../services/CeLue_FuWu.dart';
import '../services/TuBiao_FuWu.dart';
import '../widgets/GongJu_Lan.dart';
import '../widgets/CiTie_WangGe.dart';

/// 主页面：整合工具栏与磁贴编辑器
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

  /// 读取当前开始屏幕布局（通过 Export-StartLayout）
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

  // ==================== 备份（注册表方式，推荐） ====================

  /// 备份当前布局到用户选择的目录
  Future<void> _beiFen_BuJu() async {
    final muLu = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择备份保存位置',
    );
    if (muLu == null) return;

    // 在选择的目录下创建带时间戳的子目录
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

    // 验证是否是有效备份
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
                    Text(
                      '此操作将：',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text('1. 替换当前的开始屏幕布局数据', style: TextStyle(fontSize: 13)),
                    Text('2. 重启 explorer（任务栏短暂消失）', style: TextStyle(fontSize: 13)),
                    Text('3. 恢复备份时的磁贴排列和分组', style: TextStyle(fontSize: 13)),
                    SizedBox(height: 8),
                    Text(
                      '所有磁贴将被精确恢复，包括没有 .lnk 快捷方式的磁贴。',
                      style: TextStyle(fontSize: 12),
                    ),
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
      // 恢复后重新读取，刷新编辑器显示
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

  // ==================== 策略 XML 方式（兼容可选） ====================

  /// 策略方式应用布局
  Future<void> _ceLue_YingYong() async {
    if (_dangQian_BuJu.fenZu_LieBiao.isEmpty) {
      _sheZhi_ZhuangTai('没有可应用的布局');
      return;
    }

    _sheZhi_ZhuangTai('正在验证快捷方式...');
    final queShi_CiTie = await _yanZheng_KuaiJie(_dangQian_BuJu);

    if (!mounted) return;

    final queRen = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('策略方式应用'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade900.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade700),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber.shade300, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          '策略方式只能恢复系统中存在 .lnk 快捷方式的磁贴。\n'
                          '建议使用"备份/恢复"方式获得完整恢复。',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '将通过组策略方式应用布局并重启 explorer。\n'
                  '任务栏和桌面会短暂消失（约 15 秒）。',
                ),
                if (queShi_CiTie.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade900.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade700),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${queShi_CiTie.length} 个磁贴的快捷方式不存在，将不会出现：',
                          style: TextStyle(
                            color: Colors.orange.shade300,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...queShi_CiTie.map((ct) => Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Row(
                                children: [
                                  Icon(Icons.close,
                                      size: 13, color: Colors.red.shade300),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      ct.xianShiMing,
                                      style: const TextStyle(fontSize: 11),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  queShi_CiTie.isEmpty
                      ? '${_dangQian_BuJu.ciTie_ZongShu} 个磁贴全部有效。'
                      : '有效 ${_dangQian_BuJu.ciTie_ZongShu - queShi_CiTie.length} / ${_dangQian_BuJu.ciTie_ZongShu} 个磁贴。',
                  style: TextStyle(
                    color: queShi_CiTie.isEmpty ? null : Colors.orange.shade300,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(queShi_CiTie.isEmpty ? '应用' : '仍然应用'),
          ),
        ],
      ),
    );

    if (queRen != true) return;

    setState(() => _zhengZai_JiaZai = true);
    _sheZhi_ZhuangTai('正在应用布局（约需 15 秒）...');

    final xmlNeiRong = _duXie_FuWu.shengCheng_Xml(_dangQian_BuJu);
    final jieGuo = await _ceLue_FuWu.ceLue_YingYong(xmlNeiRong);

    setState(() => _zhengZai_JiaZai = false);

    if (jieGuo.chengGong) {
      _yuanShi_BuJu = _dangQian_BuJu.fuZhi();
      _sheZhi_ZhuangTai('策略方式应用成功');
    } else {
      _sheZhi_ZhuangTai('应用失败：${jieGuo.cuoWu_XinXi ?? "未知错误"}');
    }
  }

  /// 验证快捷方式是否存在
  Future<List<CiTie_MoXing>> _yanZheng_KuaiJie(BuJu_MoXing buJu) async {
    final queShi = <CiTie_MoXing>[];
    for (final fenZu in buJu.fenZu_LieBiao) {
      for (final ciTie in fenZu.ciTie_LieBiao) {
        if (ciTie.leiXing == CiTie_LeiXing.zhuoMian_YingYong &&
            ciTie.zhuoMian_LuJing != null &&
            ciTie.zhuoMian_LuJing!.isNotEmpty) {
          final zhanKai = CiTie_MoXing.zhanKai_HuanJing(ciTie.zhuoMian_LuJing!);
          if (!await File(zhanKai).exists()) {
            queShi.add(ciTie);
          }
        }
      }
    }
    return queShi;
  }

  // ==================== 应用入口（弹出模式选择） ====================

  /// 应用布局：弹出模式选择（注册表恢复 / 策略 XML）
  Future<void> _yingYong_BuJu() async {
    if (!mounted) return;

    final xuanZe = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择应用方式'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MoShi_XuanXiang(
                tuBiao: Icons.restore,
                biaoTi: '从备份恢复（推荐）',
                shuoMing: '从之前保存的备份精确恢复所有磁贴，'
                    '包括没有快捷方式的磁贴。需要先备份。',
                zhi: 'huiFu',
                yanse: Colors.blue,
              ),
              const SizedBox(height: 8),
              _MoShi_XuanXiang(
                tuBiao: Icons.policy_outlined,
                biaoTi: '策略 XML 方式',
                shuoMing: '通过组策略应用编辑器中的布局。'
                    '仅对系统中存在 .lnk 快捷方式的磁贴有效。',
                zhi: 'ceLue',
                yanse: Colors.orange,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('取消'),
          ),
        ],
      ),
    );

    if (xuanZe == 'huiFu') {
      await _huiFu_BuJu();
    } else if (xuanZe == 'ceLue') {
      await _ceLue_YingYong();
    }
  }

  /// 模式选项卡片
  Widget _MoShi_XuanXiang({
    required IconData tuBiao,
    required String biaoTi,
    required String shuoMing,
    required String zhi,
    required MaterialColor yanse,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pop(context, zhi),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(tuBiao, size: 32, color: yanse.shade300),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(biaoTi, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(shuoMing, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 导入导出（XML 预览用） ====================

  /// 导入 XML 预览
  Future<void> _daoRu_Xml() async {
    final jieGuo = await FilePicker.platform.pickFiles(
      dialogTitle: '导入布局 XML（预览用）',
      type: FileType.custom,
      allowedExtensions: ['xml'],
    );

    if (jieGuo == null || jieGuo.files.isEmpty) return;
    final luJing = jieGuo.files.first.path;
    if (luJing == null) return;

    setState(() => _zhengZai_JiaZai = true);
    _sheZhi_ZhuangTai('正在导入布局...');

    final buJu = await _duXie_FuWu.duQu_BuJu(luJing);

    if (buJu != null) {
      setState(() {
        _dangQian_BuJu = buJu;
        _yuanShi_BuJu = buJu.fuZhi();
        _zhengZai_JiaZai = false;
      });
      _sheZhi_ZhuangTai(
          '导入成功：${buJu.fenZu_LieBiao.length} 个分组，${buJu.ciTie_ZongShu} 个磁贴');
    } else {
      setState(() => _zhengZai_JiaZai = false);
      _sheZhi_ZhuangTai('导入失败：无法解析所选文件');
    }
  }

  /// 导出 XML 参考
  Future<void> _daoChu_Xml() async {
    if (_dangQian_BuJu.fenZu_LieBiao.isEmpty) {
      _sheZhi_ZhuangTai('没有可导出的布局');
      return;
    }

    final luJing = await FilePicker.platform.saveFile(
      dialogTitle: '导出布局 XML',
      fileName: 'KaiShi_BuJu.xml',
      type: FileType.custom,
      allowedExtensions: ['xml'],
    );
    if (luJing == null) return;

    try {
      final xmlNeiRong = _duXie_FuWu.shengCheng_Xml(_dangQian_BuJu);
      await _duXie_FuWu.baoCun_Xml(xmlNeiRong, luJing);
      _sheZhi_ZhuangTai('已导出到: $luJing');
    } catch (e) {
      _sheZhi_ZhuangTai('导出失败: $e');
    }
  }

  // ==================== 其他操作 ====================

  void _quXiao() {
    if (_yuanShi_BuJu == null) return;
    setState(() => _dangQian_BuJu = _yuanShi_BuJu!.fuZhi());
    _sheZhi_ZhuangTai('已恢复到原始布局');
  }

  void _tuiChu() => exit(0);

  // ==================== 构建 ====================

  @override
  Widget build(BuildContext context) {
    final zhuti = Theme.of(context);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): _duQu_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): _yingYong_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): _beiFen_BuJu,
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): _daoRu_Xml,
        const SingleActivator(LogicalKeyboardKey.keyE, control: true): _daoChu_Xml,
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
                anXia_YingYong: _yingYong_BuJu,
                anXia_BeiFen: _beiFen_BuJu,
                anXia_QuXiao: _quXiao,
                anXia_DaoRu: _daoRu_Xml,
                anXia_DaoChu: _daoChu_Xml,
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
                      'F5 读取 · Ctrl+S 应用 · Ctrl+B 备份 · Ctrl+Z 撤销',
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
