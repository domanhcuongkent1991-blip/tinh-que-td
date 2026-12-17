import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/ai/ai_chan_doan_log.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/settings/ai_chan_doan_log_page.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_du_lieu.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_luan_giai.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// MT-03 lớp 1 + lớp 3: chẩn đoán finish_reason/refusal/kiểu
/// content/usage, ghép mảnh allowlist, log metadata allowlist,
/// không thử lại cùng trần ở Tử Vi. Lớp 2 đã mở sau đo
/// mercury-3 thật 15/12/2026 (trần 3.000 + reasoning_effort
/// instant, test tham số ở ai_service_tham_so_test).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final nhatKy = <AiChanDoanBanGhi>[];

  AiService svcTraVe(String body, {int status = 200}) => AiService(
    baseUrl: 'https://api.example.com/v1',
    apiKey: 'khoa-bi-mat-test',
    model: 'model-test',
    retryDelay: Duration.zero,
    client: MockClient(
      (_) async => http.Response(
        body,
        status,
        headers: {'content-type': 'application/json'},
      ),
    ),
    ghiNhatKy: (b) async => nhatKy.add(b),
  );

  String phanHoi({
    Object? content = 'Bài luận mẫu.',
    String finish = 'stop',
    Object? refusal,
    bool coUsage = true,
  }) => jsonEncode({
    'choices': [
      {
        'finish_reason': finish,
        'message': {
          'role': 'assistant',
          'content': content,
          'refusal': ?refusal,
        },
      },
    ],
    if (coUsage) 'usage': {'prompt_tokens': 2677, 'completion_tokens': 1200},
  });

  Future<AiException> loiCua(AiService svc) async {
    try {
      await svc.chat([
        {'role': 'user', 'content': 'câu hỏi riêng tư không vào log'},
      ]);
    } on AiException catch (e) {
      return e;
    }
    fail('Phải ném AiException');
  }

  setUp(() {
    nhatKy.clear();
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'length + content rỗng → AI-EMPTY-LENGTH, tiếng Việt trước mã',
    () async {
      final e = await loiCua(svcTraVe(phanHoi(content: '', finish: 'length')));
      expect(e.maChanDoan, AiMaChanDoan.emptyLength);
      expect(e.message, startsWith('Mô hình dùng hết giới hạn độ dài'));
      expect(e.message, endsWith('(Mã chẩn đoán: AI-EMPTY-LENGTH)'));
      expect(nhatKy.single.maChanDoan, AiMaChanDoan.emptyLength);
      expect(nhatKy.single.finishReason, 'length');
      expect(nhatKy.single.tokenVao, 2677);
      expect(nhatKy.single.tokenRa, 1200);
      expect(nhatKy.single.soRequest, 1);
    },
  );

  test('usage âm coi như không báo ở attempt/onUsage (N4)', () async {
    final body = jsonEncode({
      'choices': [
        {
          'finish_reason': 'stop',
          'message': {'role': 'assistant', 'content': 'Bài luận mẫu.'},
        },
      ],
      'usage': {'prompt_tokens': -99999, 'completion_tokens': -1},
    });
    final attempts = <AiAttemptUsage>[];
    (int?, int?)? usageBao;
    final noiDung = await svcTraVe(body).chat(
      [
        {'role': 'user', 'content': 'câu hỏi'},
      ],
      onAttemptUsage: attempts.add,
      onUsage: (vao, ra) => usageBao = (vao, ra),
    );
    expect(noiDung, 'Bài luận mẫu.');
    expect(attempts.single.tokenVao, isNull);
    expect(attempts.single.tokenRa, isNull);
    expect(usageBao, (null, null));
  });

  test('length + content dở → AI-TRUNCATED, không trả bài dở', () async {
    final e = await loiCua(
      svcTraVe(phanHoi(content: '{"tongQuan": [', finish: 'length')),
    );
    expect(e.maChanDoan, AiMaChanDoan.truncated);
    expect(e.message, contains('bị cắt cụt'));
  });

  test('refusal ở message → AI-REFUSAL, không lộ nguyên văn', () async {
    final e = await loiCua(
      svcTraVe(phanHoi(content: '', refusal: 'NGUYEN-VAN-REFUSAL-XYZ')),
    );
    expect(e.maChanDoan, AiMaChanDoan.refusal);
    expect(e.message, isNot(contains('NGUYEN-VAN-REFUSAL-XYZ')));
    expect(nhatKy.single.coRefusal, isTrue);
    expect(jsonEncode(nhatKy.single.toJson()), isNot(contains('XYZ')));
  });

  test('finish content_filter → AI-REFUSAL', () async {
    final e = await loiCua(
      svcTraVe(phanHoi(content: '', finish: 'content_filter')),
    );
    expect(e.maChanDoan, AiMaChanDoan.refusal);
  });

  test('choices rỗng/sai dạng → AI-BAD-SHAPE', () async {
    for (final body in [
      '{"choices":[]}',
      '{"choices":{}}',
      '{"choices":[{"message":{}}]}',
      'không phải json',
    ]) {
      nhatKy.clear();
      final e = await loiCua(svcTraVe(body));
      expect(e.maChanDoan, AiMaChanDoan.badShape, reason: body);
    }
  });

  test('content mảnh text/output_text hợp lệ → ghép đúng', () async {
    final out =
        await svcTraVe(
          phanHoi(
            content: [
              {'type': 'text', 'text': 'Phần một. '},
              {'type': 'output_text', 'text': 'Phần hai.'},
            ],
          ),
        ).chat([
          {'role': 'user', 'content': 'x'},
        ]);
    expect(out, 'Phần một. Phần hai.');
    // N4: lượt thành công không ghi nhật ký.
    expect(nhatKy, isEmpty);
  });

  test(
    'mảnh lẫn reasoning/tool/annotation/lạ → AI-BAD-SHAPE không ghép',
    () async {
      for (final loai in ['reasoning', 'tool_call', 'annotation', 'la-xyz']) {
        nhatKy.clear();
        final e = await loiCua(
          svcTraVe(
            phanHoi(
              content: [
                {'type': 'text', 'text': 'Bài thật. '},
                {'type': loai, 'text': 'PHAN-NGHI-THO'},
              ],
            ),
          ),
        );
        expect(e.maChanDoan, AiMaChanDoan.badShape, reason: loai);
        expect(e.message, isNot(contains('PHAN-NGHI-THO')));
      }
    },
  );

  test('mảnh refusal lẫn text → AI-REFUSAL không ghép', () async {
    final e = await loiCua(
      svcTraVe(
        phanHoi(
          content: [
            {'type': 'text', 'text': 'Bài thật.'},
            {'type': 'refusal', 'refusal': 'NGUYEN-VAN-XYZ'},
          ],
        ),
      ),
    );
    expect(e.maChanDoan, AiMaChanDoan.refusal);
  });

  test('body vượt 256KB → AI-BAD-SHAPE trước parse', () async {
    final lon = phanHoi(content: 'a' * (300 * 1024));
    final e = await loiCua(svcTraVe(lon));
    expect(e.maChanDoan, AiMaChanDoan.badShape);
  });

  test('N3: stream vượt trần bị hủy, không đọc phần còn lại', () async {
    var daHuyStream = false;
    final dieuKhien = StreamController<List<int>>(
      onCancel: () => daHuyStream = true,
    );
    final svc = AiService(
      baseUrl: 'https://api.example.com/v1',
      apiKey: 'khoa-bi-mat-test',
      model: 'model-test',
      retryDelay: Duration.zero,
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(dieuKhien.stream, 200),
      ),
      ghiNhatKy: (b) async => nhatKy.add(b),
    );
    final tuongLai = loiCua(svc);
    // Một mảnh đã vượt trần 256KB; stream không bao giờ đóng,
    // nên chỉ hủy đăng ký mới kết thúc được lượt gọi.
    dieuKhien.add(List<int>.filled(300 * 1024, 97));
    final e = await tuongLai.timeout(const Duration(seconds: 5));
    expect(e.maChanDoan, AiMaChanDoan.badShape);
    expect(daHuyStream, isTrue);
    await dieuKhien.close();
  });

  test('N2: finish_reason lạ/dài tùy ý → log ghi khac', () async {
    final e = await loiCua(svcTraVe(phanHoi(content: '', finish: 'x' * 5000)));
    expect(e.maChanDoan, AiMaChanDoan.badShape);
    expect(nhatKy.single.finishReason, 'khac');
    expect(chuanHoaFinishReason('tool_calls'), 'tool_calls');
    expect(chuanHoaFinishReason(' length '), 'length');
    expect(chuanHoaFinishReason(''), isNull);
    expect(chuanHoaFinishReason(null), isNull);
  });

  test('content ghép vượt 64.000 ký tự → AI-BAD-SHAPE', () async {
    final e = await loiCua(
      svcTraVe(
        phanHoi(
          content: [
            {'type': 'text', 'text': 'a' * 40000},
            {'type': 'output_text', 'text': 'b' * 30000},
          ],
        ),
      ),
    );
    expect(e.maChanDoan, AiMaChanDoan.badShape);
    expect(nhatKy.single.doDaiContent, 70000);
  });

  test('content chuỗi thường không đổi (hồi quy 3 module còn lại)', () async {
    final out = await svcTraVe(phanHoi(content: 'OK')).chat([
      {'role': 'user', 'content': 'x'},
    ]);
    expect(out, 'OK');
    // N4: thành công không ghi nhật ký.
    expect(nhatKy, isEmpty);
  });

  test('log allowlist: không khóa/prompt/câu hỏi/host thô', () async {
    // Chỉ lượt lỗi mới ghi (N4) nên dùng nhánh length rỗng.
    await loiCua(svcTraVe(phanHoi(content: '', finish: 'length')));
    final json = jsonEncode(nhatKy.single.toJson());
    expect(json, isNot(contains('khoa-bi-mat-test')));
    expect(json, isNot(contains('riêng tư')));
    expect(json, isNot(contains('api.example.com')));
    expect(nhatKy.single.bamHost, hasLength(8));
    expect(nhatKy.single.loaiEndpoint, 'tuy-chinh');
    expect(nhatKy.single.tenModel, 'model-test');
  });

  group('vòng đời log 20 bản ghi/30 ngày/xóa toàn bộ', () {
    AiChanDoanBanGhi banGhi(DateTime t, String ma) => AiChanDoanBanGhi(
      thoiDiem: t,
      maChanDoan: ma,
      httpStatus: 200,
      finishReason: 'length',
      coRefusal: false,
      kieuContent: 'rong',
      doDaiContent: 0,
      tokenVao: 1,
      tokenRa: 2,
      tenModel: 'm',
      loaiEndpoint: 'tuy-chinh',
      bamHost: bamHostAi('api.example.com'),
      soRequest: 1,
    );

    test(
      'B1: ghi 25 bản giữ đúng MA-5…MA-24 mới→cũ, quá 30 ngày xóa',
      () async {
        final now = DateTime(2026, 12, 15, 12);
        await AiChanDoanLog.ghi(
          banGhi(now.subtract(const Duration(days: 31)), 'CU'),
          bayGio: () => now,
        );
        for (var i = 0; i < 25; i++) {
          await AiChanDoanLog.ghi(banGhi(now, 'MA-$i'), bayGio: () => now);
        }
        final ds = await AiChanDoanLog.docTatCa(bayGio: () => now);
        // Tập giữ lại phải là 20 bản MỚI NHẤT đúng thứ tự mới→cũ,
        // không phải tập chẵn/lẻ lẫn lộn của lỗi B1.
        expect(ds.map((b) => b.maChanDoan).toList(), [
          for (var i = 24; i >= 5; i--) 'MA-$i',
        ]);
        await AiChanDoanLog.xoaToanBo();
        expect(await AiChanDoanLog.docTatCa(bayGio: () => now), isEmpty);
      },
    );

    test('B1: ghi chồng nhau không mất bản ghi của nhau', () async {
      final now = DateTime(2026, 12, 15, 12);
      // Không await từng ghi: hàng đợi tuần tự hóa đọc–sửa–ghi.
      await Future.wait([
        for (var i = 0; i < 25; i++)
          AiChanDoanLog.ghi(banGhi(now, 'MA-$i'), bayGio: () => now),
      ]);
      final ds = await AiChanDoanLog.docTatCa(bayGio: () => now);
      expect(ds.map((b) => b.maChanDoan).toList(), [
        for (var i = 24; i >= 5; i--) 'MA-$i',
      ]);
    });

    test('B1: xóa trong lúc ghi đang chờ, bản ghi không sống lại', () async {
      final now = DateTime(2026, 12, 15, 12);
      final ghiChuaXong = AiChanDoanLog.ghi(
        banGhi(now, 'MA-SONG-LAI'),
        bayGio: () => now,
      );
      final xoa = AiChanDoanLog.xoaToanBo();
      await Future.wait([ghiChuaXong, xoa]);
      expect(await AiChanDoanLog.docTatCa(bayGio: () => now), isEmpty);
    });
  });

  group('Tử Vi không thử lại cùng trần khi EMPTY-LENGTH/TRUNCATED', () {
    late TuViAiDuLieu duLieu;
    setUp(() {
      duLieu = TuViAiDuLieu.tuLaSo(
        TuViEngine.lap(
          TuViInput(
            hoTen: 'Kiểm',
            ngay: 12,
            thang: 5,
            nam: 1990,
            gio: 8,
            phut: 30,
            gioiTinh: GioiTinh.nam,
            namXem: 2026,
          ),
        ),
      );
    });

    test('lượt đầu EMPTY-LENGTH: đúng 1 lần gọi, lỗi mã hiện ra', () async {
      var soLan = 0;
      final svc = TuViAiLuanGiaiService(
        chat: (messages, {daHuy}) async {
          soLan++;
          throw const AiException(
            'Mô hình dùng hết giới hạn độ dài (Mã chẩn đoán: '
            'AI-EMPTY-LENGTH)',
            maChanDoan: AiMaChanDoan.emptyLength,
          );
        },
      );
      await expectLater(
        svc.chay(duLieu: duLieu, cauHoi: '', model: 'mock'),
        throwsA(
          isA<AiException>().having(
            (e) => e.maChanDoan,
            'ma',
            AiMaChanDoan.emptyLength,
          ),
        ),
      );
      expect(soLan, 1);
    });

    test('lượt hai TRUNCATED: dừng ở 2 lần gọi, không gọi thêm', () async {
      var soLan = 0;
      final svc = TuViAiLuanGiaiService(
        chat: (messages, {daHuy}) async {
          soLan++;
          if (soLan == 1) return '{"tongQuan":[]}'; // chưa đạt kiểm
          throw const AiException(
            'Bài bị cắt cụt (Mã chẩn đoán: AI-TRUNCATED)',
            maChanDoan: AiMaChanDoan.truncated,
          );
        },
      );
      await expectLater(
        svc.chay(duLieu: duLieu, cauHoi: '', model: 'mock'),
        throwsA(
          isA<AiException>().having(
            (e) => e.maChanDoan,
            'ma',
            AiMaChanDoan.truncated,
          ),
        ),
      );
      expect(soLan, 2);
    });
  });

  testWidgets('màn log: cảnh báo chụp màn hình + xóa toàn bộ một chạm', (
    tester,
  ) async {
    final banGhi = AiChanDoanBanGhi(
      thoiDiem: DateTime(2026, 12, 15, 10, 30),
      maChanDoan: AiMaChanDoan.emptyLength,
      httpStatus: 200,
      finishReason: 'length',
      coRefusal: false,
      kieuContent: 'rong',
      doDaiContent: 0,
      tokenVao: 2677,
      tokenRa: 1200,
      tenModel: 'model-test',
      loaiEndpoint: 'tuy-chinh',
      bamHost: bamHostAi('api.example.com'),
      soRequest: 1,
    );
    // Hàng đợi nhật ký chạy root zone: ghi/đọc thật trong
    // testWidgets phải qua runAsync, không await thẳng fake zone.
    await tester.runAsync(() => AiChanDoanLog.ghi(banGhi));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => PaperBackground(child: child!),
        home: const AiChanDoanLogPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('AI-EMPTY-LENGTH'), findsOneWidget);
    expect(find.textContaining('chụp'), findsWidgets);
    // N6: ghi chú riêng tư phải liệt kê tên mô hình + băm địa
    // chỉ của bản ghi MT-03 và cảnh báo hiện rõ khi chụp/chia sẻ.
    expect(find.textContaining('tên mô hình'), findsWidgets);
    expect(find.textContaining('mã băm địa chỉ API'), findsOneWidget);
    expect(find.textContaining('mô hình: model-test'), findsOneWidget);
    expect(find.textContaining('api.example.com'), findsNothing);
    await tester.tap(find.text('Xóa toàn bộ nhật ký chẩn đoán'));
    await tester.pumpAndSettle();
    expect(find.textContaining('AI-EMPTY-LENGTH'), findsNothing);
    expect(await tester.runAsync(AiChanDoanLog.docTatCa), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('N5: nạp log lỗi hiện thông báo + Thử lại nạp lại được', (
    tester,
  ) async {
    var soLanNap = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => PaperBackground(child: child!),
        home: AiChanDoanLogPage(
          loader: () async {
            soLanNap++;
            if (soLanNap == 1) throw StateError('prefs hỏng');
            return const [];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Không đọc được nhật ký'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa có bản ghi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('N5: xóa log lỗi hiện thông báo, không ném lỗi', (tester) async {
    final banGhi = AiChanDoanBanGhi(
      thoiDiem: DateTime(2026, 12, 15, 10, 30),
      maChanDoan: AiMaChanDoan.emptyLength,
      httpStatus: 200,
      finishReason: 'length',
      coRefusal: false,
      kieuContent: 'rong',
      doDaiContent: 0,
      tokenVao: 1,
      tokenRa: 2,
      tenModel: 'model-test',
      loaiEndpoint: 'tuy-chinh',
      bamHost: bamHostAi('api.example.com'),
      soRequest: 1,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => PaperBackground(child: child!),
        home: AiChanDoanLogPage(
          loader: () async => [banGhi],
          xoa: () async => throw StateError('prefs hỏng'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa toàn bộ nhật ký chẩn đoán'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa xóa được nhật ký'), findsOneWidget);
    // Xóa hỏng thì bản ghi vẫn hiện, không giả vờ đã xóa.
    expect(find.textContaining('AI-EMPTY-LENGTH'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
