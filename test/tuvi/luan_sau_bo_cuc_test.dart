import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/luan_sau_section.dart';

/// Mẫu màn Luận sâu mức A (thiết kế mục 3 + MT-08): khối lớp 1
/// khi MỞ thẻ ở 360×640dp (mặc định đóng đo ở test MT-08 riêng),
/// phóng chữ 100/130/200%, trường hợp nặng nhất —
/// năm nhuận (13 thẻ + ô nhuận), có tháng "!" (dòng an toàn),
/// chuỗi lớp 1 chạm trần (câu khuynh hướng ≤90 ký tự, Thuận nhất/
/// Cần chú ý ≤55 ký tự gồm nhãn). Trần cứng: ≤560dp ở phóng 130%;
/// phóng 200% được cuộn, chỉ đo + không tràn/cắt.
///
/// GIỚI HẠN FONT TEST: nạp Noto Sans thật (Regular/SemiBold/Bold)
/// qua FontLoader như mẫu 2013; không nạp thì test dùng font Ahem
/// (mỗi ký tự rộng 1em) cho số đo giả. Font thật trên realme 8 Pro
/// (ColorOS) có thể lệch vài dp — vẫn phải kiểm máy thật.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Noto Sans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSans-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await loader.load();
    // Icon Material cho ảnh mẫu không thành ô vuông rỗng.
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  ThangLuanSau thang(
    int m,
    NhanThangLuanSau nhan, {
    bool nhuan = false,
    bool noiBat = false,
  }) => ThangLuanSau(
    thangAm: m,
    nhuan: nhuan,
    nhan: nhan,
    cungThang: 'Quan Lộc',
    khoangDuongLich: '3/1/2027 – 31/1/2027',
    noiDung:
        'Nhịp tháng này nối mạch năm: việc đang dở có '
        'điểm chạm rõ, nên giữ nhịp đều và chừa khoảng đệm '
        'khi sắp xếp việc quan trọng trong tháng.',
    lyDoNhan:
        'có căn cứ thuận tại cung tháng, không phía '
        'vướng rõ.',
    canCu: const [
      'Cung tháng trùng cung tiểu hạn của năm.',
      'Hóa Lộc lưu đóng tại cung tháng.',
    ],
    noiBat: noiBat,
  );

  // Chuỗi lớp 1 chạm trần thiết kế mục 3.
  const cauKhuynhHuong =
      'Năm nay mạch chính nghiêng về củng cố '
      'nền tảng, thuận ở giữa năm, cuối năm cần chậm lại.';
  const thuanNhat = 'tháng 5–7, cung Quan Lộc được nâng đỡ rõ.';
  const canChuY = 'tháng 11, mặt nhạy cảm hơn, chừa đệm.';
  final baiNang = BaiLuanSau(
    namXem: 2025,
    cauKhuynhHuong: cauKhuynhHuong,
    thuanNhat: thuanNhat,
    canChuY: canChuY,
    quyUoc: 'Lưu nguyệt: Tân Biên cách 1',
    doanNhinNhanh:
        'Mạch chính của năm là củng cố nền tảng thay '
        'vì mở rộng; điểm chú ý nhất rơi vào cuối năm khi nhịp '
        'chậm lại, đổi chiều nếu việc lớn được chốt sớm; tháng '
        'nổi bật nhất là tháng 5, nơi nhiều lớp vận cùng chạm.',
    doanLuanNam: const [
      'Năm này nằm trong đại vận tại cung Quan Lộc, nhịp mười '
          'năm đang ở đoạn củng cố vị trí.',
      'Cung của năm được tam phương nâng đỡ, nhưng một phía '
          'vướng cân công khai ở cung xung chiếu.',
      'Điểm chú ý là cuối năm; ứng xử nguyên tắc là chừa khoảng '
          'đệm và đọc kỹ điều khoản trước khi cam kết.',
    ],
    thang: [
      thang(1, NhanThangLuanSau.yen),
      thang(2, NhanThangLuanSau.thuan),
      thang(3, NhanThangLuanSau.thuanNhungVuong),
      thang(4, NhanThangLuanSau.yen),
      thang(5, NhanThangLuanSau.thuan, noiBat: true),
      thang(6, NhanThangLuanSau.thuanNhungVuong),
      thang(6, NhanThangLuanSau.yen, nhuan: true),
      thang(7, NhanThangLuanSau.thuan),
      thang(8, NhanThangLuanSau.yen),
      thang(9, NhanThangLuanSau.thuanNhungVuong, noiBat: true),
      thang(10, NhanThangLuanSau.yen),
      thang(11, NhanThangLuanSau.canThanTrong, noiBat: true),
      thang(12, NhanThangLuanSau.thuan),
    ],
  );

  Future<GlobalKey> bomMau(
    WidgetTester tester, {
    required double phong,
    BaiLuanSau? bai,
    TrangThaiLuanSau trangThai = TrangThaiLuanSau.offline,
    VoidCallback? onYeuCauAi,
    VoidCallback? onHuyAi,
    VoidCallback? onThuLaiAi,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final khoaAnh = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(360, 640))
              .copyWith(textScaler: TextScaler.linear(phong)),
          child: Scaffold(
            body: RepaintBoundary(
              key: khoaAnh,
              child: SingleChildScrollView(
                // Cùng hình học trang lá số ở khổ 360dp: lề ngoài
                // 8dp, trong thẻ 328dp (ngân sách thiết kế mục 3).
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                child: LuanSauSection(
                  bai: bai ?? baiNang,
                  // Mẫu bố cục lớp 1 khi mở; đóng là mặc định MT-08.
                  moBanDau: true,
                  trangThai: trangThai,
                  onYeuCauAi: onYeuCauAi,
                  onHuyAi: onHuyAi,
                  onThuLaiAi: onThuLaiAi,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Thanh tiến trình đang tải chạy vô hạn: pumpAndSettle không
    // bao giờ yên, chỉ pump vài khung.
    if (trangThai == TrangThaiLuanSau.dangTai) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    } else {
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull, reason: 'không tràn bố cục');
    return khoaAnh;
  }

  test('chuỗi mẫu chạm trần lớp 1, bài nặng đủ 13 thẻ có "!"', () {
    expect(cauKhuynhHuong.length, lessThanOrEqualTo(90));
    expect('Thuận nhất: $thuanNhat'.length, lessThanOrEqualTo(55));
    expect('Cần chú ý: $canChuY'.length, lessThanOrEqualTo(55));
    expect(baiNang.thang.length, 13);
    expect(baiNang.coThangCanThanTrong, isTrue);
    expect(baiNang.thangNhuan?.thangAm, 6);
  });

  for (final (ten, phong) in [('100', 1.0), ('130', 1.3), ('200', 2.0)]) {
    testWidgets('mẫu 360x640 phóng $ten%: đo khối luôn thấy + render ảnh', (
      tester,
    ) async {
      final khoaAnh = await bomMau(tester, phong: phong);
      final khoi = find.byKey(LuanSauSection.khoaKhoiLuonThay);
      final cao = tester.getSize(khoi).height;
      // ignore: avoid_print
      print(
        'mẫu luận sâu mở phóng $ten%: khối lớp 1 cao '
        '${cao.toStringAsFixed(1)}dp',
      );
      if (phong == 1.3) {
        expect(
          cao,
          lessThanOrEqualTo(560),
          reason: 'trần phần luôn thấy thiết kế mục 3',
        );
      }
      // Nhãn nguyên văn + chú thích + dòng an toàn cùng màn đầu.
      expect(
        find.text(
          'Thử nghiệm — chưa duyệt chuyên gia · '
          'khung app dựng',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('T Thuận · V Thuận nhưng vướng'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Nhãn ! chỉ nói mặt nhạy cảm hơn, '
          'không dự báo sự kiện.',
        ),
        findsOneWidget,
      );
      expect(find.text('11 !'), findsOneWidget);
      expect(find.text('Nhuận Y'), findsOneWidget);
      expect(find.text('Ẩn luận tháng'), findsOneWidget);

      await tester.runAsync(() async {
        final boundary =
            khoaAnh.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
          'docs/nghien-cuu/mau-luan-sau-360x640-phong-$ten.png',
        );
        await file.writeAsBytes(byteData!.buffer.asUint8List());
      });
    });
  }

  testWidgets('vùng chạm ≥48dp: ô nhịp, ô nhuận, nút ẩn, Vì sao', (
    tester,
  ) async {
    await bomMau(tester, phong: 1.3);
    for (final nhanO in ['1 Y', '11 !', '12 T']) {
      final o = find.ancestor(
        of: find.text(nhanO),
        matching: find.byType(InkWell),
      );
      final size = tester.getSize(o);
      expect(size.width, greaterThanOrEqualTo(48), reason: nhanO);
      expect(size.height, greaterThanOrEqualTo(48), reason: nhanO);
    }
    final oNhuan = tester.getSize(
      find.ancestor(of: find.text('Nhuận Y'), matching: find.byType(InkWell)),
    );
    expect(oNhuan.width, 88);
    expect(oNhuan.height, 48);
    final nutAn = tester.getSize(
      find.ancestor(
        of: find.text('Ẩn luận tháng'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(nutAn.height, greaterThanOrEqualTo(48));
    final viSao = find.text('Vì sao — tháng 1');
    await tester.scrollUntilVisible(viSao, 200);
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(
            find.ancestor(of: viSao, matching: find.byType(OutlinedButton)),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('TalkBack: ô tháng đọc 1→12 rồi nhuận, nhãn đầy đủ', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await bomMau(tester, phong: 1.3);
    final nhanDoc = <String>[];
    void duyet(SemanticsNode node) {
      final label = node.getSemanticsData().label;
      if (label.startsWith('Tháng ') && label.contains('Bấm để tới')) {
        nhanDoc.add(label);
      }
      node.visitChildren((con) {
        duyet(con);
        return true;
      });
    }

    duyet(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(nhanDoc.length, 13);
    expect(nhanDoc.first, startsWith('Tháng 1, Yên.'));
    expect(nhanDoc[10], startsWith('Tháng 11, Cần thận trọng.'));
    expect(nhanDoc[11], startsWith('Tháng 12, Thuận.'));
    expect(
      nhanDoc[12],
      startsWith('Tháng nhuận, chung cung với tháng 6, nhãn Yên.'),
    );
    handle.dispose();
  });

  testWidgets('ẩn/hiện luận tháng: ẩn cả dải lẫn thẻ', (tester) async {
    await bomMau(tester, phong: 1);
    expect(find.text('Luận từng tháng'), findsOneWidget);
    await tester.tap(find.text('Ẩn luận tháng'));
    await tester.pumpAndSettle();
    expect(find.text('Hiện luận tháng'), findsOneWidget);
    expect(find.text('11 !'), findsNothing);
    expect(find.text('Nhuận Y'), findsNothing);
    expect(find.text('Luận từng tháng'), findsNothing);
    // Lớp 1 nhìn nhanh + lớp 2 vẫn còn khi ẩn tháng.
    expect(find.text(cauKhuynhHuong), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsOneWidget);
    await tester.tap(find.text('Hiện luận tháng'));
    await tester.pumpAndSettle();
    expect(find.text('11 !'), findsOneWidget);
    expect(find.text('Luận từng tháng'), findsOneWidget);
  });

  testWidgets('thẻ tháng 11: nhãn, cung, khoảng dương, an toàn, Vì sao', (
    tester,
  ) async {
    await bomMau(tester, phong: 1);
    final tieuDe = find.textContaining('Tháng 11 âm lịch');
    await tester.scrollUntilVisible(tieuDe, 200);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cần thận trọng'), findsWidgets);
    expect(
      find.textContaining(
        'Cung tháng: Quan Lộc · '
        '3/1/2027 – 31/1/2027',
      ),
      findsWidgets,
    );
    expect(
      find.textContaining(
        'không phải dự báo sự kiện; nếu đang '
        'lo âu nhiều',
      ),
      findsOneWidget,
    );
    final nut = find.text('Vì sao — tháng 11');
    await tester.scrollUntilVisible(nut, 100);
    await tester.tap(nut);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Hóa Lộc lưu đóng tại cung tháng'),
      findsOneWidget,
    );
    // Quy ước lặp lại ở tầng Vì sao.
    expect(find.text('Lưu nguyệt: Tân Biên cách 1'), findsNWidgets(2));
    expect(find.text('Thu gọn Vì sao tháng 11'), findsOneWidget);
  });

  testWidgets('trạng thái offline: ước tính trước bấm, bấm gọi callback', (
    tester,
  ) async {
    var soLanBam = 0;
    await bomMau(tester, phong: 1, onYeuCauAi: () => soLanBam++);
    final uocTinh = find.textContaining(
      'Chi phí tối đa một lượt bấm: 4 lượt gọi (request), '
      '10.000 token vào + 6.000 token ra = 16.000 token',
    );
    await tester.scrollUntilVisible(uocTinh, 200);
    expect(find.text('Bản offline trên máy — đoạn nối offline, chưa dùng AI.'), findsOneWidget);
    await tester.tap(find.text('Nhờ AI viết đoạn nối'));
    await tester.pumpAndSettle();
    expect(soLanBam, 1);
  });

  testWidgets('chưa nối AI: nút không bấm được + ghi chú', (tester) async {
    await bomMau(tester, phong: 1);
    final nut = find.ancestor(
      of: find.text('Nhờ AI viết đoạn nối'),
      matching: find.byType(FilledButton),
    );
    await tester.scrollUntilVisible(nut, 200);
    expect(tester.widget<FilledButton>(nut).onPressed, isNull);
    expect(find.textContaining('Chưa nối AI ở màn này'), findsOneWidget);
  });

  testWidgets('đang tải có Hủy; lỗi có Thử lại; hủy/AI có thông báo', (
    tester,
  ) async {
    var huy = 0;
    await bomMau(
      tester,
      phong: 1,
      trangThai: TrangThaiLuanSau.dangTai,
      onHuyAi: () => huy++,
    );
    final nutHuy = find.text('Hủy lượt AI');
    await tester.scrollUntilVisible(nutHuy, 200);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(nutHuy);
    expect(huy, 1);

    var thuLai = 0;
    await bomMau(
      tester,
      phong: 1,
      trangThai: TrangThaiLuanSau.loi,
      onThuLaiAi: () => thuLai++,
    );
    final nutThuLai = find.text('Thử lại với AI');
    await tester.scrollUntilVisible(nutThuLai, 200);
    // Badge MT-08 + thông báo trạng thái cùng nói bản offline.
    expect(find.textContaining('đang hiện bản offline'), findsWidgets);
    expect(find.text('AI lỗi — đang hiện bản offline'), findsOneWidget);
    await tester.tap(nutThuLai);
    expect(thuLai, 1);

    await bomMau(tester, phong: 1, trangThai: TrangThaiLuanSau.daHuy);
    await tester.scrollUntilVisible(find.textContaining('Đã hủy lượt AI'), 200);
    expect(find.textContaining('có thể đã tính phí'), findsWidgets);

    await bomMau(tester, phong: 1, trangThai: TrangThaiLuanSau.ai);
    await tester.scrollUntilVisible(
      find.textContaining('Đoạn nối AI đã qua kiểm trong khung khóa'),
      200,
    );
    expect(find.text('Nhờ AI viết đoạn nối lần nữa'), findsOneWidget);
  });

  test('bài offline thật: năm nhuận 2025 có 13 thẻ, nhuận chung cung', () {
    final chart = TuViEngine.lap(
      TuViInput(
        ngay: 10,
        thang: 9,
        nam: 1991,
        gio: 2,
        phut: 0,
        gioiTinh: GioiTinh.nam,
        namXem: 2025,
      ),
    );
    final bai = baiLuanSauOfflineTuLaSo(chart);
    expect(bai.thang.length, 13);
    final nhuan = bai.thangNhuan;
    expect(nhuan, isNotNull);
    // 2025 âm nhuận tháng 6; thẻ nhuận ngay sau tháng 6, chung cung.
    expect(nhuan!.thangAm, 6);
    final i6 = bai.thang.indexWhere((t) => t.thangAm == 6 && !t.nhuan);
    expect(bai.thang[i6 + 1].nhuan, isTrue);
    expect(bai.thang[i6 + 1].cungThang, bai.thang[i6].cungThang);
    expect(bai.thang[i6 + 1].khoangDuongLich, contains('2025'));
    // Nhãn thật từ thuật toán tháng: không còn Yên tạm mọi
    // tháng, lý do nhãn nêu căn cứ, có tháng nổi bật.
    expect(bai.thang.every((t) => t.nhan == NhanThangLuanSau.yen), isFalse);
    expect(bai.thang.first.lyDoNhan, contains('Nhãn'));
    expect(
      bai.thang.where((t) => t.noiBat && !t.nhuan).length,
      inInclusiveRange(1, 4),
    );
    expect(bai.cauKhuynhHuong.length, lessThanOrEqualTo(90));
  });

  test('bài offline thật: năm thường 2026 có 12 thẻ, cung tháng thật', () {
    final chart = TuViEngine.lap(
      TuViInput(
        ngay: 10,
        thang: 9,
        nam: 1991,
        gio: 2,
        phut: 0,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      ),
    );
    final bai = baiLuanSauOfflineTuLaSo(chart);
    expect(bai.thang.length, 12);
    expect(bai.thangNhuan, isNull);
    // Đối chiếu lá mẫu: tháng 1 Phu Thê, tháng 12 Tử Tức.
    expect(bai.thang[0].cungThang, 'Phu Thê');
    expect(bai.thang[11].cungThang, 'Tử Tức');
    expect(bai.thang[0].khoangDuongLich, contains('2026'));
    expect(bai.doanLuanNam.join(' '), contains('tiểu hạn'));
    expect(bai.doanLuanNam.length, 5);
    expect(bai.thang.first.noiDung, isNot(contains('chưa viết luận')));
  });
}
