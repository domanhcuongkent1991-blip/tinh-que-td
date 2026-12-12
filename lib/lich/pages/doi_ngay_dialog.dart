import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../logic/dinh_dang_lich.dart';
import '../model/lich_ngay.dart';

/// Hộp thoại đổi âm lịch – dương lịch hai chiều, có chọn tháng nhuận,
/// báo lỗi tại chỗ, phạm vi năm 1900–2100 ghi rõ. Nội dung cuộn được
/// ở 320dp và khi phóng chữ lớn.
Future<void> showDoiNgayDialog(
  BuildContext context, {
  required LichEngine engine,
  DateTime? ngayDuongBanDau,
  required ValueChanged<DateTime> onMoNgay,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DoiNgayDialog(
      engine: engine,
      ngayDuongBanDau: ngayDuongBanDau,
      onMoNgay: onMoNgay,
    ),
  );
}

class _DoiNgayDialog extends StatefulWidget {
  const _DoiNgayDialog({
    required this.engine,
    required this.ngayDuongBanDau,
    required this.onMoNgay,
  });

  final LichEngine engine;
  final DateTime? ngayDuongBanDau;
  final ValueChanged<DateTime> onMoNgay;

  @override
  State<_DoiNgayDialog> createState() => _DoiNgayDialogState();
}

class _DoiNgayDialogState extends State<_DoiNgayDialog> {
  /// true = nhập dương lịch đổi sang âm lịch; false = ngược lại.
  bool _duongSangAm = true;
  bool _nhuan = false;
  String? _loi;
  String? _ketQua;
  DateTime? _ngayKetQua;

  final _ngay = TextEditingController();
  final _thang = TextEditingController();
  final _nam = TextEditingController();

  @override
  void initState() {
    super.initState();
    final d = widget.ngayDuongBanDau ?? DateTime.now();
    _ngay.text = '${d.day}';
    _thang.text = '${d.month}';
    _nam.text = '${d.year}';
  }

  @override
  void dispose() {
    _ngay.dispose();
    _thang.dispose();
    _nam.dispose();
    super.dispose();
  }

  void _doi() {
    final ngay = int.tryParse(_ngay.text.trim());
    final thang = int.tryParse(_thang.text.trim());
    final nam = int.tryParse(_nam.text.trim());
    setState(() {
      _loi = null;
      _ketQua = null;
      _ngayKetQua = null;
    });
    if (ngay == null || thang == null || nam == null) {
      setState(() => _loi = 'Hãy nhập đủ ngày, tháng và năm bằng số.');
      return;
    }
    if (nam < namToiThieu || nam > namToiDa) {
      setState(
        () => _loi =
            'Chỉ tra được năm $namToiThieu–$namToiDa theo giờ '
            'Việt Nam (UTC+7). Hãy nhập năm trong khoảng này.',
      );
      return;
    }
    if (thang < 1 || thang > 12 || ngay < 1 || ngay > 31) {
      setState(
        () =>
            _loi = 'Ngày hoặc tháng chưa hợp lệ. Hãy kiểm tra lại số đã nhập.',
      );
      return;
    }
    if (!_duongSangAm && ngay > 30) {
      setState(
        () =>
            _loi = 'Tháng âm chỉ có tối đa 30 ngày. Hãy nhập ngày từ 1 đến 30.',
      );
      return;
    }

    if (_duongSangAm) {
      final duong = DateTime(nam, thang, ngay);
      if (duong.day != ngay || duong.month != thang) {
        setState(
          () => _loi =
              'Ngày $ngay/$thang/$nam không tồn tại trong dương '
              'lịch. Hãy kiểm tra lại ngày và tháng.',
        );
        return;
      }
      final kq = widget.engine.ngay(duong);
      setState(() {
        _ngayKetQua = duong;
        _ketQua =
            '${hoaChuDau(tenThu(duong))} ${ngayDuongNgan(duong)} là '
            '${kq.nhanAm} năm ${kq.amNam}.';
      });
    } else {
      final duong = widget.engine.amSangDuong(ngay, thang, nam, nhuan: _nhuan);
      if (duong == null) {
        setState(
          () => _loi = _nhuan
              ? 'Năm $nam không có tháng $thang nhuận, hoặc ngày '
                    'không tồn tại. Hãy bỏ chọn tháng nhuận hoặc đổi năm.'
              : 'Ngày $ngay tháng $thang âm năm $nam không tồn tại '
                    '(tháng thiếu chỉ có 29 ngày). Hãy kiểm tra lại ngày.',
        );
        return;
      }
      // Giỗ tháng Chạp năm âm 2100 rơi sang dương 2101: vẫn báo kết
      // quả đổi, nhưng không mở chi tiết ngoài phạm vi hiển thị.
      final ngoaiPhamVi = duong.year < namToiThieu || duong.year > namToiDa;
      setState(() {
        _ngayKetQua = ngoaiPhamVi ? null : duong;
        _ketQua =
            'Ngày $ngay tháng $thang${_nhuan ? ' nhuận' : ''} '
            'âm năm $nam là ${tenThu(duong)} ${ngayDuongNgan(duong)}.'
            '${ngoaiPhamVi ? ' Ngày này ngoài phạm vi xem chi tiết '
                      '$namToiThieu–$namToiDa.' : ''}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Đổi âm lịch – dương lịch'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('Dương → Âm')),
                  ButtonSegment(value: false, label: Text('Âm → Dương')),
                ],
                selected: {_duongSangAm},
                onSelectionChanged: (s) => setState(() {
                  _duongSangAm = s.first;
                  _xoaKetQuaCu();
                }),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _oNhap(_ngay, 'Ngày')),
                  const SizedBox(width: 8),
                  Expanded(child: _oNhap(_thang, 'Tháng')),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _oNhap(_nam, 'Năm')),
                ],
              ),
              if (!_duongSangAm)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tháng nhuận'),
                  value: _nhuan,
                  onChanged: (v) => setState(() {
                    _nhuan = v ?? false;
                    _xoaKetQuaCu();
                  }),
                ),
              const SizedBox(height: 8),
              Text(
                'Phạm vi năm $namToiThieu–$namToiDa, giờ Việt Nam (UTC+7).',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13.5,
                  height: 20 / 13.5,
                ),
              ),
              if (_loi != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: GiayDoIcon(
                          GiayDoIconType.thongTin,
                          size: 20,
                          color: g.doSon,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _loi!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            height: 22 / 15,
                            color: g.doSonDam,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_ketQua != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: g.theChon,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: g.vienDam),
                    ),
                    child: Text(
                      _ketQua!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
        if (_ngayKetQua != null)
          GiayDoSecondaryButton(
            label: 'Mở ngày này',
            onPressed: () {
              final d = _ngayKetQua!;
              Navigator.pop(context);
              widget.onMoNgay(d);
            },
          ),
        GiayDoPrimaryButton(label: 'Đổi ngày', onPressed: _doi),
      ],
    );
  }

  /// Sửa số/chiều/tháng nhuận thì kết quả + lỗi cũ không còn đúng
  /// với dữ liệu đang nhập — xóa ngay, tránh bấm "Mở ngày này"
  /// theo kết quả của số cũ (soát 2010).
  void _xoaKetQuaCu() {
    _loi = null;
    _ketQua = null;
    _ngayKetQua = null;
  }

  Widget _oNhap(TextEditingController c, String nhan) {
    return TextField(
      controller: c,
      onChanged: (_) {
        if (_loi != null || _ketQua != null || _ngayKetQua != null) {
          setState(_xoaKetQuaCu);
        }
      },
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: nhan),
    );
  }
}
