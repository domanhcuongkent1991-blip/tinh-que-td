// Hồi quy lỗi widget lớn 1.0.0-2008 trên realme 8 Pro (12/12/2026):
// layout dùng thẻ <View> thuần làm đường kẻ, RemoteViews không hỗ trợ
// nên launcher hiện "Đã xảy ra lỗi khi tải tiện ích".
// Danh sách thẻ hỗ trợ theo tài liệu Android RemoteViews; cố ý không
// dùng nhóm API 31 (CheckBox/RadioButton/RadioGroup/Switch) để widget
// nạp được trên máy cũ hơn.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const theHoTro = {
    // Layout
    'AdapterViewFlipper',
    'FrameLayout',
    'GridLayout',
    'GridView',
    'LinearLayout',
    'ListView',
    'RelativeLayout',
    'StackView',
    'ViewFlipper',
    // Widget
    'AnalogClock',
    'Button',
    'Chronometer',
    'ImageButton',
    'ImageView',
    'ProgressBar',
    'TextClock',
    'TextView',
  };

  // Quét MỌI layout widget (không khóa cứng 2 tên file): thêm widget
  // thứ ba sau này cũng tự vào lưới hồi quy.
  final tepWidget = Directory('android/app/src/main/res/layout')
      .listSync()
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last.startsWith('widget_'))
      .where((f) => f.path.endsWith('.xml'))
      .toList();
  test('có ít nhất 2 layout widget để quét', () {
    expect(tepWidget.length, greaterThanOrEqualTo(2));
  });
  for (final tep in tepWidget) {
    final ten = tep.uri.pathSegments.last;
    test('$ten chỉ dùng thẻ RemoteViews hỗ trợ', () {
      final xml = tep.readAsStringSync();
      final khongChuThich = xml.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
      final the = RegExp(r'<([A-Za-z][A-Za-z0-9_.]*)')
          .allMatches(khongChuThich)
          .map((m) => m.group(1)!)
          .toSet();
      expect(
        the.difference(theHoTro),
        isEmpty,
        reason: 'Thẻ ngoài danh sách RemoteViews: ${the.difference(theHoTro)}',
      );
      expect(the, isNot(contains('View')));
    });
  }

  // Hồi quy trạng thái ngày widget (máy thật 12/12/2026): quét nguồn
  // Kotlin để đột biến trả khóa dùng chung / bỏ onDeleted / bỏ extra
  // id bị bắt ngay, không chỉ kiểm hàm khóa thuần.
  test('trạng thái ngày riêng theo appWidgetId trong LichWidget.kt', () {
    final kt = File(
      'android/app/src/main/kotlin/com/tinhque/tinhque/LichWidget.kt',
    ).readAsStringSync();
    expect(kt, contains('khoaNgayDangXem(appWidgetId)'));
    expect(kt, contains('khoaNgayGoc(appWidgetId)'));
    expect(kt, contains('putExtra(EXTRA_APP_WIDGET_ID'));
    expect(kt, contains('tinhque://widget/'));
    expect(kt, contains('/mo"'));
    expect(
      'override fun onDeleted'.allMatches(kt).length,
      greaterThanOrEqualTo(2),
    );
    // Khóa cũ dùng chung không bao giờ được ĐỌC làm trạng thái.
    expect(kt, isNot(contains('getString(LichBaoNative.KEY_NGAY_DANG_XEM')));
    expect(kt, isNot(contains('getString(LichBaoNative.KEY_NGAY_GOC')));
  });

  // Hồi quy máy thật 13/12/2026 (bản 2010): sau khởi động widget
  // giống mẫu, rồi cập nhật RemoteViews làm nền nâu tối, cắt chữ
  // âm lịch/viên thuốc và mất dải Giờ hoàng đạo.
  group('Widget bám mẫu giấy dó sau cập nhật (2011)', () {
    String doc(String duongDan) => File(duongDan).readAsStringSync();
    String boChuThich(String xml) =>
        xml.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

    test('một palette sáng khóa cứng, không values-night widget', () {
      // Hướng A 2012: bỏ hẳn values-night/colors_widget.xml để chế
      // độ tối hệ thống không tự đổi nền khỏi mẫu giấy dó.
      expect(
        File(
          'android/app/src/main/res/values-night/colors_widget.xml',
        ).existsSync(),
        isFalse,
      );
      final sang = doc('android/app/src/main/res/values/colors_widget.xml');
      expect(sang, contains('<color name="widget_nen">#FFF9EC</color>'));
      // Hắc đạo xám ấm, không đỏ báo động.
      expect(
        sang,
        contains('<color name="widget_vien_thuoc_hac_nen">#E7DFD2</color>'),
      );
    });

    test('layout không dựa autoSize/ellipsis để giữ chữ chính', () {
      for (final tep in tepWidget) {
        final xml = boChuThich(tep.readAsStringSync());
        expect(
          xml,
          isNot(contains('autoSizeTextType')),
          reason: '${tep.path}: ColorOS bỏ qua autoSize',
        );
        // Chỉ dòng sự kiện phụ được ellipsis để báo còn nữa; chữ
        // chính phải xuống dòng, không cắt nghĩa lặng lẽ.
        final soEllipsize = 'android:ellipsize'.allMatches(xml).length;
        expect(
          soEllipsize,
          tep.path.endsWith('widget_lich_lon.xml') ? 1 : 0,
          reason: '${tep.path}: chỉ sự kiện phụ được ellipsis',
        );
      }
    });

    test('chuỗi dài nhất có chỗ xuống dòng trong widget lớn/nhỏ', () {
      // Cắt đúng thẻ của từng id (tới "/>") để đột biến maxLines
      // của một dòng không được dòng phía sau che cho xanh giả.
      String theCua(String xml, String id) {
        final batDau = xml.indexOf('@+id/$id');
        expect(batDau, greaterThanOrEqualTo(0), reason: id);
        final ketThuc = xml.indexOf('/>', batDau);
        expect(ketThuc, greaterThan(batDau), reason: id);
        return xml.substring(batDau, ketThuc);
      }

      final lon = boChuThich(
        doc('android/app/src/main/res/layout/widget_lich_lon.xml'),
      );
      // Âm lịch tháng nhuận + viên thuốc tên thần dài xuống dòng;
      // sự kiện đúng 1 dòng + …; dải giờ 6 ô + dải tuần 7 ô có mặt.
      for (final id in ['tv_am_lich', 'tv_vien_thuoc']) {
        expect(theCua(lon, id), contains('android:maxLines="2"'), reason: id);
      }
      expect(theCua(lon, 'tv_su_kien'), contains('android:maxLines="1"'));
      expect(theCua(lon, 'tv_su_kien'), contains('android:ellipsize="end"'));
      for (var i = 0; i < 6; i++) {
        expect(lon, contains('@+id/tv_gio_$i'), reason: 'ô giờ $i');
      }
      for (var i = 0; i < 7; i++) {
        expect(lon, contains('@+id/tv_tuan_$i'), reason: 'ô tuần $i');
        // Ô tuần đúng 2 dòng (B2), không quay lại 3 dòng kẹp lõi.
        expect(
          theCua(lon, 'tv_tuan_$i'),
          contains('android:maxLines="2"'),
          reason: 'ô tuần $i 2 dòng',
        );
      }
      expect(lon, contains('@+id/dai_gio'));
      expect(lon, contains('@+id/dai_tuan'));
      expect(lon, contains('@+id/tv_tiet_khi'));
      // Nút ‹ › vùng chạm 48dp ở hàng đầu (cột phải >=55% bề ngang:
      // số 80dp MT-01 + kẻ 15dp, cột phải = rộng − 115dp).
      for (final id in ['btn_ngay_truoc', 'btn_ngay_sau']) {
        expect(
          theCua(lon, id),
          contains('android:layout_width="48dp"'),
          reason: id,
        );
        expect(
          theCua(lon, id),
          contains('android:layout_height="48dp"'),
          reason: id,
        );
      }
      expect(
        theCua(lon, 'btn_hom_nay'),
        contains('android:layout_height="48dp"'),
      );
      expect(theCua(lon, 'tv_so_ngay'), contains('android:layout_width="80dp"'));

      final nho = boChuThich(
        doc('android/app/src/main/res/layout/widget_lich_nho.xml'),
      );
      for (final id in ['tv_dau_to', 'tv_am_lich', 'tv_vien_thuoc']) {
        expect(theCua(nho, id), contains('android:maxLines="2"'), reason: id);
      }
    });

    test('options đọc đủ bốn số và chọn cặp theo hướng màn hình', () {
      final kt = doc(
        'android/app/src/main/kotlin/com/tinhque/tinhque/LichWidget.kt',
      );
      for (final hang in [
        'OPTION_APPWIDGET_MIN_WIDTH',
        'OPTION_APPWIDGET_MIN_HEIGHT',
        'OPTION_APPWIDGET_MAX_WIDTH',
        'OPTION_APPWIDGET_MAX_HEIGHT',
        'kichThuocHienTai(',
        'ORIENTATION_LANDSCAPE',
        'hienDaiGio(caoDp)',
        'setTextViewTextSize',
      ]) {
        expect(kt, contains(hang), reason: hang);
      }
      // Đột biến cũ: lấy minHeight làm chiều cao hiện tại.
      expect(kt, isNot(contains('val caoDp = options')));
      expect(kt, isNot(contains('caoDp in 1 until 125')));
      // Hoán đổi min/max khi truyền tham số phải bị bắt: mỗi tên
      // tham số đi kèm đúng hằng options của nó.
      for (final cap in [
        'minWidth = options?.getInt(',
        'minHeight = options?.getInt(',
        'maxWidth = options?.getInt(',
        'maxHeight = options?.getInt(',
      ]) {
        expect(kt, contains(cap), reason: cap);
      }
      final doanOptions = kt.substring(
        kt.indexOf('kichThuocHienTai('),
        kt.indexOf('val rongDp'),
      );
      expect(
        doanOptions.indexOf('OPTION_APPWIDGET_MIN_WIDTH'),
        lessThan(doanOptions.indexOf('OPTION_APPWIDGET_MIN_HEIGHT')),
      );
      expect(
        doanOptions.indexOf('OPTION_APPWIDGET_MIN_HEIGHT'),
        lessThan(doanOptions.indexOf('OPTION_APPWIDGET_MAX_WIDTH')),
      );
      expect(
        doanOptions.indexOf('OPTION_APPWIDGET_MAX_WIDTH'),
        lessThan(doanOptions.indexOf('OPTION_APPWIDGET_MAX_HEIGHT')),
      );
      // MT-01: hộp 80dp + trần cỡ động 1,28em qua logic thuần,
      // không khóa hồi quy cặp 72dp/60sp gây cắt số; âm lịch khổ
      // hẹp rút dạng giữ chữ nhuận, bù fontScale qua buPhongChu.
      // MT-04: cỡ số ngày qua tang.coSoNgaySp (trần ngang MT-01
      // + trần dọc chốt lõi giữa trong Logic).
      expect(kt, contains('tang.coSoNgaySp'));
      expect(kt, contains('coSoNgayNho(rongDp, caoDp, fontScale)'));
      expect(kt, contains('moTaSoNgay('));
      expect(kt, contains(r'"Âm $amNgan"'));
      expect(kt, contains('co(R.id.btn_hom_nay'));
      expect(kt, contains('buPhongChu(fontScale)'));
      // MT-04: tangLon nhận em hai dòng tiêu đề thật + cờ ngày
      // khác; cỡ tiêu đề/số ngày lấy từ tang (trần vật lý/chốt
      // lõi giữa), nút ↩ khổ hẹp.
      expect(kt, contains('xemNgayKhac = ngayXem != homNay'));
      expect(kt, contains('emThietKeTieuDe(thu)'));
      expect(kt, contains('tang.tieuDe.coDanhNghiaSp'));
      expect(kt, contains('tang.coSoNgaySp'));
      expect(kt, contains('btn_hom_nay_rut'));
      expect(kt, contains('moTaTieuDeLon(thu, thang, nam)'));
      expect(kt, contains('khungGioGanNhat('));
      expect(kt, contains('daiTuan(ngayXem, homNay)'));
      expect(kt, contains('nhoMoRong('));
      expect(kt, contains('optionsSanCo = newOptions'));
    });

    test('initialLayout không hiện ngày giả, hàng đầu cao theo nội dung', () {
      for (final tep in tepWidget) {
        final xml = boChuThich(tep.readAsStringSync());
        // N5: chữ đệm chờ cập nhật, không ngày mẫu như ngày thật.
        expect(xml, contains('Tinh Quẻ'), reason: tep.path);
        expect(xml, contains('Đang cập nhật…'), reason: tep.path);
        expect(xml, isNot(contains('28 tháng Mười')), reason: tep.path);
        expect(xml, isNot(contains('android:text="15"')), reason: tep.path);
        expect(xml, isNot(contains('android:text="12"')), reason: tep.path);
      }
      final lon = boChuThich(
        doc('android/app/src/main/res/layout/widget_lich_lon.xml'),
      );
      // MT-04: hàng đầu wrap_content + minHeight 34dp cao theo
      // nội dung, KHÔNG khóa hằng số 34dp cố định từng cắt dòng
      // hai tiêu đề; bất đẳng thức tổng khóa ở test Kotlin.
      // Nút phủ vẫn 48dp vùng chạm, nút ↩ khổ hẹp có mặt.
      expect(lon, contains('android:minHeight="34dp"'));
      expect(lon, isNot(contains('android:layout_height="34dp"')));
      expect(lon, contains('@+id/btn_hom_nay_rut'));
      expect(lon, contains('android:text="↩"'));
      // Hàng viên thuốc có id để ẩn hẳn cả margin khi trống;
      // ô tuần 2 dòng nhường chiều cao cho phần lõi (B2).
      expect(lon, contains('@+id/hang_vien_thuoc'));
      expect(lon, contains('android:layout_height="48dp"'));
      final kt = doc(
        'android/app/src/main/kotlin/com/tinhque/tinhque/LichWidget.kt',
      );
      // N3: 2x2 giữ nút chuyển ngày ở mọi khổ, không ẩn nút nữa.
      expect(kt, isNot(contains('val anNut')));
      expect(kt, contains('ACTION_CHON_NGAY'));
      expect(kt, contains('nhanNgayAm('));
      // C2/N-a: ô giờ nổi minWidth theo phóng chữ + nhãn rút.
      expect(kt, contains('"setMinWidth"'));
      expect(kt, contains('minWidthOGioNoi(rongDp, fontScale)'));
      expect(kt, contains('if (hep) "Giờ tốt" else "Giờ hoàng đạo"'));
      // B1/N-b: nhãn hoàng/hắc gộp dòng âm ở khổ sàn, ô tuần có
      // mô tả TalkBack riêng.
      expect(kt, contains('nhanGopDongAm'));
      expect(kt, contains('moTaONgayTuan(o, soDuong)'));
      expect(kt, contains('setContentDescription('));
    });
  });
}
