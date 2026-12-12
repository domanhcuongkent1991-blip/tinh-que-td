import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../model/lich_ngay.dart';

/// Chip mức đánh giá ngày Tốt/Bình thường/Xấu — kèm ký hiệu hình để không dựa
/// màu đơn độc (● tốt, ■ bình, ▲ xấu). Màu chữ đạt AA trên thẻ:
/// xanh tốt 5,92:1, chữ phụ 6,47:1, đỏ son 5,47:1.
class ChipDanhGiaNgay extends StatelessWidget {
  const ChipDanhGiaNgay({super.key, required this.muc});

  final MucDanhGiaNgay muc;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final (mau, kyHieu) = switch (muc) {
      MucDanhGiaNgay.tot => (g.xanhTot, '●'),
      MucDanhGiaNgay.binh => (g.chuPhu, '■'),
      MucDanhGiaNgay.xau => (g.doSon, '▲'),
    };
    return Semantics(
      label: 'Đánh giá ngày: ${muc.nhan}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: g.the,
          border: Border.all(color: mau, width: 1.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$kyHieu ${muc.nhan}',
          style: TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: mau,
          ),
        ),
      ),
    );
  }
}

/// Chip hoàng đạo/hắc đạo ghi chữ rõ (người dùng thường không biết
/// thần nào là hoàng đạo — phản biện 2.4).
class ChipHoangHacDao extends StatelessWidget {
  const ChipHoangHacDao({super.key, required this.hoangDao, this.thanNgay});

  final bool hoangDao;
  final String? thanNgay;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final mau = hoangDao ? g.xanhTot : g.chuPhu;
    final nhan = hoangDao ? '● Hoàng đạo' : '○ Hắc đạo';
    return Semantics(
      label: hoangDao ? 'Ngày hoàng đạo' : 'Ngày hắc đạo',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: g.the,
          border: Border.all(color: mau, width: 1.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          thanNgay == null ? nhan : '$nhan · $thanNgay',
          style: TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: mau,
          ),
        ),
      ),
    );
  }
}
