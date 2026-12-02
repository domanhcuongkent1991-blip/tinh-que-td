import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/ai/ai_luan_giai.dart';

void main() {
  group('AiLuanGiai.tryParse', () {
    test('parse JSON thuần theo đúng schema', () {
      final raw = '''{
        "tenQue": "Thuần Càn",
        "haoDong": 3,
        "tenQueBien": "Thuần Đoài",
        "giaiThuong": "Trời vững mạnh.",
        "giaiHaoDong": "Hào 3 gặp rắc đất.",
        "giaiQueBien": "Tốt, nhưng cần canh giữ.",
        "cauHoi": "Nên chuyển việc không?",
        "loiKhuyen": "Cứ làm, nhưng chuẩn bị phương án B."
      }''';
      final r = AiLuanGiai.tryParse(raw);
      expect(r, isNotNull);
      expect(r!.tenQue, 'Thuần Càn');
      expect(r.haoDong, 3);
      expect(r.tenQueBien, 'Thuần Đoài');
      expect(r.giaiThuong, 'Trời vững mạnh.');
      expect(r.giaiHaoDong, 'Hào 3 gặp rắc đất.');
      expect(r.giaiQueBien, 'Tốt, nhưng cần canh giữ.');
      expect(r.cauHoi, 'Nên chuyển việc không?');
      expect(r.loiKhuyen, 'Cứ làm, nhưng chuẩn bị phương án B.');
    });

    test('parse được JSON bọc trong fence ```json', () {
      final raw = '''```json
{"tenQue": "Thuần Càn", "haoDong": 1}
```''';
      final r = AiLuanGiai.tryParse(raw);
      expect(r, isNotNull);
      expect(r!.tenQue, 'Thuần Càn');
      expect(r.haoDong, 1);
    });

    test('parse được khi model thêm chữ trước/sau JSON', () {
      final raw = 'Dưới đây là kết quả:\n{"tenQue": "Thuần Khôn"}\nHết.';
      final r = AiLuanGiai.tryParse(raw);
      expect(r, isNotNull);
      expect(r!.tenQue, 'Thuần Khôn');
    });

    test('haoDong dạng chuỗi vẫn ép được về int', () {
      final r = AiLuanGiai.tryParse('{"haoDong": "5"}');
      expect(r, isNotNull);
      expect(r!.haoDong, 5);
    });

    test('trả null khi không có JSON nào', () {
      expect(AiLuanGiai.tryParse('Xin lỗi, tôi không thể trả lời.'), isNull);
      expect(AiLuanGiai.tryParse(''), isNull);
    });

    test('trả null khi JSON hỏng', () {
      expect(AiLuanGiai.tryParse('{"tenQue": '), isNull);
    });

    test('trường thiếu hoặc rỗng → null, không lỗi', () {
      final r = AiLuanGiai.tryParse('{"tenQue": "Thuần Càn", "cauHoi": "  "}');
      expect(r, isNotNull);
      expect(r!.tenQue, 'Thuần Càn');
      expect(r.cauHoi, isNull);
      expect(r.haoDong, isNull);
    });
  });

  group('AiLuanGiai.mucHienThi', () {
    test('chỉ lấy trường có nội dung, theo thứ tự hiển thị', () {
      final r = AiLuanGiai.tryParse('''{
        "tenQue": "Thuần Càn",
        "haoDong": 3,
        "giaiThuong": "Trời vững mạnh.",
        "cauHoi": "Có nên đi không?",
        "loiKhuyen": "Đi."
      }''');
      final muc = r!.mucHienThi;
      expect(muc.map((m) => m.nhan), [
        'Quẻ gốc',
        'Hào động',
        'Ý nghĩa quẻ gốc',
        'Trả lời câu hỏi',
        'Lời khuyên',
      ]);
      expect(muc[1].noiDung, 'Hào 3');
    });

    test('JSON rỗng → không có mục nào', () {
      final r = AiLuanGiai.tryParse('{}');
      expect(r!.mucHienThi, isEmpty);
    });
  });
}
