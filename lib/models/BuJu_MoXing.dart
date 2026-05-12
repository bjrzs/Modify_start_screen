import 'FenZu_MoXing.dart';

/// 完整的开始屏幕布局数据模型
class BuJu_MoXing {
  /// 每个分组的网格宽度（通常为 6，即可放三个中磁贴并排）
  int zuKuanDu;

  /// 所有分组列表
  List<FenZu_MoXing> fenZu_LieBiao;

  BuJu_MoXing({
    this.zuKuanDu = 6,
    List<FenZu_MoXing>? fenZu_LieBiao,
  }) : fenZu_LieBiao = fenZu_LieBiao ?? [];

  /// 磁贴总数
  int get ciTie_ZongShu {
    int zongShu = 0;
    for (final fenZu in fenZu_LieBiao) {
      zongShu += fenZu.ciTie_LieBiao.length;
    }
    return zongShu;
  }

  /// 深拷贝（用于取消操作时恢复）
  BuJu_MoXing fuZhi() {
    return BuJu_MoXing(
      zuKuanDu: zuKuanDu,
      fenZu_LieBiao: fenZu_LieBiao.map((fz) => fz.fuZhi()).toList(),
    );
  }
}
