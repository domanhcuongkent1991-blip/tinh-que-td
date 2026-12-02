import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../model/tarot_card.dart';
import '../tarot_controller.dart';
import 'deck_picker_page.dart';
import 'la_chi_tiet_page.dart';
import 'widgets/tarot_card_widget.dart';

/// Màn Tarot — rút bài, lật lá, đọc nghĩa.
class TarotHomePage extends ConsumerStatefulWidget {
  const TarotHomePage({super.key});

  @override
  ConsumerState<TarotHomePage> createState() => _TarotHomePageState();
}

class _TarotHomePageState extends ConsumerState<TarotHomePage> {
  final _soLaController = TextEditingController(text: '3');
  bool _daLat = false;

  @override
  void dispose() {
    _soLaController.dispose();
    super.dispose();
  }

  Future<void> _rut() async {
    final so = int.tryParse(_soLaController.text.trim()) ?? 3;
    if (so > kSoLaToiDa) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mỗi lần chỉ rút tối đa $kSoLaToiDa lá.')),
      );
    }
    await ref.read(tarotDrawProvider.notifier).draw(so);
    if (mounted) setState(() => _daLat = false);
  }

  void _lat() => setState(() => _daLat = true);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deckAsync = ref.watch(tarotDeckProvider);
    final las = ref.watch(tarotDrawProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarot'),
        actions: [
          IconButton(
            tooltip: 'Chọn bộ bài',
            icon: const Icon(Icons.library_books_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DeckPickerPage()),
            ),
          ),
        ],
      ),
      body: deckAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Không nạp được bộ bài:\n$e',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (deck) {
          if (deck == null) {
            return const Center(child: Text('Chưa có bộ bài nào.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _Header(deck: deck),
              const SizedBox(height: 20),
              _Controls(
                controller: _soLaController,
                onDraw: _rut,
                onFlip: _lat,
                onShuffle: () =>
                    ref.read(tarotDrawProvider.notifier).shuffle(),
                canFlip: las.isNotEmpty,
                daLat: _daLat,
              ),
              const SizedBox(height: 24),
              if (las.isEmpty)
                _EmptyState(deck: deck)
              else
                _Spread(deck: deck, las: las, daLat: _daLat),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.deck});

  final TarotDeck deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(deck.ten, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(
          '${deck.tacGia} · ${deck.license}',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.controller,
    required this.onDraw,
    required this.onFlip,
    required this.onShuffle,
    required this.canFlip,
    required this.daLat,
  });

  final TextEditingController controller;
  final VoidCallback onDraw;
  final VoidCallback onFlip;
  final VoidCallback onShuffle;
  final bool canFlip;
  final bool daLat;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 88,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              labelText: 'Số lá',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: onDraw,
          icon: const Icon(Icons.shuffle),
          label: const Text('Rút bài'),
        ),
        OutlinedButton.icon(
          onPressed: canFlip && !daLat ? onFlip : null,
          icon: const Icon(Icons.flip_to_back),
          label: const Text('Lật lá'),
        ),
        OutlinedButton.icon(
          onPressed: canFlip ? onShuffle : null,
          icon: const Icon(Icons.casino_outlined),
          label: const Text('Trộn lại'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.deck});

  final TarotDeck deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 24),
        TarotCardBack(deck: deck, width: 120),
        const SizedBox(height: 20),
        Text(
          'Rút bài để bắt đầu',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Chọn số lá rồi bấm "Rút bài".',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread({
    required this.deck,
    required this.las,
    required this.daLat,
  });

  final TarotDeck deck;
  final List<LaDaRut> las;
  final bool daLat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lá đã rút (${las.length})',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final soLa = las.length.clamp(1, 5);
            final w =
                ((constraints.maxWidth - (soLa - 1) * 12) / soLa).clamp(60.0, 150.0);
            return Wrap(
              spacing: 12,
              runSpacing: 16,
              children: [
                for (final l in las)
                  _LaSlot(
                    deck: deck,
                    la: l,
                    width: w,
                    daLat: daLat,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (daLat) ...[
          Text('Nghĩa các lá', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final l in las)
            _YDienCard(deck: deck, la: l),
          const SizedBox(height: 8),
          Text(
            'Nghĩa trên là cách diễn giải truyền thống, mang tính tham khảo '
            'chứ không phải dự đoán chắc chắn.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _LaSlot extends StatelessWidget {
  const _LaSlot({
    required this.deck,
    required this.la,
    required this.width,
    required this.daLat,
  });

  final TarotDeck deck;
  final LaDaRut la;
  final double width;
  final bool daLat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = la.card;

    void moChiTiet() {
      Navigator.of(context).push(LaChiTietPage.route(deck, la));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!daLat)
          TarotCardBack(deck: deck, width: width)
        else
          TarotCardWidget(
            deck: deck,
            cardInDeck: TarotCardInDeck(card: card, file: la.file),
            anhLung: deck.anhLung,
            nguocLa: la.nguocLa,
            width: width,
            onTap: moChiTiet,
          ),
        const SizedBox(height: 6),
        SizedBox(
          width: width,
          child: InkWell(
            onTap: daLat ? moChiTiet : null,
            child: Text(
              daLat ? card.ten : '—',
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (daLat && la.nguocLa)
          Text(
            'Ngược',
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _YDienCard extends StatelessWidget {
  const _YDienCard({required this.deck, required this.la});

  final TarotDeck deck;
  final LaDaRut la;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = la.card;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    card.ten,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (la.nguocLa)
                  Chip(
                    label: const Text('Ngược'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final k in card.tuKhoa)
                  Chip(
                    label: Text(k),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(card.nghia(la.nguocLa), style: theme.textTheme.bodyMedium),
            if (card.tinhYeu != null && card.tinhYeu!.isNotEmpty) ...[
              const SizedBox(height: 10),
              _GocNhin(
                icon: Icons.favorite_outline,
                nhan: 'Tình yêu',
                noiDung: card.tinhYeu!,
              ),
            ],
            if (card.suNghiep != null && card.suNghiep!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _GocNhin(
                icon: Icons.work_outline,
                nhan: 'Sự nghiệp',
                noiDung: card.suNghiep!,
              ),
            ],
            if (card.yDien.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                card.yDien,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Một góc nhìn bổ sung (tình yêu / sự nghiệp) — chỉ hiện với bộ có dữ liệu.
class _GocNhin extends StatelessWidget {
  const _GocNhin({
    required this.icon,
    required this.nhan,
    required this.noiDung,
  });

  final IconData icon;
  final String nhan;
  final String noiDung;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$nhan: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextSpan(
                  text: noiDung,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
