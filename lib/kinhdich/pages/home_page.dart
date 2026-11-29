import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Tab Kinh Dịch — PLACEHOLDER Task 1.
/// Task 8 viết lại đúng sketch doc mục 11 (hộp GIEO QUẺ + 2 card + quẻ gần nhất).
class KinhdichHomePage extends StatelessWidget {
  const KinhdichHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tinh Quẻ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Cài đặt',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Kinh Dịch',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}
