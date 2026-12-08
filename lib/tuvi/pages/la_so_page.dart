import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/tuvi/data/tuvi_dien_giai_loader.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Ký hiệu rút gọn lưu hóa năm xem: L = Hóa Lộc, Q = Hóa Quyền, K = Hóa Khoa,
/// Kỵ = Hóa Kỵ.
const Map<TuHoa, String> _chuLuu = {
  TuHoa.loc: 'L',
  TuHoa.quyen: 'Q',
  TuHoa.khoa: 'K',
  TuHoa.ky: 'Kỵ',
};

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
  String? _loi;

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
    for (final c in [
      _hoTen,
      _ngay,
      _thang,
      _nam,
      _gio,
      _phut,
      _namXem,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _dienNgayBayGio() {
    final now = DateTime.now();
    _amLich = false;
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
    if (ngay == null || thang == null || nam == null || gio == null || phut == null) {
      setState(() => _loi = 'Ngày, tháng, năm, giờ, phút phải là số.');
      return;
    }
    if (_gioiTinh == null) {
      setState(() => _loi = 'Hãy chọn giới tính — lá số nam và nữ lập khác nhau.');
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
      });
      _luuLichSu(input, chart);
    } catch (e) {
      setState(() => _loi = 'Không lập được lá số: $e');
    }
  }

  /// Lưu lượt lập vào lịch sử (loại 'tuvi') — không chặn UI khi lưu chậm.
  void _luuLichSu(TuViInput input, TuViChart chart) {
    unawaited(() async {
      final repo = await ref.read(historyRepositoryProvider.future);
      await repo.add(
        phanLoai: 'tuvi',
        ngayGio: DateTime.now(),
        inputJson: input.toJson(),
        ketQuaJson: {
          'hoTen': input.hoTen,
          'namXem': input.namXem,
          'tenCuc': chart.tenCuc,
          'napAmBanMenh': chart.napAmBanMenh,
          'chuMenh': chart.chuMenh,
          'chuThan': chart.chuThan,
        },
      );
      ref.invalidate(historyListFamily('tuvi'));
    }());
  }

  @override
  Widget build(BuildContext context) {
    final chart = _chart;
    return chart == null ? _form(context) : _laSo(context, chart);
  }

  // ── Form ──────────────────────────────────────────────────────────

  Widget _form(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tử Vi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _hoTen,
            decoration: const InputDecoration(labelText: 'Họ tên (tùy chọn)'),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Dương lịch')),
              ButtonSegment(value: true, label: Text('Âm lịch')),
            ],
            selected: {_amLich},
            onSelectionChanged: (s) => setState(() => _amLich = s.first),
          ),
          if (_amLich)
            CheckboxListTile(
              value: _thangNhuan,
              onChanged: (v) => setState(() => _thangNhuan = v ?? false),
              title: const Text('Tháng nhuận'),
              contentPadding: EdgeInsets.zero,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ngay,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Ngày'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _thang,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tháng'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _nam,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Năm'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _gio,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giờ (0–23)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phut,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Phút'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<GioiTinh>(
            segments: const [
              ButtonSegment(value: GioiTinh.nam, label: Text('Nam')),
              ButtonSegment(value: GioiTinh.nu, label: Text('Nữ')),
            ],
            selected: _gioiTinh == null ? {} : {_gioiTinh!},
            emptySelectionAllowed: true,
            onSelectionChanged: (s) =>
                setState(() => _gioiTinh = s.isEmpty ? null : s.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _namXem,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Năm xem'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _dienNgayBayGio,
                icon: const Icon(Icons.schedule),
                label: const Text('Ngay bây giờ'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loi != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_loi!, style: TextStyle(color: cs.error)),
            ),
          FilledButton.icon(
            onPressed: _lap,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Lập lá số'),
          ),
        ],
      ),
    );
  }

  // ── Lá số ─────────────────────────────────────────────────────────

  Widget _laSo(BuildContext context, TuViChart chart) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          chart.input.hoTen.isEmpty ? 'Lá số Tử Vi' : 'Lá số — ${chart.input.hoTen}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Nhập lá số khác',
            onPressed: () => setState(() => _chart = null),
          ),
        ],
      ),
      body: SafeArea(
        // Cuộn + thu phóng hai chiều.
        child: InteractiveViewer(
          maxScale: 4,
          child: FittedBox(
            child: SizedBox(
              width: 720,
              height: 720,
              child: _bang(context, chart),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bang(BuildContext context, TuViChart chart) {
    // Lưới theo lá số chuẩn: hàng trên Tỵ Ngọ Mùi Thân, ô giữa 2×2 là
    // thông tin lá (cell âm).
    const rows = [
      [5, 6, 7, 8],
      [4, -1, -2, 9],
      [3, -3, -4, 10],
      [2, 1, 0, 11],
    ];
    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              children: [
                for (final cell in row)
                  Expanded(
                    child: cell >= 0
                        ? _oCung(context, chart, cell)
                        : _oGiua(context, chart, cell),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _oCung(BuildContext context, TuViChart chart, int chi) {
    final c = chart.cung[chi];
    final cs = Theme.of(context).colorScheme;
    final chinh = c.sao.where((s) => s.loai == LoaiSao.chinhTinh);
    final khac = c.sao.where((s) => s.loai != LoaiSao.chinhTinh);
    final dv = c.tuoiBatDauDaiVan;
    final luu = chart.tuHoaLuu;
    return InkWell(
      onTap: () => unawaited(_hienChiTietCung(context, chart, chi)),
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(4),
          color: c.laThan ? cs.secondaryContainer : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${vietTatCan(tenCan[c.can])}.${tenChi[c.chi]}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
                const Spacer(),
                if (c.tuanTrung) _nhan(cs.surfaceContainerHighest, 'Tuần'),
                if (c.trietLo) _nhan(cs.surfaceContainerHighest, 'Triệt'),
                if (c.laThan) _nhan(cs.primaryContainer, 'Thân'),
              ],
            ),
            Text(
              tenCung[c.chiCung] + (dv == null ? '' : ' · $dv tuổi'),
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: Text(
                [
                  for (final s in chinh)
                    '${s.ten}${s.doSong == null ? '' : ' (${chuDoSong(s.doSong!)})'}'
                    '${s.tuHoa.isEmpty ? '' : ' ${s.tuHoa.map((t) => tenTuHoa[t.index]).join()}'}'
                    '${luu[s.ten] == null ? '' : ' [${_chuLuu[luu[s.ten]!]}]'}',
                  for (final s in khac)
                    '${s.ten}${luu[s.ten] == null ? '' : ' [${_chuLuu[luu[s.ten]!]}]'}',
                ].join('\n'),
                maxLines: 16,
                softWrap: false,
                overflow: TextOverflow.fade,
                style: const TextStyle(fontSize: 9, height: 1.15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nhan(Color nen, String chu) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        margin: const EdgeInsets.only(left: 2),
        decoration: BoxDecoration(
          color: nen,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(chu, style: const TextStyle(fontSize: 8)),
      );

  /// cell = -1…-4: 4 ô giữa hiển thị thông tin lá.
  Widget _oGiua(BuildContext context, TuViChart chart, int cell) {
    final cs = Theme.of(context).colorScheme;
    final i = chart.input;
    final amDuong = chart.duongNam ? 'Dương' : 'Âm';
    final gioi = i.gioiTinh == GioiTinh.nam ? 'Nam' : 'Nữ';
    final thongTin = Border.all(color: cs.outlineVariant);
    switch (cell) {
      case -1:
        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: thongTin,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                i.hoTen.isEmpty ? 'Lá số' : i.hoTen,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Text('Dương ${i.ngay}/${i.thang}/${i.nam}',
                  style: const TextStyle(fontSize: 9)),
              Text(
                'Âm ${chart.ngayAm}/${chart.thangAm}'
                '${chart.thangNhuanAm ? ' nhuận' : ''} — '
                '${tenCan[chart.truNgay.can]} ${tenChi[chart.truNgay.chi]} '
                '${tenCan[chart.truGio.can]} ${tenChi[chart.truGio.chi]}',
                style: const TextStyle(fontSize: 9),
              ),
              Text(
                '${tenCan[chart.truNam.can]} ${tenChi[chart.truNam.chi]} · '
                '${tenCan[chart.truThang.can]} ${tenChi[chart.truThang.chi]}',
                style: const TextStyle(fontSize: 9),
              ),
            ],
          ),
        );
      case -2:
        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: thongTin,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Năm xem ${chart.namXem} — ${chart.tuoi} tuổi',
                  style: const TextStyle(fontSize: 10)),
              Text('$amDuong $gioi', style: const TextStyle(fontSize: 10)),
              if (chart.daiVanHienTai != null)
                Text(
                  'Đại vận hiện tại: ${tenChi[chart.daiVanHienTai!.chi]} '
                  '(${chart.daiVanHienTai!.tuoiBatDau}–${chart.daiVanHienTai!.tuoiKetThuc})',
                  style: const TextStyle(fontSize: 9),
                ),
            ],
          ),
        );
      case -3:
        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: thongTin,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mệnh: ${tenChi[chart.cungMenh]} — ${chart.napAmBanMenh}',
                style: const TextStyle(fontSize: 10),
              ),
              Text('${chart.tenCuc} (cục ${chart.cuc})',
                  style: const TextStyle(fontSize: 10)),
              Text('Chủ Mệnh: ${chart.chuMenh} · Chủ Thân: ${chart.chuThan}',
                  style: const TextStyle(fontSize: 9)),
            ],
          ),
        );
      default: // -4
        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: thongTin,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(4),
          child: Center(
            child: Text(
              'Tử Vi Đẩu Số',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: cs.primary,
              ),
            ),
          ),
        );
    }
  }

  // ── Chi tiết cung ─────────────────────────────────────────────────

  Future<void> _hienChiTietCung(
      BuildContext context, TuViChart chart, int chi) async {
    final c = chart.cung[chi];
    // Nền diễn giải tải một lần cho cả sheet (asset ~0.7MB, đọc nhanh).
    final loader = await TuViDienGiaiLoader.tai();
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: this.context,
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${tenCung[c.chiCung]} — ${tenCan[c.can]} ${tenChi[c.chi]}'
              '${c.laThan ? ' (cung Thân)' : ''}',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (c.tuanTrung) const Text('Cung này có Tuần.'),
            if (c.trietLo) const Text('Cung này có Triệt.'),
            if (c.tuoiBatDauDaiVan != null)
              Text('Đại vận bắt đầu ${c.tuoiBatDauDaiVan} tuổi.'),
            const Divider(height: 16),
            for (final s in c.sao)
              _oSaoChiTiet(loader, c, s),
          ],
        ),
      ),
    );
  }

  /// Một sao trong chi tiết cung: mở ra xem nghĩa diễn giải offline (đợt 1).
  Widget _oSaoChiTiet(TuViDienGiaiLoader? loader, TuViCung c, TuViSao s) {
    final nghia = loader?.giaiCho(s.ten, c.chi, tenCung[c.chiCung]);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      title: Text(
        s.ten + (s.doSong == null ? '' : ' — ${tenDoSong(s.doSong!)}'),
      ),
      subtitle: s.tuHoa.isEmpty
          ? null
          : Text(s.tuHoa.map((t) => tenTuHoa[t.index]).join(', ')),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            nghia ?? 'Chưa có diễn giải cho sao này (đợt 1).',
          ),
        ),
      ],
    );
  }
}
