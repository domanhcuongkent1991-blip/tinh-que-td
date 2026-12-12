import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ai/ai_race_guard.dart';
import '../../core/nav/root_appbar_actions.dart';
import '../../core/ai/ai_service.dart';
import '../../core/settings/settings_repository.dart';
import '../data/tarot_ai_prompt.dart';
import '../model/tarot_card.dart';
import '../model/tarot_spread.dart';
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
  final _cauHoiController = TextEditingController();
  bool _daLat = false;

  /// Chọn cách trải đang mở rộng hay thu gọn (mặc định thu gọn).
  bool _moChonTrai = false;

  final _aiGuard = AiRaceGuard();
  bool get _aiDangChay => _aiGuard.dangChay;
  String? _luanGiaiAI;

  /// Trải bài đang chọn; null = rút tự do theo số lá nhập tay.
  TraiBai? _traiChon;

  @override
  void dispose() {
    _soLaController.dispose();
    _cauHoiController.dispose();
    super.dispose();
  }

  Future<void> _rut() async {
    _aiGuard.voHieuHoa(); // kết quả AI lượt cũ không hiện lên lá mới (S13)
    final trai = _traiChon;
    if (trai != null) {
      await ref.read(tarotDrawProvider.notifier).drawSpread(trai);
    } else {
      final so = phanTichSoLaNhap(_soLaController.text);
      if (so == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nhập số lá từ 1 đến $kSoLaToiDa rồi bấm Rút bài.'),
          ),
        );
        return;
      }
      if (so > kSoLaToiDa) {
        _soLaController.text = '$kSoLaToiDa';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Mỗi lần chỉ rút tối đa $kSoLaToiDa lá — '
              'lượt này rút $kSoLaToiDa lá.',
            ),
          ),
        );
      }
      await ref.read(tarotDrawProvider.notifier).draw(so);
    }
    if (mounted) {
      setState(() {
        _daLat = false;
        _luanGiaiAI = null;
      });
    }
  }

  /// Lật lá + lưu lượt rút vào lịch sử Tarot (một lần mỗi lượt rút).
  Future<void> _lat() async {
    setState(() => _daLat = true);
    try {
      await ref
          .read(tarotDrawProvider.notifier)
          .luuLichSu(cauHoi: _cauHoiController.text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Chưa lưu được lịch sử Tarot: $e')),
      );
    }
  }

  /// Diễn giải AI — mẫu chống race dùng chung [AiRaceGuard]:
  /// cờ bật đồng bộ trước mọi await (S12), rút/trộn lượt mới thì
  /// kết quả cũ không hiện lên lá mới nhưng vẫn lưu vào đúng bản
  /// ghi gốc kể cả khi đã rời màn (S13/S14).
  Future<void> _goiAI(TarotDeck deck, List<LaDaRut> las) async {
    if (las.isEmpty) return;
    final token = _aiGuard.batDau();
    if (token == null) return;
    if (mounted) setState(() {});
    final ctrl = ref.read(tarotDrawProvider.notifier);
    final cauHoi = _cauHoiController.text;
    AiService? svc;
    try {
      final settings = await (await SettingsRepository.open()).load();
      if (!settings.hasApiKey) {
        if (mounted) {
          _aiGuard.ketThuc(token);
          if (mounted) setState(() {});
          await _dialogAI(
            'Chưa cấu hình AI',
            'Vào Cài đặt để điền API key, Base URL và model '
                'thì mới gọi được diễn giải AI.',
          );
        }
        return;
      }
      // Đảm bảo đã có bản ghi lịch sử và CHỤP id gốc trước khi gọi.
      final historyId = await ctrl.luuLichSu(cauHoi: cauHoi);
      // Tên bộ gốc của lá đã rút, không phải bộ đang chọn (mục nhỏ 15).
      var deckTen = deck.ten;
      for (final d
          in ref.read(tarotDecksProvider).value ?? const <TarotDeck>[]) {
        if (d.id == las.first.deckId) deckTen = d.ten;
      }
      svc = AiService(
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      final raw = await svc.chat(
        TarotPrompts.messages(deckTen: deckTen, las: las, cauHoi: cauHoi),
      );
      // Lưu vào đúng bản ghi gốc kể cả khi rời màn/đổi lượt rút.
      Object? loiLuu;
      try {
        await ctrl.luuLuanGiaiAITheoId(historyId, raw, cauHoi: cauHoi);
      } catch (e) {
        loiLuu = e;
      }
      if (!mounted || !_aiGuard.conHieuLuc(token)) return;
      setState(() => _luanGiaiAI = raw);
      if (loiLuu != null) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Chưa lưu được diễn giải AI',
          'Kết quả AI đang hiện trên màn hình nhưng chưa ghi được '
              'vào lịch sử: $loiLuu',
        );
      }
    } on AiException catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Không gọi được AI',
          e.message,
          onThuLai: () => _goiAI(deck, las),
        );
      }
    } catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI('Lỗi không mong đợi', '$e');
      }
    } finally {
      svc?.close();
      _aiGuard.ketThuc(token);
      if (mounted) setState(() {});
    }
  }

  Future<void> _dialogAI(
    String tieuDe,
    String noiDung, {
    Future<void> Function()? onThuLai,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tieuDe),
        content: SingleChildScrollView(child: Text(noiDung)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          if (onThuLai != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                onThuLai();
              },
              child: const Text('Thử lại'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deckAsync = ref.watch(tarotDeckProvider);
    final decks = ref.watch(tarotDecksProvider).value ?? const <TarotDeck>[];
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
          ...rootAppBarActions(context),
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
              _ChonTraiBai(
                traiChon: _traiChon,
                moRong: _moChonTrai,
                onToggle: () => setState(() => _moChonTrai = !_moChonTrai),
                onChon: (t) => setState(() {
                  _traiChon = t;
                  _moChonTrai = false;
                }),
              ),
              const SizedBox(height: 16),
              _Controls(
                controller: _soLaController,
                hienSoLa: _traiChon == null,
                onDraw: _rut,
                onFlip: _lat,
                onShuffle: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  _aiGuard.voHieuHoa();
                  final ctrl = ref.read(tarotDrawProvider.notifier);
                  ctrl.shuffle();
                  setState(() => _luanGiaiAI = null);
                  // Đã lật rồi trộn lại: thứ tự mới hiện ngay nên
                  // lưu luôn thứ tự mới vào lịch sử (S10).
                  if (_daLat) {
                    try {
                      await ctrl.luuLichSu(cauHoi: _cauHoiController.text);
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Chưa lưu được lịch sử Tarot: $e'),
                        ),
                      );
                    }
                  }
                },
                canFlip: las.isNotEmpty,
                daLat: _daLat,
              ),
              const SizedBox(height: 24),
              if (las.isEmpty)
                _EmptyState(deck: deck, traiChon: _traiChon)
              else ...[
                _Spread(deck: deck, decks: decks, las: las, daLat: _daLat),
                if (_daLat) ...[
                  const SizedBox(height: 24),
                  _DienGiaiAI(
                    cauHoiController: _cauHoiController,
                    dangChay: _aiDangChay,
                    ketQua: _luanGiaiAI,
                    onGoi: () => _goiAI(deck, las),
                  ),
                ],
              ],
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
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Chọn cách trải: rút tự do hoặc một trải có vị trí.
/// Mặc định thu gọn thành một hàng có nút tắt/mở để không chiếm giao diện.
class _ChonTraiBai extends StatelessWidget {
  const _ChonTraiBai({
    required this.traiChon,
    required this.moRong,
    required this.onToggle,
    required this.onChon,
  });

  final TraiBai? traiChon;
  final bool moRong;
  final VoidCallback onToggle;
  final ValueChanged<TraiBai?> onChon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tenDangChon = traiChon == null
        ? 'Rút tự do'
        : '${traiChon!.ten} (${traiChon!.soLa} lá)';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Cách trải bài: $tenDangChon',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: moRong
                      ? 'Thu gọn cách trải bài'
                      : 'Mở cách trải bài',
                  icon: Icon(moRong ? Icons.expand_less : Icons.expand_more),
                  onPressed: onToggle,
                ),
              ],
            ),
          ),
        ),
        if (moRong) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Rút tự do'),
                selected: traiChon == null,
                onSelected: (_) => onChon(null),
              ),
              for (final t in kCacTraiBai)
                ChoiceChip(
                  label: Text('${t.ten} (${t.soLa} lá)'),
                  selected: traiChon?.id == t.id,
                  onSelected: (_) => onChon(t),
                ),
            ],
          ),
          if (traiChon != null) ...[
            const SizedBox(height: 8),
            Text(
              traiChon!.moTa,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              [
                for (var i = 0; i < traiChon!.viTri.length; i++)
                  '${i + 1}. ${traiChon!.viTri[i].ten}',
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.controller,
    required this.hienSoLa,
    required this.onDraw,
    required this.onFlip,
    required this.onShuffle,
    required this.canFlip,
    required this.daLat,
  });

  final TextEditingController controller;

  /// Chỉ rút tự do mới nhập số lá; trải có vị trí cố định số lá.
  final bool hienSoLa;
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
        if (hienSoLa)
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
  const _EmptyState({required this.deck, required this.traiChon});

  final TarotDeck deck;
  final TraiBai? traiChon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 24),
        TarotCardBack(deck: deck, width: 120),
        const SizedBox(height: 20),
        Text('Rút bài để bắt đầu', style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(
          traiChon == null
              ? 'Chọn số lá rồi bấm "Rút bài".'
              : 'Bấm "Rút bài" để rút ${traiChon!.soLa} lá '
                    'theo trải ${traiChon!.ten}.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread({
    required this.deck,
    required this.decks,
    required this.las,
    required this.daLat,
  });

  /// Bộ đang chọn (fallback khi bộ gốc không còn trong danh sách).
  final TarotDeck deck;
  final List<TarotDeck> decks;
  final List<LaDaRut> las;
  final bool daLat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lá đã rút (${las.length})', style: theme.textTheme.titleMedium),
        if (las.first.spreadId != null) ...[
          const SizedBox(height: 4),
          Text(
            'Trải bài: ${traiBaiTheoId(las.first.spreadId)?.ten ?? ''}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final soLa = las.length.clamp(1, 5);
            final w = ((constraints.maxWidth - (soLa - 1) * 12) / soLa).clamp(
              60.0,
              150.0,
            );
            return Wrap(
              spacing: 12,
              runSpacing: 16,
              children: [
                for (final l in las)
                  _LaSlot(deck: _deckGoc(l), la: l, width: w, daLat: daLat),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (daLat) ...[
          Text('Nghĩa các lá', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final l in las) _YDienCard(deck: _deckGoc(l), la: l),
          const SizedBox(height: 8),
          Text(
            'Nghĩa trên là cách diễn giải truyền thống, mang tính tham khảo '
            'chứ không phải dự đoán chắc chắn.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  TarotDeck _deckGoc(LaDaRut la) {
    for (final d in decks) {
      if (d.id == la.deckId) return d;
    }
    return deck;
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
        if (la.viTri != null) ...[
          // Chiều cao cố định 2 dòng: nhãn dài (vd "3. Hướng sắp tới")
          // không đẩy lá của nó thấp hơn các lá còn lại.
          SizedBox(
            width: width,
            height: 40,
            child: Text(
              '${(la.viTriIndex ?? 0) + 1}. ${la.viTri!.ten}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
        ],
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
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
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
                    la.viTri == null
                        ? card.ten
                        : '${(la.viTriIndex ?? 0) + 1}. ${la.viTri!.ten} — '
                              '${card.ten}',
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
            if (la.viTri != null) ...[
              const SizedBox(height: 4),
              Text(
                la.viTri!.yNghia,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final k in card.tuKhoa)
                  Chip(
                    label: Text(k),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                TextSpan(text: noiDung, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Diễn giải AI cho lượt rút đã lật — câu hỏi tuỳ chọn + nút gọi AI.
class _DienGiaiAI extends StatelessWidget {
  const _DienGiaiAI({
    required this.cauHoiController,
    required this.dangChay,
    required this.ketQua,
    required this.onGoi,
  });

  final TextEditingController cauHoiController;
  final bool dangChay;
  final String? ketQua;
  final VoidCallback onGoi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Diễn giải AI', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: cauHoiController,
          maxLines: 3,
          minLines: 1,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'Câu hỏi của bạn (không bắt buộc)',
            hintText: 'Ví dụ: Tôi có nên chuyển công việc lúc này không?',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: dangChay ? null : onGoi,
          icon: dangChay
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(dangChay ? 'Đang diễn giải...' : 'Diễn giải AI'),
        ),
        const SizedBox(height: 8),
        Text(
          kNhacRiengTuAI,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (ketQua != null && ketQua!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _NoiDungAI(raw: ketQua!),
            ),
          ),
        ],
      ],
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
