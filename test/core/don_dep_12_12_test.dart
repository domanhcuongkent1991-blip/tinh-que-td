import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/disclaimer/first_launch_gate.dart';
import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

/// Test chuyến dọn dẹp 12/12/2026 — mục nhỏ 9, 14, 16, 23, 24, 25.
void main() {
  group('mục 14: phân tích số lá nhập tay', () {
    test('trống/chữ/0/âm → null (UI báo lỗi, không kẹp lặng lẽ)', () {
      expect(phanTichSoLaNhap(''), isNull);
      expect(phanTichSoLaNhap('  '), isNull);
      expect(phanTichSoLaNhap('abc'), isNull);
      expect(phanTichSoLaNhap('0'), isNull);
      expect(phanTichSoLaNhap('-3'), isNull);
    });

    test('số hợp lệ giữ nguyên, kể cả > trần để UI báo số thực rút', () {
      expect(phanTichSoLaNhap('1'), 1);
      expect(phanTichSoLaNhap(' 3 '), 3);
      expect(phanTichSoLaNhap('15'), 15);
    });
  });

  group('mục 16: lọc bộ bài trùng id', () {
    TarotDeck bo(String id, String ten) => TarotDeck(
      id: id,
      ten: ten,
      tacGia: '',
      nguon: '',
      license: '',
      tieuLe: '',
      anhLung: '',
      kichThuocRong: 0,
      kichThuocCao: 0,
      cards: const [],
      isBundled: false,
    );

    test('bộ tự thêm trùng id bộ đóng gói/trùng nhau bị loại, giữ bản đầu', () {
      final dongGoi = [bo('rws', 'Đóng gói')];
      final tuThem = [
        bo('rws', 'Tự thêm trùng'),
        bo('moi', 'Mới'),
        bo('moi', 'Mới trùng'),
      ];
      final loc = locBoTrungId(dongGoi, tuThem);
      expect(loc.map((d) => d.ten), ['Mới']);
    });
  });

  group('mục 24: chuẩn hóa Base URL', () {
    test('cắt đuôi /chat/completions dán thừa, query/fragment, / cuối', () {
      expect(
        AiService.chuanHoaBaseUrl(
          'https://api.example.com/v1/chat/completions',
        ),
        'https://api.example.com/v1',
      );
      expect(
        AiService.chuanHoaBaseUrl('https://api.example.com/v1/'),
        'https://api.example.com/v1',
      );
      expect(
        AiService.chuanHoaBaseUrl('https://api.example.com/v1?x=1#frag'),
        'https://api.example.com/v1',
      );
      expect(
        AiService.chuanHoaBaseUrl(
          'https://api.example.com/v1/chat/completions/',
        ),
        'https://api.example.com/v1',
      );
    });
  });

  group('mục 23/25: retry, body lỗi, không lộ endpoint/key', () {
    AiService svc(http.Client client) => AiService(
      baseUrl: 'https://api.example.com/v1/chat/completions',
      apiKey: 'k-bi-mat',
      model: 'm',
      retryDelay: Duration.zero,
      client: client,
    );

    test(
      '429 lần đầu → thử lại 1 lần rồi thành công; URL không nhân đôi đuôi',
      () async {
        var lan = 0;
        Uri? uriCuoi;
        final client = MockClient((req) async {
          lan++;
          uriCuoi = req.url;
          if (lan == 1) {
            return http.Response(
              jsonEncode({
                'error': {'message': 'rate limited'},
              }),
              429,
            );
          }
          return http.Response(
            '{"choices":[{"message":{"content":"OK"}}]}',
            200,
          );
        });
        final out = await svc(client).chat([
          {'role': 'user', 'content': 'x'},
        ]);
        expect(out, 'OK');
        expect(lan, 2);
        expect(uriCuoi!.path, '/v1/chat/completions');
      },
    );

    test(
      '5xx cả 2 lần → lỗi kèm chi tiết body, key bị gỡ khỏi thông điệp',
      () async {
        var lan = 0;
        final client = MockClient((req) async {
          lan++;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'error': {'message': 'hỏng với key k-bi-mat'},
              }),
            ),
            500,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        await expectLater(
          svc(client).chat([
            {'role': 'user', 'content': 'x'},
          ]),
          throwsA(
            isA<AiException>()
                .having((e) => e.message, 'message', contains('500'))
                .having((e) => e.message, 'message', contains('hỏng'))
                .having(
                  (e) => e.message,
                  'message',
                  isNot(contains('k-bi-mat')),
                ),
          ),
        );
        expect(lan, 2);
      },
    );

    test('lỗi mạng → thông điệp chung, không kèm URL endpoint', () async {
      var lan = 0;
      final client = MockClient((req) async {
        lan++;
        throw http.ClientException('Failed host lookup', req.url);
      });
      await expectLater(
        svc(client).chat([
          {'role': 'user', 'content': 'x'},
        ]),
        throwsA(
          isA<AiException>().having(
            (e) => e.message,
            'message',
            isNot(contains('api.example.com')),
          ),
        ),
      );
      expect(lan, 2);
    });

    // Bug N2 soát 12/12: lỗi TLS/IO cấp thấp không phải
    // ClientException từng thoát thô ra dialog kèm host endpoint.
    for (final (ten, loi) in <(String, Object)>[
      (
        'HandshakeException',
        HandshakeException(
          'Handshake error in client (OS Error: '
          'CERTIFICATE_VERIFY_FAILED, host: api.example.com)',
        ),
      ),
      (
        'SocketException',
        const SocketException('Failed host lookup: api.example.com'),
      ),
    ]) {
      test(
        '$ten → thông điệp chung, thử lại 1 lần, không lộ host/chi tiết gốc',
        () async {
          var lan = 0;
          final client = MockClient((req) async {
            lan++;
            throw loi;
          });
          await expectLater(
            svc(client).chat([
              {'role': 'user', 'content': 'x'},
            ]),
            throwsA(
              isA<AiException>()
                  .having(
                    (e) => e.message,
                    'message',
                    contains('Không gọi được API'),
                  )
                  .having(
                    (e) => e.message,
                    'message',
                    isNot(contains('api.example.com')),
                  )
                  .having(
                    (e) => e.message,
                    'message',
                    isNot(contains('CERTIFICATE')),
                  ),
            ),
          );
          expect(lan, 2, reason: 'lỗi mạng được thử lại 1 lần như mục 23');
        },
      );
    }

    test('400 không thử lại', () async {
      var lan = 0;
      final client = MockClient((req) async {
        lan++;
        return http.Response(
          jsonEncode({
            'error': {'message': 'bad request'},
          }),
          400,
        );
      });
      await expectLater(
        svc(client).chat([
          {'role': 'user', 'content': 'x'},
        ]),
        throwsA(isA<AiException>()),
      );
      expect(lan, 1);
    });
  });

  group('mục 9: màn chào lần đầu', () {
    testWidgets('nhắc đủ Tarot/Kỳ Môn và bấm đồng ý vào được app', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        const MaterialApp(home: FirstLaunchGate(child: Text('TRONG APP'))),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Tarot'), findsWidgets);
      expect(find.textContaining('Kỳ Môn'), findsWidgets);
      await tester.ensureVisible(find.text('Đồng ý và bắt đầu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đồng ý và bắt đầu'));
      await tester.pumpAndSettle();
      expect(find.text('TRONG APP'), findsOneWidget);
    });
  });
}
