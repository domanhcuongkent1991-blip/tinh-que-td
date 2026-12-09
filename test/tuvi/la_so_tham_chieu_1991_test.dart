import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

/// Đối chiếu lá số tham chiếu tuvivietnam.vn (ảnh chủ nhân gửi 09/12/2026):
/// nam sinh 10/9/1991 02:00 dương lịch, xem hạn 2026.
void main() {
  final input = TuViInput(
    hoTen: '',
    nam: 1991,
    thang: 9,
    ngay: 10,
    gio: 2,
    phut: 0,
    gioiTinh: GioiTinh.nam,
    laAmLich: false,
    namXem: 2026,
  );

  test('vị trí sao/đại vận/tuần triệt khớp lá tham chiếu', () {
    final chart = TuViEngine.lap(input);
    expect(tenChi[chart.cungMenh], 'Thân');
    expect(tenChi[chart.cungThan], 'Tuất');
    expect(chart.cuc, 6);
    expect(chart.tuoi, 36);
    expect(tenChi[chart.daiVanHienTai!.chi], 'Tỵ');
    expect(chart.daiVanHienTai!.tuoiBatDau, 36);

    String cungCua(String tenSao) => tenChi[chart.cung
        .firstWhere((c) => c.sao.any((s) => s.ten == tenSao))
        .chi];
    // Chính tinh + sao chính theo ảnh mẫu.
    expect(cungCua('Thái Dương'), 'Thân');
    expect(cungCua('Cự Môn'), 'Thân');
    expect(cungCua('Thiên Cơ'), 'Tuất');
    expect(cungCua('Thiên Lương'), 'Tuất');
    expect(cungCua('Tử Vi'), 'Hợi');
    expect(cungCua('Thất Sát'), 'Hợi');
    expect(cungCua('Thiên Phủ'), 'Tỵ');
    expect(cungCua('Liêm Trinh'), 'Mão');
    expect(cungCua('Phá Quân'), 'Mão');
    expect(cungCua('Hỏa Tinh'), 'Thân');
    expect(cungCua('Linh Tinh'), 'Hợi');
    // Dị bản đã chốt: app giữ nhatnguyet Khôi Ngọ/Việt Dần cho can Tân,
    // trang mẫu ngược lại (Việt Ngọ/Khôi Dần) — ghi rõ, không sửa.
    expect(cungCua('Thiên Khôi'), 'Ngọ');
    expect(cungCua('Thiên Việt'), 'Dần');

    // Tuần Tuất/Hợi, Triệt Thìn/Tỵ (nhãn đen trên viền ô ảnh mẫu).
    expect(
        chart.cung.where((c) => c.tuanTrung).map((c) => tenChi[c.chi]),
        containsAll(['Tuất', 'Hợi']));
    expect(
        chart.cung.where((c) => c.trietLo).map((c) => tenChi[c.chi]),
        containsAll(['Thìn', 'Tỵ']));

    // Đại vận Âm Nam đi nghịch từ Mệnh 6 tuổi.
    final dv = {
      for (final c in chart.cung) tenChi[c.chi]: c.tuoiBatDauDaiVan
    };
    expect(dv['Thân'], 6);
    expect(dv['Mùi'], 16);
    expect(dv['Ngọ'], 26);
    expect(dv['Tỵ'], 36);
    expect(dv['Thìn'], 46);

    // Sao lưu 2026 (Bính Ngọ) theo ảnh mẫu.
    String cungLuu(String ten) => tenChi[chart.cung
        .firstWhere((c) => c.saoLuu.contains(ten))
        .chi];
    expect(cungLuu('Thái Tuế'), 'Ngọ');
    expect(cungLuu('Tang Môn'), 'Thân');
    expect(cungLuu('Bạch Hổ'), 'Dần');
    expect(cungLuu('Lộc Tồn'), 'Tỵ');
    expect(cungLuu('Kình Dương'), 'Ngọ');
    expect(cungLuu('Đà La'), 'Thìn');
    expect(cungLuu('Thiên Mã'), 'Thân');
    expect(cungLuu('Thiên Khốc'), 'Tý');
    expect(cungLuu('Thiên Hư'), 'Tý');

    // Vòng Tràng Sinh có đủ 12, đúng vị trí ảnh mẫu (chân ô).
    expect(cungCua('Tràng Sinh'), 'Dần');
    expect(cungCua('Đế Vượng'), 'Tuất');
    expect(cungCua('Bệnh'), 'Thân');
    expect(cungCua('Tuyệt'), 'Tỵ');

    // Tứ hóa lưu Bính: Đồng Lộc, Cơ Quyền, Xương Khoa, Liêm Kỵ.
    expect(chart.tuHoaLuu['Thiên Đồng'], TuHoa.loc);
    expect(chart.tuHoaLuu['Liêm Trinh'], TuHoa.ky);
  });

  testWidgets('lá số mới: sao lưu, Tràng Sinh, nút zoom/chụp ảnh',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(home: LaSoPage(initialInput: input)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('L.Thái Tuế'), findsOneWidget);
    expect(find.text('L.Lộc Tồn'), findsOneWidget);
    expect(find.text('Tràng Sinh'), findsOneWidget);
    expect(find.byTooltip('Phóng to lá số'), findsOneWidget);
    expect(find.byTooltip('Thu nhỏ lá số'), findsOneWidget);
    expect(find.byTooltip('Chụp ảnh lá số'), findsOneWidget);
    await tester.tap(find.byTooltip('Phóng to lá số'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Đặt lại kích thước lá số'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
