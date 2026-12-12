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
}
