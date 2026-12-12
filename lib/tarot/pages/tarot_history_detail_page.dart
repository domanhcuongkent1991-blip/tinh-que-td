import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../data/tarot_ai_prompt.dart';
import '../model/tarot_card.dart';
import '../model/tarot_history.dart';
import '../model/tarot_spread.dart';
import '../tarot_controller.dart';
import 'la_chi_tiet_page.dart';
import 'widgets/tarot_card_widget.dart';

/// Mở lại một lượt rút Tarot từ lịch sử: lá theo vị trí, nghĩa,
/// câu hỏi và luận giải AI đã lưu (nếu có).
class TarotHistoryDetailPage extends ConsumerWidget {
  const TarotHistoryDetailPage({super.key, required this.luot});

  final LuotRutTarot luot;

  static Route<void> route(LuotRutTarot luot) =>
      MaterialPageRoute(builder: (_) => TarotHistoryDetailPage(luot: luot));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final g = context.giayDo;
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
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final tenBo = luot.deckTen.isEmpty ? 'Bộ bài đã dùng' : luot.deckTen;
    final thoiGian =
        '${luot.thoiDiem.day}/${luot.thoiDiem.month}/${luot.thoiDiem.year} '
        '${luot.thoiDiem.hour.toString().padLeft(2, '0')}:'
        '${luot.thoiDiem.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Lượt rút Tarot',
            subtitle: 'Lịch sử · ${luot.tenTrai}',
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 28),
              children: [
                HeroPaperCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$tenBo · ${luot.tenTrai}',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        thoiGian,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          height: 22 / 15,
                          color: g.chuPhuDam,
                        ),
                      ),
                      if (luot.cauHoi != null && luot.cauHoi!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Câu hỏi của bạn',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(luot.cauHoi!, style: theme.textTheme.bodyMedium),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          GiayDoIcon(
                            GiayDoIconType.dauLuu,
                            size: 19,
                            color: g.xanhTot,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'Đã lưu vào lịch sử',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13.5,
                                height: 20 / 13.5,
                                fontWeight: FontWeight.w600,
                                color: g.xanhTot,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final soLa = luot.las.length.clamp(1, 5);
                    final w = ((constraints.maxWidth - (soLa - 1) * 12) / soLa)
                        .clamp(60.0, 150.0);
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
                const SectionTitle('Nghĩa các lá'),
                const SizedBox(height: 12),
                for (final l in luot.las)
                  _NghiaLa(deck: deck, la: l, trai: trai),
                if (ai != null && ai.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Luận giải AI'),
                        const SizedBox(height: 12),
                        _NoiDungAI(raw: ai),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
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

ViTriTraiBai? _viTriCua(TraiBai? trai, LaTrongLichSu la) {
  if (trai == null ||
      la.viTriIndex == null ||
      la.viTriIndex! < 0 ||
      la.viTriIndex! >= trai.viTri.length) {
    return null;
  }
  return trai.viTri[la.viTriIndex!];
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
    final g = context.giayDo;
    final card = _cardTrongBo(deck, la);
    final viTri = _viTriCua(trai, la);
    final caoNhan =
        40.0 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (viTri != null) ...[
          SizedBox(
            width: width,
            height: caoNhan,
            child: Text(
              '${(la.viTriIndex ?? 0) + 1}. ${viTri.ten}',
              style: theme.textTheme.labelMedium,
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
          Semantics(
            label: 'Lá ${la.ten}. Ảnh lá không còn trong ứng dụng',
            child: Container(
              width: width,
              height: width * 1.5,
              decoration: BoxDecoration(
                color: g.theNoi.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(width * 0.06),
                border: Border.all(color: g.vienThe),
              ),
              child: Center(
                child: GiayDoIcon(
                  GiayDoIconType.laBai,
                  size: 34,
                  color: g.chuPhuDam,
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        SizedBox(
          width: width,
          child: Text(
            la.ten,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13.5,
              height: 20 / 13.5,
              color: g.nauMuc,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (la.nguocLa) ...[
          const SizedBox(height: 4),
          StatusLabel(text: 'Ngược', color: g.doSon, compact: true),
        ],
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
    final g = context.giayDo;
    final card = _cardTrongBo(deck, la);
    final viTri = _viTriCua(trai, la);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    viTri == null
                        ? la.ten
                        : '${(la.viTriIndex ?? 0) + 1}. ${viTri.ten} — '
                              '${la.ten}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (la.nguocLa) ...[
                  const SizedBox(width: 10),
                  StatusLabel(text: 'Ngược', color: g.doSon, compact: true),
                ],
              ],
            ),
            if (viTri != null) ...[
              const SizedBox(height: 6),
              Text(
                viTri.yNghia,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: g.chuPhuDam,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              card == null
                  ? 'Bộ bài gốc không còn trong ứng dụng nên không hiện '
                        'được nghĩa của lá này.'
                  : card.nghia(la.nguocLa),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hiện luận giải AI theo từng mục; nội dung hỏng/cụt được cứu hộ
/// từng trường, tuyệt đối không hiện nội dung thô khó đọc ra giao diện.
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
            'Luận giải AI đã lưu không đọc được. '
                'Hãy hỏi AI luận giải lại ở màn Tarot.',
        style: theme.textTheme.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final muc in parsed.mucHienThi) ...[
          Text(muc.nhan, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(muc.noiDung, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
