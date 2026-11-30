import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'core/history/history_page.dart';
import 'core/nav/main_shell.dart';
import 'core/settings/settings_page.dart';
import 'core/theme/app_theme.dart';
import 'kinhdich/pages/home_page.dart';
import 'kinhdich/pages/placeholder_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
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
              builder: (_, _) => const PlaceholderPage(tieuDe: 'Tarot'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tuvi',
              builder: (_, _) => const PlaceholderPage(tieuDe: 'Tử Vi'),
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

/// Root app — Material 3, theme "Đêm huyền bí" (dark identity + light đầy đủ).
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tinh Quẻ',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
