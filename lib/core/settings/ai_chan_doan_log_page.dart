import 'package:material_ui/material_ui.dart';

import '../ai/ai_chan_doan_log.dart';
import '../theme/app_theme.dart';
import '../theme/giay_do_components.dart';

/// Màn xem nhật ký chẩn đoán AI (MT-03 lớp 1): chỉ metadata
/// allowlist, tối đa 20 bản ghi/30 ngày, không xuất/chia sẻ.
/// Kèm cảnh báo chụp/chia sẻ màn hình và nút xóa toàn bộ một
/// chạm. Nhật ký không chứa khóa API, prompt, câu hỏi, dữ kiện
/// lá số/quẻ/bài/bàn hay nội dung bài luận.
class AiChanDoanLogPage extends StatefulWidget {
  const AiChanDoanLogPage({super.key, this.loader, this.xoa});

  /// Điểm chèn nạp nhật ký cho test (null = đọc thật).
  final Future<List<AiChanDoanBanGhi>> Function()? loader;

  /// Điểm chèn xóa nhật ký cho test (null = xóa thật).
  final Future<void> Function()? xoa;

  static Route<AiChanDoanLogPage> route() =>
      MaterialPageRoute(builder: (_) => const AiChanDoanLogPage());

  @override
  State<AiChanDoanLogPage> createState() => _AiChanDoanLogPageState();
}

class _AiChanDoanLogPageState extends State<AiChanDoanLogPage> {
  List<AiChanDoanBanGhi>? _banGhi;

  /// Lỗi nạp/xóa hiện thông báo tiếng Việt + nút thử lại thay
  /// vì vòng xoay vô hạn/ném lỗi không báo (phản biện 2014 N5).
  String? _loi;

  @override
  void initState() {
    super.initState();
    _nap();
  }

  Future<void> _nap() async {
    setState(() => _loi = null);
    try {
      final ds = await (widget.loader?.call() ?? AiChanDoanLog.docTatCa());
      if (!mounted) return;
      setState(() => _banGhi = ds);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _loi =
            'Không đọc được nhật ký chẩn đoán trên máy này. '
            'Hãy thử lại; nếu vẫn lỗi, nhật ký có thể đã hỏng '
            'và sẽ tự được ghi lại từ lượt gọi AI lỗi tiếp theo.',
      );
    }
  }

  Future<void> _xoaToanBo() async {
    try {
      await (widget.xoa?.call() ?? AiChanDoanLog.xoaToanBo());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa xóa được nhật ký chẩn đoán. Hãy thử lại.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _banGhi = const []);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa toàn bộ nhật ký chẩn đoán.')),
    );
  }

  String _haiSo(int n) => n.toString().padLeft(2, '0');

  String _moTa(AiChanDoanBanGhi b) {
    final t = b.thoiDiem;
    if (b.laLuanSau) {
      // Schema riêng luận sâu MT-09: không dòng mô hình trống,
      // không finish_reason/host/nội dung bài.
      final dong = <String>[
        '${_haiSo(t.day)}/${_haiSo(t.month)}/${t.year} '
            '${_haiSo(t.hour)}:${_haiSo(t.minute)}',
        'Luận sâu · ${b.maChanDoan ?? 'khac'}',
        'lớp 2 đạt ${b.soDatLop2 ?? 0}, hỏng ${b.soHongLop2 ?? 0}',
        'tháng đạt ${b.soDatThang ?? 0}, hỏng ${b.soHongThang ?? 0}',
        if (b.tokenVao != null || b.tokenRa != null)
          'token vào/ra: ${b.tokenVao ?? '?'}/${b.tokenRa ?? '?'}',
        '${b.soRequest} yêu cầu',
      ];
      return dong.join(' · ');
    }
    final dong = <String>[
      '${_haiSo(t.day)}/${_haiSo(t.month)}/${t.year} '
          '${_haiSo(t.hour)}:${_haiSo(t.minute)}',
      // Nhật ký chỉ ghi lượt lỗi (N4); không mã = lỗi mạng/HTTP.
      b.maChanDoan ?? 'Lỗi gọi API',
      if (b.httpStatus != null) 'HTTP ${b.httpStatus}',
      if (b.finishReason != null) 'dừng: ${b.finishReason}',
      if (b.coRefusal) 'có refusal',
      'nội dung: ${b.kieuContent} ${b.doDaiContent} ký tự',
      if (b.tokenVao != null || b.tokenRa != null)
        'token vào/ra: ${b.tokenVao ?? '?'}/${b.tokenRa ?? '?'}',
      'mô hình: ${b.tenModel}',
      'địa chỉ: ${b.loaiEndpoint} · băm ${b.bamHost}',
      '${b.soRequest} yêu cầu',
    ];
    return dong.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final ds = _banGhi;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Nhật ký chẩn đoán AI',
              subtitle: 'Chỉ số liệu kỹ thuật · tối đa 20 bản ghi',
              onBack: Navigator.canPop(context)
                  ? () => Navigator.maybePop(context)
                  : null,
            ),
            Expanded(
              child: _loi != null
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(_loi!, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 16),
                          GiayDoPrimaryButton(
                            label: 'Thử lại',
                            onPressed: _nap,
                          ),
                        ],
                      ),
                    )
                  : ds == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      children: [
                        const PrivacyNote(
                          'Nhật ký chỉ gồm số liệu kỹ thuật của lượt '
                          'gọi AI (mã chẩn đoán, trạng thái, độ dài, '
                          'token; bản ghi luận sâu chỉ mã đóng, số '
                          'mục đạt/hỏng, số yêu cầu, token; bản ghi '
                          'lỗi gọi AI thường còn hiện tên mô hình '
                          'và mã băm địa chỉ API), không chứa khóa '
                          'API, câu hỏi hay nội dung luận giải. Dù '
                          'vậy, hãy cân nhắc trước khi chụp hoặc '
                          'chia sẻ màn hình này vì thời điểm gọi '
                          'và tên mô hình vẫn hiện rõ.',
                        ),
                        const SizedBox(height: 16),
                        if (ds.isEmpty)
                          Text(
                            'Chưa có bản ghi chẩn đoán nào. Nhật ký '
                            'tự xóa bản ghi quá 30 ngày.',
                            style: theme.textTheme.bodyMedium,
                          )
                        else
                          for (final b in ds) ...[
                            PaperCard(
                              child: Text(
                                _moTa(b),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: g.nauMuc,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        const SizedBox(height: 8),
                        GiayDoPrimaryButton(
                          label: 'Xóa toàn bộ nhật ký chẩn đoán',
                          onPressed: ds.isEmpty ? null : _xoaToanBo,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
