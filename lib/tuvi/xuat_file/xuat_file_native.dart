/// Tầng native xuất file bài luận (thiết kế 16/12/2026 mục
/// 3/12 B3): lưu qua SAF `ACTION_CREATE_DOCUMENT` người dùng
/// tự chọn nơi/tên (không quyền mới, file còn sau gỡ app),
/// chia sẻ text qua share sheet `ACTION_SEND` trần cứng
/// [kTranChiaSeTextByte], nháp bền tạm app-private
/// `cacheDir/export_draft/` (quét mồ côi khi mở app/hộp,
/// không hẹn giờ TTL riêng).
///
/// Kênh native tự viết trong MainActivity.kt
/// (`com.tinhque.tinhque/xuat_file`), không nạp package
/// ngoài như tiền lệ MT-06. Ghi SAF mode `wt`, đọc lại kích
/// thước + `DISPLAY_NAME` thật mới báo thành công; nhánh
/// không đọc được báo "chưa xác minh", không báo thành công
/// chắc. Hủy hộp chọn = không lưu gì, báo trung tính.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'xuat_bai_luan.dart';

/// Kết cục một lượt lưu SAF.
enum TrangThaiLuuSaf {
  /// Đã ghi và đọc lại kích thước khớp + tên thật.
  daLuu,

  /// Người dùng hủy hộp chọn nơi lưu — không lưu gì.
  huy,

  /// Đã ghi nhưng không đọc lại được kích thước/tên để xác
  /// minh — không báo thành công chắc.
  chuaXacMinh,

  /// Lỗi ghi/hộp chọn vắng — chưa lưu.
  loi,
}

class KetQuaLuuSaf {
  const KetQuaLuuSaf(this.trangThai, this.thongBao, {this.tenThat});

  final TrangThaiLuuSaf trangThai;

  /// Câu tiếng Việt hiện cho người dùng.
  final String thongBao;

  /// `DISPLAY_NAME` thật hệ thống trả (có thể khác tên đề
  /// xuất khi trùng tên), null khi không đọc được.
  final String? tenThat;
}

/// Nháp bền tạm của snapshot đang xuất: chỉ chứa đúng byte
/// snapshot, thư mục app-private `cacheDir/export_draft/`
/// (trong phạm vi `allowBackup=false`), tên ngẫu nhiên,
/// Nháp chỉ sống trong một lượt xuất: xóa khi ghi
/// xong/hủy/lỗi/đóng hộp; quét mồ côi khi mở hộp xuất và khi
/// mở app (không hẹn giờ TTL riêng). Ca giết tiến trình lúc
/// picker mở là hủy an toàn: file cờ lượt dở còn sót → lần
/// mở hộp xuất kế tiếp quét nháp + thông báo xuất lại, không
/// báo lưu thành công cho lượt đó.
abstract final class NhapXuatFile {
  static const String tenThuMuc = 'export_draft';

  /// File cờ lượt xuất đang dở trong thư mục nháp (ghi flush
  /// đồng bộ, bền hơn SharedPreferences apply bất đồng bộ khi
  /// tiến trình bị giết ngay sau khi picker mở).
  static const String tenFileCoLuotDo = 'luot-dang-do.flag';

  /// Số lượt xuất đang chạy trong tiến trình này (đếm tham
  /// chiếu): quét mồ côi không xóa nháp/cờ của lượt hiện tại,
  /// lượt đồng thời kết thúc không phá khóa/cờ của lượt khác.
  static int _soLuotDangChay = 0;

  static Future<Directory> _thuMuc() async {
    final cache = await getApplicationCacheDirectory();
    final dir = Directory('${cache.path}/$tenThuMuc');
    await dir.create(recursive: true);
    return dir;
  }

  /// Ghi nháp đúng byte snapshot, trả file nháp (null nếu
  /// hỏng — lượt xuất vẫn tiếp tục bằng byte trong bộ nhớ,
  /// nháp chỉ là lớp bền tạm chống giết tiến trình).
  static Future<File?> ghi(SnapshotXuat snapshot) async {
    _soLuotDangChay++;
    try {
      final dir = await _thuMuc();
      final file = File(
        '${dir.path}/nhap-${maNgauNhienXuat()}${maNgauNhienXuat()}.bin',
      );
      await file.writeAsBytes(snapshot.bytes, flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  static Future<void> xoa(File? file) async {
    try {
      if (file != null && await file.exists()) await file.delete();
    } catch (_) {
      // Xóa nháp hỏng không chặn lượt xuất; quét mồ côi sau.
    }
  }

  /// Quét xóa nháp mồ côi không thuộc lượt đang chạy trong
  /// phiên này. Trả số file đã xóa.
  static Future<int> quetMoCoi() async {
    // Lượt xuất trong phiên này đang chạy: không quét, tránh
    // xóa nháp/cờ của chính lượt đó.
    if (_soLuotDangChay > 0) return 0;
    var daXoa = 0;
    try {
      final dir = await _thuMuc();
      await for (final e in dir.list()) {
        // Lượt xuất có thể bắt đầu trong lúc quét đang chờ
        // list(): kiểm lại trước mỗi lần xóa.
        if (_soLuotDangChay > 0) break;
        if (e is! File) continue;
        if (e.path.endsWith(tenFileCoLuotDo)) continue;
        try {
          await e.delete();
          daXoa++;
        } catch (_) {
          // Một file xóa lỗi không abort cả lượt quét.
        }
      }
    } catch (_) {
      // Quét hỏng không chặn mở hộp/mở app.
    }
    return daXoa;
  }

  static Future<void> datCoLuotDo(bool dangDo) async {
    try {
      final dir = await _thuMuc();
      final file = File('${dir.path}/$tenFileCoLuotDo');
      if (dangDo) {
        await file.writeAsString('1', flush: true);
      } else {
        if (_soLuotDangChay > 0) _soLuotDangChay--;
        // Chỉ lượt cuối cùng mới xóa cờ file.
        if (_soLuotDangChay == 0 && await file.exists()) {
          await file.delete();
        }
      }
    } catch (_) {
      if (!dangDo && _soLuotDangChay > 0) _soLuotDangChay--;
    }
  }

  /// Kiểm lượt xuất dở từ tiến trình trước (giết tiến trình
  /// lúc picker mở): còn cờ thì xóa cờ + quét nháp, trả true
  /// để UI thông báo lượt trước đã bị hủy, cần xuất lại.
  static Future<bool> kiemLuotDoTuTruoc() async {
    if (_soLuotDangChay > 0) return false;
    try {
      final dir = await _thuMuc();
      final file = File('${dir.path}/$tenFileCoLuotDo');
      if (!await file.exists()) return false;
      // Lượt mới có thể bắt đầu chen giữa các await: không
      // xóa cờ của chính lượt đó.
      if (_soLuotDangChay > 0) return false;
      await file.delete();
      await quetMoCoi();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Dịch vụ lưu/chia sẻ qua kênh native; tiêm kênh khi test.
class XuatFileNative {
  const XuatFileNative([this._channel = const MethodChannel(tenKenh)]);

  static const String tenKenh = 'com.tinhque.tinhque/xuat_file';

  final MethodChannel _channel;

  /// Mở hộp SAF chọn nơi lưu rồi ghi đúng byte snapshot.
  /// Kiểm mã băm khớp trước khi ghi (snapshot bị sửa trong
  /// bộ nhớ thì không ghi).
  Future<KetQuaLuuSaf> luuSaf(SnapshotXuat snapshot) async {
    if (!snapshot.maBamKhop) {
      return const KetQuaLuuSaf(
        TrangThaiLuuSaf.loi,
        'Nội dung xuất đã thay đổi so với bản xem trước. '
        'Hãy xem trước lại rồi lưu.',
      );
    }
    final nhap = await NhapXuatFile.ghi(snapshot);
    await NhapXuatFile.datCoLuotDo(true);
    try {
      final kq = await _channel.invokeMapMethod<String, Object?>('luuSaf', {
        'bytes': snapshot.bytes,
        'tenFile': snapshot.tenFile,
        'mime': snapshot.dinhDang.mime,
      });
      final trangThai = kq?['trangThai'] as String?;
      final tenThat = kq?['tenThat'] as String?;
      final kichThuoc = (kq?['kichThuoc'] as num?)?.toInt();
      switch (trangThai) {
        case 'da_luu':
          if (kichThuoc == snapshot.dungLuongByte &&
              tenThat != null &&
              tenThat.isNotEmpty) {
            return KetQuaLuuSaf(
              TrangThaiLuuSaf.daLuu,
              'Đã lưu file $tenThat (${snapshot.dungLuongByte} '
              'byte) vào nơi bạn đã chọn.',
              tenThat: tenThat,
            );
          }
          return KetQuaLuuSaf(
            TrangThaiLuuSaf.chuaXacMinh,
            'Đã ghi file nhưng ứng dụng chưa xác minh được kích '
            'thước/tên file thật. Hãy kiểm tra lại file ở nơi '
            'bạn đã chọn.',
            tenThat: tenThat,
          );
        case 'huy':
          return const KetQuaLuuSaf(
            TrangThaiLuuSaf.huy,
            'Đã hủy chọn nơi lưu — chưa lưu file nào.',
          );
        default:
          // fileDoDaXoa == false: ghi dở + xóa file cụt thất
          // bại, file chứa nội dung luận còn ở nơi đã chọn.
          // (Mở stream hỏng native trả true = không có file
          // dở phải cảnh báo, file cũ không bị xóa.)
          final fileDoDaXoa = kq?['fileDoDaXoa'] as bool?;
          return KetQuaLuuSaf(
            TrangThaiLuuSaf.loi,
            fileDoDaXoa == false
                ? 'Chưa lưu được file và ứng dụng không xóa '
                      'được file dở ở nơi bạn đã chọn — hãy '
                      'kiểm tra nơi đó và xóa tay file dở nếu có.'
                : 'Chưa lưu được file. Hãy thử chọn nơi lưu khác.',
          );
      }
    } on MissingPluginException {
      return const KetQuaLuuSaf(
        TrangThaiLuuSaf.loi,
        'Nền tảng này chưa hỗ trợ lưu file qua hộp chọn của '
        'hệ thống.',
      );
    } on PlatformException {
      return const KetQuaLuuSaf(
        TrangThaiLuuSaf.loi,
        'Chưa lưu được file. Hãy thử chọn nơi lưu khác.',
      );
    } finally {
      await NhapXuatFile.datCoLuotDo(false);
      await NhapXuatFile.xoa(nhap);
    }
  }

  /// Chia sẻ text qua share sheet. Vượt trần cứng thì không
  /// gửi, trả câu hướng lưu file SAF (không cắt ngắn).
  /// Trả null khi đã mở share sheet (không khẳng định người
  /// nhận đã nhận), hoặc câu lỗi/cảnh báo để hiện.
  Future<String?> chiaSeText(SnapshotXuat snapshot) async {
    if (!snapshot.maBamKhop) {
      return 'Nội dung xuất đã thay đổi so với bản xem trước. '
          'Hãy xem trước lại rồi chia sẻ.';
    }
    if (!snapshot.chiaSeTextDuoc) {
      return 'Bài dài ${snapshot.byteChiaSeText} byte, vượt '
          'trần chia sẻ text $kTranChiaSeTextByte byte nên '
          'không gửi dạng text để tránh bị cắt ngắn. Hãy lưu '
          'file rồi gửi file đó.';
    }
    final nhap = await NhapXuatFile.ghi(snapshot);
    await NhapXuatFile.datCoLuotDo(true);
    try {
      final mo = await _channel.invokeMethod<bool>('chiaSeText', {
        'noiDung': snapshot.noiDung,
        'tieuDe': 'Chia sẻ bài luận Tinh Quẻ',
      });
      if (mo == true) return null;
      return 'Không mở được hộp chia sẻ của hệ thống.';
    } on MissingPluginException {
      return 'Nền tảng này chưa hỗ trợ chia sẻ text.';
    } on PlatformException {
      return 'Không mở được hộp chia sẻ của hệ thống.';
    } finally {
      await NhapXuatFile.datCoLuotDo(false);
      await NhapXuatFile.xoa(nhap);
    }
  }
}
