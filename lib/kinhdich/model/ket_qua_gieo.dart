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
    final goc = all64.firstWhere(
      (q) => q.kingWen == j['kingWenGoc'],
      orElse: () => throw StateError('kingWenGoc ${j['kingWenGoc']} không có trong 64 quẻ'),
    );
    final bien = all64.firstWhere(
      (q) => q.kingWen == j['kingWenBien'],
      orElse: () => throw StateError('kingWenBien ${j['kingWenBien']} không có trong 64 quẻ'),
    );
    return KetQuaGieo(
      queGoc: goc,
      queBien: bien,
      haoDong: j['haoDong'] as int,
      thoiDiem: DateTime.parse(j['thoiDiem'] as String),
      cheDo: j['cheDo'] as String,
      luanGiaiAI: j['luanGiaiAI'] as String?,
      cauHoi: j['cauHoi'] as String?,
    );
  }
}
