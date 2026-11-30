import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/ai/prompts.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';

/// Task 10 — prompt luận giải sâu.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Que don;
  late Que bien;
  late KetQuaGieo ketQua;

  setUpAll(() async {
    final all64 = await QueDataLoader.loadAll();
    don = all64.firstWhere((q) => q.kingWen == 33); // Độn
    bien = all64.firstWhere((q) => q.kingWen == 56); // Lữ
    ketQua = KetQuaGieo(
      queGoc: don,
      queBien: bien,
      haoDong: 5,
      thoiDiem: DateTime(2025, 1, 28, 23, 30),
      cheDo: 'maiHoa',
    );
  });

  test('build() chứa tên quẻ gốc, hào động, quẻ biến', () {
    final p = KdPrompts.build(ketQua, '');
    expect(p, contains(don.ten));
    expect(p, contains(bien.ten));
    expect(p, contains('hào 5'));
    expect(p, contains('33'));
    expect(p, contains('56'));
  });

  test('build() có câu hỏi khi có, không có khi rỗng', () {
    expect(KdPrompts.build(ketQua, 'nên nghỉ việc không?'),
        contains('nên nghỉ việc không?'));
    expect(KdPrompts.build(ketQua, '  '), isNot(contains('Câu hỏi của người dùng')));
  });

  test('system prompt yêu cầu JSON có cấu trúc', () {
    expect(KdPrompts.system, contains('JSON'));
    expect(KdPrompts.system, contains('giaiHaoDong'));
    expect(KdPrompts.system, contains('cauHoi'));
  });

  test('messages() gồm system + user', () {
    final msgs = KdPrompts.messages(ketQua, 'câu hỏi');
    expect(msgs.length, 2);
    expect(msgs[0]['role'], 'system');
    expect(msgs[1]['role'], 'user');
    expect(msgs[1]['content'], contains('câu hỏi'));
  });
}
