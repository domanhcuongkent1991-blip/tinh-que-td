import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';

/// Đợt 1: ghi luận giải AI đúng historyId, không đoán theo quẻ.
void main() {
  sqfliteFfiInit();

  late HistoryRepository repo;

  setUp(() async {
    repo = await HistoryRepository.openInMemory(factory: databaseFactoryFfi);
  });

  tearDown(() async => repo.close());

  Future<int> themBanGhi(int kingWen, DateTime luc) => repo.add(
    phanLoai: 'kinhdich',
    ngayGio: luc,
    inputJson: {'cheDo': 'maiHoa'},
    ketQuaJson: {
      'kingWenGoc': kingWen,
      'kingWenBien': kingWen + 1,
      'luanGiaiAI': null,
    },
  );

  test(
    '2 bản ghi cùng quẻ: ghi vào bản cũ thì bản mới không bị đụng',
    () async {
      final idCu = await themBanGhi(38, DateTime(2026, 12, 9, 10));
      final idMoi = await themBanGhi(38, DateTime(2026, 12, 9, 11));

      await luuLuanGiaiAITheoId(
        repo,
        historyId: idCu,
        noiDung: 'AI của bản cũ',
        cauHoi: 'hỏi gì?',
      );

      final cu = await repo.getById(idCu);
      final moi = await repo.getById(idMoi);
      expect(cu!.ketQuaJson['luanGiaiAI'], 'AI của bản cũ');
      expect(cu.ketQuaJson['cauHoi'], 'hỏi gì?');
      expect(moi!.ketQuaJson['luanGiaiAI'], isNull);
    },
  );

  test('không có historyId → ném lỗi, không lưu im lặng', () async {
    await themBanGhi(38, DateTime(2026, 12, 9, 10));
    await expectLater(
      luuLuanGiaiAITheoId(repo, historyId: null, noiDung: 'x', cauHoi: ''),
      throwsStateError,
    );
  });

  test('historyId không tồn tại → ném lỗi', () async {
    await expectLater(
      luuLuanGiaiAITheoId(repo, historyId: 9999, noiDung: 'x', cauHoi: ''),
      throwsStateError,
    );
  });
}
