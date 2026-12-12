import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/kinhdich/data/lap_xuan_loader.dart';
import 'package:tinhque/kinhdich/kinhdich_controller.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';

import 'ket_qua_page.dart';

/// Màn gieo quẻ — 2 chế độ: Mai Hoa theo giờ hiện tại / 2 số tùy hứng.
class GieoPage extends ConsumerStatefulWidget {
  const GieoPage({super.key});

  static Route<GieoPage> route() =>
      MaterialPageRoute(builder: (_) => const GieoPage());

  @override
  ConsumerState<GieoPage> createState() => _GieoPageState();
}

class _GieoPageState extends ConsumerState<GieoPage> {
  final _so1 = TextEditingController();
  final _so2 = TextEditingController();
  bool _dangGieo = false;

  /// Thông tin âm lịch theo SETTING (mốc năm + Tý khuya) — nạp 1 lần khi
  /// mở màn, hiển thị đúng thứ người dùng sẽ gieo.
  LunarInfo? _lunar;
  int _hourChi = 1;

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
    final now = DateTime.now();
    final s = await (await SettingsRepository.open()).load();
    final map = s.namChiMoc == 'lapXuan' ? await LapXuanLoader.load() : null;
    final lunar = LunarService.toLunar(
      now,
      tyMoNgayMoi: s.tyMoNgayMoi,
      namChiMoc: s.namChiMoc,
      lapXuanMap: map,
    );
    if (!mounted) return;
    setState(() {
      _lunar = lunar;
      _hourChi = LunarService.hourChiIndex(now);
    });
  }

  @override
  void dispose() {
    _henLamMoi?.cancel();
    _so1.dispose();
    _so2.dispose();
    super.dispose();
  }

  /// Điền 2 số NGẪU NHIÊN ĐỘC LẬP — 2 số là 2 "viên" tách riêng trong cách gieo
  /// tùy hứng, nên phải độc lập thật sự (trước đây cả 2 cùng suy ra từ 1 mốc
  /// thời gian nên bị tương quan).
  void _randomSo() {
    final rnd = Random();
    _so1.text = (rnd.nextInt(999) + 1).toString();
    _so2.text = (rnd.nextInt(999) + 1).toString();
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Không gieo được quẻ: $e')));
      }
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
        const SnackBar(content: Text('Nhập 2 số nguyên ≥ 1 (ví dụ 17 và 8)')),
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Không gieo được quẻ: $e')));
      }
    } finally {
      if (mounted) setState(() => _dangGieo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lunar = _lunar;
    final chi = _hourChi;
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
    const tenNam = [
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
    final tenChiHien = tenChi[chi - 1];
    final tenNamHien = lunar == null ? '—' : tenNam[lunar.yearChiIndex - 1];

    return Scaffold(
      appBar: AppBar(title: const Text('Gieo quẻ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Chế độ 1: Mai Hoa theo giờ ──
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mai Hoa — theo giờ hiện tại',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ngày âm ${lunar?.day ?? '—'}/${lunar?.month ?? '—'} • '
                    'năm chi $tenNamHien • giờ chi $tenChiHien',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _dangGieo ? null : _gieoMaiHoa,
                    icon: const Icon(Icons.schedule),
                    label: const Text('Gieo theo giờ hiện tại'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Chế độ 2: 2 số tùy hứng ──
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gieo theo 2 số tùy hứng',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _so1,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Số thứ nhất',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _so2,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Số thứ hai',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _randomSo,
                        icon: const Icon(Icons.casino),
                        label: const Text('Random'),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _dangGieo ? null : _gieoTheoSo,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Gieo theo số'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
