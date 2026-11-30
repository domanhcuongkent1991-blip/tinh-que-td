import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';

/// Dựng prompt cho model luận giải sâu.
///
/// Prompt tiếng Việt, yêu cầu model trả về JSON có cấu trúc.
class KdPrompts {
  KdPrompts._();

  /// Prompt hệ thống — định vai và ràng buộc đầu ra.
  static const system = '''
Bạn là chuyên gia luận giải Kinh Dịch (I Ching) bằng tiếng Việt.

Nguyên tắc:
- Giữ đúng thuật ngữ cổ (quẻ, hào, quái, hào động, quẻ biến) và Hán tự khi cần.
- Nói rõ ý nghĩa của quẻ gốc, hào động đang động, và quẻ biến.
- Tư vấn thực tế, cụ thể, không chung chung; không khẳng định số phận.
- Nếu có câu hỏi của người dùng, trả lời đúng trọng tâm câu hỏi đó.
- TUYỆT ĐỐI không bịa thêm hào, thêm quẻ, hay thêm số liệu không có trong dữ liệu.

Trả về DUY NHẤT một JSON hợp lệ (không markdown, không giải thích ngoài JSON) với các trường:
{
  "tenQue": "tên quẻ gốc",
  "haoDong": số thứ tự hào động (1-6),
  "tenQueBien": "tên quẻ biến",
  "giaiThuong": "ý nghĩa quẻ gốc (2-4 câu)",
  "giaiHaoDong": "ý nghĩa hào động (2-4 câu)",
  "giaiQueBien": "ý nghĩa quẻ biến (2-4 câu)",
  "cauHoi": "trả lời câu hỏi của người dùng (bỏ trống nếu không có câu hỏi)",
  "loiKhuyen": "lời khuyên thực tế (1-2 câu)"
}''';

  /// Dựng prompt cho 1 lượt gieo.
  ///
  /// [cauHoi] là câu hỏi của người dùng (có thể rỗng).
  static String build(KetQuaGieo ketQua, String cauHoi) {
    final goc = ketQua.queGoc;
    final bien = ketQua.queBien;
    final thoiDiem = ketQua.thoiDiem;

    final buffer = StringBuffer()
      ..writeln('Dữ liệu quẻ đã gieo:')
      ..writeln('- Quẻ gốc: ${goc.ten} (${goc.tenHan}), số King Wen ${goc.kingWen}')
      ..writeln('- Hào động: hào ${ketQua.haoDong}')
      ..writeln('- Quẻ biến: ${bien.ten} (${bien.tenHan}), số King Wen ${bien.kingWen}')
      ..writeln('- Thời điểm gieo: ${thoiDiem.day}/${thoiDiem.month}/${thoiDiem.year} '
          '${thoiDiem.hour.toString().padLeft(2, '0')}:'
          '${thoiDiem.minute.toString().padLeft(2, '0')}')
      ..writeln('- Ý nghĩa quẻ gốc: ${goc.giaiImage}');

    if (cauHoi.trim().isNotEmpty) {
      buffer
        ..writeln('')
        ..writeln('Câu hỏi của người dùng: $cauHoi');
    }

    buffer
      ..writeln('')
      ..writeln('Hãy luận giải theo khung đã nêu và trả về JSON.');

    return buffer.toString();
  }

  /// Messages đầy đủ cho `AiService.chat`.
  static List<Map<String, String>> messages(KetQuaGieo ketQua, String cauHoi) =>
      [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': build(ketQua, cauHoi)},
      ];
}
