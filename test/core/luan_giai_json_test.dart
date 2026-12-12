import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/ai/luan_giai_json.dart';

/// Parser dùng chung schema 3 trường (plan Tử Vi Task 11):
/// JSON thường → 3 trường; fence → parse được; chữ thừa → parse được;
/// chuỗi rác → null; mucHienThi bỏ trường rỗng; JSON cụt/hỏng → cứu hộ
/// từng trường, không bao giờ lộ JSON thô.
void main() {
  test('JSON thường → đủ 3 trường', () {
    final kq = LuanGiaiJson.tryParse(
      '{"tongQuan":"Tổng quan.","cauHoi":"Trả lời.","loiKhuyen":"Lời khuyên."}',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, 'Tổng quan.');
    expect(kq.cauHoi, 'Trả lời.');
    expect(kq.loiKhuyen, 'Lời khuyên.');
  });

  test('JSON trong fence ```json → parse được', () {
    final kq = LuanGiaiJson.tryParse(
      '```json\n{"tongQuan":"Tổng quan.","cauHoi":"","loiKhuyen":"Làm ngay."}\n```',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, 'Tổng quan.');
    expect(kq.loiKhuyen, 'Làm ngay.');
    // Trường rỗng bị bỏ khỏi mucHienThi.
    expect(kq.mucHienThi.length, 2);
  });

  test('chữ thừa trước/sau JSON → parse được', () {
    final kq = LuanGiaiJson.tryParse(
      'Dưới đây là luận giải:\n'
      '{"tongQuan":"Tổng quan.","cauHoi":"Trả lời.","loiKhuyen":"Lời khuyên."}\n'
      'Chúc bạn may mắn.',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, 'Tổng quan.');
  });

  test('chuỗi rác → null', () {
    expect(LuanGiaiJson.tryParse(''), isNull);
    expect(LuanGiaiJson.tryParse('không phải json'), isNull);
    expect(LuanGiaiJson.tryParse('{"a": 1}'), isNull);
    expect(LuanGiaiJson.tryParse('[1, 2, 3]'), isNull);
  });

  test('JSON cụt → cứu được trường đã đủ, không lộ JSON thô', () {
    final kq = LuanGiaiJson.tryParse(
      '{"tongQuan":"Bàn này có nhiều cát môn, nên tiến hành.","cauHoi":"Có nên',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, contains('cát môn'));
    for (final m in kq.mucHienThi) {
      expect(m.noiDung, isNot(contains('{')));
    }
  });

  test('giá trị List ghép thành đoạn văn, không toString List', () {
    final kq = LuanGiaiJson.tryParse(
      '{"tongQuan":["Câu một.","Câu hai."],"cauHoi":null,"loiKhuyen":"Làm ngay."}',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, 'Câu một.\n\nCâu hai.');
  });

  test('khóa thay thế (snake_case) vẫn nhận', () {
    final kq = LuanGiaiJson.tryParse(
      '{"tong_quan":"Tổng quan.","cau_hoi":"Trả lời.","loi_khuyen":"Lời khuyên."}',
    );
    expect(kq, isNotNull);
    expect(kq!.tongQuan, 'Tổng quan.');
    expect(kq.cauHoi, 'Trả lời.');
    expect(kq.loiKhuyen, 'Lời khuyên.');
  });

  test('mucHienThi: đúng thứ tự, bỏ trường rỗng', () {
    const kq = LuanGiaiJson(tongQuan: '  ', cauHoi: 'Trả lời.', loiKhuyen: null);
    expect(kq.mucHienThi.length, 1);
    expect(kq.mucHienThi.single.nhan, 'Trả lời câu hỏi');
  });
}
