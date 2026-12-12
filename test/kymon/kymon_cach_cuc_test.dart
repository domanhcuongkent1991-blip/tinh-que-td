import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kymon/logic/kymon_cach_cuc.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/logic/kymon_prompts.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

/// Cách cục Phục/Phản Ngâm theo định nghĩa chuẩn (đổi 12/12/2026
/// theo tra cứu `docs/nghien-cuu/phan-ngam-tra-cuu.md`):
/// Phản Ngâm = sao và/hoặc cửa thiên bàn đến cung đối diện cung
/// gốc (1↔9, 8↔2, 3↔7, 4↔6), 3 mức chỉ sao / chỉ môn / cả hai.
/// Thiên can khắc can địa KHÔNG còn gọi là Phản Ngâm.
void main() {
  KyMonBan lap(DateTime dt) => KyMonEngine.lap(KyMonInput(thoiDiem: dt));

  group('Phản Ngâm 3 mức (bàn thật từ engine)', () {
    test('chỉ môn: 01/01/2026 02:00', () {
      final ban = lap(DateTime(2026, 1, 1, 2));
      expect(KyMonCachCucLogic.mucPhanNgan(ban), (sao: false, mon: true));
      expect(KyMonCachCucLogic.nhanMucPhanNgan(ban), 'chỉ môn');
    });

    test('chỉ sao: 01/01/2026 12:00', () {
      final ban = lap(DateTime(2026, 1, 1, 12));
      expect(KyMonCachCucLogic.mucPhanNgan(ban), (sao: true, mon: false));
      expect(KyMonCachCucLogic.nhanMucPhanNgan(ban), 'chỉ sao');
    });

    test('cả sao lẫn môn: 07/01/2026 18:00', () {
      final ban = lap(DateTime(2026, 1, 7, 18));
      expect(KyMonCachCucLogic.mucPhanNgan(ban), (sao: true, mon: true));
      expect(KyMonCachCucLogic.nhanMucPhanNgan(ban), 'cả sao lẫn môn');
    });

    test('bàn 07:15 12/12/2026 không có Phản Ngâm', () {
      final ban = lap(DateTime(2026, 12, 12, 7, 15));
      expect(KyMonCachCucLogic.nhanMucPhanNgan(ban), isNull);
    });
  });

  group('đối chiếu lại 13 bàn kiểm chứng', () {
    test('cả hai lớp 0/13; chỉ môn 2/13 (B3, V1); chỉ sao 0/13', () {
      // 13 bàn = 12 bàn fixture ban_trang_12.json + bàn mẫu B7.
      final doc = jsonDecode(
        File('test/fixtures/kymon/ban_trang_12.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final ban13 = <String, KyMonBan>{
        for (final e in doc['bang'] as List)
          (e as Map<String, dynamic>)['id'] as String: lap(
            DateTime.parse(e['thoiDiem'] as String),
          ),
        'B7': lap(DateTime(2026, 12, 11, 16, 51, 11)),
      };
      expect(ban13.length, 13);

      final mucTheoBan = {
        for (final e in ban13.entries)
          e.key: KyMonCachCucLogic.nhanMucPhanNgan(e.value),
      };
      // Mức nặng nhất (cả sao lẫn môn — "đổi chỗ toàn bàn" như
      // engine MIT kiểm) đúng 0/13. Nhưng xét đủ 3 mức theo tài
      // liệu chuẩn thì B3 và V1 có Phản Ngâm mức chỉ môn (cửa
      // xoay đúng 4 bước, sao không) — ghi đúng thực tế, không
      // ép về 0/13.
      expect(mucTheoBan.values.where((m) => m == 'cả sao lẫn môn'), isEmpty);
      expect(mucTheoBan.values.where((m) => m == 'chỉ sao'), isEmpty);
      expect(
        mucTheoBan.entries.where((e) => e.value == 'chỉ môn').map((e) => e.key),
        unorderedEquals(['B3', 'V1']),
      );
      expect(mucTheoBan.values.where((m) => m != null).length, 2);
    });
  });

  group('can khắc không còn là Phản Ngâm', () {
    test('B7: 4 cung thiên can khắc can địa, 0 Phản/Phục Ngâm', () {
      final ban = lap(DateTime(2026, 12, 11, 16, 51, 11));
      expect(
        KyMonCachCucLogic.cungThienCanKhacCanDia(ban),
        unorderedEquals([2, 6, 8, 9]),
      );
      expect(KyMonCachCucLogic.nhanMucPhanNgan(ban), isNull);
      expect(KyMonCachCucLogic.cungPhucNgan(ban), isEmpty);
    });

    test('prompt AI ghi trung tính "Thiên can khắc can địa"', () {
      final ban = lap(DateTime(2026, 12, 11, 16, 51, 11));
      final prompt = KyMonPrompts.build(ban, 'việc thử');
      expect(prompt, contains('Thiên can khắc can địa tại cung'));
      expect(prompt, isNot(contains('Phản Ngâm tại cung')));
      expect(prompt, isNot(contains('Phản Ngâm (')));
    });

    test('prompt AI ghi Phản Ngâm kèm mức khi có', () {
      final ban = lap(DateTime(2026, 1, 1, 2));
      final prompt = KyMonPrompts.build(ban, 'việc thử');
      expect(
        prompt,
        contains('Phản Ngâm (chỉ môn) — sao/cửa đến cung đối diện cung gốc'),
      );
    });
  });

  group('Phục Ngâm giữ nguyên', () {
    test('giờ can Giáp (V8) phục ngâm toàn bàn 8 cung', () {
      final ban = lap(DateTime(2026, 12, 3, 12));
      expect(
        KyMonCachCucLogic.cungPhucNgan(ban),
        unorderedEquals([1, 2, 3, 4, 6, 7, 8, 9]),
      );
    });
  });
}
