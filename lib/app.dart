import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'core/disclaimer/first_launch_gate.dart';
import 'core/history/history_page.dart';
import 'core/nav/main_shell.dart';
import 'core/settings/settings_page.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/giay_do_components.dart';
import 'kinhdich/pages/home_page.dart';
import 'lich/logic/lich_bao_channel.dart';
import 'lich/model/lich_bao_model.dart';
import 'lich/pages/lich_bao_page.dart';
import 'lich/pages/lich_chi_tiet_page.dart';
import 'lich/pages/lich_thang_page.dart';
import 'kymon/model/kymon_model.dart';
import 'kymon/pages/ban_page.dart';
import 'kymon/pages/kymon_home_page.dart';
import 'tarot/pages/tarot_home_page.dart';
import 'tuvi/pages/la_so_page.dart';

/// Tạo router MỚI cho mỗi lần khởi tạo app.
///
/// Router là stateful: nếu dùng global singleton thì trạng thái điều hướng
/// (vị trí hiện tại) rò sang lần khởi tạo app sau — trong test điều này làm
/// test sau bắt đầu ở màn của test trước. Mỗi `App` có router riêng.
GoRouter _taoRouter() {
  return GoRouter(
    navigatorKey: GlobalKey<NavigatorState>(),
    initialLocation: '/lich', // mở app vào Lịch (quyết 12/12/2026)
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          // Tab 1: Lịch (màn mở đầu, thẻ Hôm nay thay trang chủ riêng).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lich',
                builder: (_, _) => const LichThangPage(),
                routes: [
                  GoRoute(path: 'bao', builder: (_, _) => const LichBaoPage()),
                  GoRoute(
                    path: 'ngay/:date',
                    builder: (context, state) {
                      // Chỉ nhận yyyy-MM-dd, ngày tồn tại thật, năm
                      // 1900–2100 (deep link lạ) — sai thì về hôm nay,
                      // không mở chi tiết rỗng trường.
                      final d = docNgayMo(state.pathParameters['date']);
                      return LichChiTietPage(ngayDuong: d ?? DateTime.now());
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/kinhdich',
                builder: (_, _) => const KinhdichHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/tarot', builder: (_, _) => const TarotHomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/tuvi', builder: (_, _) => const LaSoPage()),
            ],
          ),
          // Tab thứ 5: Kỳ Môn.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/kymon',
                builder: (_, _) => const KymonHomePage(),
                routes: [
                  GoRoute(
                    path: 'ban',
                    builder: (context, state) => BanPage(
                      ban: state.extra is KyMonBan
                          ? state.extra as KyMonBan
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Lịch sử + Cài đặt: route đẩy từ 2 biểu tượng góc phải appbar
      // 5 màn gốc; back quay về tab đang đứng.
      GoRoute(path: '/lichsu', builder: (_, _) => const HistoryPage()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );
}

/// Root app — Hướng 1 giấy dó tinh xảo, ép sáng; Hướng 3 đêm chàm
/// chưa được duyệt nên chưa mở chế độ tối toàn app.
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  late final GoRouter _router = _taoRouter();

  bool _dangDongBo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Đồng bộ mốc báo + ảnh chụp widget và mở ngày được yêu cầu từ
    // thông báo/widget (nếu có), chạy sau khung hình đầu.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dongBoVaMoNgay();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Warm start: app đang chạy nền, bấm thông báo/widget chỉ đưa
    // intent mới vào MainActivity (onNewIntent) chứ không chạy lại
    // initState — phải đọc lại layNgayMoApp mỗi lần resume mới mở
    // đúng ngày. Native tiêu thụ extra một lần nên resume thường
    // (không bấm thông báo) đọc được null, không nhảy ngày bất ngờ.
    // Đồng bộ lại luôn để nạp tiếp mốc báo sau trần 400.
    if (state == AppLifecycleState.resumed) {
      _dongBoVaMoNgay();
    }
  }

  Future<void> _dongBoVaMoNgay() async {
    if (_dangDongBo) return;
    _dangDongBo = true;
    try {
      await dongBoLichBaoVaWidget();
      final ngayMo = await const LichBaoChannel().layNgayMoApp();
      if (!mounted) return;
      final d = docNgayMo(ngayMo);
      if (d == null) return;
      _router.push('/lich/ngay/${maNgay(d)}');
    } catch (_) {
      // Lỗi kênh native không bao giờ chặn mở app.
    } finally {
      _dangDongBo = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tinh Quẻ',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      routerConfig: _router,
      // Gate lần đầu nằm TRÊN router → khi chưa đồng ý thì không điều hướng
      // được, không back được, không lọt vào app.
      builder: (context, child) => PaperBackground(
        child: FirstLaunchGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
