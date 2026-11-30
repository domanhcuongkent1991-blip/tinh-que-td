import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/que.dart';

/// Ghim: `giaiThuong` phải là tiếng Việt (không còn text Baynes tiếng Anh).
/// `giaiImage` đã là tiếng Việt sẵn từ Task 6 (nguồn nhatnguyet cột `tuong`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Que> all64;

  setUpAll(() async {
    all64 = await QueDataLoader.loadAll();
  });

  /// Chữ cái có dấu tiếng Việt — text Baynes tiếng Anh không có chúng.
  final coDau = RegExp(r'[ăâđêôơưĂÂĐÊÔƠƯàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệ'
      r'ìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]');

  /// Cụm chữ Latin ≥3 chữ cái (heuristic "câu tiếng Anh").
  final cumChuAnh = RegExp(r'[A-Za-z]{3,}');

  /// Một dòng là "sót tiếng Anh" khi: KHÔNG có chữ cái có dấu tiếng Việt
  /// VÀ có ≥2 cụm chữ Latin ≥3 chữ cái.
  ///
  /// Vì tiếng Việt cũng dùng chữ Latin nên không thể dùng mẫu chữ cái thuần.
  bool laSotTiengAnh(String dong) {
    if (coDau.hasMatch(dong)) return false;
    return cumChuAnh.allMatches(dong).length >= 2;
  }

  test('giaiThuong đã dịch tiếng Việt — không còn câu tiếng Anh sót lại', () {
    for (final q in all64) {
      expect(q.giaiThuong, isNotEmpty, reason: 'qw ${q.kingWen}');
      for (final dong in q.giaiThuong.split('\n')) {
        expect(
          laSotTiengAnh(dong),
          isFalse,
          reason: 'qw ${q.kingWen} ${q.ten}: giaiThuong còn câu tiếng Anh — '
              '"${dong.trim()}"',
        );
      }
    }
  });

  test('giaiThuong có dấu tiếng Việt (không phải text ASCII thuần)', () {
    for (final q in all64) {
      expect(
        coDau.hasMatch(q.giaiThuong),
        isTrue,
        reason: 'qw ${q.kingWen} ${q.ten}: giaiThuong không có dấu VI — '
            '"${q.giaiThuong}"',
      );
    }
  });

  test('giaiImage tiếng Việt sẵn (64/64 có dấu VI)', () {
    for (final q in all64) {
      expect(
        coDau.hasMatch(q.giaiImage),
        isTrue,
        reason: 'qw ${q.kingWen} ${q.ten}: giaiImage không có dấu VI — '
            '"${q.giaiImage}"',
      );
    }
  });

  test('giaiThuong dài hợp lý (>=25 ký tự) — không bị rút gọn thành câu rỗng', () {
    for (final q in all64) {
      expect(q.giaiThuong.length, greaterThanOrEqualTo(25),
          reason: 'qw ${q.kingWen} ${q.ten}: giaiThuong quá ngắn');
    }
  });
}
