import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/ai/ai_race_guard.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/ai/prompts.dart';
import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/core/nav/root_appbar_actions.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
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
    throw StateError(
      'Lượt gieo này chưa có bản ghi lịch sử để lưu luận giải AI.',
    );
  }
  final e = await repo.getById(historyId);
  if (e == null) {
    throw StateError('Bản ghi lịch sử không còn tồn tại.');
  }
  final json = Map<String, dynamic>.from(e.ketQuaJson)
    ..['luanGiaiAI'] = noiDung
    ..['cauHoi'] = cauHoi;
  final soDong = await repo.updateKetQuaJson(historyId, json);
  if (soDong == 0) {
    throw StateError('Bản ghi lịch sử đã bị xóa, không lưu được luận giải AI.');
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

  /// Kích hoạt tooltip quy ước khi TalkBack chạm nút (Semantics onTap).
  final _tooltipQuyUocKey = GlobalKey<TooltipState>();
  bool get _aiDangChay => _aiGuard.dangChay;
  String? _luanGiaiAI;

  /// Ô nhập câu hỏi cho AI — tuỳ chọn.
  final TextEditingController _cauHoiCtrl = TextEditingController();

  late final Future<NgttQue?> _ngttGoc;
  late final Future<NgttQue?> _ngttBien;

  /// Tooltip quy ước theo đúng cài đặt hiện tại (mục nhỏ 10) — mặc định
  /// trung tính cho tới khi nạp xong cài đặt.
  String _quyUoc =
      'Quy ước theo Cài đặt (mốc năm chi, Tý khuya); '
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
            'Tý khuya (23:00–00:00) '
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
    final g = context.giayDo;
    final theme = Theme.of(context);
    final goc = ketQua.queGoc;
    final bien = ketQua.queBien;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final theDung = _theDung(goc, ketQua.haoDong);
    final thoiDiem =
        '${ketQua.thoiDiem.day.toString().padLeft(2, '0')}/'
        '${ketQua.thoiDiem.month.toString().padLeft(2, '0')}/'
        '${ketQua.thoiDiem.year} '
        '${ketQua.thoiDiem.hour.toString().padLeft(2, '0')}:'
        '${_phut(ketQua.thoiDiem.minute)}';

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Kết quả gieo',
            subtitle: ketQua.cheDo == 'maiHoa'
                ? 'Kinh Dịch · Mai Hoa'
                : 'Kinh Dịch · Hai số tùy hứng',
            onBack: () => Navigator.maybePop(context),
            actions: rootAppBarActions(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 22),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: PrivacyNote(
                        'Riêng tư · $thoiDiem · '
                        '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : 'Hai số tùy hứng'}',
                      ),
                    ),
                    // Semantics đứng NGOÀI Tooltip: nhãn đã chứa trọn
                    // quy ước nên tooltip loại khỏi semantics (không
                    // đọc trùng, không gộp với dòng Riêng tư bên cạnh);
                    // container:true giữ nút thành nút riêng, onTap
                    // cho TalkBack kích hoạt tooltip như chạm tay.
                    Semantics(
                      container: true,
                      button: true,
                      label: 'Quy ước tính quẻ. $_quyUoc',
                      onTap: () => _tooltipQuyUocKey.currentState
                          ?.ensureTooltipVisible(),
                      child: Tooltip(
                        key: _tooltipQuyUocKey,
                        message: _quyUoc,
                        triggerMode: TooltipTriggerMode.tap,
                        excludeFromSemantics: true,
                        child: ExcludeSemantics(
                          child: SizedBox.square(
                            dimension: 48,
                            child: Center(
                              child: GiayDoIcon(
                                GiayDoIconType.thongTin,
                                size: 23,
                                color: g.chuPhuDam,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                HeroPaperCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _QueColumn(
                              que: goc,
                              haoDong: ketQua.haoDong,
                              label: 'Quẻ gốc',
                              ghiChu: 'Hào ${ketQua.haoDong} động',
                              onTap: () =>
                                  _xemChiTiet(goc, 'Quẻ gốc', bien, 'Quẻ biến'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 86),
                            child: GiayDoIcon(
                              GiayDoIconType.muiTenPhai,
                              size: 27,
                              color: g.doSon,
                            ),
                          ),
                          Expanded(
                            child: _QueColumn(
                              que: bien,
                              haoDong: ketQua.haoDong,
                              label: 'Quẻ biến',
                              ghiChu: 'Sau khi hào động đổi',
                              onTap: () =>
                                  _xemChiTiet(bien, 'Quẻ biến', goc, 'Quẻ gốc'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _TheDungBox(
                              nhan: 'Thể',
                              giaTri: theDung.$1,
                              ghiChu: '${theDung.$3} · phía mình',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TheDungBox(
                              nhan: 'Dụng',
                              giaTri: theDung.$2,
                              ghiChu: '${theDung.$4} · việc đang hỏi',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GiayDoIcon(
                            GiayDoIconType.dauLuu,
                            size: 19,
                            color: widget.historyId == null
                                ? g.doSon
                                : g.xanhTot,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              widget.historyId == null
                                  ? 'Chưa lưu được vào lịch sử'
                                  : 'Đã lưu vào lịch sử',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13.5,
                                height: 20 / 13.5,
                                fontWeight: FontWeight.w600,
                                color: widget.historyId == null
                                    ? g.doSon
                                    : g.xanhTot,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Hiểu nhanh'),
                      const SizedBox(height: 12),
                      Text(goc.giaiThuong, style: theme.textTheme.bodyMedium),
                      FutureBuilder<NgttQue?>(
                        future: _ngttGoc,
                        builder: (context, snap) {
                          if (snap.connectionState == ConnectionState.waiting) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                'Đang nạp lời hào…',
                                style: theme.textTheme.bodySmall,
                              ),
                            );
                          }
                          final ngtt = snap.data;
                          NgttHao? haoDong;
                          if (ngtt != null) {
                            for (final h in ngtt.hao) {
                              if (h.n == ketQua.haoDong) haoDong = h;
                            }
                          }
                          if (haoDong == null ||
                              haoDong.dichNghia.trim().isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Điểm đang chuyển: hào ${ketQua.haoDong} động',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: g.doSon,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  haoDong.dichNghia,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Thể là phía mình, Dụng là việc đang hỏi. '
                        'Hào động thuộc phía Dụng, cho thấy điểm đang chuyển.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: g.chuPhuDam,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PaperCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Căn cứ'),
                      const SizedBox(height: 6),
                      FutureBuilder<NgttQue?>(
                        future: _ngttGoc,
                        builder: (context, snap) {
                          final ngtt = snap.data;
                          return ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 14),
                            title: const Text('Thoán từ và tượng quẻ gốc'),
                            children: [
                              if (ngtt != null &&
                                  ngtt.thoanTu.trim().isNotEmpty) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    ngtt.thoanTu,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  goc.giaiImage,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      FutureBuilder<NgttQue?>(
                        future: _ngttGoc,
                        builder: (context, snap) {
                          final ngtt = snap.data;
                          if (ngtt == null) return const SizedBox.shrink();
                          return ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 12),
                            title: const Text('Lời hào quẻ gốc'),
                            children: [
                              NgttTabLoiHao(
                                ngtt: ngtt,
                                que: goc,
                                haoDong: ketQua.haoDong,
                              ),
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
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 12),
                            title: const Text('Lời hào quẻ biến'),
                            children: [NgttTabLoiHao(ngtt: ngtt, que: bien)],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GiayDoSecondaryButton(
                        label: 'Chi tiết quẻ gốc',
                        icon: GiayDoIconType.sach,
                        onPressed: () =>
                            _xemChiTiet(goc, 'Quẻ gốc', bien, 'Quẻ biến'),
                      ),
                      const SizedBox(height: 10),
                      GiayDoSecondaryButton(
                        label: 'Chi tiết quẻ biến',
                        icon: GiayDoIconType.sach,
                        onPressed: () =>
                            _xemChiTiet(bien, 'Quẻ biến', goc, 'Quẻ gốc'),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: GiayDoSecondaryButton(
                          label: 'Chi tiết quẻ gốc',
                          icon: GiayDoIconType.sach,
                          onPressed: () =>
                              _xemChiTiet(goc, 'Quẻ gốc', bien, 'Quẻ biến'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GiayDoSecondaryButton(
                          label: 'Chi tiết quẻ biến',
                          icon: GiayDoIconType.sach,
                          onPressed: () =>
                              _xemChiTiet(bien, 'Quẻ biến', goc, 'Quẻ gốc'),
                        ),
                      ),
                    ],
                  ),
                if (_luanGiaiAI != null && _luanGiaiAI!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Luận giải AI'),
                        const SizedBox(height: 12),
                        HienThiLuanGiaiAI(raw: _luanGiaiAI!),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('Hỏi AI luận giải'),
                      const SizedBox(height: 12),
                      Text(
                        'Câu hỏi của bạn (không bắt buộc)',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _cauHoiCtrl,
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
                        label: _aiDangChay
                            ? 'Đang luận giải…'
                            : 'Hỏi AI luận giải',
                        icon: GiayDoIconType.tiaAi,
                        loading: _aiDangChay,
                        onPressed: _aiDangChay ? null : _goiAI,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (String, String, String, String) _theDung(Que que, int haoDong) {
    const quai = {
      1: 'Càn · Kim',
      2: 'Đoài · Kim',
      3: 'Ly · Hỏa',
      4: 'Chấn · Mộc',
      5: 'Tốn · Mộc',
      6: 'Khảm · Thủy',
      7: 'Cấn · Thổ',
      8: 'Khôn · Thổ',
    };
    final tren = quai[que.quaiThuong] ?? 'Quái trên';
    final duoi = quai[que.quaiHa] ?? 'Quái dưới';
    // Hào 1–3 thuộc quái dưới, hào 4–6 thuộc quái trên; quái chứa
    // hào động là Dụng, quái còn lại là Thể.
    return haoDong <= 3
        ? (tren, duoi, 'Quái trên', 'Quái dưới')
        : (duoi, tren, 'Quái dưới', 'Quái trên');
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
                'Vào Cài đặt để điền Khóa API, Địa chỉ API và Tên mô hình '
                'thì mới gọi được luận giải AI.',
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
      var loiLuu = false;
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
      } catch (_) {
        loiLuu = true;
      }
      if (!mounted || !_aiGuard.conHieuLuc(token)) return;
      setState(() => _luanGiaiAI = raw);
      if (loiLuu) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialog(
          tieuDe: 'Chưa lưu được luận giải AI',
          noiDung:
              'Kết quả luận giải AI đang hiện trên màn hình nhưng chưa '
              'ghi được vào lịch sử. Hãy thử lại sau ít phút.',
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
          tieuDe: 'Chưa gọi được AI',
          noiDung:
              'Đã có lỗi khi gọi AI. Kiểm tra kết nối và phần Cài đặt, '
              'rồi thử lại.',
          nutChinh: 'Thử lại',
          onChinh: _goiAI,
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

class _TheDungBox extends StatelessWidget {
  const _TheDungBox({
    required this.nhan,
    required this.giaTri,
    required this.ghiChu,
  });

  final String nhan;
  final String giaTri;
  final String ghiChu;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: g.theNoi.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: g.vienThe),
      ),
      child: Column(
        children: [
          Text(
            nhan,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w600, color: g.vangDam),
          ),
          const SizedBox(height: 3),
          Text(
            giaTri,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            ghiChu,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Cột hào của một quẻ, vẽ từ hào 6 xuống hào 1.
class _QueColumn extends StatelessWidget {
  const _QueColumn({
    required this.que,
    required this.haoDong,
    required this.label,
    required this.ghiChu,
    this.onTap,
  });

  final Que que;
  final int? haoDong;
  final String label;
  final String ghiChu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    final column = LayoutBuilder(
      builder: (context, constraints) {
        final rongHao = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(72.0, 116.0)
            : 112.0;
        return Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: g.vangDam,
              ),
            ),
            const SizedBox(height: 5),
            // Không FittedBox: phóng chữ hệ thống phải to thật,
            // tên quẻ dài xuống dòng thay vì bị co nhỏ (soát 2010).
            Text(
              que.ten,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(fontSize: 25),
            ),
            if (que.tenHan.trim().isNotEmpty)
              Text(
                que.tenHan,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: g.chuPhuDam),
              ),
            const SizedBox(height: 12),
            for (var n = 6; n >= 1; n--)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: HaoGlyph(
                  yang: que.binary[n - 1] == '1',
                  dong: haoDong == n,
                  width: rongHao,
                  height: 13,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              ghiChu,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: label == 'Quẻ gốc' ? g.doSon : g.chuPhuDam,
              ),
            ),
          ],
        );
      },
    );
    if (onTap == null) return column;
    return Semantics(
      button: true,
      label: 'Xem chi tiết ${label.toLowerCase()}: ${que.ten}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: column,
          ),
        ),
      ),
    );
  }
}
