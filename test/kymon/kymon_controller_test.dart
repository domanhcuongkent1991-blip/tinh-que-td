import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/kymon/logic/kymon_controller.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

import '../helpers/history_test_helper.dart';
import 'kymon_ban_mau.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [
        lichSuOverride(db),
        // Hàm lập giả: trả bàn mẫu theo đúng input nhận được.
        kyMonLapBanProvider.overrideWithValue(
          (input) => banMau(input: input),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('lapBan → state có bàn, DB có 1 bản ghi phanLoai kymon', () async {
    final input = KyMonInput(
      thoiDiem: DateTime(2026, 12, 5, 18, 18, 9),
      nhomViec: 'Công việc',
      moTaViec: 'Có nên nhận việc mới không?',
    );
    final notifier = container.read(kyMonControllerProvider.notifier);
    final ban = await notifier.lapBan(input);
    expect(ban.cuc, 5);
    expect(container.read(kyMonControllerProvider).value, ban);
    expect(notifier.lastHistoryId, isNotNull);

    final db = await container.read(historyRepositoryProvider.future);
    final all = await db.getAll(phanLoai: 'kymon');
    expect(all, hasLength(1));
    expect(all.single.inputJson['nhomViec'], 'Công việc');
    expect(all.single.inputJson['moTaViec'], 'Có nên nhận việc mới không?');
    expect(all.single.ketQuaJson['cuc'], 5);
    expect(all.single.ketQuaJson['amDan'], isTrue);
  });

  test('bấm đúp lapBan chỉ lập + lưu 1 lần', () async {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18, 9));
    final notifier = container.read(kyMonControllerProvider.notifier);
    final f1 = notifier.lapBan(input);
    final f2 = notifier.lapBan(input);
    final results = await Future.wait([f1, f2]);
    expect(identical(results[0], results[1]), isTrue);
    final db = await container.read(historyRepositoryProvider.future);
    expect((await db.getAll(phanLoai: 'kymon')).length, 1);
  });

  test('xemLai → state + lastHistoryId, không ghi thêm bản ghi', () async {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18, 9));
    final notifier = container.read(kyMonControllerProvider.notifier);
    await notifier.lapBan(input);
    final idCu = notifier.lastHistoryId;
    final banKhac = banMau(
      input: KyMonInput(thoiDiem: DateTime(2026, 12, 6, 9, 0)),
    );
    notifier.xemLai(banKhac, historyId: 7);
    expect(container.read(kyMonControllerProvider).value, banKhac);
    expect(notifier.lastHistoryId, 7);
    final db = await container.read(historyRepositoryProvider.future);
    expect((await db.getAll(phanLoai: 'kymon')).length, 1);
    expect(idCu, isNotNull);
  });

  test('ghiLuanGiaiAI → ghi luanGiaiAI + cauHoi vào đúng bản ghi', () async {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18, 9));
    final notifier = container.read(kyMonControllerProvider.notifier);
    await notifier.lapBan(input);
    await notifier.ghiLuanGiaiAI(
      '{"tongQuan":"Bàn tốt.","cauHoi":"Nên tiến.","loiKhuyen":"Làm ngay."}',
      'Có nên nhận việc không?',
    );
    final db = await container.read(historyRepositoryProvider.future);
    final e = await db.getById(notifier.lastHistoryId!);
    expect(e, isNotNull);
    expect(e!.ketQuaJson['luanGiaiAI'], contains('Bàn tốt'));
    expect(e.ketQuaJson['cauHoi'], 'Có nên nhận việc không?');
    expect(e.ketQuaJson['cuc'], 5, reason: 'giữ nguyên bàn đã lưu');
  });

  test('ghiLuanGiaiAI khi chưa lập bàn → ném StateError', () async {
    final notifier = container.read(kyMonControllerProvider.notifier);
    await expectLater(
      notifier.ghiLuanGiaiAI('x', 'y'),
      throwsStateError,
    );
  });

  test('don() → state null, lastHistoryId null', () async {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18, 9));
    final notifier = container.read(kyMonControllerProvider.notifier);
    await notifier.lapBan(input);
    expect(container.read(kyMonControllerProvider).value, isNotNull);
    notifier.don();
    expect(container.read(kyMonControllerProvider).value, isNull);
    expect(notifier.lastHistoryId, isNull);
  });
}
