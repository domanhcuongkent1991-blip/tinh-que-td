import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'tuvi/xuat_file/xuat_file_native.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Quét nháp xuất file mồ côi của lượt trước (thiết kế xuất
  // file mục 12 B3): nháp app-private quá TTL/không thuộc
  // phiên này bị xóa; cờ lượt dở giữ lại để hộp xuất thông
  // báo lượt trước đã bị hủy do khởi động lại, cần xuất lại.
  unawaited(NhapXuatFile.quetMoCoi());
  runApp(const ProviderScope(child: App()));
}
