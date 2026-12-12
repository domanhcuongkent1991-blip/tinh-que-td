import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/kinhdich/kinhdich_controller.dart';

import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';

import 'gieo_page.dart';
import 'ket_qua_page.dart';

/// Tab Kinh Dịch — đúng sketch doc mục 11: hộp GIEO QUẺ nổi + 2 card
/// Tarot/Tử Vi + quẻ gần nhất (đọc từ lịch sử).
class KinhdichHomePage extends ConsumerWidget {
  const KinhdichHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  moTa: 'Rút bài, đọc nghĩa',
                  onTap: () => context.go('/tarot'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ModuleCard(
                  icon: Icons.auto_awesome,
                  tieuDe: 'Tử Vi',
                  moTa: 'Lập lá số 12 cung',
                  onTap: () => context.go('/tuvi'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Quẻ gần nhất (đọc từ lịch sử) ──
          Text('Quẻ gần nhất', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const _QueGanNhatCard(),
        ],
      ),
    );
  }
}

/// Card "quẻ gần nhất" — lấy bản ghi lịch sử mới nhất.
class _QueGanNhatCard extends ConsumerWidget {
  const _QueGanNhatCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final listAsync = ref.watch(historyListProvider);

    return listAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (_, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Không đọc được lịch sử',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.error),
          ),
        ),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Chưa có dữ liệu',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }
        final e = entries.first;
        final allAsync = ref.watch(queAllProvider);
        return allAsync.maybeWhen(
          data: (all64) {
            // Rehydrate như trang Lịch sử: bản ghi hỏng hiện thẻ lỗi,
            // không hiện "Quẻ #null"/ngày epoch (mục nhỏ 12).
            KetQuaGieo? ketQua;
            try {
              ketQua = KetQuaGieo.fromJson(e.ketQuaJson, all64);
            } catch (_) {
              ketQua = null;
            }
            if (ketQua == null) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Bản ghi gần nhất không đọc được.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.error),
                  ),
                ),
              );
            }
            final kq = ketQua;
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.push(
                  context,
                  KetQuaPage.route(kq, historyId: e.id),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              kq.queGoc.ten,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${kq.thoiDiem.day}/${kq.thoiDiem.month}/${kq.thoiDiem.year} '
                              '${kq.thoiDiem.hour.toString().padLeft(2, '0')}:'
                              '${kq.thoiDiem.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: theme.colorScheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            );
          },
          orElse: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Đang tải quẻ gần nhất…'),
            ),
          ),
        );
      },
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
