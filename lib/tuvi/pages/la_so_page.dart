import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/luu_anh/luu_anh_thu_vien.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/core/nav/root_appbar_actions.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_section.dart';
import 'package:tinhque/tuvi/data/tuvi_dien_giai_loader.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ngu_hanh_sao.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/luan_nhanh_card.dart';
import 'package:tinhque/tuvi/pages/luan_sau_noi.dart';

/// Màn hình Tử Vi: form nhập → lá số 4×4, bấm ô cung xem chi tiết.
class LaSoPage extends ConsumerStatefulWidget {
  const LaSoPage({super.key, this.initialInput});

  /// Điền sẵn form từ bản ghi lịch sử và lập lá ngay (không lưu thêm lịch sử).
  final TuViInput? initialInput;

  @override
  ConsumerState<LaSoPage> createState() => _LaSoPageState();
}

class _LaSoPageState extends ConsumerState<LaSoPage> {
  final _hoTen = TextEditingController();
  final _ngay = TextEditingController();
  final _thang = TextEditingController();
  final _nam = TextEditingController();
  final _gio = TextEditingController();
  final _phut = TextEditingController();
  final _namXem = TextEditingController();

  bool _amLich = false;
  bool _thangNhuan = false;
  GioiTinh? _gioiTinh;
  TuViChart? _chart;

  /// Cung đang chọn cho thẻ Luận nhanh (chiCung, mặc định Mệnh).
  /// Bấm ô cung trên bàn cập nhật thẻ, không đổi vị trí nút.
  int _chiCungChon = 0;

  /// Mở/đóng cấp thẻ Luận nhanh/Luận sâu (MT-08): mặc định đóng,
  /// mở độc lập từng thẻ, nhớ trong State trang (rời trang vào
  /// lại về đóng, không lưu SharedPreferences chuyến đầu). Đóng
  /// chỉ hiện tiêu đề + nhãn nguồn/badge + nút mở, không lộ nội
  /// dung luận tự sinh.
  bool _moLuanNhanh = false;
  bool _moLuanSau = false;
  String? _loi;
  final _bienAnh = GlobalKey();
  final _zoomCtrl = TransformationController();
  double _zoom = 1;

  /// Đang chụp ảnh lá số — chặn bấm đúp (mục nhỏ 18).
  bool _dangChup = false;

  /// Chữ ký lượt lập đã lưu gần nhất — lập lại y hệt không tạo bản ghi
  /// trùng (mục nhỏ 19); bấm "Nhập lá số khác" thì xóa chữ ký.
  String? _chuKyDaLuu;

  /// Id bản ghi lịch sử của lá đang xem (để lưu luận giải AI đúng
  /// bản ghi). Null khi chưa lưu/tìm thấy; [_luuFuture] là lượt
  /// lưu đang chạy để không tạo bản ghi trùng khi hỏi AI ngay.
  int? _historyId;
  Future<int?>? _luuFuture;
  String? _chuKyHistoryId;

  @override
  void initState() {
    super.initState();
    _namXem.text = '${DateTime.now().year}';
    final input = widget.initialInput;
    if (input != null) {
      _hoTen.text = input.hoTen;
      _ngay.text = '${input.ngay}';
      _thang.text = '${input.thang}';
      _nam.text = '${input.nam}';
      _gio.text = '${input.gio}';
      _phut.text = '${input.phut}';
      _amLich = input.laAmLich;
      _thangNhuan = input.thangNhuan;
      _gioiTinh = input.gioiTinh;
      _namXem.text = '${input.namXem}';
      try {
        _chart = TuViEngine.lap(input);
      } catch (_) {
        // Lỗi hiện khi người dùng bấm "Lập lá số" lại.
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_hoTen, _ngay, _thang, _nam, _gio, _phut, _namXem]) {
      c.dispose();
    }
    _zoomCtrl.dispose();
    super.dispose();
  }

  /// Điền ngày giờ hiện tại vào thông tin sinh + năm xem. Form đã
  /// có dữ liệu sinh thì hỏi xác nhận trước khi ghi đè (soát 2010:
  /// nhãn cũ "Ngay bây giờ" ở thẻ Năm xem làm người dùng tưởng chỉ
  /// đổi năm xem, mất thông tin sinh đã nhập).
  Future<void> _xacNhanDienNgayBayGio() async {
    final coDuLieu = [
      _ngay,
      _thang,
      _nam,
      _gio,
      _phut,
    ].any((c) => c.text.trim().isNotEmpty);
    if (!coDuLieu) {
      _dienNgayBayGio();
      return;
    }
    final dongY = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Điền ngày giờ hiện tại?'),
        content: const Text(
          'Ngày, giờ sinh đang nhập sẽ bị thay bằng ngày giờ hiện '
          'tại (dương lịch), năm xem cũng đổi theo năm nay. Họ tên '
          'và giới tính giữ nguyên.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Giữ nguyên'),
          ),
          GiayDoPrimaryButton(
            label: 'Điền ngày giờ hiện tại',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (dongY == true && mounted) _dienNgayBayGio();
  }

  void _dienNgayBayGio() {
    final now = DateTime.now();
    _amLich = false;
    _thangNhuan = false; // không sót cờ nhuận (mục nhỏ 20)
    _namXem.text = '${now.year}';
    _ngay.text = '${now.day}';
    _thang.text = '${now.month}';
    _nam.text = '${now.year}';
    _gio.text = now.hour.toString().padLeft(2, '0');
    _phut.text = now.minute.toString().padLeft(2, '0');
    setState(() => _loi = null);
  }

  void _lap() {
    final ngay = int.tryParse(_ngay.text.trim());
    final thang = int.tryParse(_thang.text.trim());
    final nam = int.tryParse(_nam.text.trim());
    final gio = int.tryParse(_gio.text.trim());
    final phut = int.tryParse(_phut.text.trim());
    final namXem = int.tryParse(_namXem.text.trim());
    if (ngay == null ||
        thang == null ||
        nam == null ||
        gio == null ||
        phut == null) {
      setState(() => _loi = 'Ngày, tháng, năm, giờ, phút phải là số.');
      return;
    }
    if (namXem == null) {
      // Không lặng lẽ thay bằng năm hiện tại (S9).
      setState(
        () => _loi = 'Năm xem phải là số (ví dụ ${DateTime.now().year}).',
      );
      return;
    }
    if (_gioiTinh == null) {
      setState(
        () => _loi = 'Hãy chọn giới tính — lá số nam và nữ lập khác nhau.',
      );
      return;
    }
    try {
      final input = TuViInput(
        hoTen: _hoTen.text.trim(),
        nam: nam,
        thang: thang,
        ngay: ngay,
        gio: gio,
        phut: phut,
        gioiTinh: _gioiTinh!,
        laAmLich: _amLich,
        thangNhuan: _thangNhuan,
        namXem: namXem,
      );
      final chart = TuViEngine.lap(input);
      setState(() {
        _loi = null;
        _chart = chart;
        _chiCungChon = 0;
        // Lá mới luôn về đóng cả hai thẻ (N7 phản biện
        // 16/12/2026): không dựa vào đường "Lá số khác" xóa
        // lá trước, để đường vào mới (lịch sử tại chỗ, deep
        // link) không lộ luận của lá mới ngay khi lập.
        _moLuanNhanh = false;
        _moLuanSau = false;
      });
      _luuLichSu(input, chart);
    } catch (e) {
      // TuViInput/TuViEngine ném ArgumentError với câu tiếng Việt
      // cho người dùng (vd ngày không tồn tại); lỗi khác không lộ
      // chi tiết kỹ thuật.
      setState(
        () => _loi = e is ArgumentError
            ? '${e.message}.'
            : 'Chưa lập được lá số. Hãy kiểm tra lại ngày, tháng, '
                  'năm, giờ và phút rồi thử lại.',
      );
    }
  }

  /// Lưu lượt lập vào lịch sử (loại 'tuvi') — không chặn UI khi lưu chậm.
  /// Lỗi ghi DB báo cho người dùng; lập lại y hệt lượt vừa lưu thì bỏ qua
  /// (mục nhỏ 19). Container/messenger chụp trước await để rời màn ngay
  /// không dùng ref/context sau dispose.
  void _luuLichSu(TuViInput input, TuViChart chart) {
    final chuKy = jsonEncode(input.toJson());
    if (chuKy == _chuKyDaLuu) return;
    _chuKyDaLuu = chuKy;
    _historyId = null;
    _chuKyHistoryId = chuKy;
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    _luuFuture = () async {
      try {
        final repo = await container.read(historyRepositoryProvider.future);
        final id = await repo.add(
          phanLoai: 'tuvi',
          ngayGio: DateTime.now(),
          inputJson: input.toJson(),
          ketQuaJson: _ketQuaGoc(input, chart),
        );
        if (_chuKyHistoryId == chuKy) _historyId = id;
        container.invalidate(historyListFamily('tuvi'));
        container.invalidate(historyTrangFamily('tuvi'));
        return id;
      } catch (e) {
        // Cho phép thử lưu lại ở lần lập sau.
        if (_chuKyDaLuu == chuKy) _chuKyDaLuu = null;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Chưa lưu được lịch sử Tử Vi. Lá số vẫn xem được.'),
          ),
        );
        return null;
      }
    }();
    unawaited(_luuFuture);
  }

  Map<String, dynamic> _ketQuaGoc(TuViInput input, TuViChart chart) => {
    'hoTen': input.hoTen,
    'namXem': input.namXem,
    'tenCuc': chart.tenCuc,
    'napAmBanMenh': chart.napAmBanMenh,
    'chuMenh': chart.chuMenh,
    'chuThan': chart.chuThan,
  };

  /// Id bản ghi lịch sử của [chart]: dùng id đã lưu khi lập, hoặc
  /// tìm bản ghi trùng chữ ký input (mở lại từ lịch sử). Chỉ tạo
  /// bản ghi mới khi [taoNeuChuaCo] (lưu bài luận AI) và chưa có.
  Future<int?> _layBanGhiId(
    TuViChart chart, {
    required bool taoNeuChuaCo,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final chuKy = jsonEncode(chart.input.toJson());
    if (_chuKyHistoryId == chuKy && _historyId != null) return _historyId;
    if (_chuKyHistoryId == chuKy && _luuFuture != null) {
      final id = await _luuFuture;
      if (id != null) return id;
    }
    final repo = await container.read(historyRepositoryProvider.future);
    final tatCa = await repo.getAll(phanLoai: 'tuvi');
    for (final e in tatCa) {
      if (jsonEncode(e.inputJson) == chuKy) {
        _chuKyHistoryId = chuKy;
        _historyId = e.id;
        return e.id;
      }
    }
    if (!taoNeuChuaCo) return null;
    final id = await repo.add(
      phanLoai: 'tuvi',
      ngayGio: DateTime.now(),
      inputJson: chart.input.toJson(),
      ketQuaJson: _ketQuaGoc(chart.input, chart),
    );
    _chuKyHistoryId = chuKy;
    _historyId = id;
    _chuKyDaLuu = chuKy;
    container.invalidate(historyListFamily('tuvi'));
    container.invalidate(historyTrangFamily('tuvi'));
    return id;
  }

  /// Mở tấm luận giải AI cho lá đang xem (bố cục 12 cung giữ nguyên).
  void _moLuanGiaiAI(TuViChart chart) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TuViAiSheet(
        chart: chart,
        layBanGhiId: ({required taoNeuChuaCo}) =>
            _layBanGhiId(chart, taoNeuChuaCo: taoNeuChuaCo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chart = _chart;
    return chart == null ? _form(context) : _laSo(context, chart);
  }

  // ── Form ──────────────────────────────────────────────────────────

  Widget _form(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    Widget chipChon(String nhan, bool chon, VoidCallback onChon) {
      return ChoiceChip(
        label: Text(nhan),
        labelStyle: const TextStyle(
          fontFamily: AppTheme.bodyFont,
          fontSize: 15,
          height: 22 / 15,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        selected: chon,
        onSelected: (_) => onChon(),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Tử Vi',
              subtitle: 'Lập lá số 12 cung',
              onBack: Navigator.canPop(context)
                  ? () => Navigator.maybePop(context)
                  : null,
              actions: rootAppBarActions(context),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(le, 4, le, 24),
                children: [
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionTitle('Thông tin sinh'),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _hoTen,
                          decoration: const InputDecoration(
                            labelText: 'Họ tên (tùy chọn)',
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            chipChon('Dương lịch', !_amLich, () {
                              setState(() {
                                _amLich = false;
                                _thangNhuan = false;
                              });
                            }),
                            chipChon('Âm lịch', _amLich, () {
                              setState(() => _amLich = true);
                            }),
                          ],
                        ),
                        if (_amLich)
                          CheckboxListTile(
                            value: _thangNhuan,
                            onChanged: (v) =>
                                setState(() => _thangNhuan = v ?? false),
                            title: const Text('Tháng nhuận'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _ngay,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Ngày',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _thang,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Tháng',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _nam,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Năm',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _gio,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Giờ (0–23)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _phut,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Phút',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Giới tính', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            chipChon('Nam', _gioiTinh == GioiTinh.nam, () {
                              setState(
                                () => _gioiTinh = _gioiTinh == GioiTinh.nam
                                    ? null
                                    : GioiTinh.nam,
                              );
                            }),
                            chipChon('Nữ', _gioiTinh == GioiTinh.nu, () {
                              setState(
                                () => _gioiTinh = _gioiTinh == GioiTinh.nu
                                    ? null
                                    : GioiTinh.nu,
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GiayDoSecondaryButton(
                          label: 'Điền ngày giờ hiện tại',
                          icon: GiayDoIconType.lich,
                          onPressed: () => unawaited(_xacNhanDienNgayBayGio()),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Điền ngày, giờ sinh và năm xem bằng thời '
                          'điểm hiện tại (dương lịch). Đã nhập thông '
                          'tin sinh thì app hỏi trước khi ghi đè.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            height: 22 / 15,
                            color: g.chuPhuDam,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionTitle('Năm xem'),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _namXem,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Năm xem',
                          ),
                        ),
                        const SizedBox(height: 14),
                        const PrivacyNote(
                          'Họ tên và ngày giờ sinh chỉ lưu trong máy để '
                          'mở lại lá số trong lịch sử.',
                        ),
                      ],
                    ),
                  ),
                  if (_loi != null) ...[
                    const SizedBox(height: 16),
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
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _loi!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 15,
                                  height: 22 / 15,
                                  color: g.doSonDam,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  GiayDoPrimaryButton(
                    label: 'Lập lá số',
                    icon: GiayDoIconType.sao,
                    onPressed: _lap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Lá số ─────────────────────────────────────────────────────────
  // Thiết kế theo mẫu 4 đã duyệt 09/12/2026 (skill uxui_pro_max,
  // docs/nghien-cuu/mau-la-so/mau-la-so-4.png + phan-tich-la-mau.md):
  // nền vàng nhạt mọi ô, âm dương chìm ô giữa, MỘT cỡ chữ cố định
  // từng tầng cho mọi ô (không co theo số sao), màu sao theo ngũ
  // hành (ngu_hanh_sao.dart), tứ hóa hiện như sao riêng in đậm, cột
  // phải căn trái tại x cố định chừa rãnh giữa, Thân ghi trong tên
  // cung, chân ô chi năm tiểu hạn | Tràng Sinh | Tháng (chi chân ô
  // trái là chi năm tiểu hạn đi vào cung, đổi theo web 12/12/2026 —
  // docs/nghien-cuu/chi-chan-o-tu-vi.md), Tuần/Triệt nhãn đen nhỏ,
  // ô giữa nhãn đen/giá trị xanh.
  // Cỡ chữ quy đổi từ mẫu 1080px: điện thoại 360dp chia 3.
  // Tháng tiểu vận theo Tân Biên cách 1, khớp lá mẫu
  // (docs/nghien-cuu/tieu-van.md); tháng nhuận như tháng trước.
  // Chạm ô xem chi tiết; chạm giữ / nút ảnh chụp PNG lá số;
  // nút +/−/đặt lại và chụm hai ngón để phóng to/thu nhỏ.

  static const _giay = Color(0xFFFEF8DC);
  static const _oGiuaNen = Color(0xFFFFFBE8);
  static const _vien = Color(0xFF785A28);
  static const _muc = Color(0xFF111827);
  static const _do = Color(0xFFC81E1E);
  static const _luu = Color(0xFF9CA3AF);
  static const _xanhGiaTri = Color(0xFF1D4ED8);

  /// Màu theo ngũ hành như lá mẫu (mẫu 4).
  static const _mauHanh = {
    NguHanh.moc: Color(0xFF15803D),
    NguHanh.hoa: _do,
    NguHanh.tho: Color(0xFFC26900),
    NguHanh.kim: Color(0xFF6B7280),
    NguHanh.thuy: _muc,
  };

  Color _mauSao(String ten) =>
      _mauHanh[nguHanhSao[ten]] ?? _muc; // chưa rõ hành: mực đen

  Widget _laSo(BuildContext context, TuViChart chart) {
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    Widget nutCongCu(
      IconData icon,
      String nhan,
      String tooltip,
      VoidCallback onPressed,
    ) {
      return Tooltip(
        message: tooltip,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 20),
          label: Text(nhan),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Tiêu đề gọn (chuyến 2013): tiêu đề + thông tin rút
            // gọn trong ngân sách 96dp kể cả phóng chữ 130% để thẻ
            // Luận nhanh nằm trọn màn đầu 360×640dp.
            Padding(
              padding: EdgeInsets.fromLTRB(le, 8, le, 6),
              child: Row(
                children: [
                  if (Navigator.canPop(context))
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Quay lại',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          chart.input.hoTen.isEmpty
                              ? 'Lá số Tử Vi'
                              : 'Lá số — ${chart.input.hoTen}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Năm xem ${chart.namXem} · ${chart.tuoi} tuổi · '
                          'chạm ô cung để xem chi tiết',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 18 / 13,
                            color: context.giayDo.chuPhuDam,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              // Dựng toàn bộ (không lười như ListView) để bàn lá số
              // dưới thẻ luôn có mặt cho tra cứu/chụp ảnh.
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(le, 2, le, 0),
                      child: LuanNhanhCard(
                        chart: chart,
                        chiCungChon: _chiCungChon,
                        onChonCung: (chiCung) =>
                            setState(() => _chiCungChon = chiCung),
                        onHoiAI: () => _moLuanGiaiAI(chart),
                        onChiTietCung: () {
                          final c = chart.cung.firstWhere(
                            (x) => x.chiCung == _chiCungChon,
                          );
                          unawaited(_hienChiTietCung(context, chart, c.chi));
                        },
                        mo: _moLuanNhanh,
                        onDoiMo: (mo) => setState(() => _moLuanNhanh = mo),
                      ),
                    ),
                    // Luận sâu mức A (3 lớp) dưới Luận nhanh: bài
                    // offline thật từ engine + thuật toán tháng,
                    // nút AI diễn đạt lại dàn ý qua điểm nối
                    // luan_sau_noi.dart (đồng ý endpoint, ước tính
                    // chi phí, hủy/thử lại, hỏng rơi offline).
                    Padding(
                      // Lề ngoài 8dp ở khổ 360 (le − 6) để bề ngang
                      // trong thẻ Luận sâu 328dp, khớp ngân sách
                      // màn thiết kế mục 3.
                      padding: EdgeInsets.fromLTRB(le - 6, 12, le - 6, 0),
                      child: LuanSauNoiSection(
                        chart: chart,
                        mo: _moLuanSau,
                        onDoiMo: (mo) => setState(() => _moLuanSau = mo),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(le, 12, le, 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            nutCongCu(
                              Icons.zoom_out,
                              'Thu nhỏ',
                              'Thu nhỏ lá số',
                              () => _datZoom(_zoom / 1.25),
                            ),
                            nutCongCu(
                              Icons.zoom_in,
                              'Phóng to',
                              'Phóng to lá số',
                              () => _datZoom(_zoom * 1.25),
                            ),
                            nutCongCu(
                              Icons.fit_screen,
                              'Đặt lại',
                              'Đặt lại kích thước lá số',
                              () => _datZoom(1),
                            ),
                            nutCongCu(
                              Icons.photo_camera_outlined,
                              'Chụp ảnh',
                              'Chụp ảnh lá số',
                              () => unawaited(_chupAnhLaSo()),
                            ),
                            nutCongCu(
                              Icons.auto_awesome_outlined,
                              'Hỏi AI luận giải',
                              'Hỏi AI luận giải lá số này',
                              () => _moLuanGiaiAI(chart),
                            ),
                            nutCongCu(
                              Icons.edit,
                              'Lá số khác',
                              'Nhập lá số khác',
                              () {
                                setState(() {
                                  _chart = null;
                                  _chiCungChon = 0;
                                  _moLuanNhanh = false;
                                  _moLuanSau = false;
                                  _chuKyDaLuu = null;
                                  _historyId = null;
                                  _chuKyHistoryId = null;
                                  _luuFuture = null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Bàn lá số dưới thẻ Luận nhanh, giữ bề ngang toàn
                        // màn như mẫu đã duyệt: cỡ chữ từng tầng trong ô
                        // tính theo bề ngang này.
                        final w = constraints.maxWidth;
                        return SizedBox(
                          height: w * 1.55,
                          child: InteractiveViewer(
                            transformationController: _zoomCtrl,
                            minScale: 0.8,
                            maxScale: 4,
                            constrained: false,
                            // Đồng bộ mức zoom khi chụm tay để nút +/− không nhảy mức
                            // (mục nhỏ 17).
                            onInteractionUpdate: (_) {
                              _zoom = _zoomCtrl.value.getMaxScaleOnAxis().clamp(
                                0.8,
                                4.0,
                              );
                            },
                            child: RepaintBoundary(
                              key: _bienAnh,
                              child: Container(
                                width: w,
                                height: w * 1.55,
                                color: _giay,
                                child: _bang(context, chart, w),
                              ),
                            ),
                          ),
                        );
                      },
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

  void _datZoom(double z) {
    final cu = _zoomCtrl.value.getMaxScaleOnAxis();
    _zoom = z.clamp(0.8, 4.0);
    if (_zoom == 1) {
      _zoomCtrl.value = Matrix4.identity();
    } else if (cu > 0) {
      // Giữ vị trí đang xem: co giãn quanh gốc, tịnh tiến nhân cùng tỉ lệ
      // thay vì reset về góc trên-trái (mục nhỏ 17).
      final k = _zoom / cu;
      final t = _zoomCtrl.value.getTranslation();
      _zoomCtrl.value = Matrix4.identity()
        ..translateByDouble(t.x * k, t.y * k, 0, 1)
        ..scaleByDouble(_zoom, _zoom, 1, 1);
    } else {
      _zoomCtrl.value = Matrix4.identity()..scaleByDouble(_zoom, _zoom, 1, 1);
    }
    setState(() {});
  }

  /// Chụp lá số thành PNG, lưu vào thư viện ảnh của máy
  /// (Pictures/TinhQue qua MediaStore, MT-06) và hiện ảnh xem trước
  /// phóng to/thu nhỏ được. Native lỗi/thiếu quyền thì lưu dự phòng
  /// thư mục tài liệu app và báo rõ chưa vào thư viện.
  Future<void> _chupAnhLaSo() async {
    if (_dangChup) return;
    _dangChup = true;
    try {
      await _chupAnhLaSoTrong();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chưa chụp được ảnh lá số. Vui lòng thử lại.'),
          ),
        );
      }
    } finally {
      _dangChup = false;
    }
  }

  Future<void> _chupAnhLaSoTrong() async {
    final ctx = _bienAnh.currentContext;
    if (ctx == null) return;
    final boundary = ctx.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null || !mounted) return;
    final bytes = byteData.buffer.asUint8List();
    final ketQuaLuu = await const LuuAnhThuVien().luuAnhPng(
      bytes,
      'la-so-${DateTime.now().millisecondsSinceEpoch}.png',
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ảnh lá số'),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
          ),
          child: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: Image.memory(bytes),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ketQuaLuu.thongBao,
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: ctx.giayDo.chuPhuDam,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _bang(BuildContext context, TuViChart chart, double w) {
    // Lưới chuẩn: hàng trên Tỵ Ngọ Mùi Thân; ô giữa gộp 2×2 thông tin lá.
    Widget hang(List<int> chis) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final chi in chis)
            Expanded(child: _oCung(context, chart, chi, w)),
        ],
      ),
    );
    return Column(
      children: [
        hang(const [5, 6, 7, 8]),
        Expanded(
          flex: 2,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: _oCung(context, chart, 4, w)),
                    Expanded(child: _oCung(context, chart, 3, w)),
                  ],
                ),
              ),
              Expanded(flex: 2, child: _oGiua(context, chart, w)),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: _oCung(context, chart, 9, w)),
                    Expanded(child: _oCung(context, chart, 10, w)),
                  ],
                ),
              ),
            ],
          ),
        ),
        hang(const [2, 1, 0, 11]),
      ],
    );
  }

  static const _tenTrangSinh = {
    'Tràng Sinh',
    'Mộc Dục',
    'Quan Đới',
    'Lâm Quan',
    'Đế Vượng',
    'Suy',
    'Bệnh',
    'Tử',
    'Mộ',
    'Tuyệt',
    'Thai',
    'Dưỡng',
  };

  String _dongSao(TuViSao s) =>
      '${s.ten}${s.doSong == null ? '' : ' (${chuDoSong(s.doSong!)})'}';

  /// Chữ một tầng cố định; chỉ co ngang khi tên quá dài so với nửa ô
  /// (font app không hẹp như font mẫu), không co theo số sao trong ô.
  Widget _chuSao(
    String chu,
    Color mau,
    double coChu, {
    bool dam = false,
    Alignment can = Alignment.centerLeft,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: can,
      child: Transform.scale(
        scaleX: 0.85,
        alignment: can,
        child: Text(
          chu,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: coChu,
            height: 1.15,
            color: mau,
            fontWeight: dam ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _oCung(BuildContext context, TuViChart chart, int chi, double w) {
    final c = chart.cung[chi];
    final chinh = c.sao.where((s) => s.loai == LoaiSao.chinhTinh).toList();
    final khac = c.sao
        .where(
          (s) => s.loai != LoaiSao.chinhTinh && !_tenTrangSinh.contains(s.ten),
        )
        .toList();
    final trangSinh = c.sao
        .where((s) => _tenTrangSinh.contains(s.ten))
        .firstOrNull;
    // Tỉ lệ quy đổi từ mẫu 4 (canvas 1080px) về bề ngang màn hình:
    // chính tinh 29, tên cung 22, sao phụ/lưu 21 (hàng 24),
    // đầu/chân ô 19-20, nhãn Tuần/Triệt 18.
    final t = w / 1080;
    final coDauChan = 19.5 * t;
    final coCung = 22 * t;
    final coChinh = 29 * t;
    final coPhu = 21 * t;
    // Mục sao phụ: tứ hóa hiện như sao riêng in đậm kèm độ sáng tứ hóa
    // theo bảng 48 ô quan sát trên web, vd "Hóa Lộc (Đ)" (fallback độ
    // sáng sao gốc chỉ còn cho JSON cũ thiếu trường — xem
    // docs/nghien-cuu/bang-do-sang-tu-hoa.md),
    // lưu hóa "L.Hóa..." xám, sao lưu xám nhạt chữ thường không nghiêng.
    final mucSao = <(String, Color, bool)>[
      for (final s in c.sao)
        for (final h in s.tuHoa)
          (
            '${tenTuHoa[h.index]}'
                '${(s.doSongTuHoa[h] ?? s.doSong) == null ? '' : ' (${chuDoSong((s.doSongTuHoa[h] ?? s.doSong)!)})'}',
            _mauSao(tenTuHoa[h.index]),
            true,
          ),
      for (final s in khac)
        (_dongSao(s), _mauSao(s.ten), saoPhuInDam.contains(s.ten)),
      for (final s in c.sao)
        if (chart.tuHoaLuu[s.ten] != null)
          ('L.${tenTuHoa[chart.tuHoaLuu[s.ten]!.index]}', _luu, false),
      for (final ten in c.saoLuu) ('L.$ten', _luu, false),
    ];
    final nua = (mucSao.length + 1) ~/ 2;
    final cotTrai = mucSao.sublist(0, nua);
    final cotPhai = mucSao.sublist(nua);
    final soHang = cotTrai.length > cotPhai.length
        ? cotTrai.length
        : cotPhai.length;
    final tenCungHien =
        tenCung[c.chiCung].toUpperCase() + (c.laThan ? ' <THÂN>' : '');
    final nhanDoc = [
      'Cung ${tenCung[c.chiCung]}',
      if (c.laThan) 'cung Thân',
      '${tenCan[c.can]} ${tenChi[c.chi]}',
      if (chinh.isNotEmpty)
        'sao chính ${chinh.map((sao) => sao.ten).join(', ')}',
      if (c.tuanTrung) 'Tuần',
      if (c.trietLo) 'Triệt',
      'Chạm để xem chi tiết cung',
    ].join(', ');
    return Semantics(
      button: true,
      label: nhanDoc,
      onTap: () {
        setState(() => _chiCungChon = c.chiCung);
        unawaited(_hienChiTietCung(context, chart, chi));
      },
      onLongPress: () => unawaited(_chupAnhLaSo()),
      child: InkWell(
        onTap: () {
          setState(() => _chiCungChon = c.chiCung);
          unawaited(_hienChiTietCung(context, chart, chi));
        },
        onLongPress: () => unawaited(_chupAnhLaSo()),
        child: ExcludeSemantics(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: _vien, width: 0.7),
              color: _giay, // mọi ô cùng nền như lá mẫu
            ),
            padding: EdgeInsets.symmetric(horizontal: 6 * t, vertical: 4 * t),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Đầu ô một hàng: can.chi trái, tên cung giữa, tuổi phải.
                SizedBox(
                  height: 26 * t,
                  child: Row(
                    children: [
                      Expanded(
                        child: _chuSao(
                          '${vietTatCan(tenCan[c.can])}.${tenChi[c.chi]}',
                          _do,
                          coDauChan,
                          dam: true,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _chuSao(
                          tenCungHien,
                          _muc,
                          coCung,
                          dam: true,
                          can: Alignment.center,
                        ),
                      ),
                      Expanded(
                        child: _chuSao(
                          c.tuoiBatDauDaiVan == null
                              ? ''
                              : '${c.tuoiBatDauDaiVan}',
                          _muc,
                          coDauChan,
                          can: Alignment.centerRight,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final s in chinh)
                  SizedBox(
                    height: 34 * t,
                    child: _chuSao(
                      _dongSao(s),
                      _mauSao(s.ten),
                      coChinh,
                      dam: true,
                      can: Alignment.center,
                    ),
                  ),
                for (var i = 0; i < soHang; i++)
                  SizedBox(
                    height: 24 * t,
                    child: Row(
                      children: [
                        Expanded(
                          child: i < cotTrai.length
                              ? _chuSao(
                                  cotTrai[i].$1,
                                  cotTrai[i].$2,
                                  coPhu,
                                  dam: cotTrai[i].$3,
                                )
                              : const SizedBox.shrink(),
                        ),
                        SizedBox(width: 6 * t),
                        // Cột phải căn trái tại x cố định (nửa ô + rãnh),
                        // không căn phải như bản trước.
                        Expanded(
                          child: i < cotPhai.length
                              ? _chuSao(
                                  cotPhai[i].$1,
                                  cotPhai[i].$2,
                                  coPhu,
                                  dam: cotPhai[i].$3,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                // Tuần/Triệt nhãn đen nhỏ giữa ô, ngay trên chân ô.
                if (c.tuanTrung || c.trietLo)
                  SizedBox(
                    height: 22 * t,
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (c.tuanTrung) _nhan('Tuần', t),
                          if (c.trietLo) _nhan('Triệt', t),
                        ],
                      ),
                    ),
                  ),
                // Chân ô: chi năm tiểu hạn trái | vòng Tràng Sinh giữa
                // đậm | Tháng phải. Chi trái KHÔNG phải chi cung: cung
                // ghi đúng chi của năm xem là cung tiểu hạn của năm đó.
                SizedBox(
                  height: 24 * t,
                  child: Row(
                    children: [
                      Expanded(
                        child: _chuSao(
                          tenChi[_chiChanO(chart, c)],
                          _muc,
                          coDauChan,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _chuSao(
                          trangSinh?.ten ?? '',
                          _muc,
                          coDauChan,
                          dam: true,
                          can: Alignment.center,
                        ),
                      ),
                      Expanded(
                        child: _chuSao(
                          c.thangTieuVan == null
                              ? ''
                              : 'Tháng ${c.thangTieuVan}',
                          _muc,
                          coDauChan,
                          can: Alignment.centerRight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Chi chân ô trái: chi năm tiểu hạn vào cung. Bản ghi lịch sử cũ
  /// chưa có [TuViCung.chiTieuHan] thì tính lại từ chi năm sinh (trụ
  /// năm) + giới tính theo cùng công thức của engine, để lá cũ mở lại
  /// vẫn hiện đúng nghĩa mới thay vì chi cung.
  int _chiChanO(TuViChart chart, TuViCung c) {
    if (c.chiTieuHan != null) return c.chiTieuHan!;
    final chiNam = chart.truNam.chi;
    final cungKhoi = const [10, 7, 4, 1][chiNam % 4];
    final chieu = chart.input.gioiTinh == GioiTinh.nam ? 1 : -1;
    return (chiNam + chieu * (c.chi - cungKhoi)) % 12;
  }

  Widget _nhan(String chu, double t) => Container(
    padding: EdgeInsets.symmetric(horizontal: 8 * t, vertical: 1 * t),
    margin: EdgeInsets.symmetric(horizontal: 2 * t),
    decoration: BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.circular(4 * t),
    ),
    child: Text(
      chu,
      style: TextStyle(
        fontSize: 18 * t,
        height: 1.15,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
  );

  /// Ô giữa gộp 2×2: âm dương chìm sau chữ, nhãn đen đậm căn trái,
  /// giá trị xanh dương ở cột riêng như lá mẫu.
  Widget _oGiua(BuildContext context, TuViChart chart, double w) {
    final i = chart.input;
    final t = w / 1080;
    final amDuong = chart.duongNam ? 'Dương' : 'Âm';
    final gioi = i.gioiTinh == GioiTinh.nam ? 'Nam' : 'Nữ';
    final thuanLy = chart.duongNam == (i.gioiTinh == GioiTinh.nam);
    final canChiXem =
        '${tenCan[(chart.namXem + 6) % 10]} ${tenChi[(chart.namXem - 4) % 12]}';
    final nhan = TextStyle(
      fontSize: 27 * t,
      color: _muc,
      fontWeight: FontWeight.bold,
      height: 1.45,
    );
    final giaTri = TextStyle(
      fontSize: 27 * t,
      color: _xanhGiaTri,
      height: 1.45,
    );
    final ketLuan = TextStyle(
      fontSize: 28 * t,
      color: _xanhGiaTri,
      fontWeight: FontWeight.bold,
      height: 1.45,
    );
    Widget hang(String n, String v, [String v2 = '']) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 190 * t,
          child: Text(n, style: nhan),
        ),
        Expanded(child: Text(v, style: giaTri)),
        if (v2.isNotEmpty)
          SizedBox(
            width: 190 * t,
            child: Text(v2, style: giaTri),
          ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _vien, width: 0.7),
        color: _oGiuaNen,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: SizedBox(
                width: w * 0.42,
                height: w * 0.42,
                child: const CustomPaint(painter: _AmDuongChim()),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(18 * t),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 500 * t,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Lá số Tử Vi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 36 * t,
                          fontWeight: FontWeight.bold,
                          color: _xanhGiaTri,
                        ),
                      ),
                      SizedBox(height: 14 * t),
                      if (i.hoTen.isNotEmpty) hang('Họ tên:', i.hoTen),
                      hang(
                        'Năm:',
                        '${chart.namAm}',
                        '${tenCan[chart.truNam.can]} ${tenChi[chart.truNam.chi]}',
                      ),
                      hang(
                        'Tháng:',
                        '${chart.thangAm}${chart.thangNhuanAm ? ' nhuận' : ''}',
                        '${tenCan[chart.truThang.can]} ${tenChi[chart.truThang.chi]}',
                      ),
                      hang(
                        'Ngày:',
                        '${chart.ngayAm}',
                        '${tenCan[chart.truNgay.can]} ${tenChi[chart.truNgay.chi]}',
                      ),
                      hang(
                        'Giờ:',
                        '${i.gio.toString().padLeft(2, '0')} giờ '
                            '${i.phut.toString().padLeft(2, '0')}',
                        '${tenCan[chart.truGio.can]} ${tenChi[chart.truGio.chi]}',
                      ),
                      hang('Năm xem:', '${chart.namXem}', canChiXem),
                      hang('', '${chart.tuoi} tuổi'),
                      SizedBox(height: 18 * t),
                      hang('Âm Dương:', '$amDuong $gioi'),
                      hang('Mệnh:', chart.napAmBanMenh),
                      hang('Cục:', chart.tenCuc),
                      hang('Chủ Mệnh:', chart.chuMenh),
                      hang('Chủ Thân:', chart.chuThan),
                      SizedBox(height: 18 * t),
                      Text(
                        'Âm Dương ${thuanLy ? 'thuận' : 'nghịch'} lý',
                        textAlign: TextAlign.center,
                        style: ketLuan,
                      ),
                      if (_quanHeCucMenh(chart) != null)
                        Text(
                          _quanHeCucMenh(chart)!,
                          textAlign: TextAlign.center,
                          style: ketLuan,
                        ),
                      Text(
                        'Thân cư ${tenCung[chart.cung[chart.cungThan].chiCung]}',
                        textAlign: TextAlign.center,
                        style: ketLuan,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Quan hệ ngũ hành Cục – Mệnh (nạp âm), vd "Cục sinh Mệnh".
  String? _quanHeCucMenh(TuViChart chart) {
    const hanh = ['Mộc', 'Hỏa', 'Thổ', 'Kim', 'Thủy'];
    final cuc = hanh.where(chart.tenCuc.startsWith).firstOrNull;
    final menh = hanh.where(chart.napAmBanMenh.endsWith).firstOrNull;
    if (cuc == null || menh == null) return null;
    final d = (hanh.indexOf(menh) - hanh.indexOf(cuc)) % 5;
    return switch (d) {
      0 => 'Cục Mệnh bình hòa',
      1 => 'Cục sinh Mệnh',
      2 => 'Cục khắc Mệnh',
      3 => 'Mệnh khắc Cục',
      _ => 'Mệnh sinh Cục',
    };
  }

  // ── Chi tiết cung ─────────────────────────────────────────────────

  Future<void> _hienChiTietCung(
    BuildContext context,
    TuViChart chart,
    int chi,
  ) async {
    final c = chart.cung[chi];
    // Nền diễn giải nạp một lần rồi cache (asset ~0.7MB).
    TuViDienGiaiLoader? loader;
    var loiDienGiai = false;
    try {
      loader = await TuViDienGiaiLoader.tai();
    } catch (_) {
      loiDienGiai = true;
    }
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: this.context,
      isScrollControlled: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final g = ctx.giayDo;
        final chuPhu15 = theme.textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          height: 22 / 15,
          color: g.chuPhuDam,
        );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.92,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'Cung ${tenCung[c.chiCung]} — '
                          '${tenCan[c.can]} ${tenChi[c.chi]}'
                          '${c.laThan ? ' (cung Thân)' : ''}',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Đóng chi tiết cung',
                      onPressed: () => Navigator.maybePop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PaperCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (c.tuoiBatDauDaiVan != null)
                        Text(
                          'Đại vận bắt đầu ${c.tuoiBatDauDaiVan} tuổi.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      const SizedBox(height: 6),
                      Text(
                        'Chi ở chân ô: ${tenChi[_chiChanO(chart, c)]} — '
                        'năm ${tenChi[_chiChanO(chart, c)]} tiểu hạn đi '
                        'vào cung này; cung ghi đúng chi của năm xem là '
                        'cung tiểu hạn của năm đó.',
                        style: chuPhu15,
                      ),
                      if (c.saoLuu.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Sao lưu năm xem: '
                          '${c.saoLuu.map((t) => 'Lưu $t').join(', ')}. '
                          'Trên lá số, sao lưu ghi tắt bằng chữ “L.” '
                          'trước tên sao.',
                          style: chuPhu15,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Giải nghĩa sao trong cung'),
                const SizedBox(height: 10),
                if (loiDienGiai)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Chưa nạp được dữ liệu giải nghĩa. Lá số vẫn xem '
                      'được, chỉ thiếu phần nghĩa sao.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: g.doSonDam,
                      ),
                    ),
                  ),
                if (c.tuanTrung) _oTuanTrietChiTiet(loader, c, 'Tuần'),
                if (c.trietLo) _oTuanTrietChiTiet(loader, c, 'Triệt'),
                for (final sao in c.sao) _oSaoChiTiet(loader, c, sao),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Tuần/Triệt trong chi tiết cung: mở ra xem diễn giải tự biên soạn
  /// (loader tra theo tên 'Tuần'/'Triệt' như sao phụ).
  Widget _oTuanTrietChiTiet(
    TuViDienGiaiLoader? loader,
    TuViCung c,
    String ten,
  ) {
    final nghia = loader?.giaiCho(ten, c.chi, tenCung[c.chiCung]);
    return _oMucChiTiet(
      ten,
      nghia ??
          (loader == null
              ? 'Chưa nạp được dữ liệu giải nghĩa.'
              : 'Chưa có giải nghĩa cho mục này.'),
    );
  }

  /// Một sao trong chi tiết cung: mở ra xem nghĩa diễn giải offline.
  Widget _oSaoChiTiet(TuViDienGiaiLoader? loader, TuViCung c, TuViSao s) {
    final nghia = loader?.giaiCho(s.ten, c.chi, tenCung[c.chiCung]);
    final cachAn = nghia == null ? loader?.cachAnSao(s.ten) : null;
    return _oMucChiTiet(
      s.ten + (s.doSong == null ? '' : ' — ${tenDoSong(s.doSong!)}'),
      nghia ??
          (cachAn == null
              ? 'Chưa có giải nghĩa cho sao này.'
              : 'Chưa có giải nghĩa cho sao này. Cách an sao: $cachAn'),
      subtitle: s.tuHoa.isEmpty
          ? null
          : s.tuHoa
                .map(
                  (t) =>
                      '${tenTuHoa[t.index]}'
                      // Dữ liệu cũ thiếu doSongTuHoa: fallback doSong như ô lá số (mục nhỏ 8).
                      '${(s.doSongTuHoa[t] ?? s.doSong) == null ? '' : ' (${chuDoSong((s.doSongTuHoa[t] ?? s.doSong)!)})'}',
                )
                .join(', '),
    );
  }

  Widget _oMucChiTiet(String tieuDe, String noiDung, {String? subtitle}) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 14),
          title: Text(tieuDe, style: theme.textTheme.titleSmall),
          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: context.giayDo.chuPhuDam,
                  ),
                ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(noiDung, style: theme.textTheme.bodyMedium),
            ),
          ],
        );
      },
    );
  }
}

/// Hình âm dương chìm mờ ở ô giữa lá số (theo mẫu đã duyệt).
class _AmDuongChim extends CustomPainter {
  const _AmDuongChim();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final tam = Offset(r, size.height / 2);
    final trang = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final nau = Paint()
      ..color = const Color(0xFF3C280A).withValues(alpha: 0.10);
    final vien = Paint()
      ..color = const Color(0xFF785A28).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(tam, r, trang);
    // Nửa phải màu nâu chìm.
    canvas.drawArc(
      Rect.fromCircle(center: tam, radius: r),
      -3.141592653589793 / 2,
      3.141592653589793,
      true,
      nau,
    );
    // Hai nửa vòng nhỏ trên/dưới tạo đường cong chữ S.
    canvas.drawCircle(Offset(r, tam.dy - r / 2), r / 2, trang);
    canvas.drawCircle(Offset(r, tam.dy + r / 2), r / 2, nau);
    // Hai chấm mắt.
    canvas.drawCircle(
      Offset(r, tam.dy - r / 2),
      r / 8,
      Paint()..color = const Color(0xFF3C280A).withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      Offset(r, tam.dy + r / 2),
      r / 8,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawCircle(tam, r, vien);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
