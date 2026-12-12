import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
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
    final g = context.giayDo;
    final card = la.card;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: card.ten,
            subtitle: la.nguocLa ? 'Tarot · Lá ngược' : 'Tarot · Chi tiết lá',
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 28),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(
                      aspectRatio:
                          deck.kichThuocRong > 0 && deck.kichThuocCao > 0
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
                if (la.nguocLa || card.tuKhoa.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (la.nguocLa)
                        StatusLabel(
                          text: 'Lá ngược',
                          color: g.doSon,
                          compact: true,
                        ),
                      for (final k in card.tuKhoa)
                        StatusLabel(text: k, compact: true),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Nghĩa lá'),
                      const SizedBox(height: 10),
                      Text(
                        card.nghia(la.nguocLa),
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (card.tinhYeu != null && card.tinhYeu!.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _Muc(
                          icon: Icons.favorite_outline,
                          tieuDe: 'Tình yêu',
                          noiDung: card.tinhYeu!,
                        ),
                      ],
                      if (card.suNghiep != null &&
                          card.suNghiep!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _Muc(
                          icon: Icons.work_outline,
                          tieuDe: 'Sự nghiệp',
                          noiDung: card.suNghiep!,
                        ),
                      ],
                      if (card.yDien.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          decoration: BoxDecoration(
                            color: g.theNoi.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: g.vienThe),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: ExcludeSemantics(
                                  child: Icon(
                                    Icons.lightbulb_outline,
                                    size: 20,
                                    color: g.vangDam,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  card.yDien,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 15,
                                    height: 22 / 15,
                                    color: g.chuPhuDam,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nghĩa trên là cách diễn giải truyền thống, mang tính '
                  'tham khảo chứ không phải dự đoán chắc chắn.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13.5,
                    height: 20 / 13.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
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
    final g = context.giayDo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ExcludeSemantics(child: Icon(icon, size: 20, color: g.doSon)),
            const SizedBox(width: 8),
            Expanded(child: Text(tieuDe, style: theme.textTheme.titleSmall)),
          ],
        ),
        const SizedBox(height: 6),
        Text(noiDung, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
