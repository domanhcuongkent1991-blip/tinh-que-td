import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kinhdich/kinhdich_controller.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';

import '../helpers/history_test_helper.dart';

/// Ghim hành vi "tự lưu khi gieo" (phản biện 3b) ở tầng controller:
/// gieo xong phải có bản ghi trong DB, và bản ghi phải rehydrate được
/// về đúng `KetQuaGieo`.
///
/// Dùng `test()` (không phải `testWidgets`) vì SQLite là I/O thật — widget test
/// chạy trong `FakeAsync` nên future của DB không bao giờ hoàn tất.
void main() {
  // Cần binding để `rootBundle` nạp được asset 64 quẻ.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('gieo theo 2 số → tự lưu 1 bản ghi vào lịch sử', () async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [lichSuOverride(db)]);
    addTearDown(container.dispose);

    final ketQua =
        await container.read(kinhdichControllerProvider.notifier).gieoSo(17, 8);

    final all = await db.getAll(phanLoai: 'kinhdich');
    expect(all.length, 1);
    expect(all.first.inputJson['so1'], 17);
    expect(all.first.inputJson['so2'], 8);
    expect(all.first.inputJson['cheDo'], 'soNgauNhien');
    expect(all.first.ketQuaJson['kingWenGoc'], ketQua.queGoc.kingWen);
    expect(all.first.ketQuaJson['kingWenBien'], ketQua.queBien.kingWen);
    expect(all.first.ketQuaJson['haoDong'], ketQua.haoDong);
    expect(all.first.ketQuaJson['luanGiaiAI'], isNull);
  });

  test('gieo Mai Hoa theo giờ → tự lưu 1 bản ghi, chế độ "maiHoa"', () async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [lichSuOverride(db)]);
    addTearDown(container.dispose);

    await container
        .read(kinhdichControllerProvider.notifier)
        .gieoMaiHoa(at: DateTime(2025, 1, 28, 23, 30));

    final all = await db.getAll(phanLoai: 'kinhdich');
    expect(all.length, 1);
    expect(all.first.inputJson['cheDo'], 'maiHoa');
    expect(all.first.ketQuaJson['kingWenGoc'], isA<int>());
  });

  test('2 lần gieo → 2 bản ghi, mới nhất trước', () async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [lichSuOverride(db)]);
    addTearDown(container.dispose);

    final controller = container.read(kinhdichControllerProvider.notifier);
    await controller.gieoSo(17, 8);
    await controller.gieoSo(3, 5);

    final all = await db.getAll(phanLoai: 'kinhdich');
    expect(all.length, 2);
    expect(all.first.inputJson['so1'], 3); // lần gieo sau
    expect(all.last.inputJson['so1'], 17);
  });

  test('bản ghi lịch sử rehydrate được về KetQuaGieo', () async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [lichSuOverride(db)]);
    addTearDown(container.dispose);

    final ketQua =
        await container.read(kinhdichControllerProvider.notifier).gieoSo(17, 8);
    final all64 = await container.read(queAllProvider.future);

    final e = (await db.getAll()).first;
    final rehydrate = KetQuaGieo.fromJson(e.ketQuaJson, all64);

    expect(rehydrate.queGoc.kingWen, ketQua.queGoc.kingWen);
    expect(rehydrate.queBien.kingWen, ketQua.queBien.kingWen);
    expect(rehydrate.haoDong, ketQua.haoDong);
    expect(rehydrate.cheDo, ketQua.cheDo);
    expect(rehydrate.luanGiaiAI, isNull);
  });

  test('ghiChu và luanGiaiAI lưu được qua updateKetQuaJson', () async {
    final db = await moLichSuInMemory();
    addTearDown(db.close);

    final container = ProviderContainer(overrides: [lichSuOverride(db)]);
    addTearDown(container.dispose);

    await container.read(kinhdichControllerProvider.notifier).gieoSo(17, 8);
    final e = (await db.getAll()).first;

    final ketQua = Map<String, dynamic>.from(e.ketQuaJson)
      ..['luanGiaiAI'] = 'Kết luận từ AI';
    await db.updateKetQuaJson(e.id, ketQua);

    final after = (await db.getAll()).first;
    expect(after.ketQuaJson['luanGiaiAI'], 'Kết luận từ AI');
  });
}
