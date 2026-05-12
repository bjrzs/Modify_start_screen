import 'package:flutter/material.dart';
import '../models/CiTie_MoXing.dart';
import '../models/FenZu_MoXing.dart';
import '../models/BuJu_MoXing.dart';
import 'CiTie_KaPian.dart';
import 'FenZu_BiaoTi.dart';

/// 磁贴网格编辑器：显示所有分组的磁贴网格，支持拖拽和编辑
class CiTie_WangGe extends StatefulWidget {
  final BuJu_MoXing buJu; // 布局数据
  final ValueChanged<BuJu_MoXing>? buJu_GaiDong; // 布局变更回调

  const CiTie_WangGe({
    super.key,
    required this.buJu,
    this.buJu_GaiDong,
  });

  @override
  State<CiTie_WangGe> createState() => _CiTie_WangGe_ZhuangTai();
}

class _CiTie_WangGe_ZhuangTai extends State<CiTie_WangGe> {
  static const double _danYuan_ChiCun = 64.0; // 一个小磁贴单位的像素大小
  int? _xuanZhong_FenZu; // 选中的分组索引
  int? _xuanZhong_CiTie; // 选中的磁贴索引

  void _tongZhi_GaiDong() {
    widget.buJu_GaiDong?.call(widget.buJu);
  }

  /// 修改磁贴大小
  void _gaiDaXiao(int fenZuIdx, int ciTieIdx, CiTie_DaXiao xinDaXiao) {
    setState(() {
      widget.buJu.fenZu_LieBiao[fenZuIdx].ciTie_LieBiao[ciTieIdx].daXiao = xinDaXiao;
      _zhengLi_WeiZhi(fenZuIdx);
    });
    _tongZhi_GaiDong();
  }

  /// 删除磁贴
  void _shanChu_CiTie(int fenZuIdx, int ciTieIdx) {
    setState(() {
      widget.buJu.fenZu_LieBiao[fenZuIdx].ciTie_LieBiao.removeAt(ciTieIdx);
      _xuanZhong_FenZu = null;
      _xuanZhong_CiTie = null;
    });
    _tongZhi_GaiDong();
  }

  /// 修改分组名称
  void _gaiMingCheng(int fenZuIdx, String xinMing) {
    setState(() {
      widget.buJu.fenZu_LieBiao[fenZuIdx].mingCheng = xinMing;
    });
    _tongZhi_GaiDong();
  }

  /// 删除分组
  void _shanChu_FenZu(int fenZuIdx) {
    final fenZu = widget.buJu.fenZu_LieBiao[fenZuIdx];
    if (fenZu.ciTie_LieBiao.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('确认删除'),
          content: Text('分组"${fenZu.mingCheng}"中有 ${fenZu.ciTie_LieBiao.length} 个磁贴，确定删除？'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  widget.buJu.fenZu_LieBiao.removeAt(fenZuIdx);
                  _xuanZhong_FenZu = null;
                  _xuanZhong_CiTie = null;
                });
                _tongZhi_GaiDong();
              },
              child: const Text('删除'),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        widget.buJu.fenZu_LieBiao.removeAt(fenZuIdx);
        _xuanZhong_FenZu = null;
        _xuanZhong_CiTie = null;
      });
      _tongZhi_GaiDong();
    }
  }

  /// 添加新分组
  void tianJia_FenZu() {
    setState(() {
      widget.buJu.fenZu_LieBiao.add(FenZu_MoXing(mingCheng: '新分组'));
    });
    _tongZhi_GaiDong();
  }

  /// 上移分组
  void _shangYi_FenZu(int fenZuIdx) {
    if (fenZuIdx <= 0) return;
    setState(() {
      final linShi = widget.buJu.fenZu_LieBiao.removeAt(fenZuIdx);
      widget.buJu.fenZu_LieBiao.insert(fenZuIdx - 1, linShi);
    });
    _tongZhi_GaiDong();
  }

  /// 下移分组
  void _xiaYi_FenZu(int fenZuIdx) {
    if (fenZuIdx >= widget.buJu.fenZu_LieBiao.length - 1) return;
    setState(() {
      final linShi = widget.buJu.fenZu_LieBiao.removeAt(fenZuIdx);
      widget.buJu.fenZu_LieBiao.insert(fenZuIdx + 1, linShi);
    });
    _tongZhi_GaiDong();
  }

  /// 自动整理磁贴位置（简单行优先布局）
  void _zhengLi_WeiZhi(int fenZuIdx) {
    final fenZu = widget.buJu.fenZu_LieBiao[fenZuIdx];
    final zuKuanDu = widget.buJu.zuKuanDu;
    final ciTieLieBiao = List<CiTie_MoXing>.from(fenZu.ciTie_LieBiao);

    // 按当前位置排序（先行后列）
    ciTieLieBiao.sort((a, b) {
      final hangBiJiao = a.hang.compareTo(b.hang);
      if (hangBiJiao != 0) return hangBiJiao;
      return a.lie.compareTo(b.lie);
    });

    // 使用占用矩阵重新排列
    final zhanYong = <List<bool>>[];

    void _kuoZhan_JuZhen(int xuYao_Hang) {
      while (zhanYong.length < xuYao_Hang) {
        zhanYong.add(List.filled(zuKuanDu, false));
      }
    }

    for (final ciTie in ciTieLieBiao) {
      final kuan = ciTie.daXiao.lieKuan;
      final gao = ciTie.daXiao.hangGao;

      bool yiFangZhi = false;
      for (int hang = 0; !yiFangZhi; hang++) {
        for (int lie = 0; lie <= zuKuanDu - kuan; lie++) {
          _kuoZhan_JuZhen(hang + gao);

          bool keFangZhi = true;
          for (int dh = 0; dh < gao && keFangZhi; dh++) {
            for (int dl = 0; dl < kuan && keFangZhi; dl++) {
              if (zhanYong[hang + dh][lie + dl]) keFangZhi = false;
            }
          }

          if (keFangZhi) {
            ciTie.lie = lie;
            ciTie.hang = hang;
            for (int dh = 0; dh < gao; dh++) {
              for (int dl = 0; dl < kuan; dl++) {
                zhanYong[hang + dh][lie + dl] = true;
              }
            }
            yiFangZhi = true;
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final zhuti = Theme.of(context);

    if (widget.buJu.fenZu_LieBiao.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.grid_view, size: 64, color: zhuti.colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              '点击「读取」按钮加载当前开始屏幕布局',
              style: zhuti.textTheme.bodyLarge?.copyWith(
                color: zhuti.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '或点击「导入」从备份文件加载',
              style: zhuti.textTheme.bodyMedium?.copyWith(
                color: zhuti.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < widget.buJu.fenZu_LieBiao.length; i++) ...[
            _jianZao_FenZu(i),
            if (i < widget.buJu.fenZu_LieBiao.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(
                  color: zhuti.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              onPressed: tianJia_FenZu,
              icon: const Icon(Icons.add),
              label: const Text('添加分组'),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// 构建单个分组
  Widget _jianZao_FenZu(int fenZuIdx) {
    final fenZu = widget.buJu.fenZu_LieBiao[fenZuIdx];
    final zuKuanDu = widget.buJu.zuKuanDu;
    final zongHang = fenZu.zongHangShu;
    final wangGeKuan = zuKuanDu * _danYuan_ChiCun;
    final wangGeGao = zongHang * _danYuan_ChiCun;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FenZu_BiaoTi(
          mingCheng: fenZu.mingCheng,
          ciTie_ShuLiang: fenZu.ciTie_LieBiao.length,
          xiuGai_MingCheng: (xin) => _gaiMingCheng(fenZuIdx, xin),
          shanChu_FenZu: () => _shanChu_FenZu(fenZuIdx),
          shangYi: fenZuIdx > 0 ? () => _shangYi_FenZu(fenZuIdx) : null,
          xiaYi: fenZuIdx < widget.buJu.fenZu_LieBiao.length - 1
              ? () => _xiaYi_FenZu(fenZuIdx)
              : null,
        ),
        // 网格区域
        DragTarget<_TuoZhuai_ShuJu>(
          onAcceptWithDetails: (xiangQing) {
            final shuJu = xiangQing.data;
            setState(() {
              // 从源分组移除
              final yuanCiTie = widget.buJu.fenZu_LieBiao[shuJu.fenZu_SuoYin]
                  .ciTie_LieBiao
                  .removeAt(shuJu.ciTie_SuoYin);
              // 添加到目标分组
              fenZu.ciTie_LieBiao.add(yuanCiTie);
              _zhengLi_WeiZhi(fenZuIdx);
              // 如果源分组和目标不同，也整理源分组
              if (shuJu.fenZu_SuoYin != fenZuIdx) {
                _zhengLi_WeiZhi(shuJu.fenZu_SuoYin);
              }
            });
            _tongZhi_GaiDong();
          },
          builder: (context, houXuanLieBiao, jvJueLieBiao) {
            return Container(
              width: wangGeKuan + 4,
              constraints: BoxConstraints(minHeight: wangGeGao + 4),
              decoration: BoxDecoration(
                color: houXuanLieBiao.isNotEmpty
                    ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: houXuanLieBiao.isNotEmpty
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Stack(
                children: [
                  // 占位：撑起 Stack 的实际高度（Positioned 子组件不参与 Stack 尺寸计算）
                  SizedBox(width: wangGeKuan, height: wangGeGao),
                  // 网格背景线
                  ..._huiZhi_WangGe_BeiJing(zuKuanDu, zongHang),
                  // 磁贴
                  for (int j = 0; j < fenZu.ciTie_LieBiao.length; j++)
                    _jianZao_KetuoZhuai_CiTie(fenZuIdx, j),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// 绘制网格背景线
  List<Widget> _huiZhi_WangGe_BeiJing(int lieHe, int hangShu) {
    final xianSe = Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.15);
    final lieBiao = <Widget>[];

    for (int lie = 1; lie < lieHe; lie++) {
      lieBiao.add(Positioned(
        left: lie * _danYuan_ChiCun + 2,
        top: 0,
        bottom: 0,
        child: Container(width: 0.5, color: xianSe),
      ));
    }
    for (int hang = 1; hang < hangShu; hang++) {
      lieBiao.add(Positioned(
        top: hang * _danYuan_ChiCun + 2,
        left: 0,
        right: 0,
        child: Container(height: 0.5, color: xianSe),
      ));
    }
    return lieBiao;
  }

  /// 构建可拖拽的磁贴
  Widget _jianZao_KetuoZhuai_CiTie(int fenZuIdx, int ciTieIdx) {
    final ciTie = widget.buJu.fenZu_LieBiao[fenZuIdx].ciTie_LieBiao[ciTieIdx];
    final beiXuanZhong = _xuanZhong_FenZu == fenZuIdx && _xuanZhong_CiTie == ciTieIdx;

    final kaPian = CiTie_KaPian(
      ciTie: ciTie,
      danYuan_ChiCun: _danYuan_ChiCun,
      beiXuanZhong: beiXuanZhong,
      anXia: () {
        setState(() {
          _xuanZhong_FenZu = fenZuIdx;
          _xuanZhong_CiTie = ciTieIdx;
        });
      },
      gaiDaXiao: (xinDaXiao) => _gaiDaXiao(fenZuIdx, ciTieIdx, xinDaXiao),
      shanChu: () => _shanChu_CiTie(fenZuIdx, ciTieIdx),
    );

    return Positioned(
      left: ciTie.lie * _danYuan_ChiCun + 2,
      top: ciTie.hang * _danYuan_ChiCun + 2,
      child: Draggable<_TuoZhuai_ShuJu>(
        data: _TuoZhuai_ShuJu(fenZuIdx, ciTieIdx),
        feedback: Material(
          elevation: 8,
          color: Colors.transparent,
          child: Opacity(opacity: 0.8, child: kaPian),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: kaPian),
        child: kaPian,
      ),
    );
  }
}

/// 拖拽数据（记录磁贴所在分组和索引）
class _TuoZhuai_ShuJu {
  final int fenZu_SuoYin;
  final int ciTie_SuoYin;
  _TuoZhuai_ShuJu(this.fenZu_SuoYin, this.ciTie_SuoYin);
}
