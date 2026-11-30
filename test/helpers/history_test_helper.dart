import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/history/history_repository.dart';

/// Trợ giúp test — mở lịch sử in-memory (sqflite_common_ffi) để widget test
/// không chạm DB thật (và không cần plugin sqflite trong test env).
///
/// Dùng `databaseFactoryFfiNoIsolate` vì `databaseFactoryFfi` chạy DB ở
/// isolate riêng — isolate đó cần timer thật, mà widget test chạy trong
/// `FakeAsync` nên treo.
///
/// Dùng:
/// ```dart
/// final db = await moLichSuInMemory();
/// await tester.pumpWidget(ProviderScope(
///   overrides: [lichSuOverride(db)],
///   child: const App(),
/// ));
/// ```
Future<HistoryRepository> moLichSuInMemory() async {
  sqfliteFfiInit();
  return HistoryRepository.openInMemory(factory: databaseFactoryFfiNoIsolate);
}

/// Override provider lịch sử trỏ về DB in-memory.
///
/// Kiểu trả về để suy luận (Riverpod 3 không export `Override` ra public API).
// ignore: strict_top_level_inference
lichSuOverride(HistoryRepository repo) =>
    historyRepositoryProvider.overrideWith((ref) async => repo);
