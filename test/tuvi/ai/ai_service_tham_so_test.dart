import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/ai/ai_service.dart';

/// C4/B3 (phản biện 15/12/2026): AiService temperature/max_tokens
/// tùy chọn + đường lui giữ trần (max_completion_tokens) + cờ hủy
/// chặn thử lại nền. File riêng không có testWidgets để HTTP thật
/// tới HttpServer local không bị mock 400 của
/// TestWidgetsFlutterBinding.
void main() {
  late HttpServer server;
  late String baseUrl;
  late List<Map<String, dynamic>> bodies;
  var tuChoiThamSo = false;
  var tuChoiTran = false;
  var tuChoiReasoning = false;
  var loi500SauReasoning = false;
  var loi500 = false;

  setUp(() async {
    bodies = [];
    tuChoiThamSo = false;
    tuChoiTran = false;
    tuChoiReasoning = false;
    loi500SauReasoning = false;
    loi500 = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://127.0.0.1:${server.port}/v1';
    server.listen((req) async {
      final raw = await utf8.decoder.bind(req).join();
      bodies.add(jsonDecode(raw) as Map<String, dynamic>);
      req.response.headers.contentType = ContentType.json;
      final b = bodies.last;
      if (loi500 ||
          (loi500SauReasoning && !b.containsKey('reasoning_effort'))) {
        req.response.statusCode = 500;
        req.response.write('{"error":{"message":"server error"}}');
      } else if (tuChoiTran &&
          (b.containsKey('temperature') ||
              b.containsKey('max_tokens') ||
              b.containsKey('max_completion_tokens'))) {
        req.response.statusCode = 400;
        req.response.write(
          '{"error":{"message":"unsupported parameter: max_tokens"}}',
        );
      } else if (tuChoiReasoning && b.containsKey('reasoning_effort')) {
        req.response.statusCode = 400;
        req.response.write(
          '{"error":{"message":"unsupported parameter: reasoning_effort"}}',
        );
      } else if (tuChoiThamSo && b.containsKey('temperature')) {
        req.response.statusCode = 400;
        req.response.write(
          '{"error":{"message":"unsupported parameter: temperature"}}',
        );
      } else {
        req.response.write('{"choices":[{"message":{"content":"OK"}}]}');
      }
      await req.response.close();
    });
  });
  tearDown(() => server.close(force: true));

  test('truyền temperature/max_tokens thì gửi đúng hai tham số', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat(
      [
        {'role': 'user', 'content': 'hỏi'},
      ],
      temperature: 0.3,
      maxTokens: 1200,
    );
    expect(out, 'OK');
    expect(bodies.single['temperature'], 0.3);
    expect(bodies.single['max_tokens'], 1200);
  });

  test('không truyền tham số: body giữ nguyên như cũ', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    await svc.chat([
      {'role': 'user', 'content': 'hỏi'},
    ]);
    expect(bodies.single.containsKey('temperature'), isFalse);
    expect(bodies.single.containsKey('max_tokens'), isFalse);
  });

  test('B3: từ chối tham số → max_completion_tokens giữ trần', () async {
    tuChoiThamSo = true;
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat(
      [
        {'role': 'user', 'content': 'hỏi'},
      ],
      temperature: 0.3,
      maxTokens: 1200,
    );
    expect(out, 'OK');
    expect(bodies, hasLength(2));
    expect(bodies.last.containsKey('temperature'), isFalse);
    expect(bodies.last.containsKey('max_tokens'), isFalse);
    expect(bodies.last['max_completion_tokens'], 1200);
  });

  test('B3: từ chối cả hai tên trần → báo lỗi, không gọi không trần', () async {
    tuChoiTran = true;
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat(
        [
          {'role': 'user', 'content': 'hỏi'},
        ],
        temperature: 0.3,
        maxTokens: 1200,
      ),
      throwsA(
        isA<AiException>().having(
          (e) => e.message,
          'message',
          contains('không trần'),
        ),
      ),
    );
    // Đúng 2 request, request nào cũng mang trần đầu ra.
    expect(bodies, hasLength(2));
    for (final b in bodies) {
      expect(
        b.containsKey('max_tokens') || b.containsKey('max_completion_tokens'),
        isTrue,
      );
    }
  });

  test('B3: hủy chặn thử lại nền sau lỗi 500', () async {
    loi500 = true;
    var soLanKiemHuy = 0;
    final svc = AiService(
      baseUrl: baseUrl,
      apiKey: 'k',
      model: 'm',
      retryDelay: Duration.zero,
    );
    await expectLater(
      svc.chat(
        [
          {'role': 'user', 'content': 'hỏi'},
        ],
        temperature: 0.3,
        maxTokens: 1200,
        // Lần kiểm đầu (trước request 1) chưa hủy; sau đó đã hủy.
        daHuy: () => soLanKiemHuy++ > 0,
      ),
      throwsA(
        isA<AiException>().having(
          (e) => e.message,
          'message',
          contains('Đã hủy'),
        ),
      ),
    );
    expect(bodies, hasLength(1));
  });

  test('m1 audit: baseUrl chứa userinfo bị từ chối, không gọi', () async {
    final svc = AiService(
      baseUrl: 'https://user:pass@api.example.com/v1',
      apiKey: 'k',
      model: 'm',
    );
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'hỏi'},
      ]),
      throwsA(
        isA<AiException>().having(
          (e) => e.message,
          'message',
          contains('user:pass@'),
        ),
      ),
    );
    expect(bodies, isEmpty);
  });

  test('MT-03 lớp 2: reasoning_effort instant gửi kèm trần 3000', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat(
      [
        {'role': 'user', 'content': 'hỏi'},
      ],
      temperature: 0.3,
      maxTokens: 3000,
      reasoningEffort: 'instant',
    );
    expect(out, 'OK');
    expect(bodies.single['reasoning_effort'], 'instant');
    expect(bodies.single['max_tokens'], 3000);
    expect(bodies.single['temperature'], 0.3);
  });

  test('MT-03 lớp 2: từ chối reasoning_effort → bỏ riêng nó, giữ trần',
      () async {
    tuChoiReasoning = true;
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat(
      [
        {'role': 'user', 'content': 'hỏi'},
      ],
      temperature: 0.3,
      maxTokens: 3000,
      reasoningEffort: 'instant',
    );
    expect(out, 'OK');
    expect(bodies, hasLength(2));
    expect(bodies.last.containsKey('reasoning_effort'), isFalse);
    expect(bodies.last['max_tokens'], 3000);
    expect(bodies.last['temperature'], 0.3);
  });

  test('MT-03 lớp 2: từ chối reasoning + temperature → '
      'max_completion_tokens, tối đa 3 request', () async {
    tuChoiReasoning = true;
    tuChoiThamSo = true;
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    final out = await svc.chat(
      [
        {'role': 'user', 'content': 'hỏi'},
      ],
      temperature: 0.3,
      maxTokens: 3000,
      reasoningEffort: 'instant',
    );
    expect(out, 'OK');
    expect(bodies, hasLength(3));
    expect(bodies.last.containsKey('reasoning_effort'), isFalse);
    expect(bodies.last.containsKey('temperature'), isFalse);
    expect(bodies.last['max_completion_tokens'], 3000);
  });

  test('MT-03 lớp 2: đường lui + lỗi mạng không vượt 3 request/lượt',
      () async {
    // Request 1 bị từ chối reasoning_effort, request 2-3 lỗi
    // 500: trần 3 request/lượt chặn thử lại mạng tiếp theo,
    // giữ tổng tối đa 6 request cho hai lượt Tử Vi.
    tuChoiReasoning = true;
    loi500SauReasoning = true;
    final svc = AiService(
      baseUrl: baseUrl,
      apiKey: 'k',
      model: 'm',
      retryDelay: Duration.zero,
    );
    await expectLater(
      svc.chat(
        [
          {'role': 'user', 'content': 'hỏi'},
        ],
        temperature: 0.3,
        maxTokens: 3000,
        reasoningEffort: 'instant',
      ),
      throwsA(isA<AiException>()),
    );
    expect(bodies, hasLength(3));
  });

  test('B3: đã hủy từ đầu → không gửi request nào', () async {
    final svc = AiService(baseUrl: baseUrl, apiKey: 'k', model: 'm');
    await expectLater(
      svc.chat([
        {'role': 'user', 'content': 'hỏi'},
      ], daHuy: () => true),
      throwsA(isA<AiException>()),
    );
    expect(bodies, isEmpty);
  });
}
