import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'gieo_page.dart';

/// Tab Kinh Dịch — đúng sketch doc mục 11: hộp GIEO QUẺ nổi + 2 card
/// Tarot/Tử Vi + quẻ gần nhất (nối lịch sử ở Task 9).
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Hộp GIEO QUẺ nổi ──
          _GieoBox(onTap: () => Navigator.push(context, GieoPage.route())),
          const SizedBox(height: 16),

          // ── 2 card Tarot / Tử Vi ──
          Row(
            children: [
              Expanded(
                child: _ModuleCard(
                  icon: Icons.style,
                  tieuDe: 'Tarot',
                  moTa: 'Đang phát triển',
                  onTap: () => context.go('/tarot'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ModuleCard(
                  icon: Icons.auto_awesome,
                  tieuDe: 'Tử Vi',
                  moTa: 'Đang phát triển',
                  onTap: () => context.go('/tuvi'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Quẻ gần nhất (nối Task 9) ──
          Text('Quẻ gần nhất', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Chưa có dữ liệu',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GieoBox extends StatelessWidget {
  const _GieoBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.filter_6, size: 44, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GIEO QUẺ',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mai Hoa Dịch Số — theo giờ hoặc 2 số tùy hứng',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.icon,
    required this.tieuDe,
    required this.moTa,
    required this.onTap,
  });

  final IconData icon;
  final String tieuDe;
  final String moTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(tieuDe, style: theme.textTheme.titleMedium),
              Text(
                moTa,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
