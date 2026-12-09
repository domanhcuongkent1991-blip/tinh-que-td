import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tarot_deck_repository.dart';
import '../model/tarot_card.dart';
import '../tarot_controller.dart';
import 'widgets/tarot_card_widget.dart';

/// Chọn bộ bài — bộ mặc định đóng gói sẵn + các bộ người dùng tự thêm.
class DeckPickerPage extends ConsumerStatefulWidget {
  const DeckPickerPage({super.key});

  @override
  ConsumerState<DeckPickerPage> createState() => _DeckPickerPageState();
}

class _DeckPickerPageState extends ConsumerState<DeckPickerPage> {
  @override
  void initState() {
    super.initState();
    // Vào màn này là nạp lại danh sách: bộ người dùng vừa chép vào phải
    // hiện ngay, không dùng cache cũ.
    TarotDeckRepository.instance.invalidate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(tarotDecksProvider);
      ref.invalidate(tarotDeckProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final decksAsync = ref.watch(tarotDecksProvider);
    final current = ref.watch(tarotDeckProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bộ bài')),
      body: decksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Không nạp được danh sách bộ bài:\n$e'),
          ),
        ),
        data: (decks) {
          if (decks.isEmpty) {
            return const Center(child: Text('Chưa có bộ bài nào.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: decks.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i == decks.length) {
                return _HuongDanThemBo();
              }
              final deck = decks[i];
              final isCurrent = current.value?.id == deck.id;
              return _DeckTile(
                deck: deck,
                isCurrent: isCurrent,
                onTap: () async {
                  await ref.read(tarotDeckProvider.notifier).select(deck.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({
    required this.deck,
    required this.isCurrent,
    required this.onTap,
  });

  final TarotDeck deck;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TarotCardBack(deck: deck, width: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deck.ten,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (isCurrent)
                          Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                      ],
                    ),
                    if (deck.tacGia.isNotEmpty)
                      Text(
                        deck.tacGia,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Nhan(
                          text: deck.isBundled
                              ? 'Có sẵn trong app'
                              : 'Bạn tự thêm',
                        ),
                        if (deck.license.isNotEmpty) _Nhan(text: deck.license),
                      ],
                    ),
                    if (deck.tieuLe.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        deck.tieuLe,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Nhan extends StatelessWidget {
  const _Nhan({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _HuongDanThemBo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Thêm bộ bài của bạn', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            FutureBuilder<String?>(
              future: TarotDeckRepository.instance.userDeckRootPath(),
              builder: (context, snap) {
                final duongDan = snap.data ?? '…/tarot/decks';
                return Text(
                  'Chép thư mục bộ bài (có manifest.json + thư mục cards/) '
                  'vào:\n$duongDan/<ten-bo>/\n\n'
                  'Sau đó mở lại màn này, bộ sẽ hiện trong danh sách. '
                  'Xem docs/superpowers/specs/2026-12-02-tarot-deck-spec.md '
                  'để biết định dạng.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
