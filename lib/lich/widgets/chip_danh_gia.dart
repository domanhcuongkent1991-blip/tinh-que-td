import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../model/lich_ngay.dart';

/// Nhãn mức đánh giá ngày Tốt/Bình thường/Xấu — kèm ký hiệu hình để
/// không dựa màu đơn độc (● tốt, ■ bình thường, ▲ xấu). Dùng
/// [StatusLabel] chung: nhãn trạng thái, không giả dạng nút bấm.
class ChipDanhGiaNgay extends StatelessWidget {
  const ChipDanhGiaNgay({super.key, required this.muc});

  final MucDanhGiaNgay muc;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final (mau, kyHieu) = switch (muc) {
      MucDanhGiaNgay.tot => (g.xanhTot, '●'),
      MucDanhGiaNgay.binh => (g.chuPhuDam, '■'),
      MucDanhGiaNgay.xau => (g.doSon, '▲'),
    };
    return Semantics(
      label: 'Đánh giá ngày: ${muc.nhan}',
      child: ExcludeSemantics(
        child: StatusLabel(
          text: '$kyHieu ${muc.nhan}',
          color: mau,
          filled: muc == MucDanhGiaNgay.tot,
        ),
      ),
    );
  }
}

/// Nhãn hoàng đạo/hắc đạo ghi chữ rõ kèm tên thần (người dùng thường
/// không biết thần nào là hoàng đạo).
class ChipHoangHacDao extends StatelessWidget {
  const ChipHoangHacDao({super.key, required this.hoangDao, this.thanNgay});

  final bool hoangDao;
  final String? thanNgay;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final nhan = hoangDao ? '● Hoàng đạo' : '○ Hắc đạo';
    return Semantics(
      label:
          '${hoangDao ? 'Ngày hoàng đạo' : 'Ngày hắc đạo'}'
          '${thanNgay == null ? '' : ', thần $thanNgay'}',
      child: ExcludeSemantics(
        child: StatusLabel(
          text: thanNgay == null ? nhan : '$nhan · $thanNgay',
          color: hoangDao ? g.xanhTot : g.chuPhuDam,
          filled: hoangDao,
        ),
      ),
    );
  }
}
