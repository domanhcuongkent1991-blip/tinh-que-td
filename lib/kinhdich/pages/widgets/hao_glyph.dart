import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';

/// Vẽ 1 hào: dương = thanh liền; âm = 2 thanh có khe.
///
/// Hình dạng phụ thuộc **chỉ** [yang]; màu phụ thuộc **chỉ** [dong]. Nhờ vậy hào âm
/// động vẫn giữ khe ở giữa (đọc đúng hình quẻ) thay vì bị vẽ thành thanh liền.
class HaoGlyph extends StatelessWidget {
  const HaoGlyph({
    super.key,
    required this.yang,
    required this.dong,
    this.width = 120,
    this.height = 14,
  });

  /// true = hào dương (thanh liền), false = hào âm (2 thanh có khe).
  final bool yang;

  /// true = hào động (tô màu accent).
  final bool dong;

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final mau = dong ? g.doSon : g.nauMuc.withValues(alpha: 0.88);

    // Hào âm: 2 thanh + 1 khe ở giữa; hào dương: 1 thanh liền.
    const tyLeKhe = 0.08;
    final khe = width * tyLeKhe;
    final doRongThanh = yang ? width : (width - khe) / 2;

    // Hào là hình trang trí; nhãn đọc màn hình do nơi chứa cung cấp
    // (tên quẻ + hào động), không đọc từng thanh hào.
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!yang) ...[
              _thanh(doRongThanh, mau),
              SizedBox(width: khe),
              _thanh(doRongThanh, mau),
            ] else
              _thanh(doRongThanh, mau),
          ],
        ),
      ),
    );
  }

  Widget _thanh(double w, Color c) => Container(
    width: w,
    height: height,
    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
  );
}
