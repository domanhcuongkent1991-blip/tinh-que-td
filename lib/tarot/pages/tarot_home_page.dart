import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ai/ai_race_guard.dart';
import '../../core/nav/root_appbar_actions.dart';
import '../../core/ai/ai_service.dart';
import '../../core/settings/settings_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../data/tarot_ai_prompt.dart';
import '../model/tarot_card.dart';
import '../model/tarot_spread.dart';
import '../tarot_controller.dart';
import 'deck_picker_page.dart';
import 'la_chi_tiet_page.dart';
import 'widgets/tarot_card_widget.dart';

/// Màn gốc Tarot — rút bài, lật lá, đọc nghĩa.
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

  void _baoChuaLuuDuoc(ScaffoldMessengerState messenger) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Chưa lưu được vào lịch sử Tarot. '
          'Lá đã lật vẫn hiện trên màn hình.',
        ),
      ),
    );
  }

  /// Lật lá + lưu lượt rút vào lịch sử Tarot (một lần mỗi lượt rút).
  Future<void> _lat() async {
    setState(() => _daLat = true);
    try {
      await ref
          .read(tarotDrawProvider.notifier)
          .luuLichSu(cauHoi: _cauHoiController.text);
    } catch (_) {
      if (!mounted) return;
      _baoChuaLuuDuoc(ScaffoldMessenger.of(context));
    }
  }

  /// Luận giải AI — mẫu chống race dùng chung [AiRaceGuard]:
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
            'Vào Cài đặt để điền Khóa API, Địa chỉ API và Tên mô hình '
                'thì mới gọi được luận giải AI.',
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
      var loiLuu = false;
      try {
        await ctrl.luuLuanGiaiAITheoId(historyId, raw, cauHoi: cauHoi);
      } catch (_) {
        loiLuu = true;
      }
      if (!mounted || !_aiGuard.conHieuLuc(token)) return;
      setState(() => _luanGiaiAI = raw);
      if (loiLuu) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Chưa lưu được luận giải AI',
          'Kết quả luận giải AI đang hiện trên màn hình nhưng chưa ghi '
              'được vào lịch sử. Hãy thử lại sau ít phút.',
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
    } catch (_) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Chưa gọi được AI',
          'Đã có lỗi khi gọi AI. Kiểm tra kết nối và phần Cài đặt, '
              'rồi thử lại.',
          onThuLai: () => _goiAI(deck, las),
        );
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
            GiayDoPrimaryButton(
              label: 'Thử lại',
              onPressed: () {
                Navigator.pop(ctx);
                onThuLai();
              },
            ),
        ],
      ),
    );
  }

  void _moChonBoBai() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const DeckPickerPage()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final deckAsync = ref.watch(tarotDeckProvider);
    final decks = ref.watch(tarotDecksProvider).value ?? const <TarotDeck>[];
    final las = ref.watch(tarotDrawProvider);
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Tarot',
            subtitle: 'Rút bài · Đọc nghĩa',
            actions: [
              GiayDoIconButton(
                icon: GiayDoIconType.laBai,
                tooltip: 'Chọn bộ bài',
                onPressed: _moChonBoBai,
              ),
              ...rootAppBarActions(context),
            ],
          ),
          Expanded(
            child: deckAsync.when(
              loading: () => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 14),
                    Text(
                      'Đang nạp bộ bài…',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 22 / 15,
                        color: g.chuPhuDam,
                      ),
                    ),
                  ],
                ),
              ),
              error: (_, _) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(le, 16, le, 24),
                child: EmptyPaperState(
                  title: 'Không nạp được bộ bài',
                  message:
                      'Hãy thử lại sau ít phút. Nếu vẫn không được, '
                      'hãy mở lại ứng dụng.',
                  action: GiayDoPrimaryButton(
                    label: 'Thử lại',
                    onPressed: () {
                      ref.invalidate(tarotDecksProvider);
                      ref.invalidate(tarotDeckProvider);
                    },
                  ),
                ),
              ),
              data: (deck) {
                if (deck == null) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(le, 16, le, 24),
                    child: EmptyPaperState(
                      title: 'Chưa có bộ bài nào.',
                      message: 'Hãy chọn hoặc thêm một bộ bài để bắt đầu rút.',
                      action: GiayDoPrimaryButton(
                        label: 'Chọn bộ bài',
                        icon: GiayDoIconType.laBai,
                        onPressed: _moChonBoBai,
                      ),
                    ),
                  );
                }
                return ListView(
                  padding: EdgeInsets.fromLTRB(le, 4, le, 28),
                  children: [
                    _Header(deck: deck),
                    const SizedBox(height: 14),
                    _ChonTraiBai(
                      traiChon: _traiChon,
                      moRong: _moChonTrai,
                      onToggle: () =>
                          setState(() => _moChonTrai = !_moChonTrai),
                      onChon: (t) => setState(() {
                        _traiChon = t;
                        _moChonTrai = false;
                      }),
                    ),
                    const SizedBox(height: 14),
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
                            await ctrl.luuLichSu(
                              cauHoi: _cauHoiController.text,
                            );
                          } catch (_) {
                            _baoChuaLuuDuoc(messenger);
                          }
                        }
                      },
                      canFlip: las.isNotEmpty,
                      daLat: _daLat,
                    ),
                    const SizedBox(height: 22),
                    if (las.isEmpty)
                      _EmptyState(deck: deck, traiChon: _traiChon)
                    else ...[
                      _Spread(
                        deck: deck,
                        decks: decks,
                        las: las,
                        daLat: _daLat,
                      ),
                      if (_daLat) ...[
                        const SizedBox(height: 22),
                        _LuanGiaiAI(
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
          ),
        ],
      ),
    );
  }
}

/// Thẻ bộ bài đang dùng: tên bộ + tác giả/giấy phép đọc rõ, không chữ mờ.
class _Header extends StatelessWidget {
  const _Header({required this.deck});

  final TarotDeck deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final phu = [
      if (deck.tacGiaHienThi.isNotEmpty) deck.tacGiaHienThi,
      if (deck.licenseHienThi.isNotEmpty) deck.licenseHienThi,
    ].join(' · ');
    return PaperCard(
      semanticLabel:
          'Bộ bài đang dùng: ${deck.ten}${phu.isEmpty ? '' : '. $phu'}',
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          TarotCardBack(deck: deck, width: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deck.ten, style: theme.textTheme.titleMedium),
                if (phu.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    phu,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 22 / 15,
                      color: g.chuPhuDam,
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

/// Chọn cách trải: rút tự do hoặc một trải có vị trí.
/// Mặc định thu gọn thành một hàng có nút mở/thu để không chiếm giao diện.
/// Nhãn chọn hiện tên đầy đủ lần đầu (Thập tự Celtic kèm tên Anh gốc).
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
    final g = context.giayDo;
    final tenDangChon = traiChon == null
        ? 'Rút tự do'
        : '${traiChon!.ten} (${traiChon!.soLa} lá)';
    final nhanMoThu = moRong ? 'Thu gọn cách trải bài' : 'Mở cách trải bài';
    return PaperCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: nhanMoThu,
            child: Semantics(
              button: true,
              expanded: moRong,
              label: 'Cách trải bài: $tenDangChon. $nhanMoThu',
              onTap: onToggle,
              child: ExcludeSemantics(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onToggle,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Cách trải bài: $tenDangChon',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        SizedBox.square(
                          dimension: 48,
                          child: Center(
                            child: Icon(
                              moRong ? Icons.expand_less : Icons.expand_more,
                              color: g.chuPhuDam,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (moRong) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ChipChon(
                  label: 'Rút tự do',
                  selected: traiChon == null,
                  onTap: () => onChon(null),
                ),
                for (final t in kCacTraiBai)
                  _ChipChon(
                    label: '${t.tenDayDu} (${t.soLa} lá)',
                    selected: traiChon?.id == t.id,
                    onTap: () => onChon(t),
                  ),
              ],
            ),
            if (traiChon != null) ...[
              const SizedBox(height: 12),
              Text(
                traiChon!.moTa,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: g.chuPhuDam,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                [
                  for (var i = 0; i < traiChon!.viTri.length; i++)
                    '${i + 1}. ${traiChon!.viTri[i].ten}',
                ].join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: g.chuPhuDam,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Chip chọn bấm được: vùng chạm tối thiểu 48dp, trạng thái chọn đọc
/// được bằng trình đọc màn hình, không chỉ dựa vào màu.
class _ChipChon extends StatelessWidget {
  const _ChipChon({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: selected ? g.theChon : g.theNoi,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(
              color: selected ? g.doSon : g.vienDam,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      GiayDoIcon(
                        GiayDoIconType.dauLuu,
                        size: 17,
                        color: g.doSon,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 15,
                          height: 22 / 15,
                          fontWeight: FontWeight.w600,
                          color: selected ? g.doSonDam : g.nauMuc,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
    final chuLon = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final oSoLa = SizedBox(
      width: chuLon ? double.infinity : 96,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: const InputDecoration(labelText: 'Số lá'),
      ),
    );
    final nutRut = GiayDoPrimaryButton(
      label: 'Rút bài',
      icon: GiayDoIconType.laBai,
      onPressed: onDraw,
    );
    final nutLat = GiayDoSecondaryButton(
      label: 'Lật lá',
      icon: GiayDoIconType.sach,
      onPressed: canFlip && !daLat ? onFlip : null,
    );
    final nutTron = GiayDoSecondaryButton(
      label: 'Trộn lại',
      icon: GiayDoIconType.doiNgay,
      onPressed: canFlip ? onShuffle : null,
    );

    if (chuLon) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hienSoLa) ...[oSoLa, const SizedBox(height: 12)],
          nutRut,
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: nutLat),
              const SizedBox(width: 12),
              Expanded(child: nutTron),
            ],
          ),
        ],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [if (hienSoLa) oSoLa, nutRut, nutLat, nutTron],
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
    final g = context.giayDo;
    return PaperCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          TarotCardBack(deck: deck, width: 120),
          const SizedBox(height: 20),
          Text(
            'Rút bài để bắt đầu',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            traiChon == null
                ? 'Chọn số lá rồi bấm “Rút bài”.'
                : 'Bấm “Rút bài” để rút ${traiChon!.soLa} lá '
                      'theo trải ${traiChon!.ten}.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 22 / 15,
              color: g.chuPhuDam,
            ),
          ),
        ],
      ),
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

  /// Bộ đang chọn (dự phòng khi bộ gốc không còn trong danh sách).
  final TarotDeck deck;
  final List<TarotDeck> decks;
  final List<LaDaRut> las;
  final bool daLat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle('Lá đã rút (${las.length})'),
        if (las.first.spreadId != null) ...[
          const SizedBox(height: 8),
          Text(
            'Trải bài: ${traiBaiTheoId(las.first.spreadId)?.ten ?? ''}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 22 / 15,
              color: g.chuPhuDam,
            ),
          ),
        ],
        const SizedBox(height: 14),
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
        if (daLat) ...[
          const SizedBox(height: 24),
          const SectionTitle('Nghĩa các lá'),
          const SizedBox(height: 12),
          for (final l in las) _YDienCard(deck: _deckGoc(l), la: l),
          const SizedBox(height: 4),
          Text(
            'Nghĩa trên là cách diễn giải truyền thống, mang tính tham khảo '
            'chứ không phải dự đoán chắc chắn.',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13.5,
              height: 20 / 13.5,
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
    final g = context.giayDo;
    final card = la.card;
    // Nhãn vị trí cao cố định theo cỡ chữ: nhãn dài không đẩy lá của nó
    // thấp hơn các lá còn lại, phóng chữ lớn vẫn đủ 2 dòng.
    final caoNhan =
        40.0 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    void moChiTiet() {
      Navigator.of(context).push(LaChiTietPage.route(deck, la));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (la.viTri != null) ...[
          SizedBox(
            width: width,
            height: caoNhan,
            child: Text(
              '${(la.viTriIndex ?? 0) + 1}. ${la.viTri!.ten}',
              style: theme.textTheme.labelMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (!daLat)
          Semantics(
            label: 'Lá chưa lật',
            child: TarotCardBack(deck: deck, width: width),
          )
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
          child: Semantics(
            button: daLat,
            label: daLat ? 'Xem chi tiết lá ${card.ten}' : null,
            onTap: daLat ? moChiTiet : null,
            child: ExcludeSemantics(
              excluding: daLat,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: daLat ? moChiTiet : null,
                child: ConstrainedBox(
                  // Vùng chạm tên lá tối thiểu 48dp (trước 32dp).
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      daLat ? card.ten : '—',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13.5,
                        height: 20 / 13.5,
                        color: g.nauMuc,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (daLat && la.nguocLa) ...[
          const SizedBox(height: 4),
          StatusLabel(text: 'Ngược', color: g.doSon, compact: true),
        ],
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
    final g = context.giayDo;
    final card = la.card;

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
                    la.viTri == null
                        ? card.ten
                        : '${(la.viTriIndex ?? 0) + 1}. ${la.viTri!.ten} — '
                              '${card.ten}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (la.nguocLa) ...[
                  const SizedBox(width: 10),
                  StatusLabel(text: 'Ngược', color: g.doSon, compact: true),
                ],
              ],
            ),
            if (la.viTri != null) ...[
              const SizedBox(height: 6),
              Text(
                la.viTri!.yNghia,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: g.chuPhuDam,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (card.tuKhoa.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in card.tuKhoa)
                    StatusLabel(text: k, compact: true),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(card.nghia(la.nguocLa), style: theme.textTheme.bodyMedium),
            if (card.tinhYeu != null && card.tinhYeu!.isNotEmpty) ...[
              const SizedBox(height: 14),
              _GocNhin(
                icon: Icons.favorite_outline,
                nhan: 'Tình yêu',
                noiDung: card.tinhYeu!,
              ),
            ],
            if (card.suNghiep != null && card.suNghiep!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _GocNhin(
                icon: Icons.work_outline,
                nhan: 'Sự nghiệp',
                noiDung: card.suNghiep!,
              ),
            ],
            if (card.yDien.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                card.yDien,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: g.chuPhuDam,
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
    final g = context.giayDo;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: ExcludeSemantics(
            child: Icon(icon, size: 20, color: g.vangDam),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$nhan: ',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: noiDung, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Luận giải AI cho lượt rút đã lật — câu hỏi tuỳ chọn + nút hỏi AI.
class _LuanGiaiAI extends StatelessWidget {
  const _LuanGiaiAI({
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
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Luận giải AI'),
          const SizedBox(height: 14),
          Text(
            'Câu hỏi của bạn (không bắt buộc)',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: cauHoiController,
            maxLines: 3,
            minLines: 1,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'Ví dụ: Tôi có nên chuyển công việc lúc này không?',
            ),
          ),
          const SizedBox(height: 12),
          const PrivacyNote(kNhacRiengTuAI),
          const SizedBox(height: 14),
          GiayDoPrimaryButton(
            label: dangChay ? 'Đang luận giải…' : 'Hỏi AI luận giải',
            icon: GiayDoIconType.tiaAi,
            loading: dangChay,
            onPressed: dangChay ? null : onGoi,
          ),
          if (ketQua != null && ketQua!.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 14),
            _NoiDungAI(raw: ketQua!),
          ],
        ],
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
            'AI trả về nội dung không đọc được. '
                'Hãy bấm Hỏi AI luận giải để thử lại.',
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
