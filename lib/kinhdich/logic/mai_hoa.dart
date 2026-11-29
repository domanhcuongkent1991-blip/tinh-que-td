/// Thuật toán Mai Hoa Dịch Số — design doc mục 8 (công thức đã 2 agent độc lập
/// tự tính lại và khớp ví dụ chuẩn Độn 33 → Lữ 56).
library;

import 'package:tinhque/kinhdich/data/king_wen_map.dart';

class MaiHoaInput {
  const MaiHoaInput({
    required this.yearChiIndex,
    required this.month,
    required this.day,
    required this.hourChiIndex,
  });

  /// Chi năm (Tý=1...Hợi=12) — theo setting Tết/Lập Xuân.
  final int yearChiIndex;
  final int month;
  final int day;
  final int hourChiIndex;
}

class GieoKetQua {
  const GieoKetQua({
    required this.quaiThuong,
    required this.quaiHa,
    required this.haoDong,
    required this.kingWenGoc,
    required this.kingWenBien,
    required this.binaryGoc,
    required this.binaryBien,
  });

  final int quaiThuong; // Tiên Thiên số 1..8
  final int quaiHa;
  final int haoDong; // 1..6
  final int kingWenGoc;
  final int kingWenBien;
  final List<int> binaryGoc; // 6 bit bottom→top (hào 1 → hào 6)
  final List<int> binaryBien;
}

class MaiHoa {
  MaiHoa._();

  /// Tiên Thiên số → 3 bit bottom→top (hào dưới trước).
  static const Map<int, List<int>> quaiBits = {
    1: [1, 1, 1], // Càn
    2: [1, 1, 0], // Đoài
    3: [1, 0, 1], // Ly
    4: [1, 0, 0], // Chấn
    5: [0, 1, 1], // Tốn
    6: [0, 1, 0], // Khảm
    7: [0, 0, 1], // Cấn
    8: [0, 0, 0], // Khôn
  };

  /// mod với dư 0 → lấy chính số chia (8 quái / 6 hào).
  static int _mod(int n, int m) {
    final r = n % m;
    return r == 0 ? m : r;
  }

  /// Dựng kết quả từ (quái thượng, quái hạ, hào động) — dùng chung cho
  /// gieo Mai Hoa (theo giờ) và gieo 2 số.
  static GieoKetQua fromQuai({
    required int quaiThuong,
    required int quaiHa,
    required int haoDong,
  }) {
    // binary bottom→top: 3 bit hạ (hào 1-3) rồi 3 bit thượng (hào 4-6).
    final bits = <int>[...quaiBits[quaiHa]!, ...quaiBits[quaiThuong]!];
    final bitsBien = [...bits]..[haoDong - 1] = bits[haoDong - 1] == 0 ? 1 : 0;
    final kwGoc = kingWenByBinary[bits.join()]!;
    final kwBien = kingWenByBinary[bitsBien.join()]!;
    return GieoKetQua(
      quaiThuong: quaiThuong,
      quaiHa: quaiHa,
      haoDong: haoDong,
      kingWenGoc: kwGoc,
      kingWenBien: kwBien,
      binaryGoc: List.unmodifiable(bits),
      binaryBien: List.unmodifiable(bitsBien),
    );
  }

  /// Gieo theo giờ/ngày/tháng/năm âm lịch.
  static GieoKetQua calc(MaiHoaInput input) {
    final t = input.yearChiIndex + input.month + input.day;
    final quaiThuong = _mod(t, 8);
    final haoDong = _mod(t + input.hourChiIndex, 6);
    final quaiHa = _mod(t + input.hourChiIndex, 8);
    return fromQuai(quaiThuong: quaiThuong, quaiHa: quaiHa, haoDong: haoDong);
  }
}
