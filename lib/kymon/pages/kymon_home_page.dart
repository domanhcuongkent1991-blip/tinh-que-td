import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nav/root_appbar_actions.dart';
import '../logic/kymon_controller.dart';
import '../model/kymon_model.dart';
import 'ban_page.dart';

/// 6 nhóm việc hỏi (plan Task 10).
const List<String> nhomViecHoi = [
  'Công việc',
  'Tình cảm',
  'Tài chính',
  'Đi lại',
  'Sức khỏe',
  'Khác',
];

/// Giới hạn năm xem (thiết kế §4.6).
const int namXemMin = 1900;
const int namXemMax = 2199;

/// Múi giờ VN trước năm này chưa được mô hình hóa — chỉ cảnh báo,
/// không lặng lẽ tính sai.
const int namCanhBaoMuiGio = 1976;

/// Form nhập giờ xem — tab Kỳ Môn, route /kymon (thiết kế §4.6).
///
/// Ngày + giờ mặc định là thời điểm hiện tại; việc hỏi 6 nhóm + mô tả
/// tự do tối đa 500 ký tự; nút Lập bàn.
///
/// Lập bàn thật qua [KyMonController] (engine Chuyển Bàn – Sách Bổ,
/// tự lưu lịch sử). [onLapBan] chỉ là điểm chèn cho test — khi null
/// thì dùng controller.
class KymonHomePage extends ConsumerStatefulWidget {
  const KymonHomePage({super.key, this.onLapBan, this.ngayGioBanDau});

  /// Lập bàn từ [KyMonInput], trả về bàn đã lập (null = lập không được).
  /// Chỉ test truyền hàm giả; production luôn dùng controller.
  final Future<KyMonBan?> Function(KyMonInput input)? onLapBan;

  /// Ngày + giờ ban đầu — mặc định là thời điểm hiện tại.
  /// Tham số này để test và để mở lại từ lịch sử sau này.
  final DateTime? ngayGioBanDau;

  @override
  ConsumerState<KymonHomePage> createState() => _KymonHomePageState();
}

class _KymonHomePageState extends ConsumerState<KymonHomePage> {
  late DateTime _ngayChon;
  late TimeOfDay _gioChon;
  String? _nhomViec;
  final _moTaController = TextEditingController();
  bool _dangLap = false;
  String? _loiNgay;

  @override
  void initState() {
    super.initState();
    final now = widget.ngayGioBanDau ?? DateTime.now();
    _ngayChon = DateTime(now.year, now.month, now.day);
    _gioChon = TimeOfDay(hour: now.hour, minute: now.minute);
  }

  @override
  void dispose() {
    _moTaController.dispose();
    super.dispose();
  }

  DateTime get _thoiDiemXem => DateTime(
        _ngayChon.year,
        _ngayChon.month,
        _ngayChon.day,
        _gioChon.hour,
        _gioChon.minute,
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kỳ Môn Độn Giáp'),
        actions: rootAppBarActions(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Thời gia · Chuyển Bàn – Sách Bổ',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Giờ xem',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: Text(_dinhDangNgay(_ngayChon)),
                            onPressed: _chonNgay,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.access_time),
                            label: Text(_gioChon.format(context)),
                            onPressed: _chonGio,
                          ),
                        ),
                      ],
                    ),
                    if (_loiNgay != null) ...[
                      const SizedBox(height: 8),
                      Text(_loiNgay!, style: TextStyle(color: colors.error)),
                    ],
                    if (_ngayChon.year < namCanhBaoMuiGio) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber,
                                color: colors.onErrorContainer),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Múi giờ Việt Nam trước năm $namCanhBaoMuiGio '
                                'chưa được mô hình hóa — kết quả có thể sai '
                                'lệch, chỉ nên xem tham khảo.',
                                style: TextStyle(
                                    color: colors.onErrorContainer),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _nhomViec,
                      decoration: const InputDecoration(
                        labelText: 'Việc cần hỏi (tùy chọn)',
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('— Không chọn —'),
                        ),
                        for (final nhom in nhomViecHoi)
                          DropdownMenuItem<String>(
                            value: nhom,
                            child: Text(nhom),
                          ),
                      ],
                      onChanged: (v) => setState(() => _nhomViec = v),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('moTaViec'),
                      controller: _moTaController,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả việc hỏi (tùy chọn)',
                        helperText: 'Tối đa 500 ký tự',
                      ),
                      maxLength: 500,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Bàn đổi mỗi 2 giờ; giờ xem là giờ đồng hồ VN '
                      '(UTC+7), không hiệu chỉnh theo kinh độ.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _dangLap ? null : _lapBan,
                      child: _dangLap
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Lập bàn'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => showCachLapBanDialog(context),
                      child: const Text('Cách lập bàn này'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chonNgay() async {
    final ngay = await showDatePicker(
      context: context,
      initialDate: _ngayChon,
      firstDate: DateTime(namXemMin),
      lastDate: DateTime(namXemMax, 12, 31),
    );
    if (ngay != null) {
      setState(() {
        _ngayChon = ngay;
        _loiNgay = null;
      });
    }
  }

  Future<void> _chonGio() async {
    final gio = await showTimePicker(
      context: context,
      initialTime: _gioChon,
    );
    if (gio != null) {
      setState(() => _gioChon = gio);
    }
  }

  Future<void> _lapBan() async {
    final thoiDiem = _thoiDiemXem;
    if (thoiDiem.year < namXemMin || thoiDiem.year > namXemMax) {
      setState(() {
        _loiNgay = 'Chỉ hỗ trợ xem từ năm $namXemMin đến $namXemMax.';
      });
      return;
    }
    final lapBan =
        widget.onLapBan ??
        (input) => ref.read(kyMonControllerProvider.notifier).lapBan(input);
    setState(() => _dangLap = true);
    try {
      final ban = await lapBan(
        KyMonInput(
          thoiDiem: thoiDiem,
          nhomViec: _nhomViec ?? '',
          moTaViec: _moTaController.text,
        ),
      );
      if (!mounted) return;
      if (ban == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không lập được bàn — thử lại.')),
        );
        return;
      }
      context.go('/kymon/ban', extra: ban);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lập được bàn: $e')),
      );
    } finally {
      if (mounted) setState(() => _dangLap = false);
    }
  }

  static String _dinhDangNgay(DateTime ngay) =>
      '${ngay.day.toString().padLeft(2, '0')}/'
      '${ngay.month.toString().padLeft(2, '0')}/${ngay.year}';
}
