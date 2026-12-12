import 'package:tinhque/kinhdich/model/que.dart';

/// Kết quả một lần gieo quẻ — serialize để lưu lịch sử (Task 9) + rehydrate.
class KetQuaGieo {
  const KetQuaGieo({
    required this.queGoc,
    required this.queBien,
    required this.haoDong,
    required this.thoiDiem,
    required this.cheDo,
    this.luanGiaiAI,
    this.cauHoi,
  });

  final Que queGoc;
  final Que queBien;
  final int haoDong;
  final DateTime thoiDiem;
  final String cheDo; // 'maiHoa' | 'soNgauNhien'
  final String? luanGiaiAI; // output AI ghi qua updateKetQuaJson (Task 10)

  /// Câu hỏi người dùng đã nhập kèm luận giải sâu (rỗng nếu không nhập).
  final String? cauHoi;

  /// Lưu KHÔNG kèm text quẻ — tra lại từ all64 (nhẹ + dữ liệu 1 nguồn).
  Map<String, dynamic> toJson() => {
    'cheDo': cheDo,
    'haoDong': haoDong,
    'thoiDiem': thoiDiem.toIso8601String(),
    'kingWenGoc': queGoc.kingWen, // không lưu text quẻ
    'kingWenBien': queBien.kingWen,
    'luanGiaiAI': luanGiaiAI,
    'cauHoi': cauHoi,
  };

  /// Rehydrate từ lịch sử — cần all64 (64 quẻ đã nạp).
  static KetQuaGieo fromJson(Map<String, dynamic> j, List<Que> all64) {
    // Kiểm khoảng giá trị bản ghi cũ/hỏng (S8): ngoài khoảng thì
    // ném lỗi để trang lịch sử hiện thẻ hỏng, không hiện sai/crash.
    final haoDong = j['haoDong'];
    if (haoDong is! int || haoDong < 1 || haoDong > 6) {
      throw FormatException('haoDong ngoài 1–6: $haoDong');
    }
    for (final khoa in ['kingWenGoc', 'kingWenBien']) {
      final kw = j[khoa];
      if (kw is! int || kw < 1 || kw > 64) {
        throw FormatException('$khoa ngoài 1–64: $kw');
      }
    }
    if (j['cheDo'] is! String ||
        !const {'maiHoa', 'soNgauNhien'}.contains(j['cheDo'])) {
      throw FormatException('cheDo lạ: ${j['cheDo']}');
    }
    if (j['luanGiaiAI'] != null && j['luanGiaiAI'] is! String) {
      throw const FormatException('luanGiaiAI không phải chuỗi');
    }
    if (j['cauHoi'] != null && j['cauHoi'] is! String) {
      throw const FormatException('cauHoi không phải chuỗi');
    }
    final goc = all64.firstWhere(
      (q) => q.kingWen == j['kingWenGoc'],
      orElse: () => throw StateError(
        'kingWenGoc ${j['kingWenGoc']} không có trong 64 quẻ',
      ),
    );
    final bien = all64.firstWhere(
      (q) => q.kingWen == j['kingWenBien'],
      orElse: () => throw StateError(
        'kingWenBien ${j['kingWenBien']} không có trong 64 quẻ',
      ),
    );
    return KetQuaGieo(
      queGoc: goc,
      queBien: bien,
      haoDong: haoDong,
      thoiDiem: DateTime.parse(j['thoiDiem'] as String),
      cheDo: j['cheDo'] as String,
      luanGiaiAI: j['luanGiaiAI'] as String?,
      cauHoi: j['cauHoi'] as String?,
    );
  }
}
