import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nav/root_appbar_actions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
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
    final theme = Theme.of(context);
    final g = context.giayDo;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final chuPhu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Kỳ Môn Độn Giáp',
              subtitle: 'Chuyển Bàn – Sách Bổ · lập bàn theo giờ xem',
              actions: rootAppBarActions(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(le, 4, le, 24),
                child: PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('Giờ xem'),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final nutNgay = OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: Text(_dinhDangNgay(_ngayChon)),
                            onPressed: _chonNgay,
                          );
                          final nutGio = OutlinedButton.icon(
                            icon: const Icon(Icons.access_time),
                            label: Text(_gioChon.format(context)),
                            onPressed: _chonGio,
                          );
                          // Màn hẹp hoặc phóng chữ lớn: xếp dọc để nhãn
                          // ngày/giờ không bị cắt.
                          final xepDoc =
                              constraints.maxWidth < 340 ||
                              MediaQuery.textScalerOf(context).scale(1) > 1.3;
                          if (xepDoc) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                nutNgay,
                                const SizedBox(height: 10),
                                nutGio,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: nutNgay),
                              const SizedBox(width: 12),
                              Expanded(child: nutGio),
                            ],
                          );
                        },
                      ),
                      if (_loiNgay != null) ...[
                        const SizedBox(height: 10),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _loiNgay!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 15,
                              height: 22 / 15,
                              color: g.doSonDam,
                            ),
                          ),
                        ),
                      ],
                      if (_ngayChon.year < namCanhBaoMuiGio) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: g.theChon,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: g.vienDam),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber,
                                color: g.doSonDam,
                                size: 24,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Múi giờ Việt Nam trước năm '
                                  '$namCanhBaoMuiGio chưa được mô hình '
                                  'hóa — kết quả có thể sai lệch, chỉ '
                                  'nên xem tham khảo.',
                                  style: chuPhu15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      const SectionTitle('Việc cần hỏi'),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _nhomViec,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Nhóm việc (tùy chọn)',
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
                      const SizedBox(height: 14),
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
                      const SizedBox(height: 6),
                      const PrivacyNote(
                        'Mô tả việc hỏi chỉ lưu trong máy, và chỉ gửi cho '
                        'AI khi bạn bấm nút hỏi AI luận giải.',
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Bàn đổi mỗi 2 giờ; giờ xem là giờ đồng hồ Việt '
                        'Nam (UTC+7), không hiệu chỉnh theo kinh độ.',
                        style: chuPhu15,
                      ),
                      const SizedBox(height: 20),
                      GiayDoPrimaryButton(
                        label: 'Lập bàn',
                        icon: GiayDoIconType.laBan,
                        loading: _dangLap,
                        onPressed: _dangLap ? null : _lapBan,
                      ),
                      const SizedBox(height: 10),
                      GiayDoSecondaryButton(
                        label: 'Cách lập bàn này',
                        icon: GiayDoIconType.sach,
                        onPressed: () => showCachLapBanDialog(context),
                      ),
                    ],
                  ),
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
    final gio = await showTimePicker(context: context, initialTime: _gioChon);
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
          const SnackBar(content: Text('Chưa lập được bàn. Vui lòng thử lại.')),
        );
        return;
      }
      context.go('/kymon/ban', extra: ban);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa lập được bàn. Vui lòng thử lại.')),
      );
    } finally {
      if (mounted) setState(() => _dangLap = false);
    }
  }

  static String _dinhDangNgay(DateTime ngay) =>
      '${ngay.day.toString().padLeft(2, '0')}/'
      '${ngay.month.toString().padLeft(2, '0')}/${ngay.year}';
}
