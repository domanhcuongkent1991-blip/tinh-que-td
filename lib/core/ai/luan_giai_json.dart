import 'dart:convert';

/// Kết quả luận giải AI — schema 3 trường dùng chung cho Tử Vi và Kỳ Môn
/// (plan Tử Vi Task 11; plan Kỳ Môn Task 12 dùng lại).
///
/// Prompt yêu cầu model trả về MỘT JSON hợp lệ với các trường chuỗi:
/// `tongQuan`, `cauHoi`, `loiKhuyen`.
///
/// Parser kiểu Tarot (mạnh hơn Kinh Dịch): JSON hỏng/cụt KHÔNG BAO GIỜ
/// hiện thô ra giao diện. Thử JSON chuẩn → cứu hộ từng trường (chịu
/// xuống dòng thật, ngoặc kép chưa thoát, khóa thay thế) → chấp nhận
/// List/Map ghép thành đoạn văn, không `toString()` Map/List.
/// Không trích được trường nào → trả null, UI báo lỗi rõ.
class LuanGiaiJson {
  const LuanGiaiJson({this.tongQuan, this.cauHoi, this.loiKhuyen});

  /// Bức tranh chung của bàn/lá.
  final String? tongQuan;

  /// Trả lời câu hỏi của người dùng (rỗng nếu không có câu hỏi).
  final String? cauHoi;

  /// Lời khuyên hành động thực tế.
  final String? loiKhuyen;

  static const _khoa = {
    'tongQuan': ['tongQuan', 'tong_quan', 'overview'],
    'cauHoi': ['cauHoi', 'cau_hoi', 'traLoi', 'answer'],
    'loiKhuyen': ['loiKhuyen', 'loi_khuyen', 'advice'],
  };

  /// Parse bền: JSON chuẩn, JSON bọc fence, JSON cụt/hỏng (cứu hộ
  /// từng trường). Trả null nếu không trích được trường nào.
  static LuanGiaiJson? tryParse(String raw) {
    final s = _boFence(raw);
    final start = s.indexOf('{');
    if (start >= 0) {
      final end = s.lastIndexOf('}');
      if (end > start) {
        try {
          final decoded = jsonDecode(s.substring(start, end + 1));
          if (decoded is Map) {
            final kq = _tuMap(decoded);
            if (kq.mucHienThi.isNotEmpty) return kq;
          }
        } catch (_) {
          // Rơi xuống cứu hộ từng trường bên dưới.
        }
      }
      final cuu = LuanGiaiJson(
        tongQuan: _trichTruong(s, _khoa['tongQuan']!),
        cauHoi: _trichTruong(s, _khoa['cauHoi']!),
        loiKhuyen: _trichTruong(s, _khoa['loiKhuyen']!),
      );
      if (cuu.mucHienThi.isNotEmpty) return cuu;
    }
    return null;
  }

  /// Nội dung có giống JSON/code không — dùng để chặn hiện thô ra UI.
  static bool trongNhuJson(String raw) {
    final s = _boFence(raw).trim();
    if (s.startsWith('{') || s.startsWith('[')) return true;
    return RegExp(r'"(tongQuan|cauHoi|loiKhuyen)"\s*:').hasMatch(s);
  }

  static String _boFence(String raw) {
    var s = raw.trim();
    final fence = s.indexOf('```');
    if (fence >= 0) {
      final after = s.substring(fence + 3);
      final nl = after.indexOf('\n');
      final body = nl >= 0 ? after.substring(nl + 1) : after;
      final end = body.indexOf('```');
      s = (end >= 0 ? body.substring(0, end) : body).trim();
    }
    return s;
  }

  static LuanGiaiJson _tuMap(Map<dynamic, dynamic> m) {
    String? lay(String khoa) {
      for (final k in _khoa[khoa]!) {
        final v = _chuoiDocDuoc(m[k]);
        if (v != null) return v;
      }
      return null;
    }

    return LuanGiaiJson(
      tongQuan: lay('tongQuan'),
      cauHoi: lay('cauHoi'),
      loiKhuyen: lay('loiKhuyen'),
    );
  }

  /// Chuỗi đọc được từ giá trị JSON: chuỗi giữ nguyên; danh sách/
  /// đối tượng ghép thành đoạn văn, không bao giờ dùng toString
  /// của Map/List.
  static String? _chuoiDocDuoc(Object? v) {
    if (v == null) return null;
    if (v is String) {
      final t = v.trim();
      return t.isEmpty ? null : t;
    }
    if (v is List) {
      final dong = [
        for (final e in v)
          if (_chuoiDocDuoc(e) != null) _chuoiDocDuoc(e)!,
      ];
      return dong.isEmpty ? null : dong.join('\n\n');
    }
    if (v is Map) {
      final phan = <String>[];
      for (final e in v.entries) {
        final t = _chuoiDocDuoc(e.value);
        if (t != null) phan.add(t);
      }
      return phan.isEmpty ? null : phan.join(' — ');
    }
    return null;
  }

  /// Cứu hộ một trường từ JSON hỏng/cụt: tìm "khoa": " rồi quét
  /// chuỗi, chịu xuống dòng thật và cụt ở cuối; dừng ở dấu ngoặc
  /// kép đóng thật (theo sau là , } hoặc khóa kế tiếp).
  static String? _trichTruong(String s, List<String> khoas) {
    for (final khoa in khoas) {
      final mau = RegExp('"$khoa"\\s*:\\s*"');
      final m = mau.firstMatch(s);
      if (m == null) continue;
      final buf = StringBuffer();
      var i = m.end;
      while (i < s.length) {
        final c = s[i];
        if (c == r'\' && i + 1 < s.length) {
          final n = s[i + 1];
          if (n == 'n') {
            buf.write('\n');
            i += 2;
          } else if (n == 'u' && i + 5 < s.length) {
            final ma = int.tryParse(s.substring(i + 2, i + 6), radix: 16);
            if (ma != null) {
              buf.writeCharCode(ma);
              i += 6;
            } else {
              i += 2;
            }
          } else {
            buf.write(n);
            i += 2;
          }
          continue;
        }
        if (c == '"') {
          final sau = s.substring(i + 1).trimLeft();
          if (sau.isEmpty ||
              sau.startsWith(',') ||
              sau.startsWith('}') ||
              RegExp(r'^"[A-Za-z_]+"\s*:').hasMatch(sau)) {
            break;
          }
          buf.write(c);
          i++;
          continue;
        }
        buf.write(c);
        i++;
      }
      final t = buf.toString().trim();
      if (t.isNotEmpty) return t;
    }
    return null;
  }

  /// Các trường có nội dung, theo thứ tự hiển thị — dùng để render card.
  List<({String nhan, String noiDung})> get mucHienThi {
    final muc = <({String nhan, String noiDung})>[];
    void them(String nhan, String? v) {
      if (v != null && v.trim().isNotEmpty) {
        muc.add((nhan: nhan, noiDung: v.trim()));
      }
    }

    them('Tổng quan', tongQuan);
    them('Trả lời câu hỏi', cauHoi);
    them('Lời khuyên', loiKhuyen);
    return muc;
  }
}
