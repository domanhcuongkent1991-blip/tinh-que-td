import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/ai/luan_giai_json.dart';
import 'package:tinhque/kymon/logic/kymon_prompts.dart';

import 'kymon_ban_mau.dart';

void main() {
  test('messages: 2 phần, system có JSON + không bịa', () {
    final msgs = KyMonPrompts.messages(banMau(), 'Có nên nhận việc không?');
    expect(msgs.length, 2);
    expect(msgs[0]['role'], 'system');
    expect(msgs[1]['role'], 'user');
    expect(KyMonPrompts.system, contains('JSON'));
    expect(KyMonPrompts.system, contains('không bịa'));
    expect(KyMonPrompts.system, contains('tongQuan'));
    expect(KyMonPrompts.system, contains('cauHoi'));
    expect(KyMonPrompts.system, contains('loiKhuyen'));
  });

  test('user: đủ dữ kiện bàn, tên tiếng Việt, không pinyin', () {
    final ban = banMau();
    final user = KyMonPrompts.build(ban, 'Có nên nhận việc mới không?');
    // Dữ kiện gốc phải có mặt.
    for (final chuoi in [
      'Bính Ngọ',
      'Tiểu Tuyết',
      'Âm độn 5 cục',
      'Trực Phù',
      'Trực Sử',
      'Thiên Bồng',
      'Khai Môn',
      'Công việc',
      'Có nên nhận việc mới không?',
    ]) {
      expect(user, contains(chuoi), reason: 'thiếu "$chuoi"');
    }
    // Không gửi tên enum pinyin/Latin sang AI.
    for (final cam in [
      'trucPhu',
      'thienAnh',
      'thienTam',
      'dangXa',
      'cungTrucPhu',
      'monThienBan',
      'canThienBan',
      'tieuTuyet',
    ]) {
      expect(user, isNot(contains(cam)), reason: 'lộ pinyin "$cam"');
    }
  });

  test('user: không có câu hỏi thì vẫn có nhóm việc + gợi ý hướng', () {
    final ban = banMau();
    final user = KyMonPrompts.build(ban, '');
    expect(user, contains('Công việc'));
    expect(user, contains('gợi ý 3 hướng tốt nhất'));
    expect(user, contains('Đông'));
  });

  group('parser cứu hộ (LuanGiaiJson) — JSON hỏng/cụt không lộ thô', () {
    test('JSON chuẩn → đủ 3 trường', () {
      final kq = LuanGiaiJson.tryParse(
        '{"tongQuan":"Bàn có nhiều cát môn.","cauHoi":"Nên tiến.","loiKhuyen":"Chuẩn bị kỹ rồi làm."}',
      );
      expect(kq, isNotNull);
      expect(kq!.tongQuan, 'Bàn có nhiều cát môn.');
      expect(kq.cauHoi, 'Nên tiến.');
      expect(kq.loiKhuyen, 'Chuẩn bị kỹ rồi làm.');
      expect(kq.mucHienThi.length, 3);
    });

    test('JSON cụt cuối → cứu được trường đã đủ', () {
      final kq = LuanGiaiJson.tryParse(
        '{"tongQuan":"Bàn này có Trực Phù ở cung Khôn, cửa Cảnh sáng.","cauHoi":"Có nên nhận',
      );
      expect(kq, isNotNull);
      expect(kq!.tongQuan, contains('Trực Phù'));
      // Trường cụt không lấy được thì bỏ, không hiện JSON thô.
      expect(kq.mucHienThi.any((m) => m.noiDung.contains('{')), isFalse);
    });

    test('JSON hỏng (xuống dòng thật, ngoặc kép chưa thoát) → cứu được', () {
      final kq = LuanGiaiJson.tryParse(
        '{"tongQuan":"Bàn có "cửa Cảnh" sáng.\nNên cân nhắc.","cauHoi":"","loiKhuyen":"Làm từng bước."}',
      );
      expect(kq, isNotNull);
      expect(kq!.tongQuan, contains('cửa Cảnh'));
      expect(kq.loiKhuyen, 'Làm từng bước.');
    });

    test('chuỗi rác / rỗng → null, UI báo lỗi thay vì hiện thô', () {
      expect(LuanGiaiJson.tryParse(''), isNull);
      expect(LuanGiaiJson.tryParse('xin chào'), isNull);
      expect(LuanGiaiJson.tryParse('{"khongCo": 1}'), isNull);
    });

    test('trongNhuJson chặn hiện thô JSON ra UI', () {
      expect(
        LuanGiaiJson.trongNhuJson('{"tongQuan":"x"}'),
        isTrue,
      );
      expect(
        LuanGiaiJson.trongNhuJson('"tongQuan": "x"'),
        isTrue,
      );
      expect(
        LuanGiaiJson.trongNhuJson('Bàn này có nhiều cát môn.'),
        isFalse,
      );
    });
  });
}
