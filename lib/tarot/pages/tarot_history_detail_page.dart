import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tarot_ai_prompt.dart';
import '../model/tarot_card.dart';
import '../model/tarot_history.dart';
import '../model/tarot_spread.dart';
import '../tarot_controller.dart';
import 'la_chi_tiet_page.dart';
import 'widgets/tarot_card_widget.dart';

/// Mở lại một lượt rút Tarot từ lịch sử: lá theo vị trí, nghĩa,
/// câu hỏi và diễn giải AI đã lưu (nếu có).
class TarotHistoryDetailPage extends ConsumerWidget {
  const TarotHistoryDetailPage({super.key, required this.luot});

  final LuotRutTarot luot;

  static Route<void> route(LuotRutTarot luot) =>
      MaterialPageRoute(builder: (_) => TarotHistoryDetailPage(luot: luot));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final decks = ref.watch(tarotDecksProvider).value ?? const <TarotDeck>[];
    TarotDeck? deck;
    for (final d in decks) {
      // Lấy bản ĐẦU như màn chọn bộ (mục nhỏ 16).
      if (d.id == luot.deckId) {
        deck = d;
        break;
      }
    }
    final trai = luot.traiBai;
    final ai = luot.luanGiaiAI;

    return Scaffold(
      appBar: AppBar(title: const Text('Lượt rút Tarot')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            '${luot.deckTen.isEmpty ? luot.deckId : luot.deckTen} · ${luot.tenTrai}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 2),
          Text(
            '${luot.thoiDiem.day}/${luot.thoiDiem.month}/${luot.thoiDiem.year} '
            '${luot.thoiDiem.hour.toString().padLeft(2, '0')}:'
            '${luot.thoiDiem.minute.toString().padLeft(2, '0')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (luot.cauHoi != null && luot.cauHoi!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Câu hỏi: ${luot.cauHoi}', style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final soLa = luot.las.length.clamp(1, 5);
              final w = ((constraints.maxWidth - (soLa - 1) * 12) / soLa).clamp(
                60.0,
                150.0,
              );
              return Wrap(
                spacing: 12,
                runSpacing: 16,
                children: [
                  for (final l in luot.las)
                    _LaLichSu(deck: deck, la: l, width: w, trai: trai),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text('Nghĩa các lá', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final l in luot.las) _NghiaLa(deck: deck, la: l, trai: trai),
          if (ai != null && ai.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Diễn giải AI', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _NoiDungAI(raw: ai),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

TarotCard? _cardTrongBo(TarotDeck? deck, LaTrongLichSu la) {
  if (deck == null) return null;
  for (final c in deck.cards) {
    if (c.card.id == la.cardId) return c.card;
  }
  return null;
}

class _LaLichSu extends StatelessWidget {
  const _LaLichSu({
    required this.deck,
    required this.la,
    required this.width,
    required this.trai,
  });

  final TarotDeck? deck;
  final LaTrongLichSu la;
  final double width;
  final TraiBai? trai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = _cardTrongBo(deck, la);
    final t = trai;
    final viTri =
        (t != null &&
            la.viTriIndex != null &&
            la.viTriIndex! >= 0 &&
            la.viTriIndex! < t.viTri.length)
        ? t.viTri[la.viTriIndex!]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (viTri != null) ...[
          SizedBox(
            width: width,
            height: 40,
            child: Text(
              '${(la.viTriIndex ?? 0) + 1}. ${viTri.ten}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (deck != null && card != null)
          TarotCardWidget(
            deck: deck!,
            cardInDeck: TarotCardInDeck(card: card, file: la.file),
            anhLung: deck!.anhLung,
            nguocLa: la.nguocLa,
            width: width,
            onTap: () => Navigator.of(context).push(
              LaChiTietPage.route(
                deck!,
                LaDaRut(
                  card: card,
                  file: la.file,
                  deckId: deck!.id,
                  nguocLa: la.nguocLa,
                  viTriIndex: la.viTriIndex,
                ),
              ),
            ),
          )
        else
          SizedBox(
            width: width,
            height: width * 1.5,
            child: const Card(child: Center(child: Icon(Icons.style_outlined))),
          ),
        const SizedBox(height: 6),
        SizedBox(
          width: width,
          child: Text(
            la.ten,
            style: theme.textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _NghiaLa extends StatelessWidget {
  const _NghiaLa({required this.deck, required this.la, required this.trai});

  final TarotDeck? deck;
  final LaTrongLichSu la;
  final TraiBai? trai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = _cardTrongBo(deck, la);
    final t = trai;
    final viTri =
        (t != null &&
            la.viTriIndex != null &&
            la.viTriIndex! >= 0 &&
            la.viTriIndex! < t.viTri.length)
        ? t.viTri[la.viTriIndex!]
        : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              viTri == null
                  ? la.ten
                  : '${(la.viTriIndex ?? 0) + 1}. ${viTri.ten} — ${la.ten}',
              style: theme.textTheme.titleMedium,
            ),
            if (viTri != null) ...[
              const SizedBox(height: 4),
              Text(
                viTri.yNghia,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              card == null
                  ? 'Bộ bài gốc không còn trong app nên không hiện được nghĩa.'
                  : card.nghia(la.nguocLa),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hiện diễn giải AI theo từng mục; JSON hỏng/cụt được cứu hộ
/// từng trường, tuyệt đối không hiện JSON/code thô ra giao diện.
class _NoiDungAI extends StatelessWidget {
  const _NoiDungAI({required this.raw});

  final String raw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsed = AiLuanGiaiTarot.tryParse(raw);
    if (parsed == null) {
      final vanBan = AiLuanGiaiTarot.trichVanBan(raw);
      return Text(
        vanBan ??
            'AI trả về định dạng không đọc được. '
                'Hãy bấm Diễn giải AI để thử lại.',
        style: theme.textTheme.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final muc in parsed.mucHienThi) ...[
          Text(muc.nhan, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(muc.noiDung, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
