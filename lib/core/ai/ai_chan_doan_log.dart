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
///
/// Khung khóa (thiết kế 16/12/2026 mục 6): luận sâu dùng CHUNG
/// nhật ký này, một nút xóa toàn bộ xóa cả hai. Bản ghi luận sâu
/// ([AiChanDoanBanGhi.luanSau]) theo schema ĐÓNG nguyên văn:
/// `thoiDiem` ISO-8601 UTC, `maChanDoan` thuộc enum đóng
/// [maChanDoanLuanSauDong], `doanAiLop2/doanAiThang/
/// tongSlotLop2/tongSlotThang` nguyên (tổng lớp 2 ≤11, tháng
/// ≤12, đoạn AI ≤ tổng), `soRequest` nguyên 0–4, `tokenVao/
/// tokenRa` nguyên ≥0 là TỔNG SỔ của lượt (usage provider báo,
/// không báo thì ước tính vào + trần cấp ra của lõi; không ghi
/// null một phần, lượt không gửi request nào ghi 0; null chỉ
/// còn ở bản ghi cũ đọc vào). Đúng 9 trường trên, không trường
/// phân loại thừa. Trường ngoài
/// schema/thiếu/sai kiểu/vượt khoảng thì bản ghi bị BỎ khi đọc,
/// không sửa đoán; bản ghi cũ schema `soDat/soHong` bị bỏ có chủ
/// ý, không migrate. Chưa cấu hình/từ chối đồng ý không ghi bản
/// ghi luận sâu. Cấm khóa/prompt/nội dung/mã khung/lý do thô/tên
/// model/`finish_reason` nguyên văn. Tầng luận sâu ghi đúng một
/// bản ghi/lượt bấm đã qua cổng cấu hình + đồng ý; AiService tắt
/// ghi tự động cho lượt luận sâu để không ghi hai bản. Trần chung
/// 20 bản/30 ngày có phân vùng: giữ tối thiểu
/// [AiChanDoanLog.toiThieuBanGhiMt03] bản ghi lỗi MT-03 mới nhất,
/// bản ghi luận sâu có thể đẩy bản ghi MT-03 cũ hơn ra.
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
    this.laLuanSau = false,
    this.doanAiLop2,
    this.doanAiThang,
    this.tongSlotLop2,
    this.tongSlotThang,
  });

  /// Bản ghi luận sâu khung khóa theo schema đóng mục 6: chỉ
  /// thời điểm UTC, mã chẩn đoán enum đóng, số đoạn nối AI đang
  /// hiện/tổng slot từng nhóm, số request, token TỔNG SỔ
  /// vào/ra của lượt (usage báo hoặc ước tính/trần cấp khi
  /// provider không báo; lượt không gửi request ghi 0). Mã
  /// ngoài enum đóng là lỗi
  /// lập trình ở tầng gọi — ném [ArgumentError] thay vì ghi mã
  /// lạ; khoảng số sai cũng ném để không ghi bản ghi sẽ bị bỏ
  /// lặng lẽ khi đọc. Mọi trường MT-03 (tên model, finish_reason,
  /// băm host...) để trống và không ghi ra JSON.
  factory AiChanDoanBanGhi.luanSau({
    required DateTime thoiDiem,
    required String maChanDoan,
    required int doanAiLop2,
    required int doanAiThang,
    required int tongSlotLop2,
    required int tongSlotThang,
    required int soRequest,
    int? tokenVao,
    int? tokenRa,
  }) {
    bool khoang(int v, int tran) => v >= 0 && v <= tran;
    if (!maChanDoanLuanSauDong.contains(maChanDoan) ||
        !khoang(tongSlotLop2, 11) ||
        !khoang(tongSlotThang, 12) ||
        !khoang(doanAiLop2, tongSlotLop2) ||
        !khoang(doanAiThang, tongSlotThang) ||
        !khoang(soRequest, 4) ||
        (tokenVao != null && tokenVao < 0) ||
        (tokenRa != null && tokenRa < 0)) {
      throw ArgumentError('Bản ghi luận sâu ngoài schema đóng mục 6');
    }
    return AiChanDoanBanGhi(
      thoiDiem: thoiDiem.toUtc(),
      maChanDoan: maChanDoan,
      httpStatus: null,
      finishReason: null,
      coRefusal: false,
      kieuContent: 'khac',
      doDaiContent: 0,
      tokenVao: tokenVao,
      tokenRa: tokenRa,
      tenModel: '',
      loaiEndpoint: '',
      bamHost: '',
      soRequest: soRequest,
      laLuanSau: true,
      doanAiLop2: doanAiLop2,
      doanAiThang: doanAiThang,
      tongSlotLop2: tongSlotLop2,
      tongSlotThang: tongSlotThang,
    );
  }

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

  /// Bản ghi luận sâu khung khóa (schema đóng mục 6).
  final bool laLuanSau;

  /// Số đoạn nối AI lớp 2 đang hiện sau gộp/hủy / tổng slot AI
  /// lớp 2 của bài (≤11); chỉ bản ghi luận sâu.
  final int? doanAiLop2;
  final int? tongSlotLop2;

  /// Số đoạn nối AI tháng đang hiện / tổng slot AI tháng của
  /// bài (≤12); chỉ bản ghi luận sâu.
  final int? doanAiThang;
  final int? tongSlotThang;

  /// Tên cũ cho màn nhật ký Cài đặt (ngoài phạm vi chuyến khung
  /// khóa): đạt = đoạn AI đang hiện, hỏng = slot còn lại.
  int? get soDatLop2 => doanAiLop2;
  int? get soHongLop2 =>
      tongSlotLop2 == null ? null : tongSlotLop2! - (doanAiLop2 ?? 0);
  int? get soDatThang => doanAiThang;
  int? get soHongThang =>
      tongSlotThang == null ? null : tongSlotThang! - (doanAiThang ?? 0);

  Map<String, dynamic> toJson() => laLuanSau
      ? {
          // Schema đóng mục 6 nguyên văn đúng 9 trường: không
          // trường phân loại thừa, không tenModel/finishReason/
          // bamHost/thông điệp thô/mã khung. thoiDiem luôn UTC.
          'thoiDiem': thoiDiem.toUtc().toIso8601String(),
          'maChanDoan': maChanDoan,
          'doanAiLop2': doanAiLop2,
          'doanAiThang': doanAiThang,
          'tongSlotLop2': tongSlotLop2,
          'tongSlotThang': tongSlotThang,
          'soRequest': soRequest,
          'tokenVao': tokenVao,
          'tokenRa': tokenRa,
        }
      : {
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
    // Bản ghi cũ mang trường phân loại thừa bị bỏ hẳn, không
    // migrate (chốt schema đóng đúng 9 trường, không loaiBanGhi).
    if (v.containsKey('loaiBanGhi')) return null;
    const khoaLuanSau = {
      'doanAiLop2',
      'doanAiThang',
      'tongSlotLop2',
      'tongSlotThang',
    };
    if (v.keys.any(khoaLuanSau.contains)) {
      // Schema đóng mục 6: đúng tập khóa này, không thừa/thiếu;
      // sai kiểu/vượt khoảng/mã ngoài enum/bản ghi cũ soDat-soHong
      // đều bị bỏ, không sửa đoán, không migrate.
      const khoaDong = {
        'thoiDiem',
        'maChanDoan',
        'doanAiLop2',
        'doanAiThang',
        'tongSlotLop2',
        'tongSlotThang',
        'soRequest',
        'tokenVao',
        'tokenRa',
      };
      if (v.length != khoaDong.length ||
          !v.keys.every(khoaDong.contains) ||
          v['thoiDiem'] is! String ||
          !(v['thoiDiem'] as String).endsWith('Z')) {
        return null;
      }
      final ma = v['maChanDoan'];
      final dLop2 = v['doanAiLop2'];
      final dThang = v['doanAiThang'];
      final tLop2 = v['tongSlotLop2'];
      final tThang = v['tongSlotThang'];
      final soReq = v['soRequest'];
      final tkVao = v['tokenVao'];
      final tkRa = v['tokenRa'];
      bool nguyenTrong(Object? x, int tran) => x is int && x >= 0 && x <= tran;
      if (ma is! String ||
          !maChanDoanLuanSauDong.contains(ma) ||
          !nguyenTrong(tLop2, 11) ||
          !nguyenTrong(tThang, 12) ||
          !nguyenTrong(dLop2, tLop2 as int) ||
          !nguyenTrong(dThang, tThang as int) ||
          !nguyenTrong(soReq, 4) ||
          !(tkVao == null || (tkVao is int && tkVao >= 0)) ||
          !(tkRa == null || (tkRa is int && tkRa >= 0))) {
        return null;
      }
      return AiChanDoanBanGhi.luanSau(
        thoiDiem: thoiDiem,
        maChanDoan: ma,
        doanAiLop2: dLop2 as int,
        doanAiThang: dThang as int,
        tongSlotLop2: tLop2,
        tongSlotThang: tThang,
        soRequest: soReq as int,
        tokenVao: tkVao as int?,
        tokenRa: tkRa as int?,
      );
    }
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

/// Enum đóng mã chẩn đoán luận sâu khung khóa (thiết kế mục 6,
/// nguyên văn 12 mã). Map nguyên nhân → mã chốt ở lõi khung
/// khóa; nhật ký không lưu nguyên lyDo/mã khung. Mã cũ
/// `dat-mot-phan`/`dat`/`token`... không còn trong enum: bản ghi
/// cũ thiếu trường schema mới bị bỏ khi đọc như thiết kế chốt.
/// Chưa cấu hình/từ chối đồng ý không ghi bản ghi nên không có
/// mã cho hai trường hợp đó.
const Set<String> maChanDoanLuanSauDong = {
  'dat-du',
  'dat-mot-phan-token',
  'dat-mot-phan-provider',
  'dat-mot-phan-khuon',
  'dat-mot-phan-kiem-ma',
  'dat-mot-phan-huy',
  'huy',
  'khong-dat-token',
  'khong-dat-provider',
  'khong-dat-kiem-ma',
  'khong-dat-khuon',
  'dan-y-hong',
};

abstract final class AiChanDoanLog {
  static const _khoa = 'ai_chan_doan_log_v1';
  static const int toiDaBanGhi = 20;
  static const int soNgayGiu = 30;

  /// Phân vùng trần chung khung khóa: giữ tối thiểu số bản ghi lỗi
  /// MT-03 (không phải luận sâu) mới nhất này khi cắt trần 20.
  static const int toiThieuBanGhiMt03 = 5;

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
      await _luu(prefs, _catTran(tatCa));
    } catch (_) {
      // Nhật ký là phụ trợ chẩn đoán; hỏng thì bỏ qua.
    }
  });

  /// Cắt trần 20 bản mới nhất có phân vùng MT-09: tối thiểu
  /// [toiThieuBanGhiMt03] bản ghi MT-03 mới nhất luôn được giữ
  /// (nếu có đủ), phần còn lại lấy bản mới nhất bất kể loại;
  /// thứ tự cũ → mới giữ nguyên.
  static List<AiChanDoanBanGhi> _catTran(List<AiChanDoanBanGhi> cuDenMoi) {
    if (cuDenMoi.length <= toiDaBanGhi) return cuDenMoi;
    final giu = <AiChanDoanBanGhi>{};
    final mt03 = cuDenMoi.where((b) => !b.laLuanSau).toList();
    giu.addAll(
      mt03.length <= toiThieuBanGhiMt03
          ? mt03
          : mt03.sublist(mt03.length - toiThieuBanGhiMt03),
    );
    for (var i = cuDenMoi.length - 1; i >= 0 && giu.length < toiDaBanGhi; i--) {
      giu.add(cuDenMoi[i]);
    }
    return [
      for (final b in cuDenMoi)
        if (giu.contains(b)) b,
    ];
  }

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
