import 'package:material_ui/material_ui.dart';

import 'o_cung_kymon.dart';

/// Hình con ngựa nhỏ màu vàng — dấu hiệu Dịch Mã trên bàn Kỳ Môn.
///
/// Chủ nhân chốt 12/12/2026: thay ký hiệu ➤ bằng hình ngựa. Vẽ bằng
/// [CustomPaint] (vector, không cần file asset, không phụ thuộc gói
/// flutter_svg — repo build offline, xem skill `android_offline_build`).
///
/// Nguồn hình: icon "horse" solid của Font Awesome Free 6.2.0
/// (CC BY 4.0, Fonticons Inc.) — path SVG gốc (viewBox 0 0 576 512)
/// đã chuyển sang [Path] Flutter bằng script `/tmp/chuyen_ngựa_svg.py`
/// (parser M/L/H/V/C/S/Q/T/Z, đã soi lại bằng ảnh vẽ thử: ngựa quay
/// phải, đủ đầu–thân–4 chân–đuôi, mắt là lỗ khoét).
/// Ghi công: cần bổ sung mục Font Awesome vào màn Credits ở chuyến
/// sau (CC BY 4.0 yêu cầu ghi công) — chưa làm trong chuyến này vì
/// phạm vi chỉ là thay dấu hiệu hiển thị.
///
/// Màu vàng [KyMonMauOCung.mauNguaDichMa] — vàng hổ phách đậm, nổi
/// trên nền ô tối, cùng tông vàng với bát thần. Kích thước mặc định
/// 14dp (rộng) — tương đương huy hiệu chữ ★◆○ ở 11sp trong hàng huy
/// hiệu ô cung ([OCungKyMon.coHuyHieu]).
class DichMaHorseIcon extends StatelessWidget {
  const DichMaHorseIcon({super.key, this.kichThuoc = 14, this.mau});

  /// Chiều rộng icon (dp); chiều cao theo đúng tỉ lệ viewBox 576:512.
  final double kichThuoc;

  /// Màu tô — mặc định vàng Dịch Mã.
  final Color? mau;

  @override
  Widget build(BuildContext context) {
    final mauTo = mau ?? KyMonMauOCung.mauNguaDichMa;
    return Semantics(
      label: 'Dịch mã',
      image: true,
      child: SizedBox(
        width: kichThuoc,
        height: kichThuoc * 512 / 576,
        child: CustomPaint(painter: _NguaPainter(mauTo)),
      ),
    );
  }
}

class _NguaPainter extends CustomPainter {
  const _NguaPainter(this.mau);

  final Color mau;

  @override
  void paint(Canvas canvas, Size size) {
    final tyLe = size.width / 576;
    canvas.save();
    canvas.scale(tyLe, tyLe);
    canvas.drawPath(_duongNgua, Paint()..color = mau);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NguaPainter old) => old.mau != mau;
}

/// Path ngựa Font Awesome gốc (viewBox 0 0 576 512) — xem ghi chú
/// trên [DichMaHorseIcon]. Không sửa tay từng điểm: sửa thì chạy
/// lại script chuyển đổi rồi thay toàn bộ hàm này.
final Path _duongNgua = _taoDuongNgua();

Path _taoDuongNgua() {
  final path = Path()
    // evenOdd: mắt ngựa (đường con thứ 2 nằm trong thân) khoét thành
    // lỗ thật thay vì tô kín — khớp bản SVG gốc.
    ..fillType = PathFillType.evenOdd;
  path.moveTo(448.0, 238.1);
  path.lineTo(448.0, 160.0);
  path.lineTo(464.0, 160.0);
  path.lineTo(473.8, 179.6);
  path.cubicTo(486.3, 204.7, 516.0, 216.0, 542.1, 205.6);
  path.cubicTo(562.6, 197.4, 576.0, 177.6, 576.0, 155.5);
  path.lineTo(576.0, 80.0);
  path.cubicTo(576.0, 60.9, 567.6, 43.7, 554.3, 32.0);
  path.lineTo(560.0, 32.0);
  path.cubicTo(568.8, 32.0, 576.0, 24.8, 576.0, 16.0);
  path.cubicTo(576.0, 7.2, 568.8, 0.0, 560.0, 0.0);
  path.lineTo(480.0, 0.0);
  path.lineTo(448.0, 0.0);
  path.cubicTo(377.3, 0.0, 320.0, 57.3, 320.0, 128.0);
  path.lineTo(224.0, 128.0);
  path.lineTo(203.2, 128.0);
  path.lineTo(148.8, 128.0);
  path.cubicTo(118.1, 128.0, 91.2, 144.3, 76.3, 168.8);
  path.cubicTo(33.2, 174.5, 0.0, 211.4, 0.0, 256.0);
  path.lineTo(0.0, 312.0);
  path.cubicTo(0.0, 325.3, 10.7, 336.0, 24.0, 336.0);
  path.cubicTo(37.3, 336.0, 48.0, 325.3, 48.0, 312.0);
  path.lineTo(48.0, 256.0);
  path.cubicTo(48.0, 242.6, 54.6, 230.8, 64.7, 223.5);
  path.cubicTo(66.3, 236.5, 71.0, 248.9, 78.3, 259.9);
  path.lineTo(106.5, 302.3);
  path.cubicTo(114.8, 314.7, 112.9, 331.0, 105.3, 343.9);
  path.cubicTo(88.8, 371.9, 84.7, 406.1, 95.3, 437.8);
  path.lineTo(112.8, 490.2);
  path.cubicTo(117.2, 503.3, 129.4, 512.1, 143.2, 512.1);
  path.lineTo(176.9, 512.1);
  path.cubicTo(198.7, 512.1, 214.2, 490.7, 207.3, 470.0);
  path.lineTo(186.5, 407.5);
  path.cubicTo(184.4, 401.1, 186.0, 394.1, 190.8, 389.3);
  path.lineTo(203.5, 376.6);
  path.cubicTo(216.7, 363.4, 224.1, 345.5, 224.1, 326.9);
  path.cubicTo(224.1, 324.6, 224.0, 322.3, 223.8, 320.0);
  path.lineTo(307.8, 344.0);
  path.cubicTo(311.9, 345.2, 316.0, 346.1, 320.1, 346.8);
  path.lineTo(320.1, 480.0);
  path.cubicTo(320.1, 497.7, 334.4, 512.0, 352.1, 512.0);
  path.lineTo(384.1, 512.0);
  path.cubicTo(401.8, 512.0, 416.1, 497.7, 416.1, 480.0);
  path.lineTo(416.1, 315.7);
  path.cubicTo(435.3, 296.5, 447.6, 270.0, 448.1, 240.0);
  path.lineTo(448.1, 240.0);
  path.lineTo(448.1, 238.1);
  path.close();
  path.moveTo(496.0, 96.0);
  path.cubicTo(487.2, 96.0, 480.0, 88.8, 480.0, 80.0);
  path.cubicTo(480.0, 71.2, 472.8, 64.0, 496.0, 64.0);
  path.cubicTo(519.2, 64.0, 512.0, 71.2, 512.0, 80.0);
  path.cubicTo(512.0, 88.8, 504.8, 96.0, 496.0, 96.0);
  path.close();
  return path;
}
