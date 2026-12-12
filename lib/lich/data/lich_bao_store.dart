/// Lưu trữ sự kiện nhắc + cấu hình báo (SharedPreferences JSON) và
/// xuất/nhập JSON sao lưu. Dữ liệu lưu hỏng một mục thì bỏ qua mục đó,
/// giữ các mục tốt còn lại (cấu hình hỏng → mặc định, không xóa sự
/// kiện); nhập JSON sai/quá khổ → ném [FormatException] kèm lý do.
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/lich_bao_model.dart';

class LichBaoStore {
  LichBaoStore([this._prefsSan]);

  static const khoaSuKien = 'lich_bao_su_kien_v1';
  static const khoaCauHinh = 'lich_bao_cau_hinh_v1';

  final SharedPreferences? _prefsSan;

  Future<SharedPreferences> get _prefs async =>
      _prefsSan ?? await SharedPreferences.getInstance();

  Future<DuLieuBao> doc() async {
    final prefs = await _prefs;
    final suKien = <SuKienLich>[];
    try {
      final chuoiSuKien = prefs.getString(khoaSuKien);
      if (chuoiSuKien != null && chuoiSuKien.isNotEmpty) {
        final giai = jsonDecode(chuoiSuKien);
        if (giai is List) {
          final daThayId = <String>{};
          for (final muc in giai) {
            if (muc is! Map) continue;
            try {
              final sk = SuKienLich.fromJson(Map<String, dynamic>.from(muc));
              // Trùng mã trong dữ liệu lưu: giữ mục đầu, bỏ mục sau.
              if (daThayId.add(sk.id)) suKien.add(sk);
            } on FormatException {
              // Một mục hỏng chỉ mất mục đó, các mục tốt giữ nguyên.
              continue;
            }
          }
        }
      }
    } catch (_) {
      // Chuỗi lưu hỏng toàn bộ / sai kiểu: sự kiện rỗng, vẫn đọc cấu
      // hình ở dưới (hai phần độc lập, hỏng phần nào mất phần đó).
    }
    var cauHinh = const CauHinhBao();
    try {
      final chuoiCauHinh = prefs.getString(khoaCauHinh);
      if (chuoiCauHinh != null && chuoiCauHinh.isNotEmpty) {
        final giai = jsonDecode(chuoiCauHinh);
        if (giai is Map) {
          cauHinh = CauHinhBao.fromJson(Map<String, dynamic>.from(giai));
        }
      }
    } catch (_) {
      cauHinh = const CauHinhBao();
    }
    return DuLieuBao(suKien: suKien, cauHinh: cauHinh);
  }

  Future<void> ghi(DuLieuBao duLieu) async {
    final prefs = await _prefs;
    await prefs.setString(
      khoaSuKien,
      jsonEncode([for (final sk in duLieu.suKien) sk.toJson()]),
    );
    await prefs.setString(khoaCauHinh, jsonEncode(duLieu.cauHinh.toJson()));
  }

  /// JSON sao lưu để người dùng sao chép/lưu nơi khác.
  String xuatJson(DuLieuBao duLieu) =>
      const JsonEncoder.withIndent('  ').convert(duLieu.toJson());

  /// Đọc JSON sao lưu, kiểm tra đầy đủ. Ném [FormatException] với
  /// lý do tiếng Việt nếu không hợp lệ; không ghi đè dữ liệu cũ ở
  /// đây — nơi gọi quyết định thay thế sau khi đọc thành công.
  DuLieuBao nhapJson(String chuoi) {
    if (utf8.encode(chuoi).length > gioiHanDungLuongJson) {
      throw const FormatException(
        'Tệp sao lưu quá lớn (tối đa 512 KB). '
        'Hãy kiểm tra lại nội dung đã dán.',
      );
    }
    final Object? giai;
    try {
      giai = jsonDecode(chuoi.trim());
    } on FormatException {
      throw const FormatException(
        'Nội dung dán vào không phải tệp sao lưu hợp lệ. '
        'Hãy dán nguyên văn nội dung đã xuất từ Tinh Quẻ.',
      );
    }
    if (giai is! Map) {
      throw const FormatException(
        'Tệp sao lưu chưa đúng định dạng. '
        'Hãy dán nguyên văn nội dung đã xuất từ Tinh Quẻ.',
      );
    }
    final map = Map<String, dynamic>.from(giai);
    final phienBan = map['phienBan'];
    if (phienBan != null && phienBan != 1) {
      throw const FormatException(
        'Phiên bản tệp sao lưu chưa được hỗ trợ. '
        'Hãy xuất lại từ bản app mới nhất.',
      );
    }
    return DuLieuBao.fromJson(map);
  }
}

/// Mẫu sự kiện sẵn cho UI: chạm mẫu là mở form điền trước, người dùng
/// sửa ngày/tháng rồi lưu (mã thật cấp lúc lưu, mã mẫu chỉ là tạm).
List<SuKienLich> mauSuKienSan() => [
  SuKienLich(
    id: 'mau-gio-ong',
    ten: 'Giỗ ông',
    loai: LoaiSuKienLich.gioAm,
    ngay: 15,
    thang: 8,
  ),
  SuKienLich(
    id: 'mau-gio-ba',
    ten: 'Giỗ bà',
    loai: LoaiSuKienLich.gioAm,
    ngay: 15,
    thang: 8,
  ),
  SuKienLich(
    id: 'mau-gio-cha',
    ten: 'Giỗ cha',
    loai: LoaiSuKienLich.gioAm,
    ngay: 15,
    thang: 8,
  ),
  SuKienLich(
    id: 'mau-gio-me',
    ten: 'Giỗ mẹ',
    loai: LoaiSuKienLich.gioAm,
    ngay: 15,
    thang: 8,
  ),
  SuKienLich(
    id: 'mau-sinh-nhat',
    ten: 'Sinh nhật',
    loai: LoaiSuKienLich.hangNamDuong,
    ngay: 1,
    thang: 1,
  ),
  SuKienLich(
    id: 'mau-ngay-cuoi',
    ten: 'Ngày cưới',
    loai: LoaiSuKienLich.hangNamDuong,
    ngay: 1,
    thang: 1,
  ),
  SuKienLich(
    id: 'mau-tra-tien-nha',
    ten: 'Trả tiền nhà',
    loai: LoaiSuKienLich.hangThangDuong,
    ngay: 1,
  ),
  SuKienLich(
    id: 'mau-cung-than-tai',
    ten: 'Cúng Thần Tài',
    loai: LoaiSuKienLich.hangThangAm,
    ngay: 10,
  ),
];
