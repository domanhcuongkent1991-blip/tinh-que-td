import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';

/// Nội dung 78 lá + manifest bộ bài là **dữ liệu tĩnh trong repo**, không
/// cần network. Test đọc thẳng file từ đĩa để không phụ thuộc `rootBundle`.
Future<String> _readAsset(String path) async {
  final file = File(path);
  if (file.existsSync()) return file.readAsString();
  throw StateError('Khong tim thay asset: $path');
}

void main() {
  group('Nội dung 78 lá', () {
    late List<dynamic> raw;

    setUpAll(() async {
      raw = json.decode(
        await _readAsset('assets/data/tarot/laconthe_78_vi.json'),
      ) as List<dynamic>;
    });

    test('đủ 78 lá', () {
      expect(raw.length, 78);
    });

    test('id chạy 0..77, không trùng', () {
      final ids = raw
          .map((e) => (e as Map<String, dynamic>)['id'] as int)
          .toList();
      expect(ids, List<int>.generate(78, (i) => i));
    });

    test('mọi lá có đủ trường bắt buộc', () {
      for (final e in raw) {
        final m = e as Map<String, dynamic>;
        expect(m['ten'], isA<String>(), reason: 'thiếu ten ở id ${m['id']}');
        expect(m['nhom'], isA<String>());
        expect(m['thuan'], isA<String>());
        expect(m['nguoc'], isA<String>());
        expect(m['yDien'], isA<String>());
        final keys = m['tuKhoa'] as List<dynamic>;
        expect(keys.length, greaterThanOrEqualTo(3));
        expect(keys.length, lessThanOrEqualTo(5));
      }
    });

    test('phân bố nhóm đúng: 22 Trọng + 4×14', () {
      final byNhom = <String, int>{};
      for (final e in raw) {
        final n = (e as Map<String, dynamic>)['nhom'] as String;
        byNhom[n] = (byNhom[n] ?? 0) + 1;
      }
      expect(byNhom['Trọng'], 22);
      expect(byNhom['Gậy'], 14);
      expect(byNhom['Chén'], 14);
      expect(byNhom['Kiếm'], 14);
      expect(byNhom['Đồng Tiền'], 14);
    });

    test('không có lá trùng tên', () {
      final names = raw
          .map((e) => (e as Map<String, dynamic>)['ten'] as String)
          .toSet();
      expect(names.length, 78);
    });

    test('nghia() chọn đúng chiều lá', () {
      final m = raw.first as Map<String, dynamic>;
      final card = TarotCard.fromJson(m);
      expect(card.nghia(false), card.thuan);
      expect(card.nghia(true), card.nguoc);
    });
  });

  group('Manifest bộ bài', () {
    late Map<String, dynamic> manifest;

    setUpAll(() async {
      manifest = json.decode(
        await _readAsset(
          'assets/tarot/decks/rws_1910/manifest.json',
        ),
      ) as Map<String, dynamic>;
    });

    test('manifest có 78 lá, id 0..77', () {
      final la = manifest['la'] as List<dynamic>;
      expect(la.length, 78);
      final ids = la
          .map((e) => (e as Map<String, dynamic>)['id'] as int)
          .toList();
      expect(ids, List<int>.generate(78, (i) => i));
    });

    test('mọi lá trỏ tới file tồn tại trong assets', () {
      final la = manifest['la'] as List<dynamic>;
      for (final e in la) {
        final m = e as Map<String, dynamic>;
        final rel = m['file'] as String;
        final path = 'assets/tarot/decks/rws_1910/$rel';
        expect(
          File(path).existsSync(),
          isTrue,
          reason: 'thiếu file ảnh $path',
        );
      }
    });

    test('có ảnh mặt lưng và file tồn tại', () {
      final back = manifest['anhLung'] as String;
      expect(
        File('assets/tarot/decks/rws_1910/$back').existsSync(),
        isTrue,
      );
    });

    test('bộ mặc định là id rws_1910', () {
      expect(manifest['id'], kDeckMacDinh);
    });
  });
}
