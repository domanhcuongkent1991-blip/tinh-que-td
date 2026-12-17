import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ai/ai_service.dart';
import '../../core/history/history_provider.dart';
import '../../core/settings/settings_repository.dart';
import '../../core/theme/giay_do_components.dart';
import '../model/tuvi_chart.dart';
import 'tuvi_ai_an_toan.dart';
import 'tuvi_ai_du_lieu.dart';
import 'tuvi_ai_luan_giai.dart';
import 'tuvi_ai_prompt.dart';
import '../xuat_file/xuat_bai_luan.dart';
import '../xuat_file/xuat_file_sheet.dart';

/// Tấm luận giải AI Tử Vi mở từ nút "Hỏi AI luận giải" trên trang
/// lá số. Giữ nguyên bố cục lá số 12 cung: toàn bộ luồng AI nằm
/// trong bottom sheet này.
///
/// [layBanGhiId] do trang lá số cấp: tìm id bản ghi lịch sử của
/// đúng lá này; `taoNeuChuaCo: true` thì tạo bản ghi nếu chưa có
/// (để lưu bài luận đúng bản ghi, mở lại hiện đủ không gọi lại AI).
class TuViAiSheet extends ConsumerStatefulWidget {
  const TuViAiSheet({
    super.key,
    required this.chart,
    required this.layBanGhiId,
  });

  final TuViChart chart;
  final Future<int?> Function({required bool taoNeuChuaCo}) layBanGhiId;

  @override
  ConsumerState<TuViAiSheet> createState() => _TuViAiSheetState();
}

class _TuViAiSheetState extends ConsumerState<TuViAiSheet> {
  final _cauHoi = TextEditingController();
  late final TuViAiDuLieu _duLieu = TuViAiDuLieu.tuLaSo(widget.chart);

  /// Bản chụp cấu hình của lượt đang chạy (audit 2012 N1): chụp
  /// một lần trong [_hoiAI] sau khi kiểm đồng ý, dùng cố định
  /// cho mọi request của lượt kể cả thử lại — đổi Cài đặt giữa
  /// chừng không đổi endpoint/model thật so với bản đã đồng ý,
  /// và model ghi lịch sử khớp bản chụp này.
  AppSettings? _banChupCauHinh;

  /// Service giữ AiRaceGuard chống bấm đúp; hàm chat bọc AiService
  /// BYOK sẵn có theo bản chụp cấu hình của lượt, không nạp lại.
  late final TuViAiLuanGiaiService _service = TuViAiLuanGiaiService(
    chat: (messages, {daHuy}) async {
      final settings = _banChupCauHinh;
      if (settings == null) {
        throw const AiException(
          'Chưa có cấu hình AI cho lượt này. Vào Cài đặt kiểm tra lại.',
        );
      }
      final svc = AiService(
        // C4: rút timeout riêng Tử Vi 45 giây (mặc định 60).
        timeout: const Duration(seconds: 45),
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      try {
        // B3: cờ hủy xuống AiService chặn thử lại nền sau hủy.
        return await svc.chat(
          messages,
          temperature: 0.3,
          // MT-03 lớp 2 (đo mercury-3 thật 15/12/2026): trần
          // tổng 3.000 + reasoning_effort 'instant' — trần
          // 3.000 một mình vẫn content rỗng trên mercury-3,
          // 'instant' cho bài đạt kiểm mã phần lọc 3/3 lượt đo.
          // Provider từ chối tham số thì AiService bỏ riêng nó,
          // giữ trần, vẫn trong trần 6 request/lần bấm.
          maxTokens: 3000,
          reasoningEffort: 'instant',
          daHuy: daHuy,
        );
      } finally {
        svc.close();
      }
    },
  );

  List<TuViAiBanGhi> _daLuu = const [];
  bool _dangTaiDaLuu = true;
  String? _loi;
  String? _thongBao;

  @override
  void initState() {
    super.initState();
    _taiDaLuu();
  }

  @override
  void dispose() {
    _cauHoi.dispose();
    for (final node in _focusNutXuat.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// FocusNode nút Xuất theo từng bài lịch sử: hộp xuất đóng
  /// thì tiêu điểm quay lại đúng nút của bài đó (N1/S1).
  final _focusNutXuat = <String, FocusNode>{};

  FocusNode _focusXuatCua(TuViAiBanGhi banGhi) => _focusNutXuat.putIfAbsent(
    '${banGhi.thoiGian.microsecondsSinceEpoch}|${banGhi.cauHoi}',
    () => FocusNode(debugLabel: 'nut-xuat-tuvi-ai'),
  );

  /// Nạp bài luận đã lưu của đúng bản ghi lá này — hiện đủ,
  /// không gọi lại AI.
  Future<void> _taiDaLuu() async {
    try {
      final id = await widget.layBanGhiId(taoNeuChuaCo: false);
      if (id == null) {
        if (mounted) setState(() => _dangTaiDaLuu = false);
        return;
      }
      final repo = await ref.read(historyRepositoryProvider.future);
      final entry = await repo.getById(id);
      if (!mounted) return;
      setState(() {
        _daLuu = entry == null ? const [] : docAiTuViTuKetQua(entry.ketQuaJson);
        _dangTaiDaLuu = false;
      });
    } catch (_) {
      if (mounted) setState(() => _dangTaiDaLuu = false);
    }
  }

  Future<void> _hoiAI() async {
    if (_service.dangChay) return;
    setState(() {
      _loi = null;
      _thongBao = null;
    });

    // C2: sàng lọc khủng hoảng trước mọi thứ — hiện thông điệp
    // hỗ trợ cố định của app, không gọi AI, không hỏi đồng ý.
    if (cauHoiKhungHoang(_cauHoi.text)) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Bạn không phải chịu đựng một mình'),
          content: const Text(kTuViAiThongDiepHoTro),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Đã hiểu'),
            ),
          ],
        ),
      );
      return;
    }

    // N3: cảnh báo dãy số dài/số điện thoại trước khi gửi.
    if (cauHoiChuaDaySoDai(_cauHoi.text)) {
      final vanGui = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Câu hỏi có dãy số dài'),
          content: const Text(
            'Câu hỏi có vẻ chứa số điện thoại hoặc dãy số dài. '
            'Nội dung này sẽ được gửi tới địa chỉ API bạn cấu '
            'hình và lưu trong lịch sử trên máy. Bạn có muốn sửa '
            'lại câu hỏi trước khi gửi không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Sửa lại'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Vẫn gửi'),
            ),
          ],
        ),
      );
      if (vanGui != true || !mounted) return;
    }

    // Chưa cấu hình BYOK → dẫn Cài đặt, không gọi model.
    final settings = await (await SettingsRepository.open()).load();
    if (!mounted) return;
    if (!settings.hasApiKey) {
      final moCaiDat = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chưa cấu hình AI'),
          content: const Text(
            'Vào Cài đặt để điền khóa API, địa chỉ API và tên mô '
            'hình của bạn thì mới gọi được luận giải AI.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Để sau'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Mở Cài đặt'),
            ),
          ],
        ),
      );
      if (moCaiDat == true && mounted) context.push('/settings');
      return;
    }

    // Đồng ý riêng tư gắn định danh endpoint đầy đủ (C3, audit
    // A1): đổi scheme/host/cổng/bất kỳ phần đường dẫn nào là
    // hỏi lại.
    if (!await TuViAiDongY.daDongYCho(settings.aiBaseUrl)) {
      if (!mounted) return;
      final endpoint = TuViAiDongY.dinhDanhEndpoint(settings.aiBaseUrl);
      final dongY = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Đồng ý gửi dữ liệu cho AI?'),
          content: Text(
            'App sẽ gửi lá số đã tính (12 cung, sao, tứ hóa, vận) '
            'và câu hỏi của bạn tới $endpoint — địa chỉ API bạn '
            'đã cấu hình trong Cài đặt. Tên, ngày giờ sinh gốc '
            'và nơi sinh không được gửi, nhưng lá số đầy đủ có '
            'thể suy ra khoảng thời gian sinh, nên đây không '
            'phải dữ liệu vô danh. Câu hỏi được lưu trong lịch '
            'sử trên máy này. Nhà cung cấp tại $endpoint có thể '
            'lưu nội dung theo điều khoản của họ; chi phí tính '
            'vào khóa API của bạn. Đừng dán nội dung diễn giải '
            'có sẵn, tên thật, số điện thoại hay thông tin cá '
            'nhân/bệnh án vào câu hỏi — phần đó sẽ được gửi đi '
            'và lưu như trên. Bạn thu hồi đồng ý được bất cứ '
            'lúc nào bằng nút dưới tấm này; đổi địa chỉ API '
            '(kể cả bất kỳ phần đường dẫn nào) sẽ được hỏi lại.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Không đồng ý'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Đồng ý'),
            ),
          ],
        ),
      );
      if (dongY != true) return;
      bool daGhi;
      try {
        daGhi = await TuViAiDongY.ghiDongY(settings.aiBaseUrl);
      } catch (_) {
        daGhi = false;
      }
      if (!mounted) return;
      if (!daGhi) {
        setState(() {
          _thongBao =
              'Chưa ghi được đồng ý do lỗi lưu trữ trên máy nên '
              'app chưa gửi dữ liệu. Hãy thử lại.';
        });
        return;
      }
    }

    // N1 audit: chụp cấu hình đúng bản đã kiểm đồng ý ở trên,
    // cố định cho cả lượt kể cả thử lại; model ghi lịch sử lấy
    // từ cùng bản chụp.
    _banChupCauHinh = settings;
    Object? loiLuu;
    setState(() {}); // bật trạng thái đang chạy ở nút
    try {
      final banGhi = await _service.chay(
        duLieu: _duLieu,
        cauHoi: _cauHoi.text,
        model: _banChupCauHinh!.aiModel,
        luu: (bg) async {
          try {
            await _luuVaoLichSu(bg);
          } catch (e) {
            loiLuu = e;
          }
        },
      );
      if (!mounted || banGhi == null) return;
      setState(() {
        _daLuu = [..._daLuu, banGhi];
        _thongBao = loiLuu == null
            ? null
            : 'Bài luận đang hiện bên dưới nhưng chưa ghi được vào '
                  'lịch sử.';
      });
    } on AiException catch (e) {
      if (mounted) setState(() => _loi = e.message);
    } on TuViAiException catch (e) {
      if (mounted) setState(() => _loi = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _loi = 'Chưa gọi được luận giải AI. Vui lòng thử lại sau.',
        );
      }
    } finally {
      if (mounted) setState(() {});
    }
  }

  /// Lưu bài luận vào đúng bản ghi lịch sử của lá này.
  Future<void> _luuVaoLichSu(TuViAiBanGhi banGhi) async {
    final id = await widget.layBanGhiId(taoNeuChuaCo: true);
    if (id == null) throw StateError('không có bản ghi lịch sử');
    final repo = await ref.read(historyRepositoryProvider.future);
    final entry = await repo.getById(id);
    if (entry == null) throw StateError('bản ghi đã bị xóa');
    final dong = await repo.updateKetQuaJson(
      id,
      gopAiTuViVaoKetQua(entry.ketQuaJson, banGhi),
    );
    if (dong == 0) throw StateError('bản ghi đã bị xóa');
    ref.invalidate(historyListFamily('tuvi'));
    ref.invalidate(historyTrangFamily('tuvi'));
  }

  /// Báo cáo nội dung AI: ghi nhận trong máy và đánh dấu bài luận
  /// trong lịch sử (app chưa có máy chủ nhận báo cáo).
  Future<void> _baoCao(TuViAiBanGhi banGhi) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Báo cáo nội dung AI này?'),
        content: const Text(
          'Báo cáo được ghi nhận trong máy và bài luận được đánh '
          'dấu đã báo cáo trong lịch sử. Nội dung không tự gửi đi '
          'đâu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Báo cáo'),
          ),
        ],
      ),
    );
    if (xacNhan != true || !mounted) return;
    final capNhat = banGhi.copyWith(daBaoCao: true);
    setState(() {
      _daLuu = [for (final b in _daLuu) b == banGhi ? capNhat : b];
    });
    try {
      final id = await widget.layBanGhiId(taoNeuChuaCo: false);
      if (id == null) return;
      final repo = await ref.read(historyRepositoryProvider.future);
      final entry = await repo.getById(id);
      if (entry == null) return;
      final danhSach = docAiTuViTuKetQua(entry.ketQuaJson);
      final moi = [
        for (final b in danhSach)
          b.thoiGian == banGhi.thoiGian && b.cauHoi == banGhi.cauHoi
              ? capNhat
              : b,
      ];
      await repo.updateKetQuaJson(id, {
        ...entry.ketQuaJson,
        'aiTuVi': moi.map((b) => b.toJson()).toList(),
      });
      ref.invalidate(historyListFamily('tuvi'));
      ref.invalidate(historyTrangFamily('tuvi'));
    } catch (_) {
      // Đánh dấu tại chỗ vẫn giữ; lỗi ghi DB không chặn người dùng.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã ghi nhận báo cáo trong máy.')),
      );
    }
  }

  /// Xuất file một bài Tử Vi AI trong lịch sử (giai đoạn 1):
  /// chung bộ sinh với luận sâu, công tắc nhạy cảm mặc định
  /// tắt, xem trước nguyên văn trước khi lưu/chia sẻ.
  bool _dangMoHopXuat = false;

  Future<void> _xuatBanGhi(TuViAiBanGhi banGhi) async {
    if (_dangMoHopXuat) return;
    _dangMoHopXuat = true;
    try {
      await _xuatBanGhiTrong(banGhi);
    } finally {
      _dangMoHopXuat = false;
    }
  }

  Future<void> _xuatBanGhiTrong(TuViAiBanGhi banGhi) async {
    final input = widget.chart.input;
    String haiSo(int n) => n.toString().padLeft(2, '0');
    final ngayGioSinh =
        '${haiSo(input.ngay)}/${haiSo(input.thang)}/${input.nam}'
        '${input.thangNhuan ? ' (tháng nhuận)' : ''}, '
        '${haiSo(input.gio)}:${haiSo(input.phut)} '
        '(${input.laAmLich ? 'âm lịch' : 'dương lịch'})';
    final ketQua = await moHopXuatFile(
      context,
      focusQuayLai: _focusXuatCua(banGhi),
      bai: BaiXuatTuViAiWrap(
        BaiXuatTuViAi(
          muc: banGhi.mucHienThi,
          daQuaKiemMa: banGhi.mucCauTruc != null,
        ),
      ),
      thongTin: ThongTinKemTheo(
        hoTen: input.hoTen.trim().isEmpty ? null : input.hoTen.trim(),
        ngayGioSinh: ngayGioSinh,
        cauHoi: banGhi.cauHoi.trim().isEmpty ? null : banGhi.cauHoi.trim(),
        tenModel: banGhi.model.trim().isEmpty ? null : banGhi.model.trim(),
      ),
    );
    if (!mounted || ketQua == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ketQua)));
  }

  /// Xóa từng bài luận (N6) khỏi lịch sử đúng bản ghi.
  Future<void> _xoaBanGhi(TuViAiBanGhi banGhi) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa bài luận này?'),
        content: const Text(
          'Bài luận AI này sẽ bị xóa khỏi lịch sử lá số trên máy. '
          'Không khôi phục được. File đã xuất/lưu/chia sẻ ngoài '
          'ứng dụng không bị xóa theo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (xacNhan != true || !mounted) return;
    // N2 audit: giữ bản sao hiển thị để khôi phục nếu ghi DB
    // hỏng — không hứa "xóa không khôi phục" rồi nuốt lỗi, bài
    // hiện lại lần mở sau mà người dùng không biết.
    final truocKhiXoa = _daLuu;
    setState(() {
      final moi = _daLuu.toList();
      final i = moi.indexWhere(
        (b) =>
            b.thoiGian == banGhi.thoiGian &&
            b.cauHoi == banGhi.cauHoi &&
            b.tongQuan == banGhi.tongQuan,
      );
      if (i >= 0) moi.removeAt(i);
      _daLuu = moi;
    });
    try {
      final id = await widget.layBanGhiId(taoNeuChuaCo: false);
      if (id == null) throw StateError('không có bản ghi lịch sử');
      final repo = await ref.read(historyRepositoryProvider.future);
      final entry = await repo.getById(id);
      if (entry == null) throw StateError('bản ghi đã bị xóa');
      final dong = await repo.updateKetQuaJson(
        id,
        xoaAiTuViKhoiKetQua(entry.ketQuaJson, banGhi),
      );
      if (dong == 0) throw StateError('bản ghi đã bị xóa');
      ref.invalidate(historyListFamily('tuvi'));
      ref.invalidate(historyTrangFamily('tuvi'));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _daLuu = truocKhiXoa;
        _loi =
            'Chưa xóa được bài luận khỏi lịch sử trên máy. Bài '
            'vẫn còn nguyên bên dưới — thử lại sau nhé.';
      });
    }
  }

  /// Chip gợi ý (N6): ô trống thì điền ngay; đang có câu gõ dở
  /// thì hỏi xác nhận, không ghi đè mất nội dung người dùng.
  Future<void> _chonGoiY(String goiY) async {
    if (_cauHoi.text.trim().isEmpty) {
      setState(() => _cauHoi.text = goiY);
      return;
    }
    final thay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thay câu hỏi đang nhập?'),
        content: Text(
          'Ô câu hỏi đang có nội dung bạn nhập. Thay bằng gợi ý '
          '“$goiY” sẽ mất nội dung đó.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Giữ nguyên'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Thay bằng gợi ý'),
          ),
        ],
      ),
    );
    if (thay == true && mounted) setState(() => _cauHoi.text = goiY);
  }

  /// Thu hồi đồng ý gửi dữ liệu AI (C3).
  Future<void> _thuHoiDongY() async {
    bool daThuHoi;
    try {
      daThuHoi = await TuViAiDongY.thuHoi();
    } catch (_) {
      daThuHoi = false;
    }
    if (!mounted) return;
    setState(() {
      _thongBao = daThuHoi
          ? 'Đã thu hồi đồng ý gửi dữ liệu cho AI. Lần hỏi sau '
                'app sẽ hỏi lại trước khi gửi.'
          : 'Chưa thu hồi được đồng ý do lỗi lưu trữ trên máy. '
                'Hãy thử thu hồi lại.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dangChay = _service.dangChay;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SectionTitle('Luận giải AI'),
              const SizedBox(height: 4),
              Text(
                'AI diễn đạt · kiểm mã căn cứ — bản thử nghiệm, '
                'chưa qua duyệt chuyên gia, nội dung chỉ để tham khảo.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              const PrivacyNote(kTuViAiNhacCauHoi),
              const SizedBox(height: 12),
              TextField(
                controller: _cauHoi,
                maxLength: TuViAiPrompt.cauHoiToiDa,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Câu hỏi (tùy chọn)',
                  hintText: 'Ví dụ: năm nay công việc có xu hướng gì?',
                ),
              ),
              const SizedBox(height: 8),
              // N9: chip gợi ý câu hỏi theo chủ đề.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final goiY in const [
                    'Năm nay công việc có xu hướng gì?',
                    'Tài chính năm nay nên chú ý điều gì?',
                    'Tình cảm và gia đình có xu hướng gì?',
                    'Vận năm nay tổng thể ra sao?',
                    'Điểm mạnh và điểm cần lưu ý của lá số này?',
                  ])
                    ActionChip(
                      label: Text(goiY),
                      onPressed: dangChay ? null : () => _chonGoiY(goiY),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // C4/B3: công bố trần request thật (2 lượt Tử Vi ×
              // tối đa 3 request mỗi lượt AiService) + ước tính
              // token thô (N5).
              Text(
                'Mỗi lần bấm gửi tối đa 6 yêu cầu tới nhà cung cấp '
                '(2 lượt luận giải, lượt thứ hai chỉ khi bài đầu '
                'chưa đạt kiểm tra mã căn cứ; mỗi lượt tối đa 3 '
                'yêu cầu gồm thử lại khi lỗi mạng, bị giới hạn '
                'lượt hoặc đổi tên tham số giới hạn độ dài). Bấm '
                'hủy sẽ chặn các yêu cầu thử lại chưa gửi; yêu '
                'cầu đã gửi có thể vẫn bị tính phí. Chi phí tính '
                'vào khóa API của bạn, kể cả yêu cầu thử lại và '
                'đường lui đổi tham số. Dữ liệu gửi đi ước tính '
                'thô khoảng '
                '${TuViAiPrompt.uocTinhTokenPrompt(_duLieu)} token '
                'mỗi yêu cầu (tối đa khoảng '
                '${TuViAiPrompt.uocTinhTokenPrompt(_duLieu) * 6} '
                'token gửi đi cho một lần bấm, chưa tính câu hỏi; '
                'ước tính theo độ dài chữ, số thật do nhà cung '
                'cấp tính), phần trả lời tối đa 3.000 token mỗi '
                'lượt, tối đa 18.000 token trả lời cho một lần '
                'bấm.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              GiayDoPrimaryButton(
                label: dangChay ? 'Đang luận giải…' : 'Hỏi AI luận giải',
                icon: GiayDoIconType.sao,
                onPressed: dangChay ? null : _hoiAI,
              ),
              if (dangChay) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _service.huy,
                  child: const Text(
                    'Hủy lượt này (lượt đã gửi có thể vẫn bị tính phí)',
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: dangChay ? null : _thuHoiDongY,
                  child: const Text('Thu hồi đồng ý gửi dữ liệu AI'),
                ),
              ),
              if (_loi != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _loi!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
              if (_thongBao != null) ...[
                const SizedBox(height: 12),
                Text(_thongBao!, style: theme.textTheme.bodyMedium),
              ],
              if (_dangTaiDaLuu) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ] else
                for (final banGhi in _daLuu.reversed) ...[
                  const SizedBox(height: 16),
                  _theBanGhi(context, banGhi),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _theBanGhi(BuildContext context, TuViAiBanGhi banGhi) {
    final theme = Theme.of(context);
    final t = banGhi.thoiGian;
    return PaperCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Luận giải AI · ${t.day}/${t.month}/${t.year}'
            '${banGhi.model.isEmpty ? '' : ' · ${banGhi.model}'}',
            style: theme.textTheme.titleSmall,
          ),
          if (banGhi.cauHoi.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Câu hỏi: ${banGhi.cauHoi.trim()}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
          for (final muc in banGhi.mucHienThi) ...[
            const SizedBox(height: 12),
            Text(muc.nhan, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(muc.noiDung, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 12),
          Text(
            kTuViAiNhacThamKhao,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('tuvi-ai-nut-xuat-file'),
              focusNode: _focusXuatCua(banGhi),
              onPressed: () => _xuatBanGhi(banGhi),
              icon: const Icon(Icons.save_alt_outlined, size: 18),
              label: const Text('Xuất file bài này'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _xoaBanGhi(banGhi),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Xóa bài này'),
              ),
              TextButton.icon(
                onPressed: banGhi.daBaoCao ? null : () => _baoCao(banGhi),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: Text(
                  banGhi.daBaoCao ? 'Đã báo cáo' : 'Báo cáo nội dung AI',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
