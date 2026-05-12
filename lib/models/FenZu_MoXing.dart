import 'CiTie_MoXing.dart';

/// 磁贴分组数据模型，对应 XML 中的 start:Group
class FenZu_MoXing {
  /// 分组名称（显示在分组上方）
  String mingCheng;

  /// 分组内的所有磁贴
  List<CiTie_MoXing> ciTie_LieBiao;

  FenZu_MoXing({
    this.mingCheng = '',
    List<CiTie_MoXing>? ciTie_LieBiao,
  }) : ciTie_LieBiao = ciTie_LieBiao ?? [];

  /// 计算分组占用的总行数（根据磁贴位置和大小推算）
  int get zongHangShu {
    if (ciTie_LieBiao.isEmpty) return 2;
    int zuiDa_Hang = 0;
    for (final ciTie in ciTie_LieBiao) {
      final dibu = ciTie.hang + ciTie.daXiao.hangGao;
      if (dibu > zuiDa_Hang) zuiDa_Hang = dibu;
    }
    return zuiDa_Hang < 2 ? 2 : zuiDa_Hang;
  }

  /// 深拷贝
  FenZu_MoXing fuZhi() {
    return FenZu_MoXing(
      mingCheng: mingCheng,
      ciTie_LieBiao: ciTie_LieBiao.map((ct) => ct.fuZhi()).toList(),
    );
  }
}
