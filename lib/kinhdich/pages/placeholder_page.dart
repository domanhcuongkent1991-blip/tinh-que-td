import 'package:material_ui/material_ui.dart';

/// Placeholder cho tab chưa làm trong phase này (Tarot / Tử Vi / Lịch sử / Cài đặt).
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.tieuDe, this.thongBao});

  final String tieuDe;
  final String? thongBao;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tieuDe)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hourglass_empty,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              thongBao ?? 'Đang phát triển',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
