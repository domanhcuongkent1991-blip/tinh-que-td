/// Lưu ảnh vào thư viện ảnh của máy (MT-06, 15/12/2026).
///
/// Trước đây ảnh lá số ghi vào thư mục tài liệu riêng của app
/// (`getApplicationDocumentsDirectory()/la-so-tuvi`) nên không hiện
/// trong thư viện ảnh mặc định, người dùng không tìm thấy. Nay ảnh
/// đi qua MediaStore vào `Pictures/TinhQue`:
///
/// - Android 10+ (API 29+): MediaStore `RELATIVE_PATH` không cần
///   xin quyền nào (scoped storage).
/// - Android 7–9 (API 24–28, minSdk của app là 24): ghi file vào
///   thư mục Pictures công khai cần quyền `WRITE_EXTERNAL_STORAGE`
///   (khai `maxSdkVersion=28` trong manifest) + quét MediaScanner
///   để thư viện thấy ảnh. Người dùng từ chối quyền thì rơi về
///   thư mục tài liệu của app như cũ và báo rõ chưa vào thư viện.
///
/// Phần native nằm trong MainActivity.kt, kênh
/// `com.tinhque.tinhque/luu_anh`, method `luuAnhPng`. Không nạp
/// package ngoài.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Thư mục con trong Pictures nơi app lưu ảnh.
const String kThuMucAnhTinhQue = 'TinhQue';

/// API Android đầu tiên lưu MediaStore không cần quyền ghi.
const int kApiMediaStoreKhongQuyen = 29;

/// Logic thuần: API này có cần quyền ghi bộ nhớ ngoài không.
bool canQuyenGhiAnh(int apiSdk) => apiSdk < kApiMediaStoreKhongQuyen;

/// Đường dẫn hiển thị cho người dùng khi ảnh đã vào thư viện.
String duongDanThuVienAnh(String tenFile) =>
    'Pictures/$kThuMucAnhTinhQue/$tenFile';

/// Làm sạch tên file ảnh: chỉ giữ chữ/số/gạch, đuôi .png cố định.
String tenFileAnhAnToan(String tenGoc) {
  final sach = tenGoc
      .replaceAll(RegExp(r'\.png$', caseSensitive: false), '')
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return '${sach.isEmpty ? 'anh-tinh-que' : sach}.png';
}

/// Kết quả một lần lưu ảnh.
enum TrangThaiLuuAnh {
  /// Đã vào thư viện ảnh, thư mục Pictures/TinhQue.
  daVaoThuVien,

  /// Chưa vào thư viện (thiếu quyền/lỗi native), đã lưu dự phòng
  /// vào thư mục tài liệu của app.
  daLuuDuPhong,

  /// Không lưu được ở đâu cả.
  loi,
}

class KetQuaLuuAnh {
  const KetQuaLuuAnh(this.trangThai, this.thongBao);

  final TrangThaiLuuAnh trangThai;

  /// Câu tiếng Việt hiện cho người dùng, nói rõ ảnh nằm ở đâu.
  final String thongBao;
}

/// Hàm lưu dự phòng (thư mục tài liệu app), chèn được khi test.
/// Trả đường dẫn đã lưu, null nếu hỏng.
typedef LuuDuPhong = Future<String?> Function(Uint8List bytes, String tenFile);

Future<String?> _luuDuPhongMacDinh(Uint8List bytes, String tenFile) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final thuMuc = Directory('${dir.path}/la-so-tuvi');
    await thuMuc.create(recursive: true);
    final file = File('${thuMuc.path}/$tenFile');
    await file.writeAsBytes(bytes);
    return file.path;
  } catch (_) {
    return null;
  }
}

class LuuAnhThuVien {
  const LuuAnhThuVien([
    this._channel = const MethodChannel(tenKenh),
    this._luuDuPhong = _luuDuPhongMacDinh,
  ]);

  static const String tenKenh = 'com.tinhque.tinhque/luu_anh';

  final MethodChannel _channel;
  final LuuDuPhong _luuDuPhong;

  /// Lưu [bytes] PNG tên [tenFile] vào thư viện ảnh; native lỗi
  /// hoặc thiếu quyền thì lưu dự phòng và báo rõ.
  Future<KetQuaLuuAnh> luuAnhPng(Uint8List bytes, String tenFile) async {
    final ten = tenFileAnhAnToan(tenFile);
    try {
      final ketQua = await _channel.invokeMapMethod<String, Object?>(
        'luuAnhPng',
        {'bytes': bytes, 'tenFile': ten, 'thuMuc': kThuMucAnhTinhQue},
      );
      if (ketQua?['trangThai'] == 'da_luu') {
        return KetQuaLuuAnh(
          TrangThaiLuuAnh.daVaoThuVien,
          'Đã lưu ảnh vào thư viện ảnh của máy, '
          'thư mục ${duongDanThuVienAnh(ten)}.',
        );
      }
      // 'can_quyen' / 'loi' / kết quả lạ: rơi xuống dự phòng.
    } on MissingPluginException {
      // Nền tảng không có kênh native (test/desktop): dự phòng.
    } on PlatformException {
      // Native báo lỗi: dự phòng.
    }
    final duongDan = await _luuDuPhong(bytes, ten);
    if (duongDan != null) {
      return const KetQuaLuuAnh(
        TrangThaiLuuAnh.daLuuDuPhong,
        'Chưa lưu được vào thư viện ảnh của máy. '
        'Ảnh đã lưu tạm trong thư mục tài liệu của ứng dụng.',
      );
    }
    return const KetQuaLuuAnh(
      TrangThaiLuuAnh.loi,
      'Chưa lưu được ảnh vào máy.',
    );
  }
}
