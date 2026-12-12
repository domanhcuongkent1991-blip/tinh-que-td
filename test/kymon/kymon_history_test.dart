import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';
import 'package:tinhque/kymon/pages/widgets/ky_mon_history_card.dart';

import '../helpers/history_test_helper.dart';
import 'kymon_ban_mau.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DB in-memory', () {
    test('lưu/mở lại phanLoai kymon, đủ dữ liệu mở bàn không tính lại',
        () async {
      final db = await moLichSuInMemory();
      addTearDown(db.close);
      final ban = banMau();
      final id = await db.add(
        phanLoai: 'kymon',
        ngayGio: ban.input.thoiDiem,
        inputJson: ban.input.toJson(),
        ketQuaJson: ban.toJson(),
      );
      final all = await db.getAll(phanLoai: 'kymon');
      expect(all, hasLength(1));
      expect(all.single.id, id);
      expect(all.single.phanLoai, 'kymon');
      // Mở lại: rehydrate từ JSON đã lưu, không gọi engine.
      final moLai = KyMonBan.fromJson(all.single.ketQuaJson);
      expect(moLai, isNotNull);
      expect(moLai!.cuc, 5);
      expect(moLai.tiet, TietKhi.tieuTuyet);
      expect(moLai.cungTheoSo(2)!.than, BatThan.trucPhu);
      expect(moLai.input.nhomViec, 'Công việc');
      // Lọc đúng loại: bản ghi kinhdich không lọt vào danh sách kymon.
      await db.add(
        phanLoai: 'kinhdich',
        ngayGio: DateTime(2026, 12, 5),
        inputJson: const {'cheDo': 'maiHoa'},
        ketQuaJson: const {'cuc': 1},
      );
      expect((await db.getAll(phanLoai: 'kymon')).length, 1);
      expect((await db.getAll()).length, 2);
    });

    test('bản ghi hỏng không sập danh sách', () async {
      sqfliteFfiInit();
      final tmp = await Directory.systemTemp.createTemp('kymon-history-');
      addTearDown(() => tmp.delete(recursive: true));
      final path = '${tmp.path}/tinhque.db';
      final repo = await HistoryRepository.openWithFactory(
        path: path,
        factory: databaseFactoryFfiNoIsolate,
      );
      addTearDown(repo.close);
      await repo.add(
        phanLoai: 'kymon',
        ngayGio: DateTime(2026, 12, 5, 18, 18),
        inputJson: banMau().input.toJson(),
        ketQuaJson: banMau().toJson(),
      );
      // Chèn trực tiếp 1 bản ghi hỏng (JSON vỡ) bằng kết nối thứ hai.
      // singleInstance: false để close() không đóng luôn DB của repo
      // (mở cùng path mặc định trả về cùng một instance).
      final db2 = await databaseFactoryFfiNoIsolate.openDatabase(
        path,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      await db2.rawInsert(
        'INSERT INTO lich_su '
        '(phan_loai, ngay_gio, input_json, ket_qua_json, ghi_chu, phien_ban) '
        'VALUES (?, ?, ?, ?, NULL, 2)',
        [
          'kymon',
          '2026-12-06T09:00:00.000',
          '{json vo',
          '{"cuc":',
        ],
      );
      await db2.close();

      final all = await repo.getAll(phanLoai: 'kymon');
      expect(all.length, 2);
      final hong = all.where((e) => e.hong).toList();
      expect(hong.length, 1);
      expect(hong.single.loiDoc, isNotNull);
      // Bản ghi tốt vẫn đọc được bình thường.
      final tot = all.where((e) => !e.hong).toList();
      expect(tot.length, 1);
      expect(KyMonBan.fromJson(tot.single.ketQuaJson)!.cuc, 5);
    });
  });

  group('KyMonHistoryCard', () {
    HistoryEntry entryTot() => HistoryEntry(
      id: 1,
      phanLoai: 'kymon',
      ngayGio: DateTime(2026, 12, 5, 18, 18),
      inputJson: banMau().input.toJson(),
      ketQuaJson: banMau().toJson(),
    );

    /// Card là ConsumerWidget nên phải bọc ProviderScope.
    Widget boc(Widget child) =>
        ProviderScope(child: MaterialApp(home: Scaffold(body: child)));

    testWidgets('hiện tiêu đề + tiết + cục, bấm gọi onTap',
        (tester) async {
      var daBam = false;
      await tester.pumpWidget(
        boc(
          KyMonHistoryCard(
            entry: entryTot(),
            onTap: () => daBam = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bàn Kỳ Môn — Công việc'), findsOneWidget);
      expect(find.textContaining('Tiểu Tuyết'), findsOneWidget);
      expect(find.textContaining('Âm độn 5 cục'), findsOneWidget);
      await tester.tap(find.text('Bàn Kỳ Môn — Công việc'));
      expect(daBam, isTrue);
    });

    testWidgets('bấm mặc định mở lại bàn đã lưu, không tính lại',
        (tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                Scaffold(body: KyMonHistoryCard(entry: entryTot())),
          ),
          GoRoute(
            path: '/kymon/ban',
            builder: (_, state) => BanPage(
              ban: state.extra is KyMonBan ? state.extra as KyMonBan : null,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bàn Kỳ Môn — Công việc'));
      await tester.pumpAndSettle();

      // Mở đúng bàn đã lưu (Âm độn 5 cục, Tiểu Tuyết), không tính lại.
      expect(find.text('Bàn Kỳ Môn'), findsOneWidget);
      // Tiết khí hiện 2 nơi sau làn B: khối thông tin bàn + dải phiếu
      // đầu bàn (cùng mẫu ban_page_test đã ghi findsWidgets).
      expect(find.textContaining('Tiểu Tuyết'), findsNWidgets(2));
      expect(find.text('Âm độn 5 cục · Thượng Nguyên'), findsOneWidget);
    });

    testWidgets('bản ghi hỏng hiện thẻ lỗi, không crash', (tester) async {
      // Bản ghi JSON rỗng → fromJson trả null → thẻ lỗi.
      final entry = HistoryEntry(
        id: 2,
        phanLoai: 'kymon',
        ngayGio: DateTime(2026, 12, 6, 9, 0),
        inputJson: const {},
        ketQuaJson: const {},
      );
      await tester.pumpWidget(boc(KyMonHistoryCard(entry: entry)));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('không đọc được (lạ dữ liệu bàn Kỳ Môn)'),
        findsOneWidget,
      );
    });

    testWidgets('chưa chọn nhóm việc thì ghi rõ', (tester) async {
      final ban = banMau(
        input: KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18)),
      );
      final entry = HistoryEntry(
        id: 3,
        phanLoai: 'kymon',
        ngayGio: DateTime(2026, 12, 5, 18, 18),
        inputJson: ban.input.toJson(),
        ketQuaJson: ban.toJson(),
      );
      await tester.pumpWidget(boc(KyMonHistoryCard(entry: entry)));
      await tester.pumpAndSettle();
      expect(find.text('Bàn Kỳ Môn — Chưa chọn việc'), findsOneWidget);
    });
  });
}
