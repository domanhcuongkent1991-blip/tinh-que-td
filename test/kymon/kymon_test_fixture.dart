import 'dart:convert';
import 'dart:io';

import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';

/// Bàn B7 (fixture) + dữ liệu hiển thị tạm kèm theo.
///
/// Dữ liệu bàn lấy từ `test/fixtures/kymon/ban_b7.json` (đọc từ ảnh mẫu
/// B7, ky-mon-don-giap.md §1.1) qua `KyMonBan.fromJson` của làn A.
/// `cachCuc`/`goiYHuong` là dữ liệu hiển thị tạm cho làn B — xem ghi chú
/// trong file fixture; khi làn dữ liệu/gợi ý thật giao thì test dùng dữ
/// liệu thật thay cho các danh sách này.
class BanB7Mau {
  const BanB7Mau({
    required this.ban,
    required this.cachCuc,
    required this.goiYHuong,
    required this.goiYGio,
  });

  final KyMonBan ban;
  final List<KyMonCachCucHienThi> cachCuc;
  final List<KyMonGoiYHienThi> goiYHuong;
  final List<KyMonGoiYHienThi> goiYGio;
}

BanB7Mau taiBanB7() {
  final json = jsonDecode(
    File('test/fixtures/kymon/ban_b7.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final ban = KyMonBan.fromJson(json);
  if (ban == null) {
    throw StateError('Fixture B7 không parse được bằng KyMonBan.fromJson');
  }
  List<KyMonCachCucHienThi> cachCuc = [
    for (final e in (json['cachCuc'] as List<dynamic>? ?? const []))
      KyMonCachCucHienThi.fromJson(e as Map<String, dynamic>),
  ];
  List<KyMonGoiYHienThi> goiYHuong = [
    for (final e in (json['goiYHuong'] as List<dynamic>? ?? const []))
      KyMonGoiYHienThi.fromJson(e as Map<String, dynamic>),
  ];
  List<KyMonGoiYHienThi> goiYGio = [
    for (final e in (json['goiYGio'] as List<dynamic>? ?? const []))
      KyMonGoiYHienThi.fromJson(e as Map<String, dynamic>),
  ];
  return BanB7Mau(
    ban: ban,
    cachCuc: cachCuc,
    goiYHuong: goiYHuong,
    goiYGio: goiYGio,
  );
}
