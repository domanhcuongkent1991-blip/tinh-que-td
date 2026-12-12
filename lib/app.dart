import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'core/disclaimer/first_launch_gate.dart';
import 'core/history/history_page.dart';
import 'core/nav/main_shell.dart';
import 'core/settings/settings_page.dart';
import 'core/theme/app_theme.dart';
import 'kinhdich/pages/home_page.dart';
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
    initialLocation: '/kinhdich',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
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
              GoRoute(
                path: '/tarot',
                builder: (_, _) => const TarotHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tuvi',
                builder: (_, _) => const LaSoPage(),
              ),
            ],
          ),
          // Tab thứ 4: Kỳ Môn (chèn trước Lịch sử).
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lichsu',
                builder: (_, _) => const HistoryPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsPage(),
      ),
    ],
  );
}

/// Root app — Material 3, theme "Đêm huyền bí" (dark identity + light đầy đủ).
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = _taoRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tinh Quẻ',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
      // Gate lần đầu nằm TRÊN router → khi chưa đồng ý thì không điều hướng
      // được, không back được, không lọt vào app.
      builder: (context, child) => FirstLaunchGate(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
