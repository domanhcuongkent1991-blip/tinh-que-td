import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ai/ai_race_guard.dart';
import '../../core/ai/ai_service.dart';
import 'tuvi_ai_an_toan.dart';
import 'tuvi_ai_du_lieu.dart';
import 'tuvi_ai_kiem.dart';
import 'tuvi_ai_prompt.dart';

/// Hàm gọi model: nhận messages, trả nội dung thô. Trang lá số
/// bọc `AiService` BYOK sẵn có vào đây; test truyền mock.
/// [daHuy] là cờ hủy truyền xuống AiService để chặn thử lại nền
/// sau khi người dùng bấm hủy (phản biện lại B3).
typedef TuViAiChatFn = Future<String> Function(
  List<Map<String, String>> messages, {
  bool Function()? daHuy,
});

/// Lỗi luận giải AI Tử Vi — message tiếng Việt hiện thẳng cho
/// người dùng, không kèm JSON thô hay chi tiết kỹ thuật.
class TuViAiException implements Exception {
  const TuViAiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Một bài luận AI đã qua kiểm chứng, lưu trong lịch sử lá số
/// (trường `aiTuVi` của ketQuaJson bản ghi 'tuvi'). Không lưu
/// khóa API hay prompt thô.
class TuViAiBanGhi {
  const TuViAiBanGhi({
    required this.cauHoi,
    required this.tongQuan,
    required this.traLoi,
    required this.loiKhuyen,
    required this.model,
    required this.thoiGian,
    this.phienBanPrompt = TuViAiPrompt.phienBan,
    this.daBaoCao = false,
    this.mucCauTruc,
  });

  final String cauHoi;
  final String tongQuan;
  final String traLoi;
  final String loiKhuyen;

  /// Tên mô hình người dùng cấu hình lúc gọi.
  final String model;
  final DateTime thoiGian;
  final int phienBanPrompt;

  /// Người dùng đã bấm báo cáo nội dung này (ghi nhận trong máy).
  final bool daBaoCao;

  /// Bài luận dạng cấu trúc mã căn cứ (làn T6): nhận định kèm
  /// mã + mô tả căn cứ đã qua kiểm. Bài lưu dạng cũ (trước T6)
  /// không có trường này, vẫn mở/hiển thị bằng ba trường chuỗi.
  final TuViAiBaiLuan? mucCauTruc;

  factory TuViAiBanGhi.tuKetQua(
    TuViAiBaiLuan kq, {
    required String cauHoi,
    required String model,
    required DateTime thoiGian,
  }) {
    String noiMuc(List<TuViAiNhanDinh> muc) =>
        muc.map((n) => n.hienThi).join('\n\n');
    return TuViAiBanGhi(
      cauHoi: catCauHoiDeLuu(cauHoi),
      tongQuan: noiMuc(kq.tongQuan),
      traLoi: noiMuc(kq.cauHoi),
      loiKhuyen: noiMuc(kq.loiKhuyen),
      model: model,
      thoiGian: thoiGian,
      mucCauTruc: kq,
    );
  }

  TuViAiBanGhi copyWith({bool? daBaoCao}) => TuViAiBanGhi(
    cauHoi: cauHoi,
    tongQuan: tongQuan,
    traLoi: traLoi,
    loiKhuyen: loiKhuyen,
    model: model,
    thoiGian: thoiGian,
    phienBanPrompt: phienBanPrompt,
    daBaoCao: daBaoCao ?? this.daBaoCao,
    mucCauTruc: mucCauTruc,
  );

  Map<String, dynamic> toJson() => {
    'cauHoi': cauHoi,
    'tongQuan': tongQuan,
    'traLoi': traLoi,
    'loiKhuyen': loiKhuyen,
    'model': model,
    'thoiGian': thoiGian.toIso8601String(),
    'phienBanPrompt': phienBanPrompt,
    'daBaoCao': daBaoCao,
    if (mucCauTruc != null) 'mucCauTruc': mucCauTruc!.toJson(),
  };

  static TuViAiBanGhi? tryFromJson(Object? v) {
    if (v is! Map) return null;
    String s(String k) => v[k] is String ? v[k] as String : '';
    final thoiGian = DateTime.tryParse(s('thoiGian'));
    if (thoiGian == null) return null;
    if (s('tongQuan').isEmpty &&
        s('traLoi').isEmpty &&
        s('loiKhuyen').isEmpty) {
      return null;
    }
    return TuViAiBanGhi(
      cauHoi: s('cauHoi'),
      tongQuan: s('tongQuan'),
      traLoi: s('traLoi'),
      loiKhuyen: s('loiKhuyen'),
      model: s('model'),
      thoiGian: thoiGian,
      phienBanPrompt: v['phienBanPrompt'] is int
          ? v['phienBanPrompt'] as int
          : TuViAiPrompt.phienBan,
      daBaoCao: v['daBaoCao'] == true,
      // Bài cũ không có mucCauTruc → null, hiển thị ba trường
      // chuỗi như trước, không vỡ lịch sử.
      mucCauTruc: TuViAiBaiLuan.tryFromJson(v['mucCauTruc']),
    );
  }

  /// Các mục hiển thị theo thứ tự, bỏ mục rỗng. Bài cấu trúc
  /// hiện nhận định kèm căn cứ thân thiện; bài cũ hiện nguyên
  /// ba trường chuỗi đã lưu.
  List<({String nhan, String noiDung})> get mucHienThi =>
      mucCauTruc?.mucHienThi ??
      [
        if (tongQuan.trim().isNotEmpty) (nhan: 'Tổng quan', noiDung: tongQuan),
        if (traLoi.trim().isNotEmpty)
          (nhan: 'Trả lời câu hỏi', noiDung: traLoi),
        if (loiKhuyen.trim().isNotEmpty)
          (nhan: 'Lời khuyên', noiDung: loiKhuyen),
      ];
}

/// Gộp một bài luận vào ketQuaJson của bản ghi lá số, giữ nguyên
/// các trường cũ (hoTen/namXem/tenCuc...). Hàm thuần để test đúng
/// bản ghi: chỉ bản ghi được truyền vào mới đổi.
/// Trần số bài luận AI lưu cho một lá số (N6): vượt trần bỏ bài
/// cũ nhất, lịch sử không phình không giới hạn.
const int kAiTuViToiDaMoiLa = 20;

Map<String, dynamic> gopAiTuViVaoKetQua(
  Map<String, dynamic> ketQuaCu,
  TuViAiBanGhi banGhi,
) {
  final tatCa = [...docAiTuViTuKetQua(ketQuaCu), banGhi];
  final giu = tatCa.length <= kAiTuViToiDaMoiLa
      ? tatCa
      : tatCa.sublist(tatCa.length - kAiTuViToiDaMoiLa);
  return {...ketQuaCu, 'aiTuVi': giu.map((b) => b.toJson()).toList()};
}

/// Xóa MỘT bài luận khỏi ketQuaJson (N6), khớp thời gian + câu
/// hỏi + tổng quan, chỉ xóa bản khớp đầu tiên. Trường khác giữ
/// nguyên.
Map<String, dynamic> xoaAiTuViKhoiKetQua(
  Map<String, dynamic> ketQuaCu,
  TuViAiBanGhi banGhi,
) {
  final danhSach = docAiTuViTuKetQua(ketQuaCu).toList();
  final i = danhSach.indexWhere(
    (b) =>
        b.thoiGian == banGhi.thoiGian &&
        b.cauHoi == banGhi.cauHoi &&
        b.tongQuan == banGhi.tongQuan,
  );
  if (i >= 0) danhSach.removeAt(i);
  return {...ketQuaCu, 'aiTuVi': danhSach.map((b) => b.toJson()).toList()};
}

/// Đọc các bài luận AI đã lưu trong ketQuaJson (rỗng nếu chưa có
/// hoặc dữ liệu cũ hỏng từng mục — mục hỏng bị bỏ, không sập).
List<TuViAiBanGhi> docAiTuViTuKetQua(Map<String, dynamic> ketQua) {
  final raw = ketQua['aiTuVi'];
  if (raw is! List) return const [];
  return [
    for (final e in raw)
      if (TuViAiBanGhi.tryFromJson(e) != null) TuViAiBanGhi.tryFromJson(e)!,
  ];
}

/// Đồng ý riêng tư AI Tử Vi gắn với ĐỊNH DANH endpoint gồm
/// scheme + host + cổng + TOÀN BỘ đường dẫn đã chuẩn hóa (audit
/// 2012 chặn A1: chỉ lấy đoạn đầu thì `.../v1/tenant-a` và
/// `.../v1/tenant-b` trùng định danh, đổi tenant/người nhận
/// không hỏi lại). Đuôi `/chat/completions` dán thừa được bỏ
/// khi chuẩn hóa nên vẫn cùng định danh. Thu hồi được bất cứ
/// lúc nào bằng [thuHoi]. Khóa v4: đồng ý v3 (đoạn đầu) không
/// còn dùng, người dùng cũ được hỏi lại một lần.
abstract final class TuViAiDongY {
  static const _khoaEndpoint = 'tuvi_ai_dong_y_endpoint_v4';

  /// Định danh endpoint hiện đủ cho người dùng, vd
  /// `https://api.example.com:8443/v1/tenant-a`. Cổng mặc định
  /// của scheme không hiện. Rỗng khi địa chỉ không đọc được
  /// hoặc chứa userinfo (m1 audit: không hiện/không chấp nhận
  /// thông tin đăng nhập trong URL).
  static String dinhDanhEndpoint(String baseUrl) {
    final uri = Uri.tryParse(AiService.chuanHoaBaseUrl(baseUrl));
    if (uri == null || uri.host.isEmpty || uri.scheme.isEmpty) return '';
    if (uri.userInfo.isNotEmpty) return '';
    final congMacDinh = uri.scheme == 'https' ? 443 : 80;
    final coCong = uri.hasPort && uri.port != congMacDinh;
    final duongDan = uri.pathSegments.where((s) => s.isNotEmpty).join('/');
    return '${uri.scheme}://${uri.host}'
        '${coCong ? ':${uri.port}' : ''}'
        '${duongDan.isEmpty ? '' : '/$duongDan'}';
  }

  static Future<bool> daDongYCho(String baseUrl) async {
    final dinhDanh = dinhDanhEndpoint(baseUrl);
    if (dinhDanh.isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_khoaEndpoint) == dinhDanh;
  }

  static Future<bool> ghiDongY(String baseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_khoaEndpoint, dinhDanhEndpoint(baseUrl));
  }

  /// Thu hồi đồng ý: lần hỏi AI sau sẽ hiện lại hộp thoại.
  /// Trả false nếu xóa khóa không thành (báo trung thực).
  static Future<bool> thuHoi() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(_khoaEndpoint);
  }
}

/// Điều phối một lượt luận giải: chống bấm đúp bằng [AiRaceGuard]
/// sẵn có (cờ bật đồng bộ trước mọi await), gọi model, kiểm chứng,
/// sai thì thử lại tối đa một lần kèm nhắc lỗi, vẫn sai thì ném
/// [TuViAiException] thân thiện và KHÔNG gọi [luu]. Chỉ bài đạt
/// kiểm chứng mới tới [luu] và được trả về.
class TuViAiLuanGiaiService {
  TuViAiLuanGiaiService({required this._chat, AiRaceGuard? guard})
    : guard = guard ?? AiRaceGuard();

  final TuViAiChatFn _chat;
  final AiRaceGuard guard;

  bool get dangChay => guard.dangChay;

  Completer<void>? _huyCompleter;

  /// Cờ hủy của lượt đang chạy, truyền xuống AiService (B3):
  /// hủy xong thì vòng thử lại nền không phát sinh request mới.
  bool _daHuyLuot = false;

  /// Hủy lượt đang chờ model (C4/B3): kết quả về sau bị bỏ,
  /// không lưu, không thử lại ở cả tầng Tử Vi lẫn AiService.
  /// Request đã gửi có thể vẫn bị nhà cung cấp tính phí — giao
  /// diện nói rõ điều này cạnh nút hủy.
  void huy() {
    _daHuyLuot = true;
    final c = _huyCompleter;
    if (c != null && !c.isCompleted) c.complete();
  }

  Future<String> _goiCoHuy(List<Map<String, String>> messages) {
    final huy = _huyCompleter = Completer<void>();
    return Future.any([
      _chat(messages, daHuy: () => _daHuyLuot),
      huy.future.then<String>(
        (_) => throw const TuViAiException(
          'Đã hủy lượt luận giải. Chưa lưu gì cả.',
        ),
      ),
    ]);
  }

  /// Dữ liệu nền đổi (lập lá khác): kết quả lượt đang chạy không
  /// còn hiệu lực hiển thị; việc lưu vẫn theo bản ghi đã chụp.
  void voHieuHoa() => guard.voHieuHoa();

  /// Chạy một lượt. Trả null nếu đang có lượt chạy (bấm đúp).
  /// [luu] chỉ được gọi khi bài đạt kiểm chứng.
  Future<TuViAiBanGhi?> chay({
    required TuViAiDuLieu duLieu,
    required String cauHoi,
    required String model,
    Future<void> Function(TuViAiBanGhi banGhi)? luu,
    DateTime Function()? bayGio,
  }) async {
    // Sàng lọc khủng hoảng TRƯỚC khi gọi AI (chặn C2): hiện
    // thông điệp hỗ trợ cố định của app, không gửi câu hỏi đi.
    if (cauHoiKhungHoang(cauHoi)) {
      throw const TuViAiException(kTuViAiThongDiepHoTro);
    }
    final token = guard.batDau();
    if (token == null) return null;
    _daHuyLuot = false;
    try {
      // MT-03 lớp 1: lượt đầu gặp AI-EMPTY-LENGTH/AI-TRUNCATED
      // thì lỗi mã chẩn đoán ném thẳng ra ngoài, KHÔNG thử lại
      // lượt hai cùng trần (thử lại vô ích tốn request). Lớp 2
      // đã mở sau đo mercury-3 thật 15/12/2026: trần tổng
      // 3.000 + reasoning_effort 'instant' ở section.
      var raw = await _goiCoHuy(TuViAiPrompt.messages(duLieu, cauHoi));
      var kiem = TuViAiKiem.kiem(raw, duLieu);
      // Phần đạt lượt 1 đủ tối thiểu giữ làm dự phòng (N2 phản
      // biện cấu trúc): lượt 2 hỏng hẳn (JSON lỗi/lỗi gọi) thì
      // dùng phần đạt lượt 1 thay vì vứt bỏ và báo lỗi.
      final baiLocLuot1 = kiem.baiLoc;
      if (kiem.ketQua == null) {
        // Lượt 1 có nhận định sai/không mã: thử lại một lần kèm
        // lỗi để model tự sửa (trần 2 lượt tầng Tử Vi giữ nguyên).
        try {
          raw = await _goiCoHuy(
            TuViAiPrompt.messagesThuLai(duLieu, cauHoi, kiem.loi),
          );
          kiem = TuViAiKiem.kiem(raw, duLieu);
        } catch (e) {
          // MT-03 lớp 1: lượt hai gặp AI-EMPTY-LENGTH/
          // AI-TRUNCATED thì hiện đúng thông báo phân loại, không
          // gọi thêm lượt nào cùng trần và không lặng lẽ dùng dự
          // phòng che lỗi chẩn đoán.
          if (e is AiException &&
              (e.maChanDoan == AiMaChanDoan.emptyLength ||
                  e.maChanDoan == AiMaChanDoan.truncated)) {
            rethrow;
          }
          // Hủy thì không lưu gì cả, kể cả dự phòng lượt 1.
          if (_daHuyLuot || baiLocLuot1 == null) rethrow;
          kiem = (ketQua: null, loi: kiem.loi, baiLoc: baiLocLuot1);
        }
      }
      // Lượt cuối vẫn còn nhận định sai nhưng phần đạt đủ tối
      // thiểu: loại nhận định sai, chỉ hiện/lưu phần đã qua
      // kiểm, không tốn thêm lượt gọi. Lượt 2 hỏng hẳn mà lượt 1
      // có phần đạt đủ tối thiểu thì dùng dự phòng lượt 1 (N2).
      // Chưa đủ tối thiểu thì báo lỗi, không lưu gì cả.
      final kq = kiem.ketQua ?? kiem.baiLoc ?? baiLocLuot1;
      if (kq == null) {
        throw const TuViAiException(
          'AI trả về nội dung chưa đạt kiểm tra mã căn cứ đối '
          'chiếu với lá số. Chưa lưu gì cả — bạn thử lại sau ít '
          'phút nhé.',
        );
      }
      final banGhi = TuViAiBanGhi.tuKetQua(
        kq,
        cauHoi: cauHoi.trim(),
        model: model,
        thoiGian: (bayGio ?? DateTime.now)(),
      );
      await luu?.call(banGhi);
      return banGhi;
    } finally {
      _huyCompleter = null;
      guard.ketThuc(token);
    }
  }
}
