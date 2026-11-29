import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/logic/que_bien.dart';
import 'package:tinhque/kinhdich/model/que.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Que> all64;

  setUpAll(() async {
    all64 = await QueDataLoader.loadAll();
  });

  group('QueBienResolver', () {
    test('resolve(Độn 33, hào 5) → Lữ 56 (ví dụ chuẩn doc mục 8)', () {
      final don = all64.firstWhere((q) => q.kingWen == 33);
      final kq = QueBienResolver.resolve(don, 5, all64);
      expect(kq.kingWen, 56);
      expect(kq.ten, 'Hỏa Sơn Lữ');
    });

    test('resolve(Thái 11, hào 1) → Thăng 46 — flip đúng hào đúng vị trí', () {
      // qw11 Địa Thiên Thái binary '111000' (tra CSV nhatnguyet); flip hào 1
      // → '011000' = Địa Phong Thăng (46) — giá trị lấy từ CSV, không suy đoán.
      final thai = all64.firstWhere((q) => q.kingWen == 11);
      expect(thai.binary, '111000');
      final kq = QueBienResolver.resolve(thai, 1, all64);
      expect(kq.kingWen, 46);
      expect(kq.ten, 'Địa Phong Thăng');
    });

    test('haoDong ngoài 1..6 → ArgumentError', () {
      final don = all64.firstWhere((q) => q.kingWen == 33);
      expect(() => QueBienResolver.resolve(don, 0, all64), throwsArgumentError);
      expect(() => QueBienResolver.resolve(don, 7, all64), throwsArgumentError);
    });
  });

  group('KetQuaGieo serialize', () {
    final thoiDiem = DateTime(2025, 1, 28, 23, 30);

    Que don() => all64.firstWhere((q) => q.kingWen == 33);

    test('roundtrip toJson→fromJson (luanGiaiAI null)', () {
      final kq = KetQuaGieo(
        queGoc: don(),
        queBien: QueBienResolver.resolve(don(), 5, all64),
        haoDong: 5,
        thoiDiem: thoiDiem,
        cheDo: 'maiHoa',
      );
      final json = kq.toJson();
      expect(json['kingWenGoc'], 33);
      expect(json['kingWenBien'], 56);
      expect(json['cheDo'], 'maiHoa');
      expect(json['luanGiaiAI'], isNull);

      final re = KetQuaGieo.fromJson(json, all64);
      expect(re.queGoc.kingWen, 33);
      expect(re.queBien.kingWen, 56);
      expect(re.haoDong, 5);
      expect(re.thoiDiem, thoiDiem);
      expect(re.cheDo, 'maiHoa');
      expect(re.luanGiaiAI, isNull);
    });

    test('roundtrip với luanGiaiAI non-null', () {
      final kq = KetQuaGieo(
        queGoc: don(),
        queBien: QueBienResolver.resolve(don(), 5, all64),
        haoDong: 5,
        thoiDiem: thoiDiem,
        cheDo: 'soNgauNhien',
        luanGiaiAI: 'Luận giải sâu từ AI.',
      );
      final re = KetQuaGieo.fromJson(kq.toJson(), all64);
      expect(re.luanGiaiAI, 'Luận giải sâu từ AI.');
    });
  });
}
