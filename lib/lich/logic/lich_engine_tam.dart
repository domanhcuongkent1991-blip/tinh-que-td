import 'package:vnlunar/vnlunar.dart';

import '../model/lich_ngay.dart';

/// Engine TẠM của làn B trong lúc chờ engine làn A (`lib/features/lich/`).
///
/// Chỉ cấp phần đã có sẵn trong app: đổi âm↔dương bằng gói `vnlunar`
/// (BSD-3, UTC+7, đã ghi công) — cùng nền engine làn A sẽ dùng. Mọi
/// trường còn lại (can chi, hoàng/hắc đạo, trực, giờ tốt, lễ, chấm
/// ngày…) để trống để giao diện ẩn mục, KHÔNG bịa số. Khi làn A xong,
/// thay class này bằng adapter bọc engine thật (xem [LichEngine]).
class LichEngineTam implements LichEngine {
  const LichEngineTam();

  @override
  LichNgay ngay(DateTime duong) {
    final d = DateTime(duong.year, duong.month, duong.day);
    // Lịch dân dụng đổi ngày 0:00 cố định, không theo setting Tý 23:00
    // của Kinh Dịch (phản biện 8.5).
    final am = convertSolar2Lunar(d.day, d.month, d.year, 7);
    return LichNgay(
      duong: d,
      amNgay: am[0],
      amThang: am[1],
      amNam: am[2],
      amNhuan: am[3] == 1,
    );
  }

  @override
  List<LichNgay> luoiThang(int nam, int thang) {
    final dauThang = DateTime(nam, thang, 1);
    // Tuần bắt đầu thứ Hai: weekday T2=1..CN=7 → số ô đệm đầu = weekday-1.
    final demDau = dauThang.weekday - 1;
    final soNgayThang = DateTime(nam, thang + 1, 0).day;
    final tongO = ((demDau + soNgayThang + 6) ~/ 7) * 7;
    final batDau = dauThang.subtract(Duration(days: demDau));
    return [
      for (var i = 0; i < tongO; i++) ngay(batDau.add(Duration(days: i))),
    ];
  }

  @override
  DateTime? amSangDuong(int ngay, int thang, int nam, {bool nhuan = false}) {
    final kq = convertLunar2Solar(ngay, thang, nam, nhuan, 7);
    if (kq[0] == 0) return null; // tháng nhuận không có trong năm đó
    final duong = DateTime(kq[2], kq[1], kq[0]);
    // Kiểm vòng tròn: ngày âm không tồn tại (30 tháng thiếu, nhuận sai
    // năm) sẽ đổi ngược ra ngày âm khác → coi như không hợp lệ.
    final kiem = this.ngay(duong);
    if (kiem.amNgay != ngay ||
        kiem.amThang != thang ||
        kiem.amNam != nam ||
        kiem.amNhuan != nhuan) {
      return null;
    }
    return duong;
  }
}
