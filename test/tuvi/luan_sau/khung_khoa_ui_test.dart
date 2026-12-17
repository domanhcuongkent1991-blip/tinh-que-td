import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/core/ai/ai_chan_doan_log.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/pages/luan_sau_section.dart';

/// UI khung khóa (thiết kế 16/12/2026 mục 2/5/6/7): MT-08 thẻ
/// đóng mặc định, trình bày (b) gạch + nhãn đậm, đoạn nối
/// AI/offline/rỗng kèm nguồn bằng chữ, badge đoạn nối AI x/tổng
/// slot là liveRegion duy nhất, chi phí tối đa tại nút,
/// semantics gộp từng khung, phóng 200% không cắt. Nhật ký
/// schema đóng mục 6: enum, token null, bản ghi cũ bị bỏ.
BaiLuanSau baiMau() => BaiLuanSau(
  namXem: 2026,
  cauKhuynhHuong: 'Năm nghiêng về phía đỡ.',
  thuanNhat: 'tháng 3',
  canChuY: 'tháng 7',
  quyUoc: 'Lưu nguyệt: Tân Biên cách 1',
  doanNhinNhanh: 'Đoạn nhìn nhanh offline.',
  doanLuanNam: const ['Đoạn cũ không hiện khi có khung.'],
  khungLop2: const [
    KhungKhoaHienThi(
      nhan: 'Khung đại hạn',
      gachYChinh: 'Chặng đặt trọng tâm tích lũy nền tảng.',
      gachCanCu: 'Đại hạn qua cung Tài Bạch',
      doanNoi: 'Mạch chung vì thế nghiêng về phía đỡ rõ hơn.',
      nguon: NguonDoanNoi.ai,
    ),
    KhungKhoaHienThi(
      nhan: 'Dòng Kỵ',
      gachYChinh: 'Mặt giao tiếp nhạy cảm hơn.',
      gachCanCu: 'Lưu Hóa Kỵ tại Thiên Di',
      doanNoi: 'Điểm vướng nằm lệch sang một phía của năm.',
      nguon: NguonDoanNoi.offline,
    ),
    KhungKhoaHienThi(
      nhan: 'Điều kiện đối chiếu',
      gachYChinh: 'Hai phía cùng hiện trong năm.',
      nguon: NguonDoanNoi.rong,
    ),
    KhungKhoaHienThi(
      nhan: 'Nguyên tắc',
      gachYChinh: 'Chừa khoảng đệm trước quyết định lớn.',
      nguon: NguonDoanNoi.khongSlot,
    ),
  ],
  thang: [
    for (var t = 1; t <= 12; t++)
      ThangLuanSau(
        thangAm: t,
        nhan: NhanThangLuanSau.yen,
        cungThang: 'Mệnh',
        khoangDuongLich: '1/1/2026 – 31/1/2026',
        noiDung: 'Tháng thường offline.',
        lyDoNhan: 'Không kích hoạt mạnh.',
        canCu: const ['Căn cứ tháng.'],
      ),
  ],
);

Future<void> bom(
  WidgetTester tester, {
  double phongChu = 1,
  bool moBanDau = false,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(phongChu)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: LuanSauSection(
              bai: baiMau(),
              trangThai: TrangThaiLuanSau.ai,
              badgeAi: BadgeAiLuanSau.banAiMotPhan,
              soDoanNoiAi: 1,
              tongSlotAi: 3,
              moBanDau: moBanDau,
              onYeuCauAi: () {},
              onHuyAi: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('MT-08 đóng mặc định: chỉ tiêu đề/nhãn/badge/nút mở', (
    tester,
  ) async {
    await bom(tester);
    expect(find.text('Luận sâu — năm 2026'), findsOneWidget);
    expect(find.text('Đoạn nối AI 1/3 slot · Bản AI một phần'), findsOneWidget);
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    // Không lộ nội dung luận khi đóng.
    expect(find.text('Khung đại hạn'), findsNothing);
    expect(find.text('Luận tổng năm'), findsNothing);
    expect(find.textContaining('Ý chính'), findsNothing);
  });

  testWidgets('mở: khung (b) gạch + nhãn đậm, nguồn đoạn bằng chữ', (
    tester,
  ) async {
    await bom(tester, moBanDau: true);
    expect(find.text('Khung đại hạn'), findsOneWidget);
    expect(find.textContaining('Ý chính: '), findsWidgets);
    expect(find.textContaining('Căn cứ: '), findsWidgets);
    expect(find.textContaining('Đoạn nối AI: '), findsOneWidget);
    expect(find.textContaining('Đoạn nối offline: '), findsOneWidget);
    expect(find.text('Không có đoạn nối cho mục này.'), findsOneWidget);
    // Khung nguyên tắc không slot: không dòng đoạn nối, gợi ý
    // nguyên văn hiện thẳng không gạch "Ý chính" (3 khung còn
    // lại mới có gạch Ý chính).
    expect(find.text('Nguyên tắc'), findsOneWidget);
    expect(find.text('Chừa khoảng đệm trước quyết định lớn.'), findsOneWidget);
    expect(find.textContaining('Ý chính: '), findsNWidgets(3));
    // Có khung thì không hiện đoạn lớp 2 kiểu cũ.
    expect(find.text('Đoạn cũ không hiện khi có khung.'), findsNothing);
    // Chi phí tối đa ngay tại nút AI.
    await tester.scrollUntilVisible(
      find.textContaining('Chi phí tối đa một lượt bấm'),
      300,
    );
    expect(
      find.textContaining(
        '4 lượt gọi (request), 10.000 token vào + '
        '6.000 token ra = 16.000 token',
      ),
      findsOneWidget,
    );
    expect(find.text('Nhờ AI viết đoạn nối lần nữa'), findsOneWidget);
    final nut = tester.getSize(
      find.ancestor(
        of: find.text('Nhờ AI viết đoạn nối lần nữa'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(nut.height, greaterThanOrEqualTo(48));
  });

  testWidgets('semantics: badge liveRegion duy nhất, khung gộp heading', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await bom(tester, moBanDau: true);
    final badge = tester.getSemantics(
      find.byKey(const ValueKey('luan-sau-badge-ai')),
    );
    expect(badge.flagsCollection.isLiveRegion, isTrue);
    expect(badge.label, contains('Đoạn nối AI 1/3 slot · Bản AI một phần'));
    // Khung đọc gộp nhãn + ý chính + căn cứ + đoạn nối + nguồn.
    expect(
      find.bySemanticsLabel(
        RegExp('Khung đại hạn.*Ý chính.*Căn cứ.*Đoạn nối AI'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('phóng 200%: gạch xuống dòng, không lỗi tràn', (tester) async {
    await bom(tester, phongChu: 2, moBanDau: true);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Nguyên tắc'), 300);
    expect(tester.takeException(), isNull);
    expect(find.text('Nguyên tắc'), findsOneWidget);
  });

  group('nhật ký schema đóng mục 6', () {
    AiChanDoanBanGhi banGhi({int? tokenVao, int? tokenRa}) =>
        AiChanDoanBanGhi.luanSau(
          thoiDiem: DateTime.utc(2026, 12, 16, 3),
          maChanDoan: 'dat-mot-phan-khuon',
          doanAiLop2: 9,
          doanAiThang: 8,
          tongSlotLop2: 11,
          tongSlotThang: 12,
          soRequest: 4,
          tokenVao: tokenVao,
          tokenRa: tokenRa,
        );

    test('toJson đúng tập khóa đóng, thoiDiem UTC, token null giữ null', () {
      final json = banGhi().toJson();
      expect(json.keys.toSet(), {
        'thoiDiem',
        'maChanDoan',
        'doanAiLop2',
        'doanAiThang',
        'tongSlotLop2',
        'tongSlotThang',
        'soRequest',
        'tokenVao',
        'tokenRa',
      });
      expect(json['thoiDiem'], endsWith('Z'));
      expect(json['tokenVao'], isNull);
      expect(json['tokenRa'], isNull);
      final doc = AiChanDoanBanGhi.tryFromJson(jsonDecode(jsonEncode(json)));
      expect(doc, isNotNull);
      expect(doc!.doanAiLop2, 9);
      expect(doc.tongSlotThang, 12);
      expect(doc.tokenVao, isNull);
    });

    test('bản ghi cũ soDat/soHong, thừa trường, sai kiểu đều bị bỏ', () {
      final cu = {
        'loaiBanGhi': 'luan-sau',
        'thoiDiem': '2026-12-15T03:00:00.000Z',
        'maChanDoan': 'dat',
        'soDatLop2': 12,
        'soHongLop2': 0,
        'soDatThang': 4,
        'soHongThang': 0,
        'soRequest': 2,
        'tokenVao': 100,
        'tokenRa': 50,
      };
      expect(AiChanDoanBanGhi.tryFromJson(cu), isNull);
      final thua = {...banGhi(tokenVao: 1, tokenRa: 2).toJson(), 'la': 1};
      expect(AiChanDoanBanGhi.tryFromJson(thua), isNull);
      // Bản ghi cũ mang trường phân loại thừa loaiBanGhi bị bỏ
      // hẳn kể cả khi phần còn lại đúng schema mới.
      final cuLoaiBanGhi = {
        ...banGhi(tokenVao: 1, tokenRa: 2).toJson(),
        'loaiBanGhi': 'luan-sau',
      };
      expect(AiChanDoanBanGhi.tryFromJson(cuLoaiBanGhi), isNull);
      final saiKieu = {...banGhi().toJson(), 'doanAiLop2': '9'};
      expect(AiChanDoanBanGhi.tryFromJson(saiKieu), isNull);
      final maLa = {...banGhi().toJson(), 'maChanDoan': 'dat-mot-phan'};
      expect(AiChanDoanBanGhi.tryFromJson(maLa), isNull);
      final vuotTran = {...banGhi().toJson(), 'tongSlotLop2': 12};
      expect(AiChanDoanBanGhi.tryFromJson(vuotTran), isNull);
      final vuotRequest = {...banGhi().toJson(), 'soRequest': 5};
      expect(AiChanDoanBanGhi.tryFromJson(vuotRequest), isNull);
      final khongUtc = {
        ...banGhi().toJson(),
        'thoiDiem': '2026-12-16T10:00:00.000',
      };
      expect(AiChanDoanBanGhi.tryFromJson(khongUtc), isNull);
    });

    test('enum đóng đúng 12 mã mục 6, factory chặn mã ngoài enum', () {
      expect(maChanDoanLuanSauDong, hasLength(12));
      expect(
        () => AiChanDoanBanGhi.luanSau(
          thoiDiem: DateTime.now(),
          maChanDoan: 'chua-cau-hinh',
          doanAiLop2: 0,
          doanAiThang: 0,
          tongSlotLop2: 11,
          tongSlotThang: 12,
          soRequest: 0,
          tokenVao: 0,
          tokenRa: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
