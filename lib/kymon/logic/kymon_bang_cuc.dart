/// Bảng cục Kỳ Môn 24 tiết × 3 nguyên + định nguyên theo phù đầu.
///
/// Nguồn: bài ca cổ *Âm dương độn nhị chí hoàn hương đồ*, đã đối chiếu
/// nguyên văn README `arc119226/qimen_dunjia` ngày 2026-12-05: khớp
/// 24/24 ô (spec 2026-12-05 Phụ lục A).
///
/// Bảng được SINH BẰNG QUY TẮC, không chép tay 72 ô: mỗi tiết chỉ lưu
/// giá trị thượng nguyên (lấy từ bài ca); trung/hạ nguyên suy ra theo
/// quy tắc ±3/±6 trên vòng số 1–9:
/// - dương độn: trung = thượng + 6, hạ = thượng + 3 (mod 9, giữ 1–9);
/// - âm độn: trung = thượng + 3, hạ = thượng + 6 (mod 9, giữ 1–9).
/// Test `kymon_bang_cuc_test.dart` đối chiếu bảng sinh ra với bảng tra
/// đủ 72 ô, riêng 2 ô Tiểu thử / Xử thử (từng chép khác nhau giữa các
/// bản sách cổ) được ghim riêng.
library;

import '../model/kymon_model.dart';

/// Định nguyên theo phù đầu: ngày Giáp/Kỷ gần nhất không sau ngày xem.
/// Chi phù đầu Tý/Ngọ/Mão/Dậu → thượng; Dần/Thân/Tỵ/Hợi → trung;
/// Thìn/Tuất/Sửu/Mùi → hạ.
abstract final class KyMonBangCuc {
  /// Giá trị thượng nguyên của 24 tiết, theo `TietKhi.index`
  /// (0 = Đông Chí … 23 = Đại Tuyết), lấy từ bài ca cổ.
  ///
  /// Dương: Đông chí 1, Tiểu hàn 2, Đại hàn 3, Lập xuân 8, Vũ thủy 9,
  /// Kinh trập 1, Xuân phân 3, Thanh minh 4, Cốc vũ 5, Lập hạ 4,
  /// Tiểu mãn 5, Mang chủng 6.
  /// Âm: Hạ chí 9, Tiểu thử 8, Đại thử 7, Lập thu 2, Xử thử 1,
  /// Bạch lộ 9, Thu phân 7, Hàn lộ 6, Sương giáng 5, Lập đông 6,
  /// Tiểu tuyết 5, Đại tuyết 4.
  static const List<int> thuongNguyen = [
    1, 2, 3, 8, 9, 1, 3, 4, 5, 4, 5, 6, //
    9, 8, 7, 2, 1, 9, 7, 6, 5, 6, 5, 4,
  ];

  /// Bảng cục đầy đủ 24 tiết × 3 nguyên (thượng, trung, hạ),
  /// sinh bằng quy tắc từ [thuongNguyen].
  static final List<List<int>> bang = List.unmodifiable([
    for (var i = 0; i < 24; i++) _hang(i),
  ]);

  static List<int> _hang(int tietIndex) {
    final thuong = thuongNguyen[tietIndex];
    final am = amDan(TietKhi.values[tietIndex]);
    // Dương: trung +6, hạ +3; âm: trung +3, hạ +6 (vòng 1–9).
    int dich(int buoc) => ((thuong - 1 + buoc) % 9) + 1;
    return [
      thuong,
      dich(am ? 3 : 6),
      dich(am ? 6 : 3),
    ];
  }

  /// true = âm độn (từ Hạ chí đến trước Đông chí),
  /// false = dương độn (từ Đông chí đến trước Hạ chí).
  /// Mốc là tiết khí đang chạy, không phải tháng dương lịch.
  static bool amDan(TietKhi tiet) => tiet.index >= 12;

  /// Định nguyên theo phù đầu của ngày xem ([truNgay]).
  static Nguyen nguyen(Tru truNgay) {
    final phu = truNgay.so60 - truNgay.so60 % 5;
    final chiPhu = phu % 12;
    if (chiPhu == 0 || chiPhu == 6 || chiPhu == 3 || chiPhu == 9) {
      return Nguyen.thuong; // Tý, Ngọ, Mão, Dậu
    }
    if (chiPhu == 2 || chiPhu == 8 || chiPhu == 5 || chiPhu == 11) {
      return Nguyen.trung; // Dần, Thân, Tỵ, Hợi
    }
    return Nguyen.ha; // Thìn, Tuất, Sửu, Mùi
  }

  /// Số cục 1–9 của tiết + nguyên.
  static int cuc(TietKhi tiet, Nguyen nguyen) =>
      bang[tiet.index][nguyen.index];
}
