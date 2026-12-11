import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/tuvi/data/tuvi_dien_giai_loader.dart';
import 'package:tinhque/tuvi/model/ngu_hanh_sao.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

/// Bố cục lá số ở kích thước điện thoại: sao phụ 2 cột không tràn/đè,
/// chân ô có chi + vòng Tràng Sinh + nhãn Tuần/Triệt.
void main() {
  final inputs = [
    TuViInput(
      hoTen: '',
      nam: 1991,
      thang: 9,
      ngay: 10,
      gio: 2,
      phut: 0,
      gioiTinh: GioiTinh.nam,
      laAmLich: false,
      namXem: 2026,
    ),
    TuViInput(
      hoTen: '',
      nam: 2003,
      thang: 10,
      ngay: 10,
      gio: 8,
      phut: 0,
      gioiTinh: GioiTinh.nu,
      laAmLich: false,
      namXem: 2026,
    ),
    TuViInput(
      hoTen: '',
      nam: 1997,
      thang: 5,
      ngay: 12,
      gio: 10,
      phut: 0,
      gioiTinh: GioiTinh.nu,
      laAmLich: false,
      namXem: 2026,
    ),
  ];

  for (final input in inputs) {
    testWidgets('không tràn bố cục ${input.nam} ở 360x800', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: LaSoPage(initialInput: input)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tuần'), findsWidgets);
      expect(find.text('Triệt'), findsWidgets);
    });
  }

  testWidgets('mẫu đã duyệt: cỡ chữ cố định từng tầng, ô giữa căn giữa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LaSoPage(initialInput: inputs.first)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    double coChu(String chu) =>
        tester.widget<Text>(find.textContaining(chu).first).style!.fontSize!;
    // Sao phụ ở ô ít sao và ô nhiều sao cùng một cỡ (không co theo số sao).
    expect(coChu('Thai Phụ'), coChu('Thiên Thọ'));
    expect(coChu('Thai Phụ'), 7);
    expect(coChu('Thái Dương (H)'), closeTo(29 / 3, 0.001));
    expect(coChu('MỆNH'), closeTo(22 / 3, 0.001));
    // Mẫu 4: Thân ghi trong tên cung, tứ hóa sao riêng in đậm,
    // không còn ký hiệu [L]/[Q] cạnh sao.
    expect(find.textContaining('PHÚC ĐỨC <THÂN>'), findsOneWidget);
    expect(find.textContaining('Hóa Lộc'), findsWidgets);
    expect(find.textContaining('[L]'), findsNothing);
    expect(find.textContaining('[Q]'), findsNothing);
    // Ô giữa: kết luận như lá mẫu; chân ô hiện tháng tiểu vận.
    expect(find.text('Âm Dương nghịch lý'), findsOneWidget);
    expect(find.text('Cục sinh Mệnh'), findsOneWidget);
    expect(find.text('Thân cư Phúc Đức'), findsOneWidget);
    expect(find.text('Tháng 12'), findsOneWidget);
    expect(find.text('Tháng 1'), findsOneWidget);
  });

  test('bảng hành đủ mọi sao app hiển thị, không sao chưa rõ hành', () {
    const khongHien = {
      'Âm Sát', 'Thiên Vu', 'Thiên Nguyệt', 'Niên Giải',
      'Tuần Không', 'Tuần Phù', 'Triệt Không', 'Triệt Phù',
      // Vòng Tràng Sinh hiện ở chân ô, không tô màu sao.
      'Tràng Sinh', 'Mộc Dục', 'Quan Đới', 'Lâm Quan', 'Đế Vượng',
      'Suy', 'Bệnh', 'Tử', 'Mộ', 'Tuyệt', 'Thai', 'Dưỡng',
    };
    final hienThi = <String>{
      for (final e in tenSao.entries)
        if (!e.key.endsWith('_jiangqian12') &&
            !e.key.startsWith('flow_') &&
            !khongHien.contains(e.value))
          e.value,
      ...tenSaoTuAn.values,
      ...tenTuHoa,
      // Sao lưu năm xem.
      'Thái Tuế', 'Tang Môn', 'Bạch Hổ', 'Lộc Tồn', 'Kình Dương',
      'Đà La', 'Thiên Mã', 'Thiên Khốc', 'Thiên Hư',
    };
    expect(
      hienThi.difference(nguHanhSao.keys.toSet()),
      isEmpty,
      reason: 'sao hiển thị thiếu hành phải ghi rõ, không tự gán',
    );
    expect(saoChuaRoHanh, isEmpty);
  });

  test(
    'cách an sao phụ từ asset CC BY-NC, sao không có nguồn trả null',
    () async {
      final loader = await TuViDienGiaiLoader.tai();
      expect(loader.cachAnSao('Tam Thai'), contains('Tả Phù'));
      expect(loader.cachAnSao('Thai Phụ'), isNull);
      expect(loader.giaiCho('Thai Phụ', 0, 'Mệnh'), contains('Tính chất gốc'));
    },
  );
}
