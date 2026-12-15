import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/luan_sau_noi.dart';

/// Widget nối thật luận sâu mức A: bài offline nhãn thật hiện
/// ngay, nút AI qua đồng ý endpoint + ước tính chi phí, hủy,
/// lỗi rơi offline + thử lại, chưa cấu hình dẫn Cài đặt. Mock
/// chat, không gọi provider thật.
TuViChart laCH1() => TuViEngine.lap(
  TuViInput(
    ngay: 12,
    thang: 3,
    nam: 1975,
    gio: 8,
    phut: 30,
    gioiTinh: GioiTinh.nam,
    namXem: 2026,
  ),
);

/// Mock AI diễn đạt đúng dàn ý trong payload: gợi ý nguyên văn
/// đóng băng, nhận định khác một câu trung tính đạt validator.
PhanHoiAiLuanSau traLoiDungDanY(YeuCauAiLuanSau yeuCau) {
  final user = yeuCau.messages.last['content']!;
  final json = user.split('<dan_y>\n')[1].split('\n</dan_y>')[0];
  final payload = jsonDecode(json) as Map<String, dynamic>;
  final goiY = {
    for (final g in payload['goiYDongBang'] as List)
      (g as Map)['ma'] as String: g['noiDung'] as String,
  };
  // Nhận định đầu mỗi tháng nổi bật đổi mẫu mở theo tháng
  // (prompt + kiểm khuôn C5: cùng mẫu tối đa 2 lần/bài).
  String vanMock(Map nd) {
    if (nd['loai'] == 'goiYNguyenTac') return goiY[nd['maGoiY']]!;
    if (nd['loai'] == 'chuyenMach') {
      return 'Mạch luận nối tiếp phần trước trong cùng năm xem.';
    }
    final ma = nd['ma'] as String;
    final thangMo = RegExp(r'^ND-T(\d\d)-01$').firstMatch(ma);
    if (thangMo != null) {
      return switch (int.parse(thangMo.group(1)!) % 4) {
        0 => 'Mạch tháng này mở ra phần việc rõ hơn thường lệ.',
        1 => 'Nhịp tháng đang xét nghiêng về phần rõ ràng hơn.',
        2 => 'Ở tháng này, phần việc chính rõ hơn thường lệ.',
        _ => 'Đi qua tháng này, mạch việc chuyển sang phần rõ hơn.',
      };
    }
    return 'Phần diễn đạt lại giữ đúng căn cứ của nhận định '
        'này trong năm xem.';
  }

  final muc = [
    for (final nd in payload['nhanDinh'] as List)
      {
        'ma': (nd as Map)['ma'],
        'maCanCu': nd['maCanCu'],
        'quanHeCauTruc': nd['quanHeBatBuoc'],
        'noiDung': vanMock(nd),
      },
  ];
  return PhanHoiAiLuanSau(jsonEncode({'nhanDinh': muc}));
}

void cauHinhByok() {
  SharedPreferences.setMockInitialValues({
    'aiApiKey': 'sk-test',
    'aiBaseUrl': 'https://api.example.com/v1',
    'aiModel': 'mercury-3',
    'luan_sau_hien_thang': true,
  });
}

Future<void> bom(WidgetTester tester, {ChatAiLuanSauFn? chatAi}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: LuanSauNoiSection(chart: laCH1(), chatAi: chatAi),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> bamNutAi(WidgetTester tester, String nhan) async {
  final nut = find.text(nhan);
  await tester.scrollUntilVisible(nut, 300);
  await tester.tap(nut);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline thật: nhãn/nổi bật/lý do/Vì sao + ước tính', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'luan_sau_hien_thang': true});
    await bom(tester);
    expect(find.textContaining('Thử nghiệm'), findsOneWidget);
    expect(find.text('1 V'), findsOneWidget);
    expect(find.textContaining('Tháng nổi bật'), findsWidgets);
    expect(find.textContaining('Lý do nhãn:'), findsWidgets);
    expect(find.textContaining('tối đa 4 lượt gọi'), findsOneWidget);
    expect(find.textContaining('ước tính gửi đi'), findsOneWidget);
    expect(find.text('Nhờ AI diễn đạt lại'), findsOneWidget);
    // Không còn adapter tạm.
    expect(find.textContaining('chưa xếp nhãn'), findsNothing);
    expect(find.textContaining('chưa viết luận'), findsNothing);
    // Vì sao tháng 1 mở căn cứ bằng lời, tên sao nhạy cảm ở đây.
    final viSao = find.text('Vì sao — tháng 1');
    await tester.scrollUntilVisible(viSao, 300);
    await tester.tap(viSao);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tang Môn lưu'), findsWidgets);
    expect(find.textContaining('Lưu nguyệt: Tân Biên cách 1'), findsWidgets);
  });

  testWidgets('AI: đồng ý endpoint + ước tính rồi diễn đạt đạt kiểm', (
    tester,
  ) async {
    cauHinhByok();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiDungDanY(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    // Hộp đồng ý: endpoint đầy đủ + trần request/token.
    expect(find.text('Đồng ý gửi dàn ý luận sâu cho AI?'), findsOneWidget);
    expect(find.textContaining('https://api.example.com/v1'), findsWidgets);
    expect(find.textContaining('tối đa 4 yêu cầu'), findsOneWidget);
    expect(find.textContaining('10000 token'), findsWidgets);
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(soGoi, 2); // lớp 2 + tháng nổi bật gộp
    expect(
      find.textContaining('Bản AI diễn đạt lại dàn ý offline'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Phần diễn đạt lại giữ đúng căn cứ'),
      findsWidgets,
    );
    expect(find.text('Nhờ AI diễn đạt lại lần nữa'), findsOneWidget);
  });

  testWidgets('không đồng ý: không gọi AI, giữ offline', (tester) async {
    cauHinhByok();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiDungDanY(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    await tester.tap(find.text('Không đồng ý'));
    await tester.pumpAndSettle();
    expect(soGoi, 0);
    expect(find.textContaining('Bản offline trên máy'), findsOneWidget);
  });

  testWidgets('hủy lượt AI: chặn request chưa gửi, rơi offline', (
    tester,
  ) async {
    cauHinhByok();
    final treo = Completer<PhanHoiAiLuanSau>();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) {
        soGoi++;
        return treo.future;
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    await tester.tap(find.text('Đồng ý'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Hủy lượt AI'), findsOneWidget);
    await tester.ensureVisible(find.text('Hủy lượt AI'));
    await tester.pump();
    await tester.tap(find.text('Hủy lượt AI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(soGoi, 1); // request tháng chưa gửi đã bị chặn
    expect(find.textContaining('Đã hủy lượt AI'), findsOneWidget);
    expect(find.textContaining('có thể đã tính phí'), findsWidgets);
    // Kết thúc request nền để guard chung toàn app mở lại
    // cho các test sau.
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
  });

  testWidgets('AI lỗi rơi offline, thử lại đạt', (tester) async {
    cauHinhByok();
    var soGoi = 0;
    var hong = true;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        if (hong) throw Exception('provider loi');
        return traLoiDungDanY(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(find.textContaining('đang hiện bản offline'), findsWidgets);
    expect(find.text('Thử lại với AI'), findsOneWidget);
    hong = false;
    await bamNutAi(tester, 'Thử lại với AI');
    // Đã đồng ý endpoint: không hỏi lại.
    expect(find.text('Đồng ý gửi dàn ý luận sâu cho AI?'), findsNothing);
    expect(
      find.textContaining('Bản AI diễn đạt lại dàn ý offline'),
      findsOneWidget,
    );
    expect(soGoi, greaterThanOrEqualTo(3));
  });

  testWidgets('C4: lần đầu hỏi hiện/ẩn tháng trước dải nhịp + nhớ lựa chọn', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await bom(tester);
    expect(find.text('Hiện phần luận từng tháng?'), findsOneWidget);
    // Dải nhịp chưa hiện trước khi hỏi xong.
    expect(find.text('1 V'), findsNothing);
    await tester.tap(find.text('Ẩn phần luận tháng'));
    await tester.pumpAndSettle();
    expect(find.text('Hiện phần luận từng tháng?'), findsNothing);
    expect(find.text('1 V'), findsNothing);
    expect(find.text('Hiện luận tháng'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('luan_sau_hien_thang'), isFalse);
    // Đổi lựa chọn bằng nút: hiện + lưu lại.
    await tester.tap(find.text('Hiện luận tháng'));
    await tester.pumpAndSettle();
    expect(find.text('1 V'), findsOneWidget);
    expect(prefs.getBool('luan_sau_hien_thang'), isTrue);
    // Vào lại tính năng: không hỏi nữa, nhớ lựa chọn hiện.
    await tester.pumpWidget(const SizedBox());
    await bom(tester);
    expect(find.text('Hiện phần luận từng tháng?'), findsNothing);
    expect(find.text('1 V'), findsOneWidget);
  });

  testWidgets('nên sửa 4: nút hiện/ẩn khóa khi thẻ hỏi lần đầu đang hiện, '
      'chọn xong mở khóa', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await bom(tester);
    expect(find.text('Hiện phần luận từng tháng?'), findsOneWidget);
    // Nút hiện/ẩn của section bị khóa trong lúc hỏi: bấm
    // không đổi trạng thái, thẻ hỏi vẫn hiện, dải nhịp ẩn.
    final nut = find.widgetWithText(OutlinedButton, 'Hiện luận tháng');
    expect(nut, findsOneWidget);
    expect(tester.widget<OutlinedButton>(nut).onPressed, isNull);
    await tester.tap(nut, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Hiện phần luận từng tháng?'), findsOneWidget);
    expect(find.text('1 V'), findsNothing);
    // Chọn bằng thẻ hỏi: thẻ ẩn, nút mở khóa và dùng được.
    await tester.tap(find.text('Hiện phần luận tháng'));
    await tester.pumpAndSettle();
    expect(find.text('Hiện phần luận từng tháng?'), findsNothing);
    expect(find.text('1 V'), findsOneWidget);
    final nutAn = find.widgetWithText(OutlinedButton, 'Ẩn luận tháng');
    expect(tester.widget<OutlinedButton>(nutAn).onPressed, isNotNull);
    await tester.tap(nutAn);
    await tester.pumpAndSettle();
    expect(find.text('1 V'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('luan_sau_hien_thang'), isFalse);
  });

  testWidgets('C2: đã đồng ý luận nhanh vẫn hỏi luận sâu; thu hồi riêng', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'aiApiKey': 'sk-test',
      'aiBaseUrl': 'https://api.example.com/v1',
      'aiModel': 'mercury-3',
      'luan_sau_hien_thang': true,
      'tuvi_ai_dong_y_endpoint_v4': 'https://api.example.com/v1',
    });
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiDungDanY(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    // Hộp luận sâu vẫn hiện dù đã đồng ý luận nhanh cùng endpoint.
    expect(find.text('Đồng ý gửi dàn ý luận sâu cho AI?'), findsOneWidget);
    expect(find.textContaining('dàn ý năm và 12 tháng'), findsOneWidget);
    expect(soGoi, 0);
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(soGoi, 2);
    final thuHoi = find.text('Thu hồi đồng ý luận sâu');
    await tester.scrollUntilVisible(thuHoi, 300);
    await tester.tap(thuHoi);
    await tester.pumpAndSettle();
    expect(find.textContaining('không bị ảnh hưởng'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('tuvi_luan_sau_dong_y_endpoint_v1'), isNull);
    expect(
      prefs.getString('tuvi_ai_dong_y_endpoint_v4'),
      'https://api.example.com/v1',
    );
  });

  testWidgets('C3: hủy rồi bấm lại ngay không song song, nền xong mới chạy', (
    tester,
  ) async {
    cauHinhByok();
    final treo = Completer<PhanHoiAiLuanSau>();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) {
        soGoi++;
        if (soGoi == 1) return treo.future;
        return Future.value(traLoiDungDanY(yeuCau));
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    await tester.tap(find.text('Đồng ý'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('Hủy lượt AI'));
    await tester.pump();
    await tester.tap(find.text('Hủy lượt AI'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đã hủy lượt AI'), findsOneWidget);
    // Bấm lại khi request nền chưa kết thúc: không gọi mới.
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    expect(soGoi, 1);
    expect(find.textContaining('đang kết thúc'), findsOneWidget);
    // Nền kết thúc: bấm lại chạy được, tổng lượt mới ≤4 request.
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    expect(soGoi, 3);
    expect(
      find.textContaining('Bản AI diễn đạt lại dàn ý offline'),
      findsOneWidget,
    );
  });

  testWidgets('chưa cấu hình BYOK: dẫn Cài đặt, không gọi AI', (tester) async {
    SharedPreferences.setMockInitialValues({'luan_sau_hien_thang': true});
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiDungDanY(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI diễn đạt lại');
    expect(find.text('Chưa cấu hình AI'), findsOneWidget);
    expect(find.text('Mở Cài đặt'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(soGoi, 0);
  });
}
