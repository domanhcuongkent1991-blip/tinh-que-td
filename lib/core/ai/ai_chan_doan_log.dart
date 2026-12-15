import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Nhật ký chẩn đoán AI (MT-03 lớp 1, thiết kế gộp chuyến sửa
/// 15/12/2026 mục 3.2). CHỈ metadata theo allowlist: thời điểm,
/// mã chẩn đoán, HTTP status, finish_reason, có/không refusal,
/// kiểu + độ dài content, usage token vào/ra, tên model, loại
/// endpoint + băm host 8 ký tự, số request của lượt.
///
/// Tuyệt đối KHÔNG lưu: khóa API, prompt, câu hỏi, dữ kiện lá
/// số/quẻ/bài/bàn, body thô, nguyên văn refusal, host thô.
/// Vòng đời: tối đa [toiDaBanGhi] bản ghi, tự xóa bản ghi quá
/// [soNgayGiu] ngày; AndroidManifest `allowBackup="false"` nên
/// không vào sao lưu Android; không có đường xuất/chia sẻ.
/// Chỉ ghi lượt LỖI/chẩn đoán (phản biện 2014 N4): lượt thành
/// công không ghi để không đẩy bản ghi lỗi ra khỏi trần 20.
class AiChanDoanBanGhi {
  const AiChanDoanBanGhi({
    required this.thoiDiem,
    required this.maChanDoan,
    required this.httpStatus,
    required this.finishReason,
    required this.coRefusal,
    required this.kieuContent,
    required this.doDaiContent,
    required this.tokenVao,
    required this.tokenRa,
    required this.tenModel,
    required this.loaiEndpoint,
    required this.bamHost,
    required this.soRequest,
  });

  final DateTime thoiDiem;

  /// Mã chẩn đoán (AI-EMPTY-LENGTH/AI-TRUNCATED/AI-REFUSAL/
  /// AI-BAD-SHAPE); null khi lỗi mạng/HTTP/timeout không thuộc
  /// bốn nhánh chẩn đoán. Lượt thành công không ghi nhật ký.
  final String? maChanDoan;
  final int? httpStatus;
  final String? finishReason;
  final bool coRefusal;

  /// 'chuoi' | 'danh-sach-manh' | 'rong' | 'khac'.
  final String kieuContent;
  final int doDaiContent;
  final int? tokenVao;
  final int? tokenRa;
  final String tenModel;

  /// 'mac-dinh' | 'tuy-chinh'. App không nhúng endpoint mặc
  /// định (BYOK) nên thực tế luôn 'tuy-chinh'; trường giữ đúng
  /// allowlist thiết kế nếu sau này có endpoint mặc định.
  final String loaiEndpoint;

  /// Băm host 8 ký tự hex, không lưu host thô.
  final String bamHost;
  final int soRequest;

  Map<String, dynamic> toJson() => {
    'thoiDiem': thoiDiem.toIso8601String(),
    'maChanDoan': maChanDoan,
    'httpStatus': httpStatus,
    'finishReason': finishReason,
    'coRefusal': coRefusal,
    'kieuContent': kieuContent,
    'doDaiContent': doDaiContent,
    'tokenVao': tokenVao,
    'tokenRa': tokenRa,
    'tenModel': tenModel,
    'loaiEndpoint': loaiEndpoint,
    'bamHost': bamHost,
    'soRequest': soRequest,
  };

  static AiChanDoanBanGhi? tryFromJson(Object? v) {
    if (v is! Map) return null;
    final thoiDiem = DateTime.tryParse('${v['thoiDiem']}');
    if (thoiDiem == null) return null;
    int? soNguyen(Object? x) => x is int ? x : null;
    String? chuoi(Object? x) => x is String && x.isNotEmpty ? x : null;
    return AiChanDoanBanGhi(
      thoiDiem: thoiDiem,
      maChanDoan: chuoi(v['maChanDoan']),
      httpStatus: soNguyen(v['httpStatus']),
      // Bản ghi cũ (trước N2) có thể chứa chuỗi tùy ý của
      // provider: chuẩn hóa lại khi đọc, không hiện nguyên văn.
      finishReason: chuanHoaFinishReason(chuoi(v['finishReason'])),
      coRefusal: v['coRefusal'] == true,
      kieuContent: chuoi(v['kieuContent']) ?? 'khac',
      doDaiContent: soNguyen(v['doDaiContent']) ?? 0,
      tokenVao: soNguyen(v['tokenVao']),
      tokenRa: soNguyen(v['tokenRa']),
      tenModel: chuoi(v['tenModel']) ?? '',
      loaiEndpoint: chuoi(v['loaiEndpoint']) ?? 'tuy-chinh',
      bamHost: chuoi(v['bamHost']) ?? '',
      soRequest: soNguyen(v['soRequest']) ?? 0,
    );
  }
}

/// Băm host 8 ký tự hex (FNV-1a 32-bit): đủ phân biệt nhà cung
/// cấp khi chụp ảnh khoanh vùng, không khôi phục được host thô
/// từ nhật ký. Không dùng cho mục đích bảo mật.
String bamHostAi(String host) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(host.toLowerCase())) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// Chuẩn hóa `finish_reason` của provider về tập đóng
/// (phản biện 2014 N2): chỉ giữ mã dừng chuẩn, cắt 32 ký tự
/// trước khi đối chiếu; chuỗi lạ/dài tùy ý ghi 'khac', không
/// lưu/hiện nguyên văn chuỗi provider tự chế.
String? chuanHoaFinishReason(String? tho) {
  if (tho == null) return null;
  final cat = tho.trim();
  if (cat.isEmpty) return null;
  final ngan = cat.length > 32 ? cat.substring(0, 32) : cat;
  const tapDong = {'stop', 'length', 'content_filter', 'refusal', 'tool_calls'};
  return tapDong.contains(ngan) ? ngan : 'khac';
}

abstract final class AiChanDoanLog {
  static const _khoa = 'ai_chan_doan_log_v1';
  static const int toiDaBanGhi = 20;
  static const int soNgayGiu = 30;

  /// Khóa tuần tự mọi thao tác đọc–sửa–ghi/xóa (phản biện 2014
  /// B1 vùng kề): hai lượt AI chồng nhau không ghi đè mất bản
  /// ghi của nhau; bấm xóa trong lúc một ghi đang chạy thì xóa
  /// chờ ghi xong mới chạy, bản ghi cũ không sống lại sau xóa.
  /// Khóa Completer thay chuỗi future tĩnh để không giữ zone
  /// của lượt gọi trước (fake-async trong test widget).
  static Completer<void>? _khoaDangGiu;

  static Future<T> _tuTuan<T>(Future<T> Function() viec) async {
    while (_khoaDangGiu != null) {
      await _khoaDangGiu!.future;
    }
    final khoa = Completer<void>();
    _khoaDangGiu = khoa;
    try {
      return await viec();
    } finally {
      _khoaDangGiu = null;
      khoa.complete();
    }
  }

  /// Nguồn thứ tự duy nhất trong lưu trữ: CŨ → MỚI (B1). Chỉ
  /// [docTatCa] đảo ngược khi trả ra cho màn hình; [ghi] nối
  /// bản mới vào cuối rồi cắt đầu, giữ đúng 20 bản mới nhất.
  static Future<List<AiChanDoanBanGhi>> _docCuDenMoi(
    SharedPreferences prefs, {
    DateTime Function()? bayGio,
  }) async {
    final raw = prefs.getStringList(_khoa) ?? const [];
    final moc = (bayGio ?? DateTime.now)().subtract(
      const Duration(days: soNgayGiu),
    );
    final conHan = <AiChanDoanBanGhi>[];
    for (final dong in raw) {
      AiChanDoanBanGhi? b;
      try {
        b = AiChanDoanBanGhi.tryFromJson(jsonDecode(dong));
      } catch (_) {
        b = null;
      }
      if (b != null && !b.thoiDiem.isBefore(moc)) conHan.add(b);
    }
    return conHan;
  }

  static Future<void> _luu(
    SharedPreferences prefs,
    List<AiChanDoanBanGhi> cuDenMoi,
  ) => prefs.setStringList(
    _khoa,
    cuDenMoi.map((b) => jsonEncode(b.toJson())).toList(),
  );

  /// Ghi một bản ghi, cắt trần 20 bản MỚI NHẤT và xóa bản ghi
  /// quá 30 ngày. Lỗi ghi nhật ký không bao giờ làm hỏng lượt
  /// gọi AI.
  static Future<void> ghi(
    AiChanDoanBanGhi banGhi, {
    DateTime Function()? bayGio,
  }) => _tuTuan(() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tatCa = [...await _docCuDenMoi(prefs, bayGio: bayGio), banGhi];
      final giu = tatCa.length <= toiDaBanGhi
          ? tatCa
          : tatCa.sublist(tatCa.length - toiDaBanGhi);
      await _luu(prefs, giu);
    } catch (_) {
      // Nhật ký là phụ trợ chẩn đoán; hỏng thì bỏ qua.
    }
  });

  /// Đọc toàn bộ bản ghi còn hạn, mới nhất trước. Bản ghi quá
  /// 30 ngày bị loại (và ghi lại danh sách đã cắt nếu có loại).
  static Future<List<AiChanDoanBanGhi>> docTatCa({
    DateTime Function()? bayGio,
  }) => _tuTuan(() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_khoa) ?? const [];
    final conHan = await _docCuDenMoi(prefs, bayGio: bayGio);
    if (conHan.length != raw.length) await _luu(prefs, conHan);
    return conHan.reversed.toList();
  });

  /// Xóa toàn bộ nhật ký chẩn đoán thật, một chạm từ Cài đặt.
  /// Xếp hàng sau mọi ghi đang chờ nên không bản ghi nào sống
  /// lại sau khi xóa.
  static Future<void> xoaToanBo() => _tuTuan(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_khoa);
  });
}
