import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'ai_chan_doan_log.dart';

/// Dòng nhắc riêng tư hiện cạnh nút AI (mục nhỏ 25).
const String kNhacRiengTuAI =
    'Câu hỏi và nội dung quẻ/bài/bàn sẽ được gửi tới địa chỉ API '
    'bạn đã cấu hình trong Cài đặt.';

/// Lỗi gọi AI — message tiếng Việt để hiện thẳng cho người dùng.
/// [maChanDoan] (MT-03 lớp 1): mã khoanh vùng đặt SAU thông báo
/// tiếng Việt trong [message], vd `AI-EMPTY-LENGTH`; nơi gọi
/// dùng mã này để quyết định không thử lại cùng trần.
class AiException implements Exception {
  const AiException(this.message, {this.maChanDoan});

  final String message;
  final String? maChanDoan;

  @override
  String toString() => message;
}

/// Mã chẩn đoán MT-03 lớp 1 (thiết kế gộp chuyến sửa mục 3.2).
abstract final class AiMaChanDoan {
  static const String emptyLength = 'AI-EMPTY-LENGTH';
  static const String truncated = 'AI-TRUNCATED';
  static const String refusal = 'AI-REFUSAL';
  static const String badShape = 'AI-BAD-SHAPE';
}

/// Ngân sách request HTTP dùng chung nhiều lượt [AiService.chat]
/// (làn luận sâu mức A): mỗi request thật — gồm thử lại mạng/429
/// và đường lui tham số trong [AiService.chat] — trừ một suất
/// TRƯỚC khi gửi; hết suất thì không request nào phát sinh nữa.
/// Module không truyền ngân sách giữ nguyên trần cũ (3/lượt).
class AiTranRequest {
  AiTranRequest(int tong) : _conLai = tong < 0 ? 0 : tong;

  int _conLai;
  int _daDung = 0;

  int get conLai => _conLai;
  int get daDung => _daDung;

  /// Trừ một suất cho request sắp gửi; false = đã hết trần.
  bool tieuThu() {
    if (_conLai <= 0) return false;
    _conLai--;
    _daDung++;
    return true;
  }
}

/// Một HTTP attempt thật của [AiService.chat] (MT-09 sổ token
/// từng attempt): phát cho MỌI response có usage kể cả response
/// lỗi trước đường lui/thử lại nội bộ, kèm thứ tự attempt để
/// nơi gọi ghép đúng ước tính/trần cấp của request logic.
/// [tuChoiTruocSinh] = provider từ chối trước sinh nội dung
/// (mọi 4xx gồm 400 tham số và 429): sổ tính theo usage báo,
/// không báo thì 100% ước tính vào + 0 token ra (đăng ký đo
/// MT-09: không căn cứ chính sách provider cho sàn 60%).
/// Còn lại (success/timeout/5xx/lỗi mạng/body vượt trần) không
/// báo usage thì sổ tính 100% ước tính vào + trần ra đã cấp.
class AiAttemptUsage {
  const AiAttemptUsage({
    required this.thuTu,
    required this.httpStatus,
    required this.tuChoiTruocSinh,
    this.tokenVao,
    this.tokenRa,
    this.bodyVuotTran = false,
    this.timeout = false,
  });

  /// Thứ tự attempt trong lượt [AiService.chat] (từ 1).
  final int thuTu;

  /// HTTP status; null khi timeout/lỗi mạng không có response.
  final int? httpStatus;
  final bool tuChoiTruocSinh;
  final int? tokenVao;
  final int? tokenRa;
  final bool bodyVuotTran;
  final bool timeout;
}

/// Client OpenAI-compatible (`POST {baseUrl}/chat/completions`).
///
/// Cố ý KHÔNG nhúng key: key/baseUrl/model do người dùng nhập trong Cài đặt.
class AiService {
  AiService({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    this.timeout = const Duration(seconds: 60),
    this.retryDelay = const Duration(seconds: 2),
    http.Client? client,
    Future<void> Function(AiChanDoanBanGhi banGhi)? ghiNhatKy,
  }) : _client = client ?? http.Client(),
       _ghiNhatKy = ghiNhatKy ?? AiChanDoanLog.ghi;

  /// Ghi nhật ký metadata chẩn đoán (MT-03 lớp 1); test chèn
  /// hàm thu thập thay vì ghi SharedPreferences thật.
  final Future<void> Function(AiChanDoanBanGhi banGhi) _ghiNhatKy;

  /// Trần body phản hồi trước ghép/parse: 256KB (MT-03 lớp 1).
  static const int tranBodyByte = 256 * 1024;

  /// Trần content ghép: 64.000 ký tự (MT-03 lớp 1).
  static const int tranContentKyTu = 64000;

  final String baseUrl;
  final String apiKey;
  final String model;
  final Duration timeout;

  /// Chờ trước lần thử lại duy nhất khi lỗi 429/5xx/mạng (mục nhỏ 23).
  final Duration retryDelay;
  final http.Client _client;

  /// Chuẩn hóa Base URL người dùng dán (mục nhỏ 24): bỏ đuôi
  /// `/chat/completions` dán thừa, bỏ query/fragment và dấu `/` cuối —
  /// dán nguyên `.../v1/chat/completions` vẫn gọi đúng một lần đuôi.
  static String chuanHoaBaseUrl(String raw) {
    var s = raw.trim();
    // Cắt query/fragment bằng chuỗi: Uri.replace(query: '') để lại '?#'.
    final cat = s.indexOf(RegExp(r'[?#]'));
    if (cat >= 0) s = s.substring(0, cat);
    s = s.replaceAll(RegExp(r'/+$'), '');
    const duoi = '/chat/completions';
    if (s.toLowerCase().endsWith(duoi)) {
      s = s.substring(0, s.length - duoi.length).replaceAll(RegExp(r'/+$'), '');
    }
    return s;
  }

  /// Gửi [messages] và trả về nội dung trả lời.
  ///
  /// [temperature]/[maxTokens] tùy chọn (chuyến 2012, chặn C4):
  /// chỉ gửi khi nơi gọi truyền; mặc định null giữ nguyên hành vi
  /// cũ của Kinh Dịch/Tarot/Kỳ Môn. Nhà cung cấp từ chối tham số
  /// (400 nhắc tên tham số/không hỗ trợ) thì đường lui thử
  /// `max_completion_tokens` thay `max_tokens` (bỏ temperature)
  /// để GIỮ trần đầu ra; vẫn bị từ chối thì báo lỗi rõ và dừng,
  /// không gọi không trần (phản biện lại B3). Nơi gọi không
  /// truyền [maxTokens] thì đường lui bỏ temperature như cũ.
  ///
  /// [daHuy] (B3): cờ hủy của nơi gọi, kiểm trước mỗi request
  /// (gồm thử lại mạng/429 và đường lui tham số) — đã hủy thì
  /// không phát sinh request mới. Request đã gửi không rút lại
  /// được và có thể vẫn bị tính phí.
  ///
  /// [reasoningEffort] tùy chọn (MT-03 lớp 2, đo mercury-3
  /// 15/12/2026): giá trị 'instant' tắt phần suy luận riêng ở
  /// provider hỗ trợ; nhà cung cấp từ chối tham số này thì
  /// đường lui bỏ riêng nó trước, giữ temperature + trần.
  ///
  /// Tối đa 3 request cho một lượt [chat] trong mọi tổ hợp
  /// đường lui tham số + thử lại mạng/429/5xx (trần 6 request
  /// cho hai lượt Tử Vi không bị vượt).
  ///
  /// [tranRequest] tùy chọn (luận sâu mức A): ngân sách request
  /// HTTP dùng chung nhiều lượt — mọi request thật trừ suất
  /// trước khi gửi, hết suất thì ném [AiException] thay vì gửi.
  /// [tranBodyByteYeuCau] tùy chọn: trần body phản hồi riêng
  /// của lượt này (chỉ hạ xuống dưới [tranBodyByte], không nâng
  /// lên); vượt trần hủy stream như trần mặc định.
  /// [onUsage] tùy chọn: nhận token vào/ra provider báo trong
  /// `usage` (null khi provider không báo) để nơi gọi cộng trần
  /// token thật; không kèm nội dung/khóa.
  ///
  /// [onAttemptUsage] tùy chọn (MT-09): nhận [AiAttemptUsage]
  /// cho từng HTTP attempt thật, kể cả attempt lỗi trước đường
  /// lui/thử lại nội bộ và attempt timeout/lỗi mạng, để nơi gọi
  /// giữ sổ token từng attempt; không gán đè lượt cuối.
  /// [ghiNhatKyTuDong] false (luận sâu MT-09): tắt ghi nhật ký
  /// tự động của lượt này vì tầng luận sâu ghi đúng một bản
  /// ghi/lượt bấm theo schema riêng vào cùng nhật ký.
  ///
  /// [cheDoKhungKhoa] true (chỉ lượt luận sâu khung khóa,
  /// thiết kế mục 5): tắt thử lại nội bộ 429/5xx/lỗi mạng kèm
  /// backoff và tắt đường lui đổi `max_completion_tokens`/bỏ
  /// temperature — lịch 4 request cố định của lõi khung khóa
  /// là nơi thử lại duy nhất, mỗi attempt tính sổ riêng. Chỉ
  /// còn đường lui bỏ riêng `reasoning_effort` khi provider
  /// từ chối tham số đó (giữ temperature + trần, tính
  /// attempt). Không theo chuyển hướng HTTP
  /// (`followRedirects=false`): 3xx là lỗi provider, khóa API
  /// không bao giờ bị mang sang host khác theo `Location`.
  /// Chặn chuyển hướng áp cho mọi đường AI (audit 2018 B1).
  ///
  /// Ném [AiException] với message tiếng Việt khi: chưa cấu hình, lỗi 401/403,
  /// timeout, lỗi mạng, hoặc response không có nội dung.
  Future<String> chat(
    List<Map<String, String>> messages, {
    double? temperature,
    int? maxTokens,
    String? reasoningEffort,
    bool Function()? daHuy,
    AiTranRequest? tranRequest,
    int? tranBodyByteYeuCau,
    void Function(int? tokenVao, int? tokenRa)? onUsage,
    void Function(AiAttemptUsage attempt)? onAttemptUsage,
    bool ghiNhatKyTuDong = true,
    bool cheDoKhungKhoa = false,
  }) async {
    if (baseUrl.trim().isEmpty) {
      throw const AiException(
        'Chưa có địa chỉ API. Vào Cài đặt để điền Địa chỉ API.',
      );
    }
    if (apiKey.trim().isEmpty) {
      throw const AiException(
        'Chưa có khóa API. Vào Cài đặt để điền Khóa API của bạn.',
      );
    }
    if (model.trim().isEmpty) {
      throw const AiException(
        'Chưa có tên mô hình. Vào Cài đặt để điền Tên mô hình.',
      );
    }

    final url = '${chuanHoaBaseUrl(baseUrl)}/chat/completions';
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const AiException(
        'Địa chỉ API không hợp lệ. Kiểm tra lại Địa chỉ API trong Cài đặt.',
      );
    }
    // m1 audit 2012: từ chối userinfo trong URL
    // (https://user:pass@host/v1) — thông tin đăng nhập không
    // đi kèm địa chỉ, khóa API đã có trường riêng trong Cài đặt.
    if (uri.userInfo.isNotEmpty) {
      throw const AiException(
        'Địa chỉ API không được chứa tên đăng nhập/mật khẩu '
        'dạng user:pass@. Xóa phần đó khỏi Địa chỉ API trong '
        'Cài đặt, khóa API điền ở trường Khóa API.',
      );
    }
    // Key được gửi kèm mọi request → bắt buộc HTTPS, trừ server chạy local
    // (Ollama/LM Studio...). HTTP thường sẽ lộ key trên đường truyền.
    final laLocalhost =
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '::1' ||
        uri.host == '[::1]';
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && laLocalhost)) {
      throw const AiException(
        'Địa chỉ API phải bắt đầu bằng https:// (chỉ localhost được dùng http://).',
      );
    }

    // Thử lại tối đa 1 lần khi lỗi 429/5xx/mạng (mục nhỏ 23).
    // Đường lui tham số (B3 + MT-03 lớp 2): bậc 0 = temperature
    // + max_tokens + reasoning_effort (nếu nơi gọi truyền);
    // bậc 1 = bỏ riêng reasoning_effort khi có, không có thì
    // max_completion_tokens bỏ temperature; bậc 2 =
    // max_completion_tokens bỏ temperature. Bậc cuối vẫn bị từ
    // chối mà nơi gọi đòi trần thì dừng báo lỗi, không bỏ trần.
    // Mọi đường lui/thử lại đều tính vào trần 3 request/lượt.
    // Timeout không thử lại (đã chờ đủ lâu).
    http.Response? res;
    var daThuLaiMang = false;
    var bacThamSo = 0;
    var soRequest = 0;

    // Nhật ký metadata allowlist (MT-03 lớp 1): chỉ ghi ở kết
    // cục LỖI cuối của lượt (N4: thành công không ghi), không
    // khóa/prompt/câu hỏi/body/refusal thô/host thô. Ghi hỏng
    // không làm hỏng lượt gọi.
    void ghiLog({
      String? maChanDoan,
      int? httpStatus,
      String? finishReason,
      bool coRefusal = false,
      String kieuContent = 'rong',
      int doDaiContent = 0,
      int? tokenVao,
      int? tokenRa,
    }) {
      if (!ghiNhatKyTuDong) return;
      unawaited(
        _ghiNhatKy(
          AiChanDoanBanGhi(
            thoiDiem: DateTime.now(),
            maChanDoan: maChanDoan,
            httpStatus: httpStatus,
            finishReason: finishReason,
            coRefusal: coRefusal,
            kieuContent: kieuContent,
            doDaiContent: doDaiContent,
            tokenVao: tokenVao,
            tokenRa: tokenRa,
            tenModel: model,
            loaiEndpoint: 'tuy-chinh',
            bamHost: bamHostAi(uri.host),
            soRequest: soRequest,
          ),
        ).catchError((_) {}),
      );
    }

    void kiemHuy() {
      if (daHuy?.call() ?? false) {
        throw const AiException('Đã hủy lượt gọi AI.');
      }
    }

    // Sổ attempt MT-09: usage đọc từ body mọi response (kể cả
    // lỗi) nếu parse được; callback hỏng không làm hỏng lượt.
    // Usage âm coi như không báo (N4 phản biện 16/12/2026):
    // provider lỗi/độc hại trả số âm không được kéo sổ token
    // xuống dưới 0 để gửi vượt trần công bố; nơi gọi tính
    // 100% ước tính + trần cấp như khi không báo usage.
    (int?, int?) docUsage(String body) {
      try {
        final j = jsonDecode(body);
        if (j is Map && j['usage'] is Map) {
          final usage = j['usage'] as Map;
          int? so(Object? v) => v is int && v >= 0 ? v : null;
          return (
            so(usage['prompt_tokens']) ?? so(usage['input_tokens']),
            so(usage['completion_tokens']) ?? so(usage['output_tokens']),
          );
        }
      } catch (_) {}
      return (null, null);
    }

    void phatAttempt(AiAttemptUsage attempt) {
      try {
        onAttemptUsage?.call(attempt);
      } catch (_) {}
    }

    // Trần body riêng của lượt (luận sâu 64KB): chỉ hạ, không
    // nâng quá trần chung 256KB của module khác.
    final tranBodyLuot = tranBodyByteYeuCau == null
        ? tranBodyByte
        : (tranBodyByteYeuCau < 0
              ? 0
              : (tranBodyByteYeuCau > tranBodyByte
                    ? tranBodyByte
                    : tranBodyByteYeuCau));

    while (true) {
      kiemHuy();
      // Ngân sách dùng chung trừ TRƯỚC mỗi request thật (kể cả
      // thử lại/đường lui): hết suất là dừng, không gửi thêm.
      if (tranRequest != null && !tranRequest.tieuThu()) {
        throw const AiException(
          'Đã chạm trần số yêu cầu cho lượt luận này nên app '
          'dừng gọi AI và dùng bản viết sẵn trên máy.',
        );
      }
      soRequest++;
      try {
        res = await _guiDocBodyCoTran(
          uri,
          jsonEncode({
            'model': model,
            'messages': messages,
            'stream': false,
            if ((bacThamSo == 0 ||
                    (bacThamSo == 1 && reasoningEffort != null)) &&
                temperature != null)
              'temperature': temperature,
            if ((bacThamSo == 0 ||
                    (bacThamSo == 1 && reasoningEffort != null)) &&
                maxTokens != null)
              'max_tokens': maxTokens,
            if (bacThamSo >= 1 &&
                !(bacThamSo == 1 && reasoningEffort != null) &&
                maxTokens != null)
              'max_completion_tokens': maxTokens,
            if (bacThamSo == 0 && reasoningEffort != null)
              'reasoning_effort': reasoningEffort,
          }),
          tranBodyLuot,
          followRedirects: false,
        ).timeout(timeout);
      } on TimeoutException {
        phatAttempt(
          AiAttemptUsage(
            thuTu: soRequest,
            httpStatus: null,
            tuChoiTruocSinh: false,
            timeout: true,
          ),
        );
        ghiLog();
        throw const AiException(
          'Quá thời gian chờ phản hồi. Kiểm tra mạng hoặc thử lại.',
        );
      } catch (e) {
        // Lỗi mạng: ClientException của package:http lẫn lỗi IO cấp
        // thấp mà nó không bọc (HandshakeException/TlsException,
        // SocketException, HttpException — đều là IOException).
        // Trước đây nhóm IO thoát thô ra dialog kèm chi tiết gốc/
        // host endpoint (bug N2 soát 12/12/2026). Lỗi khác (lập
        // trình) vẫn ném nguyên để không nuốt bug.
        if (e is! http.ClientException && e is! IOException) rethrow;
        phatAttempt(
          AiAttemptUsage(
            thuTu: soRequest,
            httpStatus: null,
            tuChoiTruocSinh: false,
          ),
        );
        if (!cheDoKhungKhoa && !daThuLaiMang && soRequest < 3) {
          kiemHuy();
          daThuLaiMang = true;
          await Future<void>.delayed(retryDelay);
          continue;
        }
        // Không kèm chi tiết lỗi gốc: nó có thể chứa URL endpoint
        // người dùng cấu hình (mục nhỏ 25).
        ghiLog();
        throw const AiException(
          'Không gọi được API. Kiểm tra mạng và địa chỉ API '
          'trong Cài đặt rồi thử lại.',
        );
      }
      // Attempt có response: phát usage ngay, kể cả khi sắp đi
      // đường lui tham số/thử lại 429-5xx (sổ cộng mọi attempt).
      {
        final (vao, ra) = docUsage(res.body);
        phatAttempt(
          AiAttemptUsage(
            thuTu: soRequest,
            httpStatus: res.statusCode,
            // 3xx ở chế độ khung khóa bị chặn trước sinh nội
            // dung như 4xx: sổ tính 0 token ra khi không báo.
            tuChoiTruocSinh:
                (res.statusCode >= 400 && res.statusCode < 500) ||
                (res.statusCode >= 300 && res.statusCode < 400),
            tokenVao: vao,
            tokenRa: ra,
            bodyVuotTran: res.bodyBytes.length > tranBodyLuot,
          ),
        );
      }
      // Mọi đường AI không theo chuyển hướng (audit 2018 B1):
      // 3xx dừng ngay, không gửi lại request kèm khóa API tới
      // host trong Location (kể cả host khác endpoint đã đồng ý).
      if (res.statusCode >= 300 && res.statusCode < 400) {
        ghiLog(httpStatus: res.statusCode);
        throw const AiException(
          'Địa chỉ API trả chuyển hướng (redirect) nên app dừng '
          'để không gửi khóa API sang máy chủ khác. Kiểm tra lại '
          'Địa chỉ API trong Cài đặt rồi thử lại.',
        );
      }
      // Đường lui tham số (B3): 400 nhắc tham số/không hỗ trợ ở
      // bậc 0 → bậc 1 max_completion_tokens giữ trần. Bậc 1 vẫn
      // bị từ chối mà nơi gọi có đòi trần → dừng báo lỗi rõ,
      // không gọi không trần. Không đòi trần (maxTokens null)
      // thì bậc 1 chỉ bỏ temperature, hành vi cũ giữ nguyên.
      if (res.statusCode == 400 &&
          (temperature != null ||
              maxTokens != null ||
              reasoningEffort != null) &&
          _laLoiThamSo(res.body)) {
        // Khung khóa: chỉ bỏ riêng reasoning_effort (bậc 1),
        // không đổi max_completion_tokens/bỏ temperature.
        final bacCuoi = cheDoKhungKhoa
            ? (reasoningEffort != null ? 1 : 0)
            : (reasoningEffort != null ? 2 : 1);
        if (bacThamSo < bacCuoi && soRequest < 3) {
          kiemHuy();
          bacThamSo++;
          continue;
        }
        if (maxTokens != null) {
          ghiLog(httpStatus: res.statusCode);
          if (cheDoKhungKhoa) {
            throw const AiException(
              'Nhà cung cấp từ chối tham số của lượt luận sâu '
              '(temperature/giới hạn độ dài) nên app dừng lượt '
              'này thay vì đổi tham số giữa chừng. Kiểm tra lại '
              'địa chỉ API và tên mô hình trong Cài đặt.',
            );
          }
          throw const AiException(
            'Nhà cung cấp không chấp nhận giới hạn độ dài trả '
            'lời (max_tokens/max_completion_tokens) nên app dừng '
            'để tránh chi phí không trần. Kiểm tra lại địa chỉ '
            'API và tên mô hình trong Cài đặt.',
          );
        }
      }
      final loiTamThoi = res.statusCode == 429 || res.statusCode >= 500;
      if (!cheDoKhungKhoa && loiTamThoi && !daThuLaiMang && soRequest < 3) {
        kiemHuy();
        daThuLaiMang = true;
        await Future<void>.delayed(_choThuLai(res));
        continue;
      }
      break;
    }
    final phanHoi = res;

    if (phanHoi.statusCode == 401 || phanHoi.statusCode == 403) {
      ghiLog(httpStatus: phanHoi.statusCode);
      throw const AiException(
        'Khóa API không đúng hoặc không có quyền truy cập. Kiểm tra lại Khóa API trong Cài đặt.',
      );
    }
    if (phanHoi.statusCode == 429) {
      ghiLog(httpStatus: phanHoi.statusCode);
      throw AiException(
        'API đang giới hạn lượt gọi (lỗi 429)${_chiTietLoi(phanHoi)} '
        'Chờ một lúc rồi thử lại.',
      );
    }
    if (phanHoi.statusCode >= 400) {
      ghiLog(httpStatus: phanHoi.statusCode);
      throw AiException(
        'API trả lỗi ${phanHoi.statusCode}${_chiTietLoi(phanHoi)}',
      );
    }

    // MT-03 lớp 1: chẩn đoán được thay vì "không nhận được nội
    // dung" chung chung. Thông báo tiếng Việt trước, mã sau.
    AiException loiChanDoan(String thongBao, String ma) =>
        AiException('$thongBao (Mã chẩn đoán: $ma)', maChanDoan: ma);
    const thongBaoBadShape =
        'Phản hồi trống hoặc không đúng chuẩn nên app không hiện '
        'được bài. Kiểm tra địa chỉ API và tên mô hình trong Cài đặt.';
    const thongBaoRefusal =
        'Nhà cung cấp từ chối câu hỏi này. Thử câu hỏi khác hoặc '
        'đổi mô hình trong Cài đặt.';

    if (phanHoi.bodyBytes.length > tranBodyLuot) {
      ghiLog(
        maChanDoan: AiMaChanDoan.badShape,
        httpStatus: phanHoi.statusCode,
        kieuContent: 'khac',
        doDaiContent: phanHoi.bodyBytes.length,
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(phanHoi.body) as Map<String, dynamic>;
    } catch (_) {
      ghiLog(
        maChanDoan: AiMaChanDoan.badShape,
        httpStatus: phanHoi.statusCode,
        kieuContent: 'khac',
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    // usage: token vào/ra nếu provider trả (chỉ số, vào log).
    // Số âm coi như không báo (N4), không vào log/sổ token.
    int? tokenVao;
    int? tokenRa;
    final usage = body['usage'];
    if (usage is Map) {
      int? so(Object? v) => v is int && v >= 0 ? v : null;
      tokenVao = so(usage['prompt_tokens']) ?? so(usage['input_tokens']);
      tokenRa = so(usage['completion_tokens']) ?? so(usage['output_tokens']);
    }
    // Báo usage thật cho nơi gọi cộng trần (luận sâu); callback
    // hỏng không làm hỏng lượt gọi.
    try {
      onUsage?.call(tokenVao, tokenRa);
    } catch (_) {}

    void ghiLogPhanHoi({
      String? maChanDoan,
      String? finishReason,
      bool coRefusal = false,
      String kieuContent = 'rong',
      int doDaiContent = 0,
    }) => ghiLog(
      maChanDoan: maChanDoan,
      httpStatus: phanHoi.statusCode,
      finishReason: finishReason,
      coRefusal: coRefusal,
      kieuContent: kieuContent,
      doDaiContent: doDaiContent,
      tokenVao: tokenVao,
      tokenRa: tokenRa,
    );

    final choices = body['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      ghiLogPhanHoi(maChanDoan: AiMaChanDoan.badShape);
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }
    final first = choices.first as Map;
    // N2: finish_reason là chuỗi tùy ý của provider — chuẩn
    // hóa về tập đóng ngay khi đọc, lạ/dài ghi 'khac', không
    // lưu/hiện nguyên văn vào nhật ký/màn log.
    final finishReason = chuanHoaFinishReason(
      first['finish_reason'] is String
          ? first['finish_reason'] as String
          : null,
    );
    final message = first['message'];
    if (message is! Map) {
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.badShape,
        finishReason: finishReason,
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    // refusal ở message hoặc finish_reason từ chối: không hiện
    // nguyên văn refusal của provider.
    final refusalTho = message['refusal'];
    final coRefusal =
        (refusalTho is String && refusalTho.trim().isNotEmpty) ||
        finishReason == 'content_filter' ||
        finishReason == 'refusal';
    if (coRefusal) {
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.refusal,
        finishReason: finishReason,
        coRefusal: true,
      );
      throw loiChanDoan(thongBaoRefusal, AiMaChanDoan.refusal);
    }

    // content: chuỗi thường (Kinh Dịch/Tarot/Kỳ Môn không đổi)
    // hoặc danh sách mảnh ghép theo allowlist text/output_text.
    // Mảnh refusal → AI-REFUSAL; mảnh reasoning/tool/annotation/
    // loại lạ → AI-BAD-SHAPE, không bao giờ ghép phần nghĩ thô.
    final contentTho = message['content'];
    final String kieuContent;
    final String content;
    if (contentTho is String) {
      kieuContent = contentTho.trim().isEmpty ? 'rong' : 'chuoi';
      content = contentTho;
    } else if (contentTho is List) {
      kieuContent = 'danh-sach-manh';
      final cacManh = <String>[];
      for (final manh in contentTho) {
        if (manh is! Map) {
          ghiLogPhanHoi(
            maChanDoan: AiMaChanDoan.badShape,
            finishReason: finishReason,
            kieuContent: kieuContent,
          );
          throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
        }
        final loai = manh['type'];
        if (loai == 'refusal') {
          ghiLogPhanHoi(
            maChanDoan: AiMaChanDoan.refusal,
            finishReason: finishReason,
            coRefusal: true,
            kieuContent: kieuContent,
          );
          throw loiChanDoan(thongBaoRefusal, AiMaChanDoan.refusal);
        }
        if (loai != 'text' && loai != 'output_text') {
          ghiLogPhanHoi(
            maChanDoan: AiMaChanDoan.badShape,
            finishReason: finishReason,
            kieuContent: kieuContent,
          );
          throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
        }
        final chu = manh['text'];
        if (chu is! String) {
          ghiLogPhanHoi(
            maChanDoan: AiMaChanDoan.badShape,
            finishReason: finishReason,
            kieuContent: kieuContent,
          );
          throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
        }
        cacManh.add(chu);
      }
      content = cacManh.join();
    } else if (contentTho == null) {
      kieuContent = 'rong';
      content = '';
    } else {
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.badShape,
        finishReason: finishReason,
        kieuContent: 'khac',
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    if (content.length > tranContentKyTu) {
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.badShape,
        finishReason: finishReason,
        kieuContent: kieuContent,
        doDaiContent: content.length,
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    // Hết giới hạn độ dài: content rỗng (model suy luận đốt hết
    // trần vào phần nghĩ) khác bài bị cắt cụt; cả hai không hiện
    // bài dở và nơi gọi không thử lại cùng trần.
    if (finishReason == 'length') {
      if (content.trim().isEmpty) {
        ghiLogPhanHoi(
          maChanDoan: AiMaChanDoan.emptyLength,
          finishReason: finishReason,
          kieuContent: kieuContent,
          doDaiContent: content.length,
        );
        throw loiChanDoan(
          'Mô hình dùng hết giới hạn độ dài cho phần suy nghĩ nên '
          'chưa viết được bài, dù app đã xin giới hạn cao và giảm '
          'phần suy luận. Hãy đổi sang mô hình thường trong '
          'Cài đặt rồi thử lại.',
          AiMaChanDoan.emptyLength,
        );
      }
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.truncated,
        finishReason: finishReason,
        kieuContent: kieuContent,
        doDaiContent: content.length,
      );
      throw loiChanDoan(
        'Bài bị cắt cụt vì hết giới hạn độ dài nên app không hiện '
        'bài dở, dù app đã xin giới hạn cao. Hãy đổi sang mô '
        'hình thường trong Cài đặt rồi thử lại.',
        AiMaChanDoan.truncated,
      );
    }

    if (content.trim().isEmpty) {
      ghiLogPhanHoi(
        maChanDoan: AiMaChanDoan.badShape,
        finishReason: finishReason,
        kieuContent: kieuContent,
        doDaiContent: content.length,
      );
      throw loiChanDoan(thongBaoBadShape, AiMaChanDoan.badShape);
    }

    // N4: lượt thành công KHÔNG ghi nhật ký, tránh đẩy bản ghi
    // lỗi cần khoanh vùng ra khỏi trần 20 bản ghi.
    return content;
  }

  /// Gửi request và đọc body dạng stream có trần [tranBodyByte]
  /// (phản biện 2014 N3): vượt trần thì hủy đăng ký stream ngay
  /// và chỉ giữ trần+1 byte đầu làm dấu vượt, thay vì tải trọn
  /// body nhiều MB vào bộ nhớ rồi mới kiểm. Body lỗi HTTP bị
  /// cắt ở trần vẫn đủ cho nhận diện lỗi tham số/chi tiết ngắn;
  /// body thành công vượt trần bị nhánh AI-BAD-SHAPE chặn như cũ.
  Future<http.Response> _guiDocBodyCoTran(
    Uri uri,
    String body,
    int tranBody, {
    bool followRedirects = false,
  }) async {
    final yeuCau = http.Request('POST', uri)
      ..followRedirects = followRedirects
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      })
      ..body = body;
    final streamed = await _client.send(yeuCau);
    final bytes = <int>[];
    await for (final manh in streamed.stream) {
      final conLai = tranBody + 1 - bytes.length;
      if (manh.length >= conLai) {
        bytes.addAll(manh.sublist(0, conLai));
        break; // hủy stream: không đọc phần còn lại
      }
      bytes.addAll(manh);
    }
    return http.Response.bytes(
      bytes,
      streamed.statusCode,
      headers: streamed.headers,
      request: yeuCau,
    );
  }

  /// Body lỗi 400 có phải do nhà cung cấp từ chối
  /// temperature/max_tokens/max_completion_tokens/
  /// reasoning_effort không (B3 + MT-03 lớp 2).
  bool _laLoiThamSo(String body) {
    final b = body.toLowerCase();
    return b.contains('temperature') ||
        b.contains('max_tokens') ||
        b.contains('max_completion_tokens') ||
        b.contains('max tokens') ||
        b.contains('reasoning_effort') ||
        b.contains('reasoning effort') ||
        b.contains('unsupported parameter') ||
        b.contains('unknown parameter') ||
        b.contains('unrecognized');
  }

  /// Thời gian chờ thử lại: tôn trọng Retry-After (giây) nhưng kẹp
  /// tối đa 5 giây để không treo UI; không có header thì [retryDelay].
  Duration _choThuLai(http.Response res) {
    final giay = int.tryParse(res.headers['retry-after'] ?? '');
    if (giay == null || giay < 0) return retryDelay;
    return Duration(seconds: giay > 5 ? 5 : giay);
  }

  /// Chi tiết lỗi từ body (error.message) để người dùng biết nguyên nhân
  /// thay vì chỉ mã số (mục nhỏ 23). Cắt ngắn và gỡ API key nếu server
  /// lỡ echo lại.
  String _chiTietLoi(http.Response res) {
    try {
      final j = jsonDecode(res.body);
      String? msg;
      if (j is Map) {
        final err = j['error'];
        if (err is Map && err['message'] is String) {
          msg = err['message'] as String;
        } else if (j['message'] is String) {
          msg = j['message'] as String;
        }
      }
      if (msg == null || msg.trim().isEmpty) return '.';
      var sach = msg.trim().replaceAll(apiKey, '***');
      if (sach.length > 200) sach = '${sach.substring(0, 200)}…';
      return ': $sach.';
    } catch (_) {
      return '.';
    }
  }

  void close() => _client.close();
}
