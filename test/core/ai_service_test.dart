import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/ai/ai_service.dart';

/// Task 10 — AiService (OpenAI-compatible). Test dùng HttpServer thật 127.0.0.1.
void main() {
  late HttpServer server;
  late String baseUrl;
  int status = 200;
  String body = '{"choices":[{"message":{"content":"OK"}}]}';
  Duration delay = Duration.zero;

  setUp(() async {
    status = 200;
    body = '{"choices":[{"message":{"content":"OK"}}]}';
    delay = Duration.zero;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://127.0.0.1:${server.port}/v1';
    server.listen((req) async {
      await req.drain();
      if (delay > Duration.zero) await Future.delayed(delay);
      req.response.statusCode = status;
      req.response.headers.contentType = ContentType.json;
      req.response.write(body);
      await req.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test('200 + choices[0].message.content → trả về "OK"', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat([
      {'role': 'user', 'content': 'xin chào'},
    ]);
    expect(out, 'OK');
  });

  test('401 → AiException nói khóa API không đúng', () async {
    status = 401;
    body = '{"error":{"message":"invalid api key"}}';
    final svc = AiService(baseUrl: baseUrl, apiKey: 'sai', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(
        isA<AiException>().having(
          (e) => e.message,
          'message',
          contains('Khóa API'),
        ),
      ),
    );
  });

  test('body rỗng choices → exception "không nhận được nội dung"', () async {
    body = '{"choices":[]}';
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(
        isA<AiException>().having(
          (e) => e.message.toLowerCase(),
          'message',
          contains('không nhận được nội dung'),
        ),
      ),
    );
  });

  test('content rỗng → exception "không nhận được nội dung"', () async {
    body = '{"choices":[{"message":{"content":""}}]}';
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(
        isA<AiException>().having(
          (e) => e.message.toLowerCase(),
          'message',
          contains('không nhận được nội dung'),
        ),
      ),
    );
  });

  test('timeout → exception tiếng Việt', () async {
    delay = const Duration(seconds: 3);
    final svc = AiService(
      baseUrl: baseUrl,
      apiKey: 'k',
      model: 'm',
      timeout: const Duration(milliseconds: 300),
    );
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(isA<AiException>()),
    );
  });

  test('mạng lỗi (server đã đóng) → exception tiếng Việt', () async {
    final badUrl = 'http://127.0.0.1:1/v1';
    final svc = AiService(baseUrl: badUrl, apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(isA<AiException>()),
    );
  });

  test(
    'body gửi đi đúng: model + messages + stream false, header Bearer',
    () async {
      // Server riêng để bắt payload + header (listener setUp đã chiếm server này).
      final srv = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => srv.close(force: true));

      Map<String, dynamic>? capturedBody;
      String? capturedAuth;
      String? capturedContentType;
      String? capturedPath;

      srv.listen((req) async {
        capturedPath = req.uri.path;
        capturedAuth = req.headers.value('authorization');
        capturedContentType = req.headers.value('content-type');
        final raw = await utf8.decoder.bind(req).join();
        capturedBody = jsonDecode(raw) as Map<String, dynamic>;
        req.response.statusCode = 200;
        req.response.write('{"choices":[{"message":{"content":"OK"}}]}');
        await req.response.close();
      });

      final svc = AiService(
        baseUrl: 'http://127.0.0.1:${srv.port}/v1',
        apiKey: 'sk-secret',
        model: 'my-model',
      );
      await svc.chat([
        {'role': 'system', 'content': 'bạn là chuyên gia'},
        {'role': 'user', 'content': 'xin chào'},
      ]);

      expect(capturedPath, '/v1/chat/completions');
      expect(capturedAuth, 'Bearer sk-secret');
      expect(capturedContentType, contains('application/json'));
      expect(capturedBody!['model'], 'my-model');
      expect(capturedBody!['stream'], isFalse);
      final msgs = capturedBody!['messages'] as List;
      expect(msgs.length, 2);
      expect((msgs.first as Map)['role'], 'system');
      expect((msgs.last as Map)['content'], 'xin chào');
    },
  );

  test('model rỗng → exception (chưa cấu hình)', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: '');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(isA<AiException>()),
    );
  });

  test('baseUrl rỗng → exception (chưa cấu hình)', () async {
    final svc = AiService(baseUrl: '', apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(isA<AiException>()),
    );
  });

  test('http:// tới host công khai → chặn để không lộ API key', () async {
    final svc = AiService(
      baseUrl: 'http://api.example.com/v1',
      apiKey: 'k',
      model: 'm',
    );
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'x'},
      ]),
      throwsA(
        isA<AiException>().having(
          (e) => e.message,
          'message',
          contains('https://'),
        ),
      ),
    );
  });

  test('localhost http:// vẫn được phép (model chạy local)', () async {
    // Server test đã bind 127.0.0.1 → chứng minh rule không chặn local.
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat([
      {'role': 'user', 'content': 'x'},
    ]);
    expect(out, 'OK');
  });
}
