import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tinhque/core/history/history_repository.dart';

/// Task 9 — repository lịch sử (SQLite). Test dùng ffi in-memory.
void main() {
  sqfliteFfiInit();

  late HistoryRepository repo;

  setUp(() async {
    repo = await HistoryRepository.openInMemory(factory: databaseFactoryFfi);
  });

  tearDown(() async {
    await repo.close();
  });

  Map<String, dynamic> inputJson(int so) => {'cheDo': 'soNgauNhien', 'so1': so};

  Map<String, dynamic> ketQuaJson(int kingWen) => {
        'cheDo': 'soNgauNhien',
        'haoDong': 3,
        'thoiDiem': '2026-11-30T10:00:00.000',
        'kingWenGoc': kingWen,
        'kingWenBien': kingWen + 1,
        'luanGiaiAI': null,
      };

  test('add 2 bản ghi phân loại khác nhau → getAll length 2', () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
    );
    await repo.add(
      phanLoai: 'tarot',
      ngayGio: DateTime(2026, 11, 29, 21),
      inputJson: {'cheDo': 'tarot'},
      ketQuaJson: {'cheDo': 'tarot'},
    );

    final all = await repo.getAll();
    expect(all.length, 2);
  });

  test("getAll('kinhdich') lọc đúng phân loại", () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
    );
    await repo.add(
      phanLoai: 'tarot',
      ngayGio: DateTime(2026, 11, 29, 21),
      inputJson: {'cheDo': 'tarot'},
      ketQuaJson: {'cheDo': 'tarot'},
    );

    expect((await repo.getAll(phanLoai: 'kinhdich')).length, 1);
    expect((await repo.getAll(phanLoai: 'tarot')).length, 1);
  });

  test('getAll(limit: 1) giới hạn số bản ghi', () async {
    for (var i = 0; i < 3; i++) {
      await repo.add(
        phanLoai: 'kinhdich',
        ngayGio: DateTime(2026, 11, 30, 10, i),
        inputJson: inputJson(i),
        ketQuaJson: ketQuaJson(12),
      );
    }
    expect((await repo.getAll(limit: 1)).length, 1);
  });

  test('updateKetQuaJson ghi output AI → getAll thấy luanGiaiAI', () async {
    final id = await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
    );

    final ketQua = ketQuaJson(12)..['luanGiaiAI'] = 'Kết luận từ AI';
    await repo.updateKetQuaJson(id, ketQua);

    final all = await repo.getAll();
    expect(all.length, 1);
    expect(all.first.ketQuaJson['luanGiaiAI'], 'Kết luận từ AI');
  });

  test('deleteAll → 0 bản ghi', () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
    );
    await repo.deleteAll();
    expect((await repo.getAll()).length, 0);
  });

  test('roundtrip JSON không mất trường', () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10, 30),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
      ghiChu: 'ghi chú của tôi',
    );

    final e = (await repo.getAll()).first;
    expect(e.id, isNot(0));
    expect(e.phanLoai, 'kinhdich');
    expect(e.ngayGio, DateTime(2026, 11, 30, 10, 30));
    expect(e.inputJson['so1'], 17);
    expect(e.ketQuaJson['kingWenGoc'], 12);
    expect(e.ketQuaJson['luanGiaiAI'], isNull);
    expect(e.ghiChu, 'ghi chú của tôi');
  });

  test('getAll sắp xếp mới nhất trước', () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 28, 10),
      inputJson: inputJson(1),
      ketQuaJson: ketQuaJson(1),
    );
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(2),
      ketQuaJson: ketQuaJson(2),
    );

    final all = await repo.getAll();
    expect(all.first.inputJson['so1'], 2);
  });

  test('dữ liệu JSON lưu dạng chuỗi hợp lệ (đọc lại bằng jsonDecode)', () async {
    await repo.add(
      phanLoai: 'kinhdich',
      ngayGio: DateTime(2026, 11, 30, 10),
      inputJson: inputJson(17),
      ketQuaJson: ketQuaJson(12),
    );

    final raw = (await repo.getAll()).first;
    expect(() => jsonDecode(jsonEncode(raw.ketQuaJson)), returnsNormally);
  });
}
