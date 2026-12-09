import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tuvi/data/tuvi_dien_giai_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asset dien_giai.json: Tử Vi Mệnh Tý + map sao vi→Latin', () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    // Ghim theo spot-check build (Task 1)
    final tv = loader.taiCung('zi-wei', 'zi', 'life');
    expect(tv, isNotNull);
    expect(tv!, contains('đế vương'));
    expect(loader.saoKey('Tử Vi'), 'zi-wei');
    expect(loader.saoKey('Lộc Tồn'), 'lu-cun');
    expect(loader.saoKey('Sao Không Có'), isNull);
  });

  test('noiDungSao ghép: nghĩa tại cung + lưu ý độ sáng từ engine', () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    // key lạ → null, không ném
    expect(loader.taiCung('sao-la', 'ngo', 'quan-loc'), isNull);
  });

  test('diễn giải sao phụ: 14 phụ tinh chính, tự biên soạn',
      () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    const muoiBonSao = [
      'Tả Phù', 'Hữu Bật', 'Văn Xương', 'Văn Khúc', 'Thiên Khôi',
      'Thiên Việt', 'Lộc Tồn', 'Thiên Mã', 'Kình Dương', 'Đà La',
      'Hỏa Tinh', 'Linh Tinh', 'Địa Không', 'Địa Kiếp',
    ];
    for (final ten in muoiBonSao) {
      final text = loader.dienGiaiPhu(ten);
      expect(text, isNotNull, reason: ten);
      expect(text!.trim(), isNotEmpty, reason: ten);
      expect(text, contains('Tính chất gốc'), reason: ten);
      expect(text, contains('Mặt thuận'), reason: ten);
      expect(text, contains('Theo lĩnh vực cung'), reason: ten);
      // Chi tiết cung tra qua giaiCho phải hiện diễn giải sao phụ.
      expect(loader.giaiCho(ten, 0, 'Mệnh'), text, reason: ten);
    }
    expect(loader.dienGiaiPhu('Sao Không Có'), isNull);
    // Nguồn tự biên soạn tách khỏi CC BY-NC chính tinh.
    expect(loader.nguonPhu, contains('tự biên soạn'));
    expect(loader.nguonPhu, contains('Tân Biên'));
    expect(loader.nguonPhu, contains('Hàm Số'));
  });


  test('diễn giải đủ 93 sao app an được: tạp diệu, tự an, vòng, Tuần/Triệt',
      () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    const tatCa = [
      // 14 phụ tinh chính (lô 1)
      'Tả Phù', 'Hữu Bật', 'Văn Xương', 'Văn Khúc', 'Thiên Khôi',
      'Thiên Việt', 'Lộc Tồn', 'Thiên Mã', 'Kình Dương', 'Đà La',
      'Hỏa Tinh', 'Linh Tinh', 'Địa Không', 'Địa Kiếp',
      // 29 tạp diệu
      'Hồng Loan', 'Thiên Hỷ', 'Thiên Diêu', 'Thiên Hình', 'Đào Hoa',
      'Tam Thai', 'Bát Tọa', 'Ân Quang', 'Thiên Quý', 'Thai Phụ',
      'Phong Cáo', 'Thiên Tài', 'Thiên Thọ', 'Long Trì', 'Phượng Các',
      'Cô Thần', 'Quả Tú', 'Thiên Không', 'Thiên Thương', 'Thiên Sứ',
      'Thiên Khốc', 'Thiên Hư', 'Thiên Quan', 'Thiên Phúc', 'Phá Toái',
      'Thiên Trù', 'Giải Thần', 'Thiên Đức', 'Nguyệt Đức',
      // 12 sao tự an
      'Lưu Hà', 'Quốc Ấn', 'Đường Phù', 'Thiên Giải', 'Địa Giải',
      'Thiên Y', 'Thiên La', 'Lưu Niên Văn Tinh', 'Đẩu Quân', 'Hoa Cái',
      'Kiếp Sát', 'Địa Võng',
      // 36 sao vòng Tràng Sinh/Bác Sỹ/Thái Tuế
      'Tràng Sinh', 'Mộc Dục', 'Quan Đới', 'Lâm Quan', 'Đế Vượng', 'Suy',
      'Bệnh', 'Tử', 'Mộ', 'Tuyệt', 'Thai', 'Dưỡng',
      'Bác Sỹ', 'Lực Sĩ', 'Thanh Long', 'Tiểu Hao', 'Tướng Quân',
      'Tấu Thư', 'Phi Liêm', 'Hỷ Thần', 'Bệnh Phù', 'Đại Hao',
      'Phục Binh', 'Quan Phủ',
      'Thái Tuế', 'Thiếu Dương', 'Tang Môn', 'Thiếu Âm', 'Quan Phù',
      'Tử Phù', 'Tuế Phá', 'Long Đức', 'Bạch Hổ', 'Phúc Đức',
      'Điếu Khách', 'Trực Phù',
      // Tuần/Triệt
      'Tuần', 'Triệt',
    ];
    expect(tatCa.length, 93);
    expect(tatCa.toSet().length, 93);
    for (final ten in tatCa) {
      final text = loader.dienGiaiPhu(ten);
      expect(text, isNotNull, reason: ten);
      expect(text!.trim(), isNotEmpty, reason: ten);
      expect(text, contains('Tính chất gốc'), reason: ten);
      expect(text, contains('Mặt thuận'), reason: ten);
      expect(text, contains('Mặt nghịch'), reason: ten);
      expect(text, contains('Theo lĩnh vực cung'), reason: ten);
      expect(loader.giaiCho(ten, 0, 'Mệnh'), text, reason: ten);
    }
    // Sao app không an (keyKhongDung/vòng Tướng Quân) không có diễn giải.
    for (final ten in ['Âm Sát', 'Thiên Nguyệt', 'Niên Giải', 'Thiên Vu']) {
      expect(loader.dienGiaiPhu(ten), isNull, reason: ten);
    }
    expect(loader.nguonPhu, contains('93 mục'));
  });

  group('cache nạp một lần', () {
    setUp(TuViDienGiaiLoader.xoaCacheChoTest);
    tearDown(TuViDienGiaiLoader.xoaCacheChoTest);

    test('gọi tai() 2 lần chỉ đọc asset 1 lần, cùng một loader', () async {
      var soLanDoc = 0;
      Future<String> doc() async {
        soLanDoc++;
        return '{"m":{},"s":{},"sao":{}}';
      }

      final a = await TuViDienGiaiLoader.tai(docAsset: doc);
      final b = await TuViDienGiaiLoader.tai(docAsset: doc);
      expect(soLanDoc, 1);
      expect(identical(a, b), isTrue);
    });

    test('lỗi nạp được ném ra và lần sau thử lại được', () async {
      var lan = 0;
      Future<String> doc() async {
        lan++;
        if (lan == 1) throw StateError('asset hỏng');
        return '{"m":{},"s":{},"sao":{}}';
      }

      await expectLater(
          TuViDienGiaiLoader.tai(docAsset: doc), throwsStateError);
      final loader = await TuViDienGiaiLoader.tai(docAsset: doc);
      expect(loader.saoKey('Tử Vi'), isNull);
      expect(lan, 2);
    });

    test('JSON sai cấu trúc → tra cứu trả null, không crash', () {
      final loader = TuViDienGiaiLoader('{"m":1,"s":"x","sao":[]}');
      expect(loader.taiCung('zi-wei', 'zi', 'life'), isNull);
      expect(loader.nenSao('zi-wei'), isNull);
      expect(loader.saoKey('Tử Vi'), isNull);
    });
  });
}
