import 'package:material_ui/material_ui.dart';

import '../model/tarot_card.dart';
import '../tarot_controller.dart';
import 'widgets/tarot_card_widget.dart';

/// Trang xem chi tiết một lá: ảnh lớn + toàn bộ nghĩa của lá.
///
/// Mở bằng cách bấm vào lá đã rút ở màn Tarot.
class LaChiTietPage extends StatelessWidget {
  const LaChiTietPage({super.key, required this.deck, required this.la});

  final TarotDeck deck;
  final LaDaRut la;

  static Route<void> route(TarotDeck deck, LaDaRut la) =>
      MaterialPageRoute<void>(
        builder: (_) => LaChiTietPage(deck: deck, la: la),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = la.card;

    return Scaffold(
      appBar: AppBar(title: Text(card.ten)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: AspectRatio(
                  aspectRatio: deck.kichThuocRong > 0 && deck.kichThuocCao > 0
                      ? deck.kichThuocRong / deck.kichThuocCao
                      : 1 / 1.71,
                  child: TarotCardWidget(
                    deck: deck,
                    cardInDeck: TarotCardInDeck(card: card, file: la.file),
                    anhLung: deck.anhLung,
                    nguocLa: la.nguocLa,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (la.nguocLa)
                  Chip(
                    label: const Text('Lá ngược'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (card.tuKhoa.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final k in card.tuKhoa)
                    Chip(
                      label: Text(k),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text('Nghĩa lá', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(card.nghia(la.nguocLa), style: theme.textTheme.bodyLarge),
            if (card.tinhYeu != null && card.tinhYeu!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Muc(
                icon: Icons.favorite_outline,
                tieuDe: 'Tình yêu',
                noiDung: card.tinhYeu!,
              ),
            ],
            if (card.suNghiep != null && card.suNghiep!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _Muc(
                icon: Icons.work_outline,
                tieuDe: 'Sự nghiệp',
                noiDung: card.suNghiep!,
              ),
            ],
            if (card.yDien.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        card.yDien,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Nghĩa trên là cách diễn giải truyền thống, mang tính tham khảo '
              'chứ không phải dự đoán chắc chắn.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Muc extends StatelessWidget {
  const _Muc({required this.icon, required this.tieuDe, required this.noiDung});

  final IconData icon;
  final String tieuDe;
  final String noiDung;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(tieuDe, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 4),
        Text(noiDung, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
