import 'package:flutter/material.dart';

/// 顶部工具栏：读取/应用/备份/取消/导入XML/导出XML/退出
class GongJu_Lan extends StatelessWidget {
  final VoidCallback? anXia_DuQu;
  final VoidCallback? anXia_YingYong;
  final VoidCallback? anXia_BeiFen;
  final VoidCallback? anXia_QuXiao;
  final VoidCallback? anXia_DaoRu;
  final VoidCallback? anXia_DaoChu;
  final VoidCallback? anXia_TuiChu;
  final bool zhengZai_JiaZai;
  final int ciTie_ShuLiang;
  final int fenZu_ShuLiang;

  const GongJu_Lan({
    super.key,
    this.anXia_DuQu,
    this.anXia_YingYong,
    this.anXia_BeiFen,
    this.anXia_QuXiao,
    this.anXia_DaoRu,
    this.anXia_DaoChu,
    this.anXia_TuiChu,
    this.zhengZai_JiaZai = false,
    this.ciTie_ShuLiang = 0,
    this.fenZu_ShuLiang = 0,
  });

  @override
  Widget build(BuildContext context) {
    final zhuti = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: zhuti.colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(color: zhuti.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          _JianZao_AnNiu(
            tuBiao: Icons.refresh,
            wenZi: '读取',
            tiShi: '读取当前开始屏幕布局 (F5)',
            anXia: zhengZai_JiaZai ? null : anXia_DuQu,
            context: context,
          ),
          const SizedBox(width: 4),
          _JianZao_AnNiu(
            tuBiao: Icons.send,
            wenZi: '应用',
            tiShi: '应用布局到开始屏幕 (Ctrl+S)',
            anXia: zhengZai_JiaZai ? null : anXia_YingYong,
            context: context,
            qiangDiao: true,
          ),
          const SizedBox(width: 4),
          _JianZao_AnNiu(
            tuBiao: Icons.backup_outlined,
            wenZi: '备份',
            tiShi: '备份当前布局（注册表+文件）(Ctrl+B)',
            anXia: zhengZai_JiaZai ? null : anXia_BeiFen,
            context: context,
          ),
          const SizedBox(width: 4),
          _JianZao_AnNiu(
            tuBiao: Icons.undo,
            wenZi: '撤销',
            tiShi: '撤销编辑，恢复到上次读取的状态 (Ctrl+Z)',
            anXia: zhengZai_JiaZai ? null : anXia_QuXiao,
            context: context,
          ),

          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 28,
            color: zhuti.colorScheme.outlineVariant,
          ),
          const SizedBox(width: 16),

          _JianZao_AnNiu(
            tuBiao: Icons.file_upload_outlined,
            wenZi: '导入 XML',
            tiShi: '导入布局 XML 文件到编辑器 (Ctrl+O)',
            anXia: zhengZai_JiaZai ? null : anXia_DaoRu,
            context: context,
          ),
          const SizedBox(width: 4),
          _JianZao_AnNiu(
            tuBiao: Icons.file_download_outlined,
            wenZi: '导出 XML',
            tiShi: '导出编辑器中的布局为 XML 文件 (Ctrl+E)',
            anXia: zhengZai_JiaZai ? null : anXia_DaoChu,
            context: context,
          ),

          const Spacer(),
          if (zhengZai_JiaZai)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          if (!zhengZai_JiaZai && ciTie_ShuLiang > 0)
            Text(
              '$fenZu_ShuLiang 个分组 · $ciTie_ShuLiang 个磁贴',
              style: zhuti.textTheme.bodySmall?.copyWith(
                color: zhuti.colorScheme.onSurfaceVariant,
              ),
            ),

          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 28,
            color: zhuti.colorScheme.outlineVariant,
          ),
          const SizedBox(width: 16),

          _JianZao_AnNiu(
            tuBiao: Icons.exit_to_app,
            wenZi: '退出',
            tiShi: '退出程序 (Esc)',
            anXia: anXia_TuiChu,
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _JianZao_AnNiu({
    required IconData tuBiao,
    required String wenZi,
    required VoidCallback? anXia,
    required BuildContext context,
    String? tiShi,
    bool qiangDiao = false,
  }) {
    final anNiu = qiangDiao
        ? FilledButton.icon(
            onPressed: anXia,
            icon: Icon(tuBiao, size: 18),
            label: Text(wenZi),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )
        : TextButton.icon(
            onPressed: anXia,
            icon: Icon(tuBiao, size: 18),
            label: Text(wenZi),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          );

    if (tiShi != null) {
      return Tooltip(message: tiShi, child: anNiu);
    }
    return anNiu;
  }
}
