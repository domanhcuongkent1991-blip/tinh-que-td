import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../logic/dinh_dang_lich.dart';
import '../model/lich_ngay.dart';

/// Hộp đổi ngày âm ↔ dương nhanh (2 chiều, có chọn tháng nhuận, báo
/// lỗi tại chỗ, kẹp phạm vi năm 1900–2100 ghi rõ — phản biện 2.6).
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
  /// true = nhập dương đổi sang âm; false = nhập âm đổi sang dương.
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
      setState(() => _loi = 'Nhập đủ ngày, tháng, năm bằng số.');
      return;
    }
    if (nam < namToiThieu || nam > namToiDa) {
      setState(
        () => _loi = 'Chỉ tra năm $namToiThieu–$namToiDa (giờ Việt Nam UTC+7).',
      );
      return;
    }
    if (thang < 1 || thang > 12 || ngay < 1 || ngay > 31) {
      setState(() => _loi = 'Ngày hoặc tháng không hợp lệ.');
      return;
    }
    if (!_duongSangAm && ngay > 30) {
      setState(() => _loi = 'Tháng âm chỉ có tối đa 30 ngày.');
      return;
    }

    if (_duongSangAm) {
      final duong = DateTime(nam, thang, ngay);
      if (duong.day != ngay || duong.month != thang) {
        setState(
          () => _loi = 'Ngày $ngay/$thang/$nam không tồn tại trong dương lịch.',
        );
        return;
      }
      final kq = widget.engine.ngay(duong);
      setState(() {
        _ngayKetQua = duong;
        _ketQua =
            '${tenThu(duong)} ${ngayDuongNgan(duong)} là '
            '${kq.nhanAm} năm ${kq.amNam}.';
      });
    } else {
      final duong = widget.engine.amSangDuong(ngay, thang, nam, nhuan: _nhuan);
      if (duong == null) {
        setState(
          () => _loi = _nhuan
              ? 'Năm $nam không có tháng $thang nhuận, hoặc ngày không tồn tại.'
              : 'Ngày $ngay tháng $thang âm năm $nam không tồn tại '
                    '(tháng thiếu chỉ có 29 ngày).',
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
      backgroundColor: g.the,
      title: const Text('Đổi ngày âm ↔ dương'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Dương → Âm')),
                ButtonSegment(value: false, label: Text('Âm → Dương')),
              ],
              selected: {_duongSangAm},
              onSelectionChanged: (s) => setState(() {
                _duongSangAm = s.first;
                _loi = null;
                _ketQua = null;
                _ngayKetQua = null;
              }),
            ),
            const SizedBox(height: 16),
            Row(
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
                onChanged: (v) => setState(() => _nhuan = v ?? false),
              ),
            const SizedBox(height: 4),
            Text(
              'Phạm vi năm $namToiThieu–$namToiDa, giờ Việt Nam (UTC+7).',
              style: theme.textTheme.bodySmall,
            ),
            if (_loi != null) ...[
              const SizedBox(height: 8),
              Text(
                _loi!,
                style: theme.textTheme.bodyMedium?.copyWith(color: g.doSon),
              ),
            ],
            if (_ketQua != null) ...[
              const SizedBox(height: 12),
              Text(_ketQua!, style: theme.textTheme.bodyLarge),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
        FilledButton(onPressed: _doi, child: const Text('Đổi ngày')),
        if (_ngayKetQua != null)
          FilledButton(
            onPressed: () {
              final d = _ngayKetQua!;
              Navigator.pop(context);
              widget.onMoNgay(d);
            },
            child: const Text('Mở ngày này'),
          ),
      ],
    );
  }

  Widget _oNhap(TextEditingController c, String nhan) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: nhan),
    );
  }
}
