import 'package:flutter_test/flutter_test.dart';
import 'package:xiu_gai_kai_shi_ping_mu/models/CiTie_MoXing.dart';
import 'package:xiu_gai_kai_shi_ping_mu/models/FenZu_MoXing.dart';
import 'package:xiu_gai_kai_shi_ping_mu/models/BuJu_MoXing.dart';

void main() {
  test('CiTie_DaXiao XML 值转换', () {
    expect(CiTie_DaXiao.xiao1x1.xmlZhi, '1x1');
    expect(CiTie_DaXiao.zhong2x2.xmlZhi, '2x2');
    expect(CiTie_DaXiao.kuan4x2.xmlZhi, '4x2');
    expect(CiTie_DaXiao.da4x4.xmlZhi, '4x4');
  });

  test('CiTie_DaXiao 尺寸正确', () {
    expect(CiTie_DaXiao.xiao1x1.lieKuan, 1);
    expect(CiTie_DaXiao.xiao1x1.hangGao, 1);
    expect(CiTie_DaXiao.zhong2x2.lieKuan, 2);
    expect(CiTie_DaXiao.zhong2x2.hangGao, 2);
    expect(CiTie_DaXiao.kuan4x2.lieKuan, 4);
    expect(CiTie_DaXiao.kuan4x2.hangGao, 2);
    expect(CiTie_DaXiao.da4x4.lieKuan, 4);
    expect(CiTie_DaXiao.da4x4.hangGao, 4);
  });

  test('BuJu_MoXing 深拷贝', () {
    final yuanShi = BuJu_MoXing(
      zuKuanDu: 6,
      fenZu_LieBiao: [
        FenZu_MoXing(
          mingCheng: '测试',
          ciTie_LieBiao: [
            CiTie_MoXing(xianShiMing: '计算器', lie: 0, hang: 0),
          ],
        ),
      ],
    );
    final fuBen = yuanShi.fuZhi();
    fuBen.fenZu_LieBiao[0].mingCheng = '已修改';
    expect(yuanShi.fenZu_LieBiao[0].mingCheng, '测试');
  });
}
