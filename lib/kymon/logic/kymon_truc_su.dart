/// Quy tắc trực sử — FILE RIÊNG, ghim bằng test riêng
/// (`kymon_truc_su_test.dart`).
///
/// Quy tắc cổ "trực phù tùy thời can, trực sử tùy giờ giáp":
/// trực phù xoay theo can giờ (cung F), trực sử xoay theo số giờ
/// trong tuần (cung Z = P đi g' bước qua CUNG SỐ 1→…→9→1, dương
/// thuận / âm nghịch) — hai cơ chế khác nhau. Đếm qua cung số,
/// KHÔNG đếm qua vòng Lộ thư (đếm vòng Lộ thư là lỗi phổ biến,
/// sai ~80% bàn).
///
/// Quy tắc cung 5 (spec §7.2 bước 10): P/F/Z rơi cung 5 thì tính
/// toán dùng cung đã gửi 2 (Pky/Fky/Zky), NHƯNG nhãn thì phân biệt:
/// nhãn trực phù lấy cung NGUYÊN, nhãn trực sử lấy cung ĐÃ GỬI
/// (xem `nhanTrucPhu` / `nhanTrucSu` trong `kymon_ten.dart`).
library;

import '../model/kymon_model.dart';

/// (Danh sách cảnh báo 4 ca biên từng nằm ở đây đã gỡ 12/12/2026:
/// vector bổ sung V6–V10 đối chiếu khớp 100% cả 4 ca — dương cục
/// Z = 5, âm cục F = 5, giờ can Giáp ban ngày, ranh giới tiết
/// khí — chủ nhân chốt gỡ nhãn; bằng chứng ở
/// `test/kymon/vector_bo_sung_test.dart`.)

abstract final class KyMonTrucSu {
  /// Can ẩn của tuần thủ giờ (nghi tuần thủ):
  /// Giáp Tý→Mậu, Giáp Tuất→Kỷ, Giáp Thân→Canh, Giáp Ngọ→Tân,
  /// Giáp Thìn→Nhâm, Giáp Dần→Quý.
  static const List<ThienCan> _nghiTuanThu = [
    ThienCan.mau,
    ThienCan.ky,
    ThienCan.canh,
    ThienCan.tan,
    ThienCan.nham,
    ThienCan.quy,
  ];

  /// Số thứ tự của tuần trong vòng 60 (0 = Giáp Tý … 5 = Giáp Dần).
  static int cuCua(Tru truGio) => truGio.so60 ~/ 10;

  /// Can ẩn tuần thủ của trụ giờ.
  static ThienCan truc(Tru truGio) => _nghiTuanThu[cuCua(truGio)];

  /// Vị trí giờ trong tuần (0-index, Giáp X = 0 … 9).
  static int gioTrongCuc(Tru truGio) => truGio.so60 % 10;

  /// Đi [buoc] bước từ [cungGoc] qua CUNG SỐ 1→…→9→1
  /// (dương thuận, âm nghịch). Kết quả 5 giữ nguyên 5
  /// (chưa gửi — gửi sang 2 bằng [gui]).
  static int viTri({
    required int cungGoc,
    required int buoc,
    required bool amDan,
  }) {
    assert(cungGoc >= 1 && cungGoc <= 9);
    assert(buoc >= 0 && buoc <= 9);
    final dich = amDan ? -buoc : buoc;
    return ((cungGoc - 1 + dich) % 9) + 1;
  }

  /// Gửi cung 5 sang cung 2; cung khác giữ nguyên.
  static int gui(int cung) => cung == 5 ? 2 : cung;
}
