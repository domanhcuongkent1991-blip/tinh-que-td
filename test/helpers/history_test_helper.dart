import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/disclaimer/first_launch_gate.dart';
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
  // Controller đọc setting khi gieo → cần mock shared_preferences.
  //
  // Mặc định coi như ĐÃ đồng ý miễn trừ trách nhiệm lần đầu → gate mở, app
  // hiện bình thường. Test riêng về gate dùng
  // `SharedPreferences.setMockInitialValues({})` (không có cờ) để mô phỏng
  // lần mở đầu tiên.
  SharedPreferences.setMockInitialValues({
    kDaDongYMienTruTrachNhiem: true,
  });
  // Xoá cache asset của `rootBundle` (CachingAssetBundle) — BẮT BUỘC cho
  // test-isolation.
  //
  // Lý do: `rootBundle.loadString(key)` cache Future<String> trong
  // `CachingAssetBundle._stringCache` SUỐT VÌNH ỨNG DỤNG. Future đó được
  // tạo trong zone của test đầu tiên; khi test đó kết thúc, zone bị hủy và
  // Future không bao giờ hoàn tất nữa. Test thứ 2 gọi `loadString` cùng key
  // → `putIfAbsent` trả về Future orphan đó → await treo vô hạn.
  //
  // Bằng chứng: test/core/diag4_test.dart (loadString lần 1 OK, lần 2 treo),
  // diag5 (cache=false lần 2 OK), diag6 (identical(f1,f2)=true → trả Future cũ).
  rootBundle.clear();
  return HistoryRepository.openInMemory(factory: databaseFactoryFfiNoIsolate);
}

/// Override provider lịch sử trỏ về DB in-memory.
///
/// Kiểu trả về để suy luận (Riverpod 3 không export `Override` ra public API).
// ignore: strict_top_level_inference
lichSuOverride(HistoryRepository repo) =>
    historyRepositoryProvider.overrideWith((ref) async => repo);
