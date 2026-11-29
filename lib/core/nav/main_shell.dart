import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

/// Khung điều hướng 4 tab (Kinh Dịch / Tarot / Tử Vi / Lịch sử) —
/// GoRouter `StatefulShellRoute.indexedStack`. Settings là route riêng qua appbar.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    ('Kinh Dịch', Icons.filter_6),
    ('Tarot', Icons.style),
    ('Tử Vi', Icons.auto_awesome),
    ('Lịch sử', Icons.history),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradient = theme.brightness == Brightness.dark
        ? AppTheme.darkScaffoldGradient
        : AppTheme.lightScaffoldGradient;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(child: shell),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (tieuDe, icon) in _tabs)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(icon, fill: 1),
              label: tieuDe,
            ),
        ],
      ),
    );
  }
}
