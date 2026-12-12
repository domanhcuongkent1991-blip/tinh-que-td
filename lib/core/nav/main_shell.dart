import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../theme/giay_do_components.dart';

/// Khung điều hướng 5 tab (Lịch / Kinh Dịch / Tarot / Tử Vi / Kỳ Môn) —
/// GoRouter `StatefulShellRoute.indexedStack`, mở app vào Lịch.
/// Lịch sử + Cài đặt là route đẩy qua 2 biểu tượng góc phải appbar
/// 5 màn gốc (quyết 12/12/2026, không còn tab Lịch sử/trang chủ riêng).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: MainNavBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}

/// Thanh điều hướng dưới 5 mục — tách riêng khỏi [MainShell] để test được
/// độc lập (không cần dựng cả GoRouter shell).
///
/// Nhãn tự co chữ vừa ô khi màn hẹp / cỡ chữ hệ thống lớn (lỗi D3 đối
/// chiếu 12/12/2026: nhãn bị cắt mép phải trên máy chủ nhân, nghi cỡ
/// chữ hệ thống lớn). Nhãn dài nhất "Kinh Dịch" đậm 12sp vượt ô 64dp
/// của màn 320dp (320/5) ở cỡ chữ 1,3 nên nhãn bị ngắt/cắt; cơ chế đo
/// bằng chính style theme nên đổi phông Noto Sans vẫn đúng số đo.
/// Cách sửa: đo nhãn dài nhất bằng chính style của theme rồi giảm cỡ chữ
/// nhãn vừa đủ để nhãn dài nhất lọt ô (chừa 2dp mỗi bên); màn rộng / cỡ
/// chữ thường thì giữ nguyên 12sp của theme, không co oan. Icon, màu,
/// độ đậm giữ nguyên theo theme.
class MainNavBar extends StatelessWidget {
  const MainNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _tabs = [
    // Icon tờ lịch tháng, phân biệt với đồng hồ Lịch sử góc phải.
    ('Lịch', GiayDoIconType.lich),
    ('Kinh Dịch', GiayDoIconType.que),
    ('Tarot', GiayDoIconType.laBai),
    ('Tử Vi', GiayDoIconType.sao),
    ('Kỳ Môn', GiayDoIconType.laBan),
  ];

  /// NavigationBar tự kẹp tỉ lệ chữ nhãn tối đa 1,3 (hằng số nội bộ
  /// `_kMaxLabelTextScaleFactor` của material_ui) — đo nhãn cũng kẹp
  /// cùng mức để số đo khớp chữ thật sẽ vẽ.
  static const _tiLeChuNhanToiDa = 1.3;

  /// Lề chừa mỗi bên nhãn trong ô, tránh chữ sát mép ô/mép màn hình.
  static const _leNgangNhan = 2.0;

  /// Cỡ chữ nhãn vừa ô: cỡ gốc của theme, chỉ giảm khi nhãn dài nhất
  /// (đo bằng style đậm của mục đang chọn — style rộng nhất) không lọt
  /// bề ngang một ô. Không giảm dưới 8,5sp để nhãn còn đọc được; ở
  /// 320dp + cỡ chữ 1,3 cỡ tính ra ≈10sp (hiệu dụng ≈13sp) nên sàn
  /// này không chạm trong phạm vi đã chốt.
  double _coChuNhan(BuildContext context, double beNgangThanh) {
    final kieuChon = Theme.of(context).navigationBarTheme.labelTextStyle
        ?.resolve({WidgetState.selected});
    final coGoc = kieuChon?.fontSize ?? 12;
    if (!beNgangThanh.isFinite || beNgangThanh <= 0) return coGoc;

    final beNgangO = beNgangThanh / _tabs.length - _leNgangNhan * 2;
    if (beNgangO <= 0) return coGoc;

    final tiLeChu = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _tiLeChuNhanToiDa);
    var rongNhat = 0.0;
    for (final (tieuDe, _) in _tabs) {
      final doChu = TextPainter(
        text: TextSpan(text: tieuDe, style: kieuChon),
        textDirection: Directionality.of(context),
        textScaler: tiLeChu,
      )..layout();
      rongNhat = math.max(rongNhat, doChu.width);
      doChu.dispose();
    }
    if (rongNhat <= beNgangO) return coGoc;
    return math.max(8.5, coGoc * beNgangO / rongNhat);
  }

  @override
  Widget build(BuildContext context) {
    final kieuNhanGoc = Theme.of(context).navigationBarTheme.labelTextStyle;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Safe-area ngang (tai thỏ khi xoay ngang): chừa padding
        // hai bên, nhãn đo theo bề ngang còn lại (mục nhỏ 5).
        final pad = MediaQuery.paddingOf(context);
        final coChu = _coChuNhan(
          context,
          constraints.maxWidth - pad.left - pad.right,
        );
        return Padding(
          padding: EdgeInsets.only(left: pad.left, right: pad.right),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            // Chỉ ghi đè cỡ chữ; màu/độ đậm/font vẫn lấy từ theme.
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) =>
                  kieuNhanGoc?.resolve(states)?.copyWith(fontSize: coChu),
            ),
            labelPadding: const EdgeInsets.only(top: 4),
            destinations: [
              for (var i = 0; i < _tabs.length; i++)
                NavigationDestination(
                  icon: GiayDoIcon(
                    _tabs[i].$2,
                    size: 24,
                    color: i == selectedIndex
                        ? AppTheme.doSon
                        : AppTheme.chuPhuDam,
                  ),
                  selectedIcon: GiayDoIcon(
                    _tabs[i].$2,
                    size: 25,
                    color: AppTheme.doSon,
                  ),
                  label: _tabs[i].$1,
                ),
            ],
          ),
        );
      },
    );
  }
}
