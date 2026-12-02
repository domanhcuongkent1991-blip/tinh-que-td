import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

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
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String apiKey;
  final String model;
  final Duration timeout;
  final http.Client _client;

  /// Gửi [messages] và trả về nội dung trả lời.
  ///
  /// Ném [AiException] với message tiếng Việt khi: chưa cấu hình, lỗi 401/403,
  /// timeout, lỗi mạng, hoặc response không có nội dung.
  Future<String> chat(List<Map<String, String>> messages) async {
    if (baseUrl.trim().isEmpty) {
      throw const AiException(
          'Chưa cấu hình địa chỉ API. Vào Cài đặt để điền Base URL.');
    }
    if (apiKey.trim().isEmpty) {
      throw const AiException(
          'Chưa có API key. Vào Cài đặt để điền key của bạn.');
    }
    if (model.trim().isEmpty) {
      throw const AiException(
          'Chưa chọn model. Vào Cài đặt để điền tên model.');
    }

    final url = '${baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}/chat/completions';
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const AiException('Địa chỉ API không hợp lệ.');
    }
    // Key được gửi kèm mọi request → bắt buộc HTTPS, trừ server chạy local
    // (Ollama/LM Studio...). HTTP thường sẽ lộ key trên đường truyền.
    final laLocalhost = uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '::1' ||
        uri.host == '[::1]';
    if (uri.scheme != 'https' && !(uri.scheme == 'http' && laLocalhost)) {
      throw const AiException(
          'Địa chỉ API phải bắt đầu bằng https:// (chỉ localhost được dùng http://).');
    }

    late http.Response res;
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
          'Quá thời gian chờ phản hồi. Kiểm tra mạng hoặc thử lại.');
    } catch (e) {
      throw AiException('Không gọi được API: $e');
    }

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw const AiException(
          'API key không đúng hoặc không có quyền truy cập. Kiểm tra lại key.');
    }
    if (res.statusCode >= 400) {
      throw AiException('API trả lỗi ${res.statusCode}.');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw const AiException('Phản hồi từ API không đúng định dạng.');
    }

    final choices = body['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AiException('Không nhận được nội dung — thử lại.');
    }
    final first = choices.first;
    if (first is! Map) {
      throw const AiException('Không nhận được nội dung — thử lại.');
    }
    final message = first['message'];
    if (message is! Map) {
      throw const AiException('Không nhận được nội dung — thử lại.');
    }
    final content = message['content'];
    if (content is! String || content.trim().isEmpty) {
      throw const AiException('Không nhận được nội dung — thử lại.');
    }
    return content;
  }

  void close() => _client.close();
}
