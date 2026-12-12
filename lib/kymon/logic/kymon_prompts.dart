/// Prompt AI luận giải Kỳ Môn — schema 3 trường, parser cứu hộ kiểu Tarot.
///
/// Chỉ gửi tên tiếng Việt sang AI, không gửi tên enum pinyin.
/// Parse kết quả bằng `LuanGiaiJson.tryParse` (dùng chung với Tử Vi):
/// JSON hỏng/cụt KHÔNG BAO GIỜ hiện thô ra giao diện.
library;

import 'dart:convert';

import '../model/kymon_model.dart';
import '../data/kymon_thap_can_khac_ung.dart';
import '../model/kymon_ten.dart';
import 'kymon_cach_cuc.dart';
import 'kymon_goi_y.dart';

abstract final class KyMonPrompts {
  static const system = '''
Bạn là chuyên gia diễn giải Kỳ Môn Độn Giáp bằng tiếng Việt. Đọc bàn theo đúng trình tự người đọc bàn chuyên nghiệp: nhìn bức tranh chung trước (tiết khí, cục, trực phù/trực sử), đọc từng cung theo dụng thần, liên kết các cung thành một câu chuyện, rồi mới trả lời câu hỏi và khuyên hành động.

Nguyên tắc:
- Chỉ luận trên đúng các cung, thần, cửa, sao và can được cung cấp; TUYỆT ĐỐI không bịa thêm cung, môn, tinh, thần hay can, không đổi vị trí các thành phần trong bàn.
- Can ngày là người hỏi, can giờ là việc hỏi (câu chung đợt 1); đối cung là phía đối tác/đối phương.
- Thập Can Khắc Ứng: dùng đúng tên cách + tính cát/bình/hung + ý chính được cung cấp cho từng cung, không tự đặt tên cách khác; ý chính chỉ là nền, còn tùy môn/sao/thần cùng cung.
- Tổng quan: nêu chủ đề chính của cả bàn, điểm thuận/nghịch giữa các cung; không suy diễn ngoài dữ kiện.
- Trả lời câu hỏi: trả lời thẳng trọng tâm, nêu điều kiện làm xu hướng mạnh/yếu đi; không khẳng định số phận hay tương lai cố định, kết quả là xu hướng nếu giữ nguyên hướng đi.
- Lời khuyên: hành động thực tế, cụ thể, làm được ngay; không thay lời khuyên y tế, pháp lý hay tài chính chuyên môn.
- Viết gọn để không bị cắt cụt: tổng quan 2-3 câu, trả lời 2-3 câu, lời khuyên 1-2 câu.

Trả về DUY NHẤT một JSON hợp lệ (không markdown, không giải thích ngoài JSON) với các trường chuỗi:
{
  "tongQuan": "bức tranh chung của bàn và chủ đề chính",
  "cauHoi": "trả lời câu hỏi của người dùng (bỏ trống nếu không có câu hỏi)",
  "loiKhuyen": "lời khuyên hành động thực tế"
}
Trong nội dung các trường: không dùng dấu ngoặc kép thẳng chưa thoát (dùng dấu nháy đơn nếu cần trích), không xuống dòng thật trong chuỗi (dùng ký tự thoát nếu cần tách đoạn).''';

  /// Dựng nội dung user: JSON rút gọn của bàn + việc cần hỏi.
  /// Chỉ chứa tên tiếng Việt (không có tên enum pinyin).
  static String build(KyMonBan ban, String viecCanHoi) {
    final cungJson = <Map<String, Object?>>[];
    for (final c in ban.cung) {
      cungJson.add({
        'cung': c.soCung,
        'tên cung': tenCung(c.soCung),
        'hướng': tenHuong(c.soCung),
        'thần': c.than == null ? null : tenVietThan(c.than!),
        'cửa thiên': c.monThienBan == null
            ? null
            : '${tenVietMon(c.monThienBan!)} Môn',
        'can thiên': c.canThienBan == null ? null : tenViet(c.canThienBan!),
        'sao thiên': c.tinhThienBan == null
            ? null
            : tenVietTinh(c.tinhThienBan!),
        'can địa': c.canDiaBan == null ? null : tenViet(c.canDiaBan!),
        'sao địa': c.tinhDiaBan == null ? null : tenVietTinh(c.tinhDiaBan!),
        'cửa địa': c.monDiaBan == null
            ? null
            : '${tenVietMon(c.monDiaBan!)} Môn',
        if (c.canGiuaGui != null) 'can giữa gửi': tenViet(c.canGiuaGui!),
      });
    }
    final goiY = KyMonGoiY.goiYPhuongHuong(ban).take(3).toList();
    final duLieu = <String, Object?>{
      'phương pháp': 'Chuyển Bàn – Sách Bổ',
      'thời điểm': ban.input.thoiDiem.toIso8601String(),
      'bát tự': batTu(ban),
      'tiết khí': tenVietTiet(ban.tiet),
      'giờ giao tiết': ban.gioGiaoTiet.toIso8601String(),
      'nguyên': tenVietNguyen(ban.nguyen),
      'cục': moTaCuc(ban),
      'Trực Phù': nhanTrucPhu(ban),
      'Trực Sử': nhanTrucSu(ban),
      'can giữa': tenViet(ban.canGiua),
      'cung': cungJson,
      'cách cục phát hiện': _cachCuc(ban),
      'Thập Can Khắc Ứng': [
        for (final d in bangKhacUngCuaBan(
          ban,
          tenCungTheoSo: tenCung,
          tenCanViet: tenViet,
        ))
          '${d.nhanViTri}: ${tenViet(d.toHop.canThien)} '
              '${tenViet(d.toHop.canDia)} — ${d.toHop.tenCach} '
              '(${tenTinhKhacUng(d.toHop.tinh)}). ${d.toHop.yChinh}',
      ],
      'gợi ý 3 hướng tốt nhất': [
        for (final g in goiY)
          'Cung ${tenCung(g.soCung)} (${g.huong}): ${g.lyDo.join('; ')}',
      ],
    };
    final b = StringBuffer()
      ..writeln('Dữ liệu bàn Kỳ Môn Độn Giáp:')
      ..writeln(jsonEncode(duLieu));
    if (ban.input.nhomViec.trim().isNotEmpty) {
      b.writeln('Nhóm việc hỏi: ${ban.input.nhomViec.trim()}');
    }
    final viec = viecCanHoi.trim().isEmpty
        ? ban.input.moTaViec.trim()
        : viecCanHoi.trim();
    if (viec.isNotEmpty) {
      b
        ..writeln('')
        ..writeln('Câu hỏi của người dùng: $viec');
    }
    b
      ..writeln('')
      ..writeln('Hãy diễn giải theo khung đã nêu và trả về JSON.');
    return b.toString();
  }

  static List<Map<String, String>> messages(KyMonBan ban, String viecCanHoi) =>
      [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': build(ban, viecCanHoi)},
      ];

  /// Cách cục đợt 1 phát hiện từ bàn (tên tiếng Việt, không cần
  /// nạp JSON — cùng logic với UI, [KyMonCachCucLogic]).
  ///
  /// Phản Ngâm theo định nghĩa chuẩn (sao/môn đến cung đối diện
  /// cung gốc, ghi rõ mức). Thiên can khắc can địa ghi trung
  /// tính theo đúng tên quan hệ — thuộc hệ Thập Can Khắc Ứng,
  /// không gọi là Phản Ngâm (đổi 12/12/2026).
  static List<String> _cachCuc(KyMonBan ban) {
    final out = <String>[
      for (final so in KyMonCachCucLogic.cungPhucNgan(ban))
        'Phục Ngâm tại cung ${tenCung(so)}',
    ];
    final muc = KyMonCachCucLogic.nhanMucPhanNgan(ban);
    if (muc != null) {
      out.add('Phản Ngâm ($muc) — sao/cửa đến cung đối diện cung gốc');
    }
    for (final so in KyMonCachCucLogic.cungThienCanKhacCanDia(ban)) {
      out.add('Thiên can khắc can địa tại cung ${tenCung(so)}');
    }
    return out;
  }
}
