import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/ai/ai_chan_doan_log.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/luan_sau_noi.dart';

/// Widget nối thật luận sâu khung khóa: thẻ mặc định đóng
/// (MT-08), mở không tự gọi AI, khung gạch + đoạn nối offline
/// hiện ngay, nút AI qua đồng ý v3 endpoint+model + chi phí tối
/// đa tại nút, hủy giữ cờ chặn request chưa gửi, lỗi rơi
/// offline + thử lại, chưa cấu hình/từ chối không ghi nhật ký.
/// Mock chat, không gọi provider thật.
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

/// Mock AI khung khóa: đọc payload JSON allowlist, trả đoạn
/// nối trung tính cho từng mã khung, mẫu mở xoay 12 mẫu để
/// không vượt khuôn 2 lần/bài.
int _demDoanMock = 0;
PhanHoiAiLuanSau traLoiKhungKhoa(YeuCauAiLuanSau yeuCau) {
  final payload =
      jsonDecode(yeuCau.messages.last['content']!) as Map<String, dynamic>;
  const moDau = [
    'Mạch này vì thế',
    'Nhịp chung ở đây',
    'Đoạn này nối tiếp',
    'Phần này vì vậy',
    'Chặng này theo đó',
    'Điểm này trong mạch',
    'Mặt này của năm',
    'Hướng này vì thế',
    'Lớp này nối tiếp',
    'Khoảng này trong năm',
    'Trục này vì vậy',
    'Nét này của mạch',
  ];
  String thanTheoPhia(Object? phia) => switch (phia) {
    'thuan' =>
      'nghiêng về phía đỡ, với nhịp đều hơn là những bước '
          'nhảy ngắn trong năm này.',
    'vuong' =>
      'điểm vướng nổi rõ hơn, làm nhịp chung chững lại so '
          'với các đoạn yên hơn của năm.',
    _ =>
      'các phía cùng hiện, bức tranh đổi sắc theo từng đoạn '
          'của mạch chung năm này.',
  };
  final muc = [
    for (final k in payload['khung'] as List)
      {
        'ma': (k as Map)['ma'],
        'noiDung':
            '${moDau[_demDoanMock++ % moDau.length]} '
            '${thanTheoPhia(k['phia'])}',
      },
  ];
  return PhanHoiAiLuanSau(jsonEncode({'doanNoi': muc}));
}

void cauHinhByok() {
  SharedPreferences.setMockInitialValues({
    'aiApiKey': 'sk-test',
    'aiBaseUrl': 'https://api.example.com/v1',
    'aiModel': 'mercury-3',
    'luan_sau_hien_thang': true,
  });
}

void cauHinhByokDaDongY() {
  SharedPreferences.setMockInitialValues({
    'aiApiKey': 'sk-test',
    'aiBaseUrl': 'https://api.example.com/v1',
    'aiModel': 'mercury-3',
    'luan_sau_hien_thang': true,
    'tuvi_luan_sau_dong_y_endpoint_v3': jsonEncode({
      'endpoint': 'https://api.example.com/v1',
      'model': 'mercury-3',
    }),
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
  // MT-08: mặc định đóng chỉ tiêu đề/nhãn/badge/nút mở; mở thẻ
  // rồi mới kiểm nội dung luận bên trong.
  expect(find.text('Mở Luận sâu'), findsOneWidget);
  expect(find.text('Chưa chạy AI'), findsOneWidget);
  expect(find.text('Luận tổng năm'), findsNothing);
  await tester.tap(find.text('Mở Luận sâu'));
  await tester.pumpAndSettle();
}

Future<void> bamNutAi(WidgetTester tester, String nhan) async {
  final nut = find.text(nhan);
  await tester.scrollUntilVisible(nut, 300);
  await tester.tap(nut);
  await tester.pumpAndSettle();
}

/// Bấm nút AI mà lượt treo nền (progress chạy mãi): không
/// pumpAndSettle được, chỉ pump vài nhịp.
Future<void> bamNutAiTreo(WidgetTester tester, String nhan) async {
  final nut = find.text(nhan);
  await tester.scrollUntilVisible(nut, 300);
  await tester.tap(nut);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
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
    expect(
      find.textContaining('Chi phí tối đa một lượt bấm: 4 lượt gọi'),
      findsOneWidget,
    );
    expect(
      find.textContaining('10.000 token vào + 6.000 token ra = 16.000 token'),
      findsOneWidget,
    );
    expect(find.text('Nhờ AI viết đoạn nối'), findsOneWidget);
    // Khung (b): gạch ý chính/căn cứ + đoạn nối offline kèm nguồn.
    expect(find.textContaining('Ý chính: '), findsWidgets);
    expect(find.textContaining('Đoạn nối offline: '), findsWidgets);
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

  testWidgets('AI: mở không tự gọi, đồng ý v3 rồi đoạn nối đạt kiểm', (
    tester,
  ) async {
    cauHinhByok();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiKhungKhoa(yeuCau);
      },
    );
    // Mở thẻ không tự gọi AI tính phí.
    expect(soGoi, 0);
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    // Hộp đồng ý v3 một nguồn từ lõi DongYKhungKhoa.vanBanDongY:
    // endpoint chuẩn hóa đầy đủ + model + cảnh báo query bị bỏ
    // + trần 4 yêu cầu/10.000 vào + 6.000 ra.
    expect(find.text('Đồng ý gửi khung luận sâu cho AI?'), findsOneWidget);
    expect(
      find.textContaining(
        'Dữ kiện gửi tới https://api.example.com/v1 với model '
        'mercury-3',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('phần truy vấn (query)'), findsOneWidget);
    expect(
      find.textContaining(
        'tối đa 4 yêu cầu, 10.000 token gửi đi và 6.000 token '
        'trả lời',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    // Hướng A 15 slot, mock mẫu mở xoay 12 không rơi khuôn:
    // đúng 2 request chính, không thử lại.
    expect(soGoi, 2);
    expect(find.textContaining('Đoạn nối AI 15/15 slot'), findsWidgets);
    expect(find.textContaining('slot'), findsWidgets);
    expect(find.textContaining('Đoạn nối AI: '), findsWidgets);
    expect(find.text('Nhờ AI viết đoạn nối lần nữa'), findsOneWidget);
    // Nhật ký schema đóng: đúng một bản ghi, token ghi tổng sổ
    // (ước tính/cấp) khi provider không báo usage.
    final nhatKy = await AiChanDoanLog.docTatCa();
    expect(nhatKy, hasLength(1));
    expect(nhatKy.single.laLuanSau, isTrue);
    expect(nhatKy.single.soRequest, 2);
    expect(nhatKy.single.tokenVao, greaterThan(0));
    expect(nhatKy.single.tokenRa, greaterThan(0));
  });

  testWidgets('không đồng ý: không gọi AI, giữ offline', (tester) async {
    cauHinhByok();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiKhungKhoa(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    await tester.tap(find.text('Không đồng ý'));
    await tester.pumpAndSettle();
    expect(soGoi, 0);
    expect(find.textContaining('Bản offline trên máy'), findsOneWidget);
    // Từ chối đồng ý không ghi nhật ký luận sâu (mục 6).
    expect(await AiChanDoanLog.docTatCa(), isEmpty);
  });

  testWidgets('hủy lượt AI: chặn request chưa gửi, giữ offline', (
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
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    await tester.tap(find.text('Đồng ý'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Hủy lượt AI'), findsOneWidget);
    await tester.ensureVisible(find.text('Hủy lượt AI'));
    await tester.pump();
    await tester.tap(find.text('Hủy lượt AI'));
    await tester.pump();
    // Request đang bay không ngắt được: lượt vẫn đang chạy tới
    // khi phản hồi về, phần đã gửi có thể đã tính phí.
    expect(find.text('Đang chạy AI…'), findsOneWidget);
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
    expect(soGoi, 1); // request tháng chưa gửi đã bị chặn
    expect(find.textContaining('Đã hủy lượt AI'), findsOneWidget);
    expect(find.textContaining('có thể đã tính phí'), findsWidgets);
    expect(find.text('Đã hủy — đang hiện bản offline'), findsOneWidget);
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
        return traLoiKhungKhoa(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(find.textContaining('đang hiện bản offline'), findsWidgets);
    expect(find.text('Thử lại với AI'), findsOneWidget);
    hong = false;
    await bamNutAi(tester, 'Thử lại với AI');
    // Đã đồng ý v3 đúng endpoint+model: không hỏi lại.
    expect(find.text('Đồng ý gửi khung luận sâu cho AI?'), findsNothing);
    expect(find.textContaining('Đoạn nối AI: '), findsWidgets);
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

  testWidgets('C2: đồng ý luận nhanh/v1/v2 vẫn hỏi v3; thu hồi xóa v1+v2+v3', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'aiApiKey': 'sk-test',
      'aiBaseUrl': 'https://api.example.com/v1',
      'aiModel': 'mercury-3',
      'luan_sau_hien_thang': true,
      'tuvi_ai_dong_y_endpoint_v4': 'https://api.example.com/v1',
      'tuvi_luan_sau_dong_y_endpoint_v1': 'https://api.example.com/v1',
      'tuvi_luan_sau_dong_y_endpoint_v2': jsonEncode({
        'endpoint': 'https://api.example.com/v1',
        'model': 'mercury-3',
      }),
    });
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiKhungKhoa(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    // Hộp v3 vẫn hiện dù đã đồng ý luận nhanh + luận sâu v1/v2.
    expect(find.text('Đồng ý gửi khung luận sâu cho AI?'), findsOneWidget);
    expect(find.textContaining('đồng ý bản cũ'), findsOneWidget);
    expect(soGoi, 0);
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(soGoi, 2); // Hướng A: 2 request chính, không rơi khuôn
    final thuHoi = find.text('Thu hồi đồng ý luận sâu');
    await tester.scrollUntilVisible(thuHoi, 300);
    await tester.tap(thuHoi);
    await tester.pumpAndSettle();
    expect(find.textContaining('không bị ảnh hưởng'), findsOneWidget);
    // Thu hồi sau lượt xóa đoạn AI đang hiện + badge về chưa chạy.
    expect(find.textContaining('Đoạn nối AI: '), findsNothing);
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    // Thu hồi xóa cả v1, v2 và v3, đồng ý luận nhanh giữ nguyên.
    expect(prefs.getString('tuvi_luan_sau_dong_y_endpoint_v1'), isNull);
    expect(prefs.getString('tuvi_luan_sau_dong_y_endpoint_v2'), isNull);
    expect(prefs.getString('tuvi_luan_sau_dong_y_endpoint_v3'), isNull);
    expect(
      prefs.getString('tuvi_ai_dong_y_endpoint_v4'),
      'https://api.example.com/v1',
    );
  });

  testWidgets('C3: hủy khi nền chưa về không bấm lại được, nền xong mới chạy', (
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
        return Future.value(traLoiKhungKhoa(yeuCau));
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    await tester.tap(find.text('Đồng ý'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('Hủy lượt AI'));
    await tester.pump();
    await tester.tap(find.text('Hủy lượt AI'));
    await tester.pump();
    // Lượt chưa kết thúc hẳn: nút AI chưa hiện lại, không song song.
    expect(find.text('Nhờ AI viết đoạn nối'), findsNothing);
    expect(soGoi, 1);
    // Nền kết thúc: bấm lại chạy được (2 request chính).
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đã hủy lượt AI'), findsOneWidget);
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    expect(soGoi, 3); // 1 lượt hủy + 2 request chính Hướng A
    expect(find.textContaining('Đoạn nối AI: '), findsWidgets);
  });

  testWidgets('chưa cấu hình BYOK: dẫn Cài đặt, không gọi AI', (tester) async {
    SharedPreferences.setMockInitialValues({'luan_sau_hien_thang': true});
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiKhungKhoa(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    expect(find.text('Chưa cấu hình AI'), findsOneWidget);
    expect(find.text('Mở Cài đặt'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(soGoi, 0);
    // Chưa cấu hình không ghi nhật ký luận sâu (mục 6).
    expect(await AiChanDoanLog.docTatCa(), isEmpty);
  });
  testWidgets('model rỗng: không chạy, không ghi nhật ký', (tester) async {
    SharedPreferences.setMockInitialValues({
      'aiApiKey': 'sk-test',
      'aiBaseUrl': 'https://api.example.com/v1',
      'aiModel': '   ',
      'luan_sau_hien_thang': true,
    });
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) async {
        soGoi++;
        return traLoiKhungKhoa(yeuCau);
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    expect(find.text('Chưa cấu hình AI'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(soGoi, 0);
    expect(await AiChanDoanLog.docTatCa(), isEmpty);
  });

  testWidgets('C1: badge đếm doanAi, slot rơi khuôn hiện offline thay thế '
      'từ doanHienThi', (tester) async {
    cauHinhByokDaDongY();
    await bom(
      tester,
      chatAi: (yeuCau) async {
        // Mọi đoạn cùng mẫu mở 4 token: gộp khuôn chỉ giữ 2
        // đoạn AI, slot còn lại hiện câu offline thay thế của
        // doanHienThi, badge đếm đúng 2 doanAi.
        expect(yeuCau.cheDoKhungKhoa, isTrue);
        final payload = jsonDecode(
          yeuCau.messages.last['content']!,
        ) as Map<String, dynamic>;
        String than(Object? phia) => switch (phia) {
          'thuan' =>
            'nghiêng về phía đỡ, với nhịp đều hơn là những bước '
                'nhảy ngắn trong năm này.',
          'vuong' =>
            'điểm vướng nổi rõ hơn, làm nhịp chung chững lại so '
                'với các đoạn yên hơn của năm.',
          _ =>
            'các phía cùng hiện, bức tranh đổi sắc theo từng đoạn '
                'của mạch chung năm này.',
        };
        return PhanHoiAiLuanSau(
          jsonEncode({
            'doanNoi': [
              for (final k in payload['khung'] as List)
                {
                  'ma': (k as Map)['ma'],
                  'noiDung': 'Mạch này vì thế ${than(k['phia'])}',
                },
            ],
          }),
        );
      },
    );
    await bamNutAi(tester, 'Nhờ AI viết đoạn nối');
    expect(
      find.text('Đoạn nối AI 2/15 slot · Bản AI một phần'),
      findsOneWidget,
    );
    expect(find.textContaining('Đoạn nối AI: '), findsNWidgets(2));
    expect(find.textContaining('Đoạn nối offline: '), findsWidgets);
  });

  testWidgets('thu hồi giữa lượt: không khóa, chặn request chưa gửi, '
      'ghi nhật ký lượt đã gửi, xóa đoạn/badge', (tester) async {
    cauHinhByokDaDongY();
    final treo = Completer<PhanHoiAiLuanSau>();
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) {
        soGoi++;
        return treo.future;
      },
    );
    await bamNutAiTreo(tester, 'Nhờ AI viết đoạn nối');
    expect(find.text('Đang chạy AI…'), findsOneWidget);
    final thuHoi = find.widgetWithText(TextButton, 'Thu hồi đồng ý luận sâu');
    await tester.scrollUntilVisible(thuHoi, 300);
    // Thu hồi không bị khóa khi lượt đang chạy.
    expect(tester.widget<TextButton>(thuHoi).onPressed, isNotNull);
    await tester.tap(thuHoi);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('tuvi_luan_sau_dong_y_endpoint_v3'), isNull);
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
    expect(soGoi, 1); // request tháng chưa gửi đã bị chặn
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    expect(find.textContaining('Đoạn nối AI: '), findsNothing);
    expect(find.textContaining('Đã thu hồi đồng ý'), findsOneWidget);
    // Lượt đã gửi ghi đúng một bản ghi huy, đoạn hiện 0.
    final nhatKy = await AiChanDoanLog.docTatCa();
    expect(nhatKy, hasLength(1));
    expect(nhatKy.single.maChanDoan, 'huy');
    expect(nhatKy.single.soRequest, 1);
    expect(nhatKy.single.doanAiLop2, 0);
    expect(nhatKy.single.doanAiThang, 0);
  });

  testWidgets('đổi model giữa lượt: vô hiệu kết quả, chặn request chưa '
      'gửi, ghi nhật ký lượt đã gửi', (tester) async {
    cauHinhByokDaDongY();
    final treo = Completer<PhanHoiAiLuanSau>();
    YeuCauAiLuanSau? yeuCauDau;
    var soGoi = 0;
    await bom(
      tester,
      chatAi: (yeuCau) {
        soGoi++;
        yeuCauDau = yeuCau;
        return treo.future;
      },
    );
    await bamNutAiTreo(tester, 'Nhờ AI viết đoạn nối');
    expect(soGoi, 1);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aiModel', 'model-khac');
    treo.complete(traLoiKhungKhoa(yeuCauDau!));
    await tester.pumpAndSettle();
    // Request tháng/thử lại bị cổng cấu hình chặn trước khi
    // tới hàm chat; kết quả lớp 2 đã về cũng không áp.
    expect(soGoi, 1);
    expect(find.textContaining('Đoạn nối AI: '), findsNothing);
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    expect(find.textContaining('đã đổi giữa lượt'), findsOneWidget);
    final nhatKy = await AiChanDoanLog.docTatCa();
    expect(nhatKy, hasLength(1));
    expect(nhatKy.single.maChanDoan, 'huy');
    expect(nhatKy.single.soRequest, 1);
    expect(nhatKy.single.doanAiLop2, 0);
  });
}
