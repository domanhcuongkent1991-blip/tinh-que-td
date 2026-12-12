import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/data/king_wen_map.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';
import 'package:tinhque/kinhdich/model/que.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Que> all64;

  setUpAll(() async {
    all64 = await QueDataLoader.loadAll();
  });

  test('Đúng 64 quẻ, King Wen 1..64 duy nhất', () {
    expect(all64.length, 64);
    expect(all64.map((q) => q.kingWen).toSet().length, 64);
    expect(all64.map((q) => q.kingWen).reduce((a, b) => a > b ? a : b), 64);
    expect(all64.map((q) => q.kingWen).reduce((a, b) => a < b ? a : b), 1);
  });

  test('binary 6 ký tự khớp (quaiThuong, quaiHa) qua bảng quái — cho TẤT CẢ 64', () {
    for (final q in all64) {
      expect(q.binary.length, 6, reason: 'qw ${q.kingWen}');
      final haBits = q.binary.substring(0, 3);
      final thuongBits = q.binary.substring(3, 6);
      final ha = MaiHoa.quaiBits.entries
          .firstWhere((e) => e.value.join() == haBits,
              orElse: () => throw StateError('qw ${q.kingWen}: hạ $haBits không có trong bảng quái'))
          .key;
      final thuong = MaiHoa.quaiBits.entries
          .firstWhere((e) => e.value.join() == thuongBits,
              orElse: () => throw StateError('qw ${q.kingWen}: thượng $thuongBits không có trong bảng quái'))
          .key;
      expect(ha, q.quaiHa, reason: 'qw ${q.kingWen} ${q.ten}');
      expect(thuong, q.quaiThuong, reason: 'qw ${q.kingWen} ${q.ten}');
    }
  });

  test('chéo kingWenByBinary khớp từng bản ghi', () {
    for (final q in all64) {
      expect(kingWenByBinary[q.binary], q.kingWen, reason: 'qw ${q.kingWen}');
    }
  });

  test('text đầy đủ không rỗng; trường chết hao/luanGiai đã dọn', () async {
    for (final q in all64) {
      expect(q.ten, isNotEmpty);
      expect(q.tenHan, isNotEmpty);
      expect(q.giaiThuong, isNotEmpty);
      expect(q.giaiImage, isNotEmpty);
    }
    // Asset không còn 2 khóa chết (mục nhỏ 3 báo cáo bug 12/12/2026).
    final raw = await rootBundle
        .loadString('assets/data/kinh_dich/que_64_vi.json');
    final list = jsonDecode(raw) as List;
    for (final e in list) {
      expect((e as Map).containsKey('hao'), isFalse);
      expect(e.containsKey('luanGiai'), isFalse);
    }
    // JSON cũ còn 2 khóa chết vẫn đọc được (fromJson bỏ qua khóa lạ).
    final cu = Que.fromJson({
      'kingWen': 1,
      'ten': 'Kiền',
      'tenHan': '乾',
      'binary': '111111',
      'quaiThuong': 1,
      'quaiHa': 1,
      'giaiThuong': 'x',
      'giaiImage': 'y',
      'luanGiai': '(Chưa có đoạn luận giải...)',
      'hao': <dynamic>[],
    });
    expect(cu.kingWen, 1);
  });

  test('q33 Độn khớp ví dụ chuẩn', () {
    final q33 = all64.firstWhere((q) => q.kingWen == 33);
    expect(q33.ten, 'Thiên Sơn Độn');
    expect(q33.tenHan, '遯');
    expect(q33.binary, '001111');
    expect(q33.quaiThuong, 1);
    expect(q33.quaiHa, 7);
  });
}
