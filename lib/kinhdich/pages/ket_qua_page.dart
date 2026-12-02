import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/ai/prompts.dart';
import 'package:tinhque/core/data_credits/data_credits_page.dart';
import 'package:tinhque/core/history/history_provider.dart';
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
class KetQuaPage extends ConsumerStatefulWidget {
  const KetQuaPage({super.key, required this.ketQua});

  static Route<KetQuaPage> route(KetQuaGieo ketQua) =>
      MaterialPageRoute(builder: (_) => KetQuaPage(ketQua: ketQua));

  final KetQuaGieo ketQua;

  @override
  ConsumerState<KetQuaPage> createState() => _KetQuaPageState();
}

class _KetQuaPageState extends ConsumerState<KetQuaPage> {
  KetQuaGieo get ketQua => widget.ketQua;

  bool _aiDangChay = false;
  String? _luanGiaiAI;

  /// Ô nhập câu hỏi cho AI — tuỳ chọn.
  final TextEditingController _cauHoiCtrl = TextEditingController();

  late final Future<NgttQue?> _ngttGoc;
  late final Future<NgttQue?> _ngttBien;

  @override
  void initState() {
    super.initState();
    _luanGiaiAI = ketQua.luanGiaiAI;
    // Lịch sử: mở lại bản ghi cũ thì câu hỏi đã nhập vẫn còn.
    _cauHoiCtrl.text = ketQua.cauHoi ?? '';
    _ngttGoc = NgttLoader.load(ketQua.queGoc.kingWen);
    _ngttBien = NgttLoader.load(ketQua.queBien.kingWen);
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
              Icon(Icons.schedule, size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${ketQua.thoiDiem.day}/${ketQua.thoiDiem.month}/${ketQua.thoiDiem.year} '
                  '${ketQua.thoiDiem.hour}:${_phut(ketQua.thoiDiem.minute)} • '
                  '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : '2 số tùy hứng'}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Tooltip(
                message: 'Quy ước: năm chi theo Tết âm lịch; Tý khuya (23h–24h) dùng '
                    'ngày âm của ngày hiện tại; tháng nhuận tính theo số tháng thường.',
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(Icons.info_outline,
                    size: 16, color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tên quẻ gốc — serif accent vàng
          Text(
            goc.ten,
            style: theme.textTheme.headlineMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          Text(
            goc.tenHan,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),

          // Sơ đồ hào: quẻ gốc (hào động highlight) | mũi tên | quẻ biến
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _QueColumn(que: goc, haoDong: ketQua.haoDong, label: 'Hào ${ketQua.haoDong} động'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.arrow_forward,
                    size: 28, color: theme.colorScheme.primary),
              ),
              _QueColumn(que: bien, haoDong: null, label: 'Quẻ biến'),
            ],
          ),
          const SizedBox(height: 20),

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
                  NgttTabLoiHao(
                      ngtt: ngtt, que: goc, haoDong: ketQua.haoDong),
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
                children: [
                  NgttTabLoiHao(ngtt: ngtt, que: bien),
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // Tượng
          Text('Tượng', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(goc.giaiImage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          // Đoán giải (tinix VI)
          Text('Đoán giải', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(goc.luanGiai, style: theme.textTheme.bodyMedium),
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
          Text('Câu hỏi của bạn (không bắt buộc)', style: theme.textTheme.titleSmall),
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

          // Hành động
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                      context, QueChiTietPage.route(goc)),
                  icon: const Icon(Icons.book),
                  label: const Text('Xem chi tiết'),
                ),
              ),
              const SizedBox(width: 12),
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
                  label: Text(_aiDangChay
                      ? 'Đang luận giải...'
                      : 'Luận giải sâu'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Miễn trừ trách nhiệm — hiện ở MỌI trang kết quả (spec mục 4)
          const DisclaimerBanner(),
        ],
      ),
    );
  }

  /// Gọi AI — hành vi dialog theo plan Task 10:
  /// loading có spinner + nút đóng (đóng = hủy, KHÔNG lưu);
  /// lỗi → message tiếng Việt + nút thử lại/đóng;
  /// thành công → hiện kết quả + ghi `luanGiaiAI` vào bản ghi lịch sử.
  Future<void> _goiAI() async {
    final settings = await (await SettingsRepository.open()).load();
    if (!mounted) return;

    if (!settings.hasApiKey) {
      await _dialog(
        tieuDe: 'Chưa cấu hình AI',
        noiDung: 'Vào Cài đặt để điền API key, Base URL và model '
            'thì mới gọi được luận giải sâu.',
        nutChinh: null,
      );
      return;
    }

    setState(() => _aiDangChay = true);
    try {
      final svc = AiService(
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      final raw = await svc.chat(KdPrompts.messages(ketQua, _cauHoiCtrl.text.trim()));
      svc.close();

      if (!mounted) return;
      setState(() {
        _luanGiaiAI = raw;
        _aiDangChay = false;
      });
      await _luuLuanGiaiAI(raw);
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => _aiDangChay = false);
      await _dialog(
        tieuDe: 'Không gọi được AI',
        noiDung: e.message,
        nutChinh: 'Thử lại',
        onChinh: _goiAI,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiDangChay = false);
      await _dialog(
        tieuDe: 'Lỗi không mong đợi',
        noiDung: '$e',
        nutChinh: null,
      );
    }
  }

  /// Ghi output AI vào bản ghi lịch sử (bản ghi gần nhất của module này).
  Future<void> _luuLuanGiaiAI(String noiDung) async {
    try {
      final repo = await ref.read(historyRepositoryProvider.future);
      final all = await repo.getAll(phanLoai: 'kinhdich');
      if (all.isEmpty) return;
      final e = all.first;
      // Chỉ ghi đè khi bản ghi này cùng lượt gieo đang xem.
      if (e.ketQuaJson['kingWenGoc'] != ketQua.queGoc.kingWen) return;
      final json = Map<String, dynamic>.from(e.ketQuaJson)
        ..['luanGiaiAI'] = noiDung
        ..['cauHoi'] = _cauHoiCtrl.text.trim();
      await repo.updateKetQuaJson(e.id, json);
    } catch (_) {
      // Lỗi ghi lịch sử không chặn việc hiển thị kết quả.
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

  String _phut(int m) => m.toString().padLeft(2, '0');
}

/// Cột hào của 1 quẻ — vẽ từ hào 6 xuống hào 1 (trên xuống dưới).
class _QueColumn extends StatelessWidget {
  const _QueColumn({required this.que, required this.haoDong, required this.label});

  final Que que;
  final int? haoDong;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
        // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
        for (var n = 6; n >= 1; n--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: HaoGlyph(
              yang: que.binary[n - 1] == '1',
              dong: haoDong == n,
            ),
          ),
        const SizedBox(height: 6),
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(que.ten, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
