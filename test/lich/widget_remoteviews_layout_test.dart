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

    test('values-night giữ cùng palette giấy dó sáng', () {
      Map<String, String> mau(String duongDan) {
        final xml = doc(duongDan);
        return {
          for (final m in RegExp(
            r'<color name="([^"]+)">([^<]+)</color>',
          ).allMatches(xml))
            m.group(1)!: m.group(2)!,
        };
      }

      final sang = mau('android/app/src/main/res/values/colors_widget.xml');
      final toi = mau(
        'android/app/src/main/res/values-night/colors_widget.xml',
      );
      expect(toi, sang, reason: 'chế độ tối không đổi diện mạo khỏi mẫu');
      expect(sang['widget_nen'], '#FFF9EC');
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
      // Âm lịch tháng nhuận, viên thuốc tên thần dài, sự kiện dài và
      // dải đủ 6 giờ đều nhiều dòng; triện chồng góc ngoài hàng giữa.
      for (final id in ['tv_am_lich', 'tv_vien_thuoc', 'tv_gio_tot']) {
        expect(theCua(lon, id), contains('android:maxLines="2"'), reason: id);
      }
      expect(theCua(lon, 'tv_su_kien'), contains('android:maxLines="3"'));
      // Triện chỉ chừa 14dp ở dòng âm lịch, không bóp cột chữ.
      expect(theCua(lon, 'tv_am_lich'), contains('android:paddingEnd="14dp"'));
      expect(
        theCua(lon, 'tv_trien'),
        contains('android:layout_gravity="end|top"'),
      );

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
      // Hình học soát lại 2011: số ngày không vượt hộp 64dp, âm
      // lịch khổ hẹp rút dạng giữ chữ nhuận, triện/nút bù fontScale.
      expect(kt, isNot(contains('else 62f')));
      expect(kt, isNot(contains('62.5f')));
      expect(kt, contains('else 54f'));
      expect(kt, contains(r'"Âm $amNgan"'));
      expect(kt, contains('co(R.id.tv_trien'));
      expect(kt, contains('co(R.id.btn_hom_nay'));
      expect(kt, contains('coerceIn(0.5f, 1f)'));
      expect(kt, contains('optionsSanCo = newOptions'));
      expect(kt, contains('val anNut = rongDp in 1 until 130 ||'));
    });
  });
}
