import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_loi_hao.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_loi_que.dart';

/// Đợt 2 thu nhỏ: không còn Đoán giải placeholder, thoán từ/lời hào động lên đầu,
/// giải nghĩa thoán từ ở chi tiết, migration lịch sử, bản ghi hỏng,
/// xóa đúng phạm vi.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  testWidgets('kết quả: thoán từ + lời hào động hiện, Đoán giải ẩn', (
    tester,
  ) async {
    final all64 = await QueDataLoader.loadAll();
    final don = all64.firstWhere((q) => q.kingWen == 33);
    final bien = all64.firstWhere((q) => q.kingWen == 56);
    // Trường luanGiai đã dọn: không còn mục Đoán giải placeholder.
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: KetQuaPage(
            ketQua: KetQuaGieo(
              queGoc: don,
              queBien: bien,
              haoDong: 5,
              thoiDiem: DateTime(2025, 1, 28, 23, 30),
              cheDo: 'maiHoa',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hiểu nhanh', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Thoán từ và tượng quẻ gốc', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.textContaining('hào 5 động', skipOffstage: false),
      findsWidgets,
    );
    expect(find.text('Đoán giải', skipOffstage: false), findsNothing);
    expect(
      find.textContaining('Chưa có đoạn luận giải', skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('chi tiết: giải nghĩa thoán từ đóng mặc định, mục rỗng ẩn', (
    tester,
  ) async {
    const ngtt = NgttQue(
      kingWen: 1,
      ten: 'Kiền',
      thoanTu: 'Nguyên hanh lợi trinh.',
      thoanTuProse: [
        NgttTang(ten: 'Trình Di', doan: ['Đoạn giải nghĩa thoán từ.']),
      ],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: NgttTabLoiQue(ngtt: ngtt)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Giải nghĩa thoán từ'), findsOneWidget);
    expect(find.text('Đoạn giải nghĩa thoán từ.'), findsNothing);
    expect(find.text('Thoán truyện'), findsNothing);
    expect(find.text('Văn ngôn'), findsNothing);
    await tester.tap(find.text('Giải nghĩa thoán từ'));
    await tester.pumpAndSettle();
    expect(find.text('Đoạn giải nghĩa thoán từ.'), findsOneWidget);
  });

  test(
    'migration v1→v2 giữ bản ghi, thêm phien_ban; bản ghi hỏng không sập',
    () async {
      final dir = await Directory.systemTemp.createTemp('tinhque_dot2');
      final path = '${dir.path}/lichsu.db';
      // DB v1 gốc + 1 bản ghi tốt + 1 bản ghi JSON hỏng.
      final db1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
            CREATE TABLE lich_su (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              phan_loai TEXT NOT NULL, ngay_gio TEXT NOT NULL,
              input_json TEXT NOT NULL, ket_qua_json TEXT NOT NULL,
              ghi_chu TEXT)''');
          },
        ),
      );
      await db1.insert('lich_su', {
        'phan_loai': 'kinhdich',
        'ngay_gio': '2025-01-28T10:00:00.000',
        'input_json': '{"cheDo":"maiHoa"}',
        'ket_qua_json': '{"kingWenGoc":33}',
      });
      await db1.insert('lich_su', {
        'phan_loai': 'kinhdich',
        'ngay_gio': '2025-01-29T10:00:00.000',
        'input_json': '{hong',
        'ket_qua_json': 'khong-phai-json',
      });
      await db1.close();

      final repo = await HistoryRepository.openWithFactory(
        path: path,
        factory: databaseFactoryFfi,
      );
      final all = await repo.getAll();
      expect(all.length, 2);
      expect(all.where((e) => e.hong).length, 1);
      expect(all.firstWhere((e) => !e.hong).phienBan, 1);
      expect(all.firstWhere((e) => !e.hong).ketQuaJson['kingWenGoc'], 33);
      await repo.close();
      await dir.delete(recursive: true);
    },
  );

  test('xóa đúng phạm vi: chỉ xóa mục được chọn', () async {
    final repo = await HistoryRepository.openInMemory(
      factory: databaseFactoryFfi,
    );
    for (final loai in ['kinhdich', 'tuvi']) {
      await repo.add(
        phanLoai: loai,
        ngayGio: DateTime(2025, 1, 28),
        inputJson: const {},
        ketQuaJson: const {},
      );
    }
    await repo.deleteAll(phanLoai: 'kinhdich');
    final conLai = await repo.getAll();
    expect(conLai.length, 1);
    expect(conLai.first.phanLoai, 'tuvi');
    await repo.close();
  });

  testWidgets('lời hào xếp 6→1, vạch khớp quẻ Khuê, hào động đúng', (
    tester,
  ) async {
    const khue = Que(
      kingWen: 38,
      ten: 'Hỏa Trạch Khuê',
      tenHan: '睽',
      binary: '110101',
      quaiThuong: 3,
      quaiHa: 2,
      giaiThuong: '',
      giaiImage: '',
    );
    // binary bottom→top 110101: hào 1..6 = dương dương âm dương âm dương.
    expect(khue.binary, '110101');
    final ngtt = NgttQue(
      kingWen: 38,
      ten: 'Khuê',
      thoanTu: '',
      hao: [
        for (var n = 1; n <= 6; n++)
          NgttHao(n: n, ten: 'Hào $n', dichNghia: 'Lời hào $n'),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: NgttTabLoiHao(ngtt: ngtt, que: khue, haoDong: 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nhan = tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((t) => t.data)
        .whereType<String>()
        .where((t) => RegExp(r'^Hào [1-6]( · động)?$').hasMatch(t))
        .toList();
    expect(nhan, ['Hào 6', 'Hào 5', 'Hào 4', 'Hào 3', 'Hào 2 · động', 'Hào 1']);

    final glyphs = tester
        .widgetList<HaoGlyph>(find.byType(HaoGlyph, skipOffstage: false))
        .toList();
    expect(glyphs.map((g) => g.yang).toList(), [
      true,
      false,
      true,
      false,
      true,
      true,
    ]);
    expect(glyphs.map((g) => g.dong).toList(), [
      false,
      false,
      false,
      false,
      true,
      false,
    ]);
  });
}
