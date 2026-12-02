import 'dart:convert';

/// Kết quả luận giải sâu do AI trả về — parse từ JSON.
///
/// Prompt ([KdPrompts.system]) yêu cầu model trả về MỘT JSON hợp lệ với các
/// trường: tenQue, haoDong, tenQueBien, giaiThuong, giaiHaoDong, giaiQueBien,
/// cauHoi, loiKhuyen.
///
/// Vì model đôi khi vẫn bọc JSON trong ```json ... ``` hoặc thêm chữ trước/sau,
/// parser ở đây bền: cắt phần JSON ra rồi decode, không decode được thì trả
/// null (UI fallback sang hiển thị text thô).
class AiLuanGiai {
  const AiLuanGiai({
    this.tenQue,
    this.haoDong,
    this.tenQueBien,
    this.giaiThuong,
    this.giaiHaoDong,
    this.giaiQueBien,
    this.cauHoi,
    this.loiKhuyen,
  });

  /// Tên quẻ gốc.
  final String? tenQue;

  /// Số thứ tự hào động (1-6).
  final int? haoDong;

  /// Tên quẻ biến.
  final String? tenQueBien;

  /// Ý nghĩa quẻ gốc.
  final String? giaiThuong;

  /// Ý nghĩa hào động.
  final String? giaiHaoDong;

  /// Ý nghĩa quẻ biến.
  final String? giaiQueBien;

  /// Trả lời câu hỏi của người dùng (rỗng nếu không có câu hỏi).
  final String? cauHoi;

  /// Lời khuyên thực tế.
  final String? loiKhuyen;

  /// Parse chuỗi AI trả về. Trả null nếu không tìm thấy JSON hợp lệ.
  static AiLuanGiai? tryParse(String raw) {
    final json = _catJson(raw);
    if (json == null) return null;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return null;
      return AiLuanGiai(
        tenQue: _str(decoded['tenQue']),
        haoDong: _int(decoded['haoDong']),
        tenQueBien: _str(decoded['tenQueBien']),
        giaiThuong: _str(decoded['giaiThuong']),
        giaiHaoDong: _str(decoded['giaiHaoDong']),
        giaiQueBien: _str(decoded['giaiQueBien']),
        cauHoi: _str(decoded['cauHoi']),
        loiKhuyen: _str(decoded['loiKhuyen']),
      );
    } catch (_) {
      return null;
    }
  }

  /// Cắt ra khối JSON đầu tiên trong chuỗi tự do.
  ///
  /// Bỏ fence ```json, rồi lấy từ `{` đầu tiên tới `}` cuối cùng — cách này
  /// chịu được chữ thừa của model mà vẫn không nuốt mất `}` bên trong chuỗi.
  static String? _catJson(String raw) {
    var s = raw.trim();

    // Bỏ fence markdown nếu có: ```json ... ```
    final fenceStart = s.indexOf('```');
    if (fenceStart >= 0) {
      final afterFence = s.substring(fenceStart + 3);
      final newline = afterFence.indexOf('\n');
      final body = newline >= 0 ? afterFence.substring(newline + 1) : afterFence;
      final fenceEnd = body.indexOf('```');
      s = (fenceEnd >= 0 ? body.substring(0, fenceEnd) : body).trim();
    }

    final start = s.indexOf('{');
    if (start < 0) return null;
    final end = s.lastIndexOf('}');
    if (end <= start) return null;
    return s.substring(start, end + 1);
  }

  static String? _str(Object? v) {
    if (v == null) return null;
    final t = v.toString().trim();
    return t.isEmpty ? null : t;
  }

  static int? _int(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  /// Các trường có nội dung, theo thứ tự hiển thị — dùng để render card.
  List<({String nhan, String noiDung})> get mucHienThi {
    final muc = <({String nhan, String noiDung})>[];
    void them(String nhan, String? giaTri) {
      final v = giaTri?.trim();
      if (v == null || v.isEmpty) return;
      muc.add((nhan: nhan, noiDung: v));
    }

    them('Quẻ gốc', tenQue);
    if (haoDong != null) them('Hào động', 'Hào $haoDong');
    them('Ý nghĩa quẻ gốc', giaiThuong);
    them('Ý nghĩa hào động', giaiHaoDong);
    them('Quẻ biến', tenQueBien);
    them('Ý nghĩa quẻ biến', giaiQueBien);
    them('Trả lời câu hỏi', cauHoi);
    them('Lời khuyên', loiKhuyen);
    return muc;
  }
}
