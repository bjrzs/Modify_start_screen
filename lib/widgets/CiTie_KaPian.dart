import 'package:flutter/material.dart';
import '../models/CiTie_MoXing.dart';

/// 单个磁贴卡片组件，显示图标和名称
class CiTie_KaPian extends StatelessWidget {
  final CiTie_MoXing ciTie; // 磁贴数据
  final double danYuan_ChiCun; // 一个小磁贴单位的像素大小
  final bool beiXuanZhong; // 是否被选中
  final VoidCallback? anXia; // 点击回调
  final Function(CiTie_DaXiao)? gaiDaXiao; // 修改大小回调
  final VoidCallback? shanChu; // 删除回调

  const CiTie_KaPian({
    super.key,
    required this.ciTie,
    required this.danYuan_ChiCun,
    this.beiXuanZhong = false,
    this.anXia,
    this.gaiDaXiao,
    this.shanChu,
  });

  /// 根据应用标识生成稳定的背景色
  Color _shengCheng_BeiJingSe(BuildContext context) {
    if (ciTie.beiJingSe != null) {
      return Color(ciTie.beiJingSe!);
    }
    final hash = ciTie.tiQu_BiaoShi.hashCode;
    final seXiangHuan = <Color>[
      const Color(0xFF0078D4), // 蓝
      const Color(0xFF107C10), // 绿
      const Color(0xFFD83B01), // 橙
      const Color(0xFF5C2D91), // 紫
      const Color(0xFF008272), // 青
      const Color(0xFFB4009E), // 品红
      const Color(0xFFCA5010), // 深橙
      const Color(0xFF004E8C), // 深蓝
      const Color(0xFF7A7574), // 灰
      const Color(0xFF767676), // 中灰
    ];
    return seXiangHuan[hash.abs() % seXiangHuan.length];
  }

  @override
  Widget build(BuildContext context) {
    final kuanDu = ciTie.daXiao.lieKuan * danYuan_ChiCun;
    final gaoDu = ciTie.daXiao.hangGao * danYuan_ChiCun;
    final beiJingSe = _shengCheng_BeiJingSe(context);
    final jianGe = 2.0; // 磁贴之间的间距

    return GestureDetector(
      onTap: anXia,
      onSecondaryTapUp: (xiangQing) {
        _xianShi_YouJian_CaiDan(context, xiangQing.globalPosition);
      },
      child: Container(
        width: kuanDu - jianGe,
        height: gaoDu - jianGe,
        decoration: BoxDecoration(
          color: beiJingSe,
          borderRadius: BorderRadius.circular(2),
          border: beiXuanZhong
              ? Border.all(color: Colors.white, width: 2)
              : null,
        ),
        child: Stack(
          children: [
            // 图标
            Center(
              child: ciTie.tuBiao_ShuJu != null
                  ? Image.memory(
                      ciTie.tuBiao_ShuJu!,
                      width: kuanDu * 0.45,
                      height: gaoDu * 0.45,
                      fit: BoxFit.contain,
                      errorBuilder: (_, err, st) => _moRen_TuBiao(kuanDu, gaoDu),
                    )
                  : _moRen_TuBiao(kuanDu, gaoDu),
            ),

            // 名称（仅中/宽/大磁贴显示）
            if (ciTie.daXiao != CiTie_DaXiao.xiao1x1)
              Positioned(
                left: 6,
                bottom: 4,
                right: 6,
                child: Text(
                  ciTie.xianShiMing,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    shadows: [Shadow(blurRadius: 2, color: Colors.black54)],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // 大小标记（右上角）
            if (beiXuanZhong)
              Positioned(
                top: 2,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    ciTie.daXiao.xianShiMing,
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 默认占位图标
  Widget _moRen_TuBiao(double kuanDu, double gaoDu) {
    final daxiao = (kuanDu < gaoDu ? kuanDu : gaoDu) * 0.35;
    IconData tuBiao;
    switch (ciTie.leiXing) {
      case CiTie_LeiXing.uwpYingYong:
        tuBiao = Icons.apps;
        break;
      case CiTie_LeiXing.zhuoMian_YingYong:
      case CiTie_LeiXing.zhuoMian_YingYongID:
        tuBiao = Icons.desktop_windows;
        break;
      case CiTie_LeiXing.wenJianJia:
        tuBiao = Icons.folder;
        break;
      case CiTie_LeiXing.fuZhu_CiTie:
        tuBiao = Icons.web;
        break;
    }
    return Icon(tuBiao, size: daxiao, color: Colors.white70);
  }

  /// 显示右键菜单
  void _xianShi_YouJian_CaiDan(BuildContext context, Offset weiZhi) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(weiZhi.dx, weiZhi.dy, weiZhi.dx, weiZhi.dy),
      items: [
        const PopupMenuItem(value: 'xiao', child: Text('小 (1×1)')),
        const PopupMenuItem(value: 'zhong', child: Text('中 (2×2)')),
        const PopupMenuItem(value: 'kuan', child: Text('宽 (4×2)')),
        const PopupMenuItem(value: 'da', child: Text('大 (4×4)')),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'shanChu',
          child: Text('取消固定', style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    ).then((zhi) {
      if (zhi == null) return;
      switch (zhi) {
        case 'xiao':
          gaiDaXiao?.call(CiTie_DaXiao.xiao1x1);
          break;
        case 'zhong':
          gaiDaXiao?.call(CiTie_DaXiao.zhong2x2);
          break;
        case 'kuan':
          gaiDaXiao?.call(CiTie_DaXiao.kuan4x2);
          break;
        case 'da':
          gaiDaXiao?.call(CiTie_DaXiao.da4x4);
          break;
        case 'shanChu':
          shanChu?.call();
          break;
      }
    });
  }
}
