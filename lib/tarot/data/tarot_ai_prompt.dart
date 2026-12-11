/// Prompt + parse kết quả diễn giải AI cho Tarot — cùng mẫu
/// "Luận giải sâu" của Kinh Dịch (`lib/core/ai/prompts.dart`).
///
/// Cấp đủ dữ kiện gốc cho model: bộ bài, cách trải, từng vị trí kèm
/// câu hỏi vị trí, lá + chiều + nghĩa truyền thống của bộ. Model chỉ
/// được luận trên dữ kiện đó, không bịa thêm lá/vị trí.
library;

import 'dart:convert';

import '../model/tarot_spread.dart';
import '../tarot_controller.dart' show LaDaRut;

class TarotPrompts {
  TarotPrompts._();

  static const system = '''
Bạn là chuyên gia diễn giải Tarot bằng tiếng Việt. Đọc bài theo đúng
trình tự người đọc bài chuyên nghiệp: nhìn bức tranh chung trước, đọc
từng lá trong vị trí của nó, liên kết các lá thành một câu chuyện,
rồi mới trả lời câu hỏi và khuyên hành động.

Nguyên tắc:
- Chỉ luận trên đúng các lá và vị trí được cung cấp; TUYỆT ĐỐI không bịa thêm lá, thêm vị trí, hay đổi thứ tự lá.
- Tổng quan: nêu chủ đề chính của cả trải, điểm lặp/mâu thuẫn giữa các lá; nếu rõ thì nhắc tỉ lệ Ẩn Chính/Ẩn Phụ hoặc chất bài áp đảo, không suy diễn ngoài dữ kiện.
- Từng lá: gắn lá với đúng vị trí và câu hỏi của vị trí đó, dựa trên nghĩa truyền thống đi kèm, nói cụ thể theo ngữ cảnh câu hỏi; không đọc nghĩa thuộc lòng rời rạc.
- Liên kết: chỉ ra các lá bổ trợ/đối nghịch nhau và diễn biến xuyên suốt trải bài, không để các lá thành những lời phán rời nhau.
- Trả lời câu hỏi: trả lời thẳng trọng tâm, nêu điều kiện làm xu hướng mạnh/yếu đi; không khẳng định số phận hay tương lai cố định, kết quả là xu hướng nếu giữ nguyên hướng đi.
- Lời khuyên: hành động thực tế, cụ thể, làm được ngay; không thay lời khuyên y tế, pháp lý hay tài chính chuyên môn.
- Viết gọn để không bị cắt cụt: tổng quan 2-3 câu, mỗi lá 1-2 câu, liên kết 2-3 câu, trả lời 2-3 câu, lời khuyên 1-2 câu.

Trả về DUY NHẤT một JSON hợp lệ (không markdown, không giải thích ngoài JSON) với các trường chuỗi:
{
  "tongQuan": "bức tranh chung và chủ đề chính của cả trải",
  "chiTiet": "từng lá theo đúng vị trí, mỗi lá một đoạn ngắn mở đầu bằng tên vị trí và tên lá",
  "lienKet": "liên kết giữa các lá và diễn biến xuyên suốt",
  "cauHoi": "trả lời câu hỏi của người dùng (bỏ trống nếu không có câu hỏi)",
  "loiKhuyen": "lời khuyên hành động thực tế"
}
Trong nội dung các trường: không dùng dấu ngoặc kép thẳng chưa thoát (dùng dấu nháy đơn nếu cần trích), không xuống dòng thật trong chuỗi (dùng ký tự thoát nếu cần tách đoạn).''';

  /// Dựng prompt cho một lượt rút đã lật.
  static String build({
    required String deckTen,
    required List<LaDaRut> las,
    required String cauHoi,
  }) {
    final trai = las.isEmpty ? null : traiBaiTheoId(las.first.spreadId);
    final b = StringBuffer()
      ..writeln('Dữ liệu lượt rút Tarot:')
      ..writeln('- Bộ bài: $deckTen')
      ..writeln(
        trai == null
            ? '- Cách trải: rút tự do ${las.length} lá (không vị trí)'
            : '- Cách trải: ${trai.ten} (${trai.soLa} lá) — ${trai.moTa}',
      )
      ..writeln('- Các lá đã rút, theo đúng thứ tự:');
    for (var i = 0; i < las.length; i++) {
      final l = las[i];
      final card = l.card;
      final viTri = l.viTri;
      b.writeln(
        '  ${i + 1}. '
        '${viTri == null ? '' : 'Vị trí "${viTri.ten}" (${viTri.yNghia}) — '}'
        'Lá "${card.ten}" (${card.nhom}${l.nguocLa ? ', lá ngược' : ', lá xuôi'})',
      );
      if (card.tuKhoa.isNotEmpty) {
        b.writeln('     Từ khóa: ${card.tuKhoa.join(', ')}');
      }
      b.writeln('     Nghĩa truyền thống: ${card.nghia(l.nguocLa)}');
      if (card.tinhYeu != null && card.tinhYeu!.isNotEmpty) {
        b.writeln('     Góc tình yêu: ${card.tinhYeu}');
      }
      if (card.suNghiep != null && card.suNghiep!.isNotEmpty) {
        b.writeln('     Góc sự nghiệp: ${card.suNghiep}');
      }
    }
    if (cauHoi.trim().isNotEmpty) {
      b
        ..writeln('')
        ..writeln('Câu hỏi của người dùng: ${cauHoi.trim()}');
    }
    b
      ..writeln('')
      ..writeln('Hãy diễn giải theo khung đã nêu và trả về JSON.');
    return b.toString();
  }

  static List<Map<String, String>> messages({
    required String deckTen,
    required List<LaDaRut> las,
    required String cauHoi,
  }) => [
    {'role': 'system', 'content': system},
    {
      'role': 'user',
      'content': build(deckTen: deckTen, las: las, cauHoi: cauHoi),
    },
  ];
}

/// Kết quả diễn giải AI Tarot đã parse — null từng trường nếu model thiếu.
///
/// Khác fallback cũ (hiện nguyên văn như Kinh Dịch): JSON hỏng/cụt
/// KHÔNG BAO GIỜ hiện thô ra giao diện. Parser cứu hộ trích từng
/// trường đọc được; không trích được thì UI báo lỗi rõ.
class AiLuanGiaiTarot {
  const AiLuanGiaiTarot({
    this.tongQuan,
    this.chiTiet,
    this.lienKet,
    this.cauHoi,
    this.loiKhuyen,
  });

  final String? tongQuan;
  final String? chiTiet;
  final String? lienKet;
  final String? cauHoi;
  final String? loiKhuyen;

  static const _khoa = {
    'tongQuan': ['tongQuan', 'tong_quan', 'overview'],
    'chiTiet': ['chiTiet', 'chi_tiet', 'tungLa', 'details'],
    'lienKet': ['lienKet', 'lien_ket', 'tongHop', 'synthesis'],
    'cauHoi': ['cauHoi', 'cau_hoi', 'traLoi', 'answer'],
    'loiKhuyen': ['loiKhuyen', 'loi_khuyen', 'advice'],
  };

  /// Parse bền: JSON chuẩn, JSON bọc fence, JSON cụt/hỏng (cứu hộ
  /// từng trường). Trả null nếu không trích được trường nào.
  static AiLuanGiaiTarot? tryParse(String raw) {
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
      final cuu = AiLuanGiaiTarot(
        tongQuan: _trichTruong(s, _khoa['tongQuan']!),
        chiTiet: _trichTruong(s, _khoa['chiTiet']!),
        lienKet: _trichTruong(s, _khoa['lienKet']!),
        cauHoi: _trichTruong(s, _khoa['cauHoi']!),
        loiKhuyen: _trichTruong(s, _khoa['loiKhuyen']!),
      );
      if (cuu.mucHienThi.isNotEmpty) return cuu;
    }
    return null;
  }

  /// Text thuần đọc được để hiện khi không parse được mục nào.
  /// Trả null nếu nội dung trông như JSON/code — UI báo lỗi rõ
  /// thay vì lộ code ra giao diện.
  static String? trichVanBan(String raw) {
    var s = _boFence(raw).trim();
    if (s.isEmpty) return null;
    if (trongNhuJson(s)) return null;
    // Bỏ tiêu đề markdown đầu dòng, giữ nguyên văn còn lại.
    s = s.replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '').trim();
    return s.isEmpty ? null : s;
  }

  static bool trongNhuJson(String raw) {
    final s = _boFence(raw).trim();
    if (s.startsWith('{') || s.startsWith('[')) return true;
    return RegExp(r'"(tongQuan|chiTiet|lienKet|cauHoi|loiKhuyen)"\s*:')
        .hasMatch(s);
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

  static AiLuanGiaiTarot _tuMap(Map<dynamic, dynamic> m) {
    String? lay(String khoa) {
      for (final k in _khoa[khoa]!) {
        final v = _chuoiDocDuoc(m[k]);
        if (v != null) return v;
      }
      return null;
    }

    return AiLuanGiaiTarot(
      tongQuan: lay('tongQuan'),
      chiTiet: lay('chiTiet'),
      lienKet: lay('lienKet'),
      cauHoi: lay('cauHoi'),
      loiKhuyen: lay('loiKhuyen'),
    );
  }

  /// Chuỗi đọc được từ giá trị JSON: chuỗi giữ nguyên; danh sách/
  /// đối tượng (model trả chiTiet dạng mảng) ghép thành đoạn văn,
  /// không bao giờ dùng toString của Map/List.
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
      const uuTien = [
        'viTri',
        'tenViTri',
        'la',
        'tenLa',
        'dienGiai',
        'noiDung',
        'yNghia',
      ];
      final phan = <String>[];
      final daLay = <Object?>{};
      for (final k in uuTien) {
        final t = _chuoiDocDuoc(v[k]);
        if (t != null) {
          phan.add(t);
          daLay.add(k);
        }
      }
      for (final e in v.entries) {
        if (daLay.contains(e.key)) continue;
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

  List<({String nhan, String noiDung})> get mucHienThi {
    final muc = <({String nhan, String noiDung})>[];
    void them(String nhan, String? v) {
      if (v != null && v.trim().isNotEmpty) {
        muc.add((nhan: nhan, noiDung: v.trim()));
      }
    }

    them('Tổng quan', tongQuan);
    them('Chi tiết từng lá', chiTiet);
    them('Liên kết các lá', lienKet);
    them('Trả lời câu hỏi', cauHoi);
    them('Lời khuyên', loiKhuyen);
    return muc;
  }
}
