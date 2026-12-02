import 'package:tinhque/kinhdich/data/ngtt_loader.dart';

/// Nạp trước toàn bộ nội dung Ngô Tất Tố (64 quẻ) — GỌI TRONG `setUpAll`.
///
/// Vì sao cần:
/// - `rootBundle.loadString` trong fake-async zone của `testWidgets` chỉ hoàn
///   tất ở lần load đầu tiên của file test; các lần sau treo vô hạn →
///   `FutureBuilder` không bao giờ xong → `pumpAndSettle` timeout.
/// - `setUpAll` chạy NGOÀI fake-async zone nên load thật, không treo.
/// - `NgttLoader` giữ cache tĩnh theo `kingWen` → lần gọi trong test chỉ đọc
///   cache, không chạm `rootBundle` nữa.
///
/// Nhờ vậy widget nào gọi `NgttLoader.load(...)` trong test đều hoàn tất tức thì.
Future<void> preloadNgtt() async {
  for (var kingWen = 1; kingWen <= 64; kingWen++) {
    await NgttLoader.load(kingWen);
  }
}
