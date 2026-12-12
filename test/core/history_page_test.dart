import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/history/history_page.dart';
import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

import '../helpers/history_test_helper.dart';

/// Màn Lịch sử — trạng thái rỗng, danh sách, xoá toàn bộ, bản ghi hỏng.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Que don;
  late Que bien;
  late HistoryRepository db;

  setUpAll(() async {
    final all64 = await QueDataLoader.loadAll();
    don = all64.firstWhere((q) => q.kingWen == 33); // Độn
    bien = all64.firstWhere((q) => q.kingWen == 56); // Lữ
  });

  setUp(() async {
    db = await moLichSuInMemory();
  });

  tearDown(() async {
    await db.close();
  });

  KetQuaGieo ketQua() => KetQuaGieo(
        queGoc: don,
        queBien: bien,
        haoDong: 5,
        thoiDiem: DateTime(2025, 1, 28, 23, 30),
        cheDo: 'maiHoa',
      );

  Widget wrap() => ProviderScope(
        overrides: [lichSuOverride(db)],
        child: const MaterialApp(home: HistoryPage()),
      );

  testWidgets('chưa có bản ghi → hiện thông điệp rỗng', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(
      find.text('Chưa có lượt gieo nào.\nGieo quẻ xong sẽ tự lưu ở đây.'),
      findsOneWidget,
    );
  });

  testWidgets('có 1 bản ghi → hiện tên quẻ, hào động và quẻ biến',
      (tester) async {
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 23, 30),
      inputJson: {'cheDo': 'maiHoa'},
      ketQuaJson: ketQua().toJson(),
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text(don.ten), findsOneWidget);
    expect(find.text('Hào 5 động → ${bien.ten}'), findsOneWidget);
    expect(find.textContaining('Mai Hoa theo giờ'), findsOneWidget);
  });

  testWidgets('chế độ 2 số → hiện nhãn "2 số tùy hứng"', (tester) async {
    final kq = KetQuaGieo(
      queGoc: don,
      queBien: bien,
      haoDong: 5,
      thoiDiem: DateTime(2025, 1, 28, 10),
      cheDo: 'soNgauNhien',
    );
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 10),
      inputJson: {'cheDo': 'soNgauNhien', 'so1': 17, 'so2': 8},
      ketQuaJson: kq.toJson(),
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.textContaining('Hai số tùy hứng'), findsOneWidget);
  });

  testWidgets('bản ghi hỏng JSON → hiện "không đọc được", không crash',
      (tester) async {
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 10),
      inputJson: {'cheDo': 'maiHoa'},
      ketQuaJson: {'kingWenGoc': 9999, 'kingWenBien': 1, 'haoDong': 1,
          'thoiDiem': '2025-01-28T10:00:00.000', 'cheDo': 'maiHoa'},
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('Bản ghi không đọc được (thiếu dữ liệu quẻ).'),
        findsOneWidget);
  });

  testWidgets('xác nhận xoá → danh sách trống', (tester) async {
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 23, 30),
      inputJson: {'cheDo': 'maiHoa'},
      ketQuaJson: ketQua().toJson(),
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
    expect(find.text(don.ten), findsOneWidget);

    await tester.tap(find.byTooltip('Xóa lịch sử mục đang xem'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa lịch sử Kinh Dịch?'), findsOneWidget);

    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text(don.ten), findsNothing);
    expect((await db.getAll()).length, 0);
  });

  testWidgets('huỷ xoá → bản ghi còn nguyên', (tester) async {
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 23, 30),
      inputJson: {'cheDo': 'maiHoa'},
      ketQuaJson: ketQua().toJson(),
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Xóa lịch sử mục đang xem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    expect(find.text(don.ten), findsOneWidget);
    expect((await db.getAll()).length, 1);
  });

  testWidgets('lọc theo loại: mặc định Kinh Dịch, chọn Tử Vi hiện bản ghi Tử Vi, tap mở lại lá số',
      (tester) async {
    await db.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2025, 1, 28, 23, 30),
      inputJson: {'cheDo': 'maiHoa'},
      ketQuaJson: ketQua().toJson(),
    );
    final input = TuViInput(
      ngay: 12,
      thang: 5,
      nam: 1990,
      gio: 8,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      hoTen: 'Trần Tử Vi',
      namXem: 2025,
    );
    final chart = TuViEngine.lap(input);
    await db.add(
      phanLoai: 'tuvi',
      ngayGio: DateTime(2025, 6, 1, 9),
      inputJson: input.toJson(),
      ketQuaJson: const {},
    );

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    // Mặc định chip Kinh Dịch → chỉ thấy bản ghi kinh dịch.
    expect(find.text(don.ten), findsOneWidget);
    expect(find.text('Trần Tử Vi'), findsNothing);

    await tester.tap(find.text('Tử Vi'));
    await tester.pumpAndSettle();

    expect(find.text('Trần Tử Vi'), findsOneWidget);
    expect(find.text(don.ten), findsNothing);

    // Tap bản ghi Tử Vi → mở lại lá số đã lập.
    await tester.tap(find.text('Trần Tử Vi'));
    await tester.pumpAndSettle();

    expect(find.text('Lá số — Trần Tử Vi'), findsOneWidget);
    expect(chart.tenCuc, isNotEmpty);
  });
}
