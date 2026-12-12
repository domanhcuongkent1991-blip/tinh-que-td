import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/ai/ai_race_guard.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/ai/prompts.dart';
import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';
import 'package:tinhque/kinhdich/pages/widgets/hien_thi_luan_giai_ai.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_loi_hao.dart';

import 'que_chi_tiet_page.dart';

/// Màn kết quả gieo: quẻ gốc + hào động + quẻ biến (doc mục 11).
/// Ghi luận giải AI vào ĐÚNG bản ghi lịch sử [historyId].
///
/// Ném [StateError] nếu không có id hoặc bản ghi không còn tồn tại —
/// không đoán bản ghi theo quẻ và không nuốt lỗi im lặng.
Future<void> luuLuanGiaiAITheoId(
  HistoryRepository repo, {
  required int? historyId,
  required String noiDung,
  required String cauHoi,
}) async {
  if (historyId == null) {
    throw StateError('Lượt gieo này chưa có bản ghi lịch sử để lưu AI.');
  }
  final e = await repo.getById(historyId);
  if (e == null) {
    throw StateError('Bản ghi lịch sử #$historyId không còn tồn tại.');
  }
  final json = Map<String, dynamic>.from(e.ketQuaJson)
    ..['luanGiaiAI'] = noiDung
    ..['cauHoi'] = cauHoi;
  final soDong = await repo.updateKetQuaJson(historyId, json);
  if (soDong == 0) {
    throw StateError(
      'Bản ghi lịch sử #$historyId đã bị xóa, không lưu được AI.',
    );
  }
}

class KetQuaPage extends ConsumerStatefulWidget {
  const KetQuaPage({super.key, required this.ketQua, this.historyId});

  static Route<KetQuaPage> route(KetQuaGieo ketQua, {int? historyId}) =>
      MaterialPageRoute(
        builder: (_) => KetQuaPage(ketQua: ketQua, historyId: historyId),
      );

  final KetQuaGieo ketQua;

  /// Id bản ghi lịch sử của đúng lượt gieo đang xem (null nếu chưa lưu được).
  final int? historyId;

  @override
  ConsumerState<KetQuaPage> createState() => _KetQuaPageState();
}

class _KetQuaPageState extends ConsumerState<KetQuaPage> {
  KetQuaGieo get ketQua => widget.ketQua;

  final _aiGuard = AiRaceGuard();
  bool get _aiDangChay => _aiGuard.dangChay;
  String? _luanGiaiAI;

  /// Ô nhập câu hỏi cho AI — tuỳ chọn.
  final TextEditingController _cauHoiCtrl = TextEditingController();

  late final Future<NgttQue?> _ngttGoc;
  late final Future<NgttQue?> _ngttBien;

  /// Tooltip quy ước theo đúng cài đặt hiện tại (mục nhỏ 10) — mặc định
  /// trung tính cho tới khi nạp xong cài đặt.
  String _quyUoc = 'Quy ước theo Cài đặt (mốc năm chi, Tý khuya); '
      'tháng nhuận tính theo số tháng thường.';

  @override
  void initState() {
    super.initState();
    _luanGiaiAI = ketQua.luanGiaiAI;
    // Lịch sử: mở lại bản ghi cũ thì câu hỏi đã nhập vẫn còn.
    _cauHoiCtrl.text = ketQua.cauHoi ?? '';
    _ngttGoc = NgttLoader.load(ketQua.queGoc.kingWen);
    _ngttBien = NgttLoader.load(ketQua.queBien.kingWen);
    _napQuyUoc();
  }

  Future<void> _napQuyUoc() async {
    try {
      final s = await (await SettingsRepository.open()).load();
      if (!mounted) return;
      setState(() {
        _quyUoc =
            'Quy ước: năm chi theo '
            '${s.namChiMoc == 'lapXuan' ? 'Lập Xuân' : 'Tết âm lịch'}; '
            'Tý khuya (23h–24h) '
            '${s.tyMoNgayMoi ? 'mở ngày mới' : 'dùng ngày âm của ngày hiện tại'}; '
            'tháng nhuận tính theo số tháng thường.';
      });
    } catch (_) {
      // Không đọc được cài đặt: giữ câu trung tính, không ghi sai quy ước.
    }
  }

  @override
  void dispose() {
    _cauHoiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goc = ketQua.queGoc;
    final bien = ketQua.queBien;

    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả gieo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thời điểm + chế độ + tooltip quy ước
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${ketQua.thoiDiem.day}/${ketQua.thoiDiem.month}/${ketQua.thoiDiem.year} '
                  '${ketQua.thoiDiem.hour}:${_phut(ketQua.thoiDiem.minute)} • '
                  '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : '2 số tùy hứng'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Tooltip(
                message: _quyUoc,
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(
                  Icons.info_outline,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tên quẻ gốc — serif accent vàng
          Text(
            goc.ten,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          Text(
            goc.tenHan,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),

          // Sơ đồ hào: quẻ gốc (hào động highlight) | mũi tên | quẻ biến.
          // Bấm vào từng cột để xem chi tiết đúng quẻ đó.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _QueColumn(
                que: goc,
                haoDong: ketQua.haoDong,
                label: 'Hào ${ketQua.haoDong} động',
                onTap: () => _xemChiTiet(goc, 'Quẻ gốc', bien, 'Quẻ biến'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(
                  Icons.arrow_forward,
                  size: 28,
                  color: theme.colorScheme.primary,
                ),
              ),
              _QueColumn(
                que: bien,
                haoDong: ketQua.haoDong,
                label: 'Quẻ biến',
                onTap: () => _xemChiTiet(bien, 'Quẻ biến', goc, 'Quẻ gốc'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Phần đọc chính lên đầu: thoán từ + lời hào động (Ngô Tất Tố).
          FutureBuilder<NgttQue?>(
            future: _ngttGoc,
            builder: (context, snap) {
              final ngtt = snap.data;
              if (ngtt == null) return const SizedBox.shrink();
              NgttHao? haoDong;
              for (final h in ngtt.hao) {
                if (h.n == ketQua.haoDong) haoDong = h;
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ngtt.thoanTu.trim().isNotEmpty) ...[
                    Text('Thoán từ', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(ngtt.thoanTu, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 16),
                  ],
                  if (haoDong != null &&
                      haoDong.dichNghia.trim().isNotEmpty) ...[
                    Text(
                      'Lời hào ${ketQua.haoDong} động',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(haoDong.dichNghia, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),

          // Lời hào Ngô Tất Tố — quẻ gốc (hào động highlight) + quẻ biến.
          // 2 ExpansionTile riêng, đóng mặc định để trang không quá dài.
          FutureBuilder<NgttQue?>(
            future: _ngttGoc,
            builder: (context, snap) {
              final ngtt = snap.data;
              if (ngtt == null) return const SizedBox.shrink();
              return ExpansionTile(
                title: const Text('Lời hào quẻ gốc'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [
                  NgttTabLoiHao(ngtt: ngtt, que: goc, haoDong: ketQua.haoDong),
                ],
              );
            },
          ),
          FutureBuilder<NgttQue?>(
            future: _ngttBien,
            builder: (context, snap) {
              final ngtt = snap.data;
              if (ngtt == null) return const SizedBox.shrink();
              return ExpansionTile(
                title: const Text('Lời hào quẻ biến'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [NgttTabLoiHao(ngtt: ngtt, que: bien)],
              );
            },
          ),
          const SizedBox(height: 12),

          // Tượng
          Text('Tượng', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(goc.giaiImage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          // Kết quả AI (nếu đã có)
          if (_luanGiaiAI != null && _luanGiaiAI!.isNotEmpty) ...[
            Text('Luận giải sâu (AI)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: HienThiLuanGiaiAI(raw: _luanGiaiAI!),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Ô nhập câu hỏi cho AI (tuỳ chọn)
          Text(
            'Câu hỏi của bạn (không bắt buộc)',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _cauHoiCtrl,
            maxLines: 3,
            minLines: 1,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Ví dụ: Tôi có nên chuyển công việc lúc này không?',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),

          // Hành động: chi tiết quẻ gốc + quẻ biến, rồi luận giải AI.
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _xemChiTiet(goc, 'Quẻ gốc', bien, 'Quẻ biến'),
                  icon: const Icon(Icons.book),
                  label: const Text('Xem chi tiết'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _xemChiTiet(bien, 'Quẻ biến', goc, 'Quẻ gốc'),
                  icon: const Icon(Icons.menu_book),
                  label: const Text('Chi tiết quẻ biến'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _aiDangChay ? null : _goiAI,
                  icon: _aiDangChay
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _aiDangChay ? 'Đang luận giải...' : 'Luận giải sâu',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            kNhacRiengTuAI,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  /// Gọi AI — mẫu chống race dùng chung [AiRaceGuard] (S12/S13):
  /// cờ bật đồng bộ trước await nạp settings (bấm đúp không gọi
  /// model 2 lần); rời màn giữa chừng vẫn lưu kết quả vào đúng bản
  /// ghi gốc. Lỗi → message tiếng Việt + nút thử lại/đóng.
  Future<void> _goiAI() async {
    final token = _aiGuard.batDau();
    if (token == null) return;
    if (mounted) setState(() {});
    final container = ProviderScope.containerOf(context, listen: false);
    final historyId = widget.historyId;
    final cauHoi = _cauHoiCtrl.text.trim();
    AiService? svc;
    try {
      final settings = await (await SettingsRepository.open()).load();
      if (!settings.hasApiKey) {
        if (mounted) {
          _aiGuard.ketThuc(token);
          if (mounted) setState(() {});
          await _dialog(
            tieuDe: 'Chưa cấu hình AI',
            noiDung:
                'Vào Cài đặt để điền API key, Base URL và model '
                'thì mới gọi được luận giải sâu.',
            nutChinh: null,
          );
        }
        return;
      }
      svc = AiService(
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      final raw = await svc.chat(KdPrompts.messages(ketQua, cauHoi));
      // Lưu vào đúng bản ghi gốc kể cả khi đã rời màn (S13/S14).
      Object? loiLuu;
      try {
        final repo = await container.read(historyRepositoryProvider.future);
        await luuLuanGiaiAITheoId(
          repo,
          historyId: historyId,
          noiDung: raw,
          cauHoi: cauHoi,
        );
        container.invalidate(historyListProvider);
        container.invalidate(historyTrangFamily('kinhdich'));
      } catch (e) {
        loiLuu = e;
      }
      if (!mounted || !_aiGuard.conHieuLuc(token)) return;
      setState(() => _luanGiaiAI = raw);
      if (loiLuu != null) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialog(
          tieuDe: 'Chưa lưu được luận giải AI',
          noiDung:
              'Kết quả AI đang hiện trên màn hình nhưng chưa ghi được '
              'vào lịch sử: $loiLuu',
          nutChinh: null,
        );
      }
    } on AiException catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialog(
          tieuDe: 'Không gọi được AI',
          noiDung: e.message,
          nutChinh: 'Thử lại',
          onChinh: _goiAI,
        );
      }
    } catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialog(
          tieuDe: 'Lỗi không mong đợi',
          noiDung: '$e',
          nutChinh: null,
        );
      }
    } finally {
      svc?.close();
      _aiGuard.ketThuc(token);
      if (mounted) setState(() {});
    }
  }

  /// Dialog kết quả / lỗi.
  Future<void> _dialog({
    required String tieuDe,
    required String noiDung,
    required String? nutChinh,
    Future<void> Function()? onChinh,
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
          if (nutChinh != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                onChinh?.call();
              },
              child: Text(nutChinh),
            ),
        ],
      ),
    );
  }

  /// Mở chi tiết [que] kèm ngữ cảnh lượt gieo (vai trò, hào động,
  /// quẻ còn lại để chuyển qua lại trong trang chi tiết).
  void _xemChiTiet(Que que, String vaiTro, Que queConLai, String vaiTroConLai) {
    Navigator.push(
      context,
      QueChiTietPage.route(
        que,
        vaiTro: vaiTro,
        haoDong: ketQua.haoDong,
        queConLai: queConLai,
        vaiTroConLai: vaiTroConLai,
      ),
    );
  }

  String _phut(int m) => m.toString().padLeft(2, '0');
}

/// Cột hào của 1 quẻ — vẽ từ hào 6 xuống hào 1 (trên xuống dưới).
class _QueColumn extends StatelessWidget {
  const _QueColumn({
    required this.que,
    required this.haoDong,
    required this.label,
    this.onTap,
  });

  final Que que;
  final int? haoDong;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final column = Column(
      children: [
        // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
        // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
        for (var n = 6; n >= 1; n--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: HaoGlyph(yang: que.binary[n - 1] == '1', dong: haoDong == n),
          ),
        const SizedBox(height: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(que.ten, style: theme.textTheme.bodyMedium),
      ],
    );
    if (onTap == null) return column;
    return Semantics(
      button: true,
      label: 'Xem chi tiết $label: ${que.ten}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: column,
        ),
      ),
    );
  }
}
