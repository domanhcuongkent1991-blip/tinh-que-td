import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/data/lap_xuan_loader.dart';
import 'package:tinhque/kinhdich/kinhdich_controller.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';

import 'ket_qua_page.dart';

/// Màn gieo quẻ — 2 chế độ: Mai Hoa theo giờ hiện tại / 2 số tùy hứng.
class GieoPage extends ConsumerStatefulWidget {
  const GieoPage({super.key, this.napAmLich});

  /// Điểm chèn nạp âm lịch cho test (null = nạp thật theo cài đặt).
  final Future<({LunarInfo lunar, int hourChi})> Function()? napAmLich;

  static Route<GieoPage> route() =>
      MaterialPageRoute(builder: (_) => const GieoPage());

  @override
  ConsumerState<GieoPage> createState() => _GieoPageState();
}

class _GieoPageState extends ConsumerState<GieoPage> {
  final _so1 = TextEditingController();
  final _so2 = TextEditingController();
  bool _dangGieo = false;

  /// Thông tin âm lịch theo cài đặt (mốc năm + Tý khuya) — nạp 1 lần khi
  /// mở màn, hiển thị đúng thứ người dùng sẽ gieo.
  LunarInfo? _lunar;
  int _hourChi = 1;

  /// Nạp âm lịch lỗi khi chưa có dữ liệu nào: hiện lỗi + thử lại
  /// thay vì "Đang nạp…" vô hạn. Lỗi làm mới khi đã có dữ liệu thì
  /// giữ dữ liệu cũ, không báo lỗi lặp mỗi 30 giây.
  bool _loiNapAmLich = false;

  /// Làm mới âm lịch/giờ chi định kỳ: để màn mở qua 23:00 hoặc qua giờ
  /// chi mới thì hiển thị không cũ hơn giờ gieo thật (mục nhỏ 11).
  Timer? _henLamMoi;

  @override
  void initState() {
    super.initState();
    _napAmLich();
    _henLamMoi = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _napAmLich(),
    );
  }

  Future<void> _napAmLich() async {
    try {
      final ({LunarInfo lunar, int hourChi}) ketQua;
      if (widget.napAmLich != null) {
        ketQua = await widget.napAmLich!();
      } else {
        final now = DateTime.now();
        final s = await (await SettingsRepository.open()).load();
        final map = s.namChiMoc == 'lapXuan'
            ? await LapXuanLoader.load()
            : null;
        ketQua = (
          lunar: LunarService.toLunar(
            now,
            tyMoNgayMoi: s.tyMoNgayMoi,
            namChiMoc: s.namChiMoc,
            lapXuanMap: map,
          ),
          hourChi: LunarService.hourChiIndex(now),
        );
      }
      if (!mounted) return;
      setState(() {
        _lunar = ketQua.lunar;
        _hourChi = ketQua.hourChi;
        _loiNapAmLich = false;
      });
    } catch (_) {
      // Bắt lỗi tại đây: Timer 30 giây không sinh unhandled lặp.
      if (!mounted || _lunar != null || _loiNapAmLich) return;
      setState(() => _loiNapAmLich = true);
    }
  }

  @override
  void dispose() {
    _henLamMoi?.cancel();
    _so1.dispose();
    _so2.dispose();
    super.dispose();
  }

  /// Điền 2 số ngẫu nhiên độc lập — 2 số là 2 "viên" tách riêng trong cách
  /// gieo tùy hứng, nên phải độc lập thật sự (trước đây cả 2 cùng suy ra
  /// từ 1 mốc thời gian nên bị tương quan).
  void _ngauNhienSo() {
    final rnd = Random();
    _so1.text = (rnd.nextInt(999) + 1).toString();
    _so2.text = (rnd.nextInt(999) + 1).toString();
  }

  void _baoChuaGieoDuoc() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chưa gieo được quẻ. Hãy thử lại sau ít phút.'),
      ),
    );
  }

  Future<void> _gieoMaiHoa() async {
    if (_dangGieo) return;
    setState(() => _dangGieo = true);
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final ctrl = container.read(kinhdichControllerProvider.notifier);
      final kq = await ctrl.gieoMaiHoa();
      if (mounted) {
        await Navigator.push(
          context,
          KetQuaPage.route(kq, historyId: ctrl.lastHistoryId),
        );
      }
    } catch (_) {
      _baoChuaGieoDuoc();
    } finally {
      if (mounted) setState(() => _dangGieo = false);
    }
  }

  Future<void> _gieoTheoSo() async {
    if (_dangGieo) return;
    final so1 = int.tryParse(_so1.text.trim());
    final so2 = int.tryParse(_so2.text.trim());
    if (so1 == null || so2 == null || so1 < 1 || so2 < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nhập 2 số nguyên từ 1 trở lên, ví dụ 17 và 8.'),
        ),
      );
      return;
    }
    setState(() => _dangGieo = true);
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final ctrl = container.read(kinhdichControllerProvider.notifier);
      final kq = await ctrl.gieoSo(so1, so2);
      if (mounted) {
        await Navigator.push(
          context,
          KetQuaPage.route(kq, historyId: ctrl.lastHistoryId),
        );
      }
    } catch (_) {
      _baoChuaGieoDuoc();
    } finally {
      if (mounted) setState(() => _dangGieo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final lunar = _lunar;
    const tenChi = [
      'Tý',
      'Sửu',
      'Dần',
      'Mão',
      'Thìn',
      'Tỵ',
      'Ngọ',
      'Mùi',
      'Thân',
      'Dậu',
      'Tuất',
      'Hợi',
    ];
    final tenChiHien = tenChi[_hourChi - 1];
    final tenNamHien = lunar == null ? '—' : tenChi[lunar.yearChiIndex - 1];
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final chuLon = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final phu = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );

    final oSo1 = TextField(
      controller: _so1,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Số thứ nhất'),
    );
    final oSo2 = TextField(
      controller: _so2,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _gieoTheoSo(),
      decoration: const InputDecoration(labelText: 'Số thứ hai'),
    );
    final nutNgauNhien = GiayDoSecondaryButton(
      label: 'Ngẫu nhiên',
      icon: GiayDoIconType.doiNgay,
      onPressed: _dangGieo ? null : _ngauNhienSo,
    );
    final nutGieoSo = GiayDoPrimaryButton(
      label: 'Gieo theo số',
      icon: GiayDoIconType.que,
      loading: _dangGieo,
      onPressed: _dangGieo ? null : _gieoTheoSo,
    );

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Gieo quẻ',
            subtitle: 'Kinh Dịch · Gieo quẻ',
            onBack: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 22),
              children: [
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('Mai Hoa — theo giờ hiện tại'),
                      const SizedBox(height: 10),
                      if (lunar == null && _loiNapAmLich) ...[
                        Text(
                          'Chưa nạp được ngày âm lịch theo cài đặt. '
                          'Hãy thử lại; gieo theo 2 số ở dưới vẫn '
                          'dùng được.',
                          style: phu,
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GiayDoSecondaryButton(
                            label: 'Thử lại',
                            onPressed: () {
                              setState(() => _loiNapAmLich = false);
                              _napAmLich();
                            },
                          ),
                        ),
                      ] else
                        Text(
                          lunar == null
                              ? 'Đang nạp ngày âm lịch…'
                              : 'Ngày ${lunar.day} tháng ${lunar.month} '
                                    'âm lịch · năm chi $tenNamHien · '
                                    'giờ chi $tenChiHien',
                          style: phu,
                        ),
                      const SizedBox(height: 16),
                      GiayDoPrimaryButton(
                        label: 'Gieo theo giờ hiện tại',
                        icon: GiayDoIconType.lich,
                        loading: _dangGieo,
                        onPressed: _dangGieo ? null : _gieoMaiHoa,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('Gieo theo 2 số tùy hứng'),
                      const SizedBox(height: 10),
                      Text(
                        'Nhập hai số nguyên từ 1 trở lên, ví dụ 17 và 8. '
                        'Chưa nghĩ ra số thì bấm Ngẫu nhiên.',
                        style: phu,
                      ),
                      const SizedBox(height: 14),
                      if (chuLon) ...[
                        oSo1,
                        const SizedBox(height: 12),
                        oSo2,
                      ] else
                        Row(
                          children: [
                            Expanded(child: oSo1),
                            const SizedBox(width: 12),
                            Expanded(child: oSo2),
                          ],
                        ),
                      const SizedBox(height: 16),
                      if (chuLon) ...[
                        nutGieoSo,
                        const SizedBox(height: 10),
                        nutNgauNhien,
                      ] else
                        Row(
                          children: [
                            Expanded(child: nutNgauNhien),
                            const SizedBox(width: 12),
                            Expanded(child: nutGieoSo),
                          ],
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
}
