import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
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
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Bộ bài',
            subtitle: 'Tarot · Chọn bộ đang dùng',
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: decksAsync.when(
              loading: () => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 14),
                    Text(
                      'Đang nạp danh sách bộ bài…',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 22 / 15,
                        color: context.giayDo.chuPhuDam,
                      ),
                    ),
                  ],
                ),
              ),
              error: (_, _) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(le, 16, le, 24),
                child: EmptyPaperState(
                  title: 'Không nạp được danh sách bộ bài',
                  message:
                      'Hãy thử lại sau ít phút. Nếu vẫn không được, '
                      'hãy mở lại ứng dụng.',
                  action: GiayDoPrimaryButton(
                    label: 'Thử lại',
                    onPressed: () {
                      TarotDeckRepository.instance.invalidate();
                      ref.invalidate(tarotDecksProvider);
                      ref.invalidate(tarotDeckProvider);
                    },
                  ),
                ),
              ),
              data: (decks) {
                if (decks.isEmpty) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(le, 16, le, 24),
                    child: const EmptyPaperState(
                      title: 'Chưa có bộ bài nào.',
                      message:
                          'Hãy mở lại ứng dụng sau ít phút để nạp lại '
                          'các bộ bài có sẵn.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(le, 4, le, 24),
                  itemCount: decks.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (i == decks.length) {
                      return const _HuongDanThemBo();
                    }
                    final deck = decks[i];
                    final isCurrent = current.value?.id == deck.id;
                    return _DeckTile(
                      deck: deck,
                      isCurrent: isCurrent,
                      onTap: () async {
                        await ref
                            .read(tarotDeckProvider.notifier)
                            .select(deck.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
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
    final g = context.giayDo;
    final phu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );

    return PaperCard(
      semanticLabel:
          '${deck.ten}${isCurrent ? ', bộ đang dùng' : ''}. '
          'Chọn bộ bài này',
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TarotCardBack(deck: deck, width: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deck.ten, style: theme.textTheme.titleMedium),
                if (deck.tacGiaHienThi.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(deck.tacGiaHienThi, style: phu15),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (isCurrent)
                      StatusLabel(
                        text: 'Đang dùng',
                        color: g.xanhTot,
                        compact: true,
                      ),
                    StatusLabel(
                      text: deck.isBundled
                          ? 'Có sẵn trong ứng dụng'
                          : 'Bạn tự thêm',
                      compact: true,
                    ),
                    if (deck.licenseHienThi.isNotEmpty)
                      StatusLabel(text: deck.licenseHienThi, compact: true),
                  ],
                ),
                if (deck.tieuLe.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(deck.tieuLe, style: phu15),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HuongDanThemBo extends StatelessWidget {
  const _HuongDanThemBo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final phu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Thêm bộ bài của bạn'),
          const SizedBox(height: 10),
          Text(
            'Nếu bạn đã có sẵn một bộ bài Tarot trên máy, hãy chép cả '
            'thư mục của bộ đó vào thư mục dưới đây, mỗi bộ một thư mục '
            'riêng. Sau đó mở lại màn này, bộ mới sẽ hiện trong danh sách.',
            style: phu15,
          ),
          const SizedBox(height: 12),
          FutureBuilder<String?>(
            future: TarotDeckRepository.instance.userDeckRootPath(),
            builder: (context, snap) {
              final duongDan = snap.data;
              if (duongDan == null) {
                return Text('Đang tìm thư mục chứa bộ bài…', style: phu15);
              }
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: g.theNoi.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: g.vienThe),
                ),
                child: SelectableText(
                  duongDan,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    height: 20 / 13.5,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
