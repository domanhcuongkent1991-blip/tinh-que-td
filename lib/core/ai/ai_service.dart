import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Dòng nhắc riêng tư hiện cạnh nút AI (mục nhỏ 25).
const String kNhacRiengTuAI =
    'Câu hỏi và nội dung quẻ/bài/bàn sẽ được gửi tới địa chỉ API '
    'bạn đã cấu hình trong Cài đặt.';

/// Lỗi gọi AI — message tiếng Việt để hiện thẳng cho người dùng.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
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
  }) : _client = client ?? http.Client();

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
  /// Ném [AiException] với message tiếng Việt khi: chưa cấu hình, lỗi 401/403,
  /// timeout, lỗi mạng, hoặc response không có nội dung.
  Future<String> chat(List<Map<String, String>> messages) async {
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

    // Thử tối đa 2 lần: lỗi 429/5xx hoặc lỗi mạng được thử lại 1 lần
    // sau retryDelay (mục nhỏ 23). Timeout không thử lại (đã chờ đủ lâu).
    http.Response? res;
    for (var lan = 0; lan < 2; lan++) {
      try {
        res = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $apiKey',
              },
              body: jsonEncode({
                'model': model,
                'messages': messages,
                'stream': false,
              }),
            )
            .timeout(timeout);
      } on TimeoutException {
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
        if (lan == 0) {
          await Future<void>.delayed(retryDelay);
          continue;
        }
        // Không kèm chi tiết lỗi gốc: nó có thể chứa URL endpoint
        // người dùng cấu hình (mục nhỏ 25).
        throw const AiException(
          'Không gọi được API. Kiểm tra mạng và địa chỉ API '
          'trong Cài đặt rồi thử lại.',
        );
      }
      final loiTamThoi = res.statusCode == 429 || res.statusCode >= 500;
      if (loiTamThoi && lan == 0) {
        await Future<void>.delayed(_choThuLai(res));
        continue;
      }
      break;
    }
    final phanHoi = res!;

    if (phanHoi.statusCode == 401 || phanHoi.statusCode == 403) {
      throw const AiException(
        'Khóa API không đúng hoặc không có quyền truy cập. Kiểm tra lại Khóa API trong Cài đặt.',
      );
    }
    if (phanHoi.statusCode == 429) {
      throw AiException(
        'API đang giới hạn lượt gọi (lỗi 429)${_chiTietLoi(phanHoi)} '
        'Chờ một lúc rồi thử lại.',
      );
    }
    if (phanHoi.statusCode >= 400) {
      throw AiException(
        'API trả lỗi ${phanHoi.statusCode}${_chiTietLoi(phanHoi)}',
      );
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(phanHoi.body) as Map<String, dynamic>;
    } catch (_) {
      throw const AiException(
        'Phản hồi từ API không đúng định dạng. Thử lại sau ít phút.',
      );
    }

    final choices = body['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AiException('Không nhận được nội dung. Thử lại sau ít phút.');
    }
    final first = choices.first;
    if (first is! Map) {
      throw const AiException('Không nhận được nội dung. Thử lại sau ít phút.');
    }
    final message = first['message'];
    if (message is! Map) {
      throw const AiException('Không nhận được nội dung. Thử lại sau ít phút.');
    }
    final content = message['content'];
    if (content is! String || content.trim().isEmpty) {
      throw const AiException('Không nhận được nội dung. Thử lại sau ít phút.');
    }
    return content;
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
