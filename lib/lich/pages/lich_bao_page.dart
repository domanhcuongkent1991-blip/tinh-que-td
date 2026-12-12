/// Màn Nhắc việc & giỗ (đợt 2+3 module Lịch): danh sách sự kiện +
/// đếm ngược, thêm/sửa/xóa, công tắc rằm/mùng một/tiết khí (tắt sẵn),
/// xin quyền thông báo, hướng dẫn chống báo trễ trên ColorOS,
/// xuất/nhập JSON sao lưu. Mọi thay đổi đều ghi store rồi đồng bộ
/// mốc báo + ảnh chụp widget xuống native; tạo nhắc đầu tiên thì
/// xin quyền thông báo.
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../data/lich_bao_store.dart';
import '../logic/dinh_dang_lich.dart';
import '../logic/lich_bao_channel.dart';
import '../logic/lich_bao_logic.dart';
import '../model/lich_bao_model.dart';

class LichBaoPage extends StatefulWidget {
  const LichBaoPage({super.key, this.store, this.channel, this.bayGio});

  /// Điểm tiêm cho test; null = store/kênh thật, giờ thật.
  final LichBaoStore? store;
  final LichBaoChannel? channel;
  final DateTime? bayGio;

  @override
  State<LichBaoPage> createState() => _LichBaoPageState();
}

class _LichBaoPageState extends State<LichBaoPage> {
  late final LichBaoStore _store = widget.store ?? LichBaoStore();
  late final LichBaoChannel _channel = widget.channel ?? const LichBaoChannel();

  DuLieuBao? _duLieu;

  DateTime get _bayGio => widget.bayGio ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    unawaited(_tai());
  }

  Future<void> _tai() async {
    DuLieuBao duLieu;
    try {
      duLieu = await _store.doc();
    } catch (_) {
      duLieu = const DuLieuBao();
    }
    if (mounted) setState(() => _duLieu = duLieu);
  }

  /// Ghi dữ liệu mới + đồng bộ native. Nếu đây là nhắc đầu tiên
  /// (trước chưa có nhắc nào bật) thì xin quyền thông báo và chờ kết
  /// quả thật. Trả cảnh báo tiếng Việt nếu quyền bị từ chối hoặc đặt
  /// lịch báo xuống máy thất bại (nơi gọi hiện thay tin thành công),
  /// null nếu mọi thứ ổn. [baoBuChoSuKienId]/[baoBuTuDong]: nguồn
  /// nhắc vừa tạo/bật ở lần lưu này, để báo bù nếu giờ nhắc kỳ gần
  /// nhất đã qua mà sự kiện chưa qua.
  Future<String?> _luu(
    DuLieuBao moi, {
    Set<String> baoBuChoSuKienId = const {},
    bool baoBuTuDong = false,
  }) async {
    final truoc = _duLieu;
    setState(() => _duLieu = moi);
    await _store.ghi(moi);
    String? canhBao;
    if (truoc != null && !truoc.coNhacDangBat && moi.coNhacDangBat) {
      final duocCap = await _channel.xinQuyenThongBao();
      if (!duocCap) {
        canhBao =
            'Chưa được cấp quyền thông báo nên nhắc sẽ không hiện. '
            'Hãy bật trong Cài đặt → Ứng dụng → Tinh Quẻ → Thông báo.';
      }
    }
    final dongBoOk = await dongBoLichBaoVaWidget(
      store: _store,
      channel: _channel,
      bayGio: _bayGio,
      baoBuChoSuKienId: baoBuChoSuKienId,
      baoBuTuDong: baoBuTuDong,
    );
    if (!dongBoOk) {
      canhBao ??=
          'Đã lưu nhưng chưa đặt được lịch báo trên máy. '
          'Hãy mở lại app hoặc kiểm tra quyền thông báo.';
    }
    return canhBao;
  }

  void _baoTin(String tin) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tin)));
  }

  // ----------------------------------------------------------------
  // Thêm / sửa / xóa sự kiện
  // ----------------------------------------------------------------

  Future<void> _moForm({SuKienLich? sua, SuKienLich? mau}) async {
    final duLieu = _duLieu;
    if (duLieu == null) return;
    final ketQua = await showDialog<_KetQuaForm>(
      context: context,
      builder: (_) =>
          _FormSuKien(banDau: sua ?? mau, laSua: sua != null, bayGio: _bayGio),
    );
    if (ketQua == null || !mounted) return;
    if (ketQua.xoa && sua != null) {
      final canhBao = await _luu(
        DuLieuBao(
          suKien: [
            for (final sk in duLieu.suKien)
              if (sk.id != sua.id) sk,
          ],
          cauHinh: duLieu.cauHinh,
        ),
      );
      _baoTin(canhBao ?? 'Đã xóa "${sua.ten}"');
      return;
    }
    final sk = ketQua.suKien;
    if (sk == null) return;
    final ds = [...duLieu.suKien];
    final viTri = ds.indexWhere((e) => e.id == sk.id);
    if (viTri >= 0) {
      ds[viTri] = sk;
    } else if (ds.length >= gioiHanSoSuKien) {
      _baoTin(
        'Đã đạt tối đa $gioiHanSoSuKien sự kiện, '
        'hãy xóa bớt trước khi thêm.',
      );
      return;
    } else {
      ds.add(sk);
    }
    final canhBao = await _luu(
      DuLieuBao(suKien: ds, cauHinh: duLieu.cauHinh),
      baoBuChoSuKienId: sk.bat ? {sk.id} : const {},
    );
    _baoTin(
      canhBao ?? (viTri >= 0 ? 'Đã lưu "${sk.ten}"' : 'Đã thêm "${sk.ten}"'),
    );
  }

  Future<void> _batTatSuKien(SuKienLich sk, bool bat) async {
    final duLieu = _duLieu;
    if (duLieu == null) return;
    final canhBao = await _luu(
      DuLieuBao(
        suKien: [
          for (final e in duLieu.suKien)
            if (e.id == sk.id) e.copyWith(bat: bat) else e,
        ],
        cauHinh: duLieu.cauHinh,
      ),
      baoBuChoSuKienId: bat ? {sk.id} : const {},
    );
    if (canhBao != null) _baoTin(canhBao);
  }

  Future<void> _doiCauHinh(CauHinhBao cauHinh) async {
    final duLieu = _duLieu;
    if (duLieu == null) return;
    final cu = duLieu.cauHinh;
    final vuaBat =
        (cauHinh.baoRam && !cu.baoRam) ||
        (cauHinh.baoMungMot && !cu.baoMungMot) ||
        (cauHinh.baoTietKhi && !cu.baoTietKhi);
    final canhBao = await _luu(
      DuLieuBao(suKien: duLieu.suKien, cauHinh: cauHinh),
      baoBuTuDong: vuaBat,
    );
    if (canhBao != null) _baoTin(canhBao);
  }

  // ----------------------------------------------------------------
  // Quyền + cài đặt hệ thống
  // ----------------------------------------------------------------

  Future<void> _xinQuyen() async {
    final ok = await _channel.xinQuyenThongBao();
    _baoTin(
      ok
          ? 'Đã cấp quyền thông báo'
          : 'Chưa được cấp quyền thông báo. Hãy bật trong '
                'Cài đặt → Ứng dụng → Tinh Quẻ → Thông báo.',
    );
  }

  Future<void> _moCaiDat(Future<bool> Function() mo, String ten) async {
    final ok = await mo();
    if (!ok) {
      _baoTin(
        'Chưa mở được $ten tự động. Hãy vào Cài đặt → Ứng dụng → '
        'Tinh Quẻ để chỉnh tay.',
      );
    }
  }

  // ----------------------------------------------------------------
  // Xuất / nhập JSON
  // ----------------------------------------------------------------

  Future<void> _xuatJson() async {
    final duLieu = _duLieu;
    if (duLieu == null) return;
    final chuoi = _store.xuatJson(duLieu);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xuất JSON sao lưu'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(chuoi, style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
          FilledButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: chuoi));
              if (context.mounted) Navigator.of(context).pop();
              _baoTin('Đã sao chép JSON sao lưu');
            },
            child: const Text('Sao chép'),
          ),
        ],
      ),
    );
  }

  Future<void> _nhapJson() async {
    final duLieu = _duLieu;
    if (duLieu == null) return;
    final moi = await showDialog<DuLieuBao>(
      context: context,
      builder: (_) => _DialogNhapJson(store: _store),
    );
    if (moi == null || !mounted) return;
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thay thế dữ liệu nhắc?'),
        content: Text(
          'Nhập sẽ thay toàn bộ ${duLieu.suKien.length} sự kiện hiện '
          'tại bằng ${moi.suKien.length} sự kiện trong JSON sao lưu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Thay thế'),
          ),
        ],
      ),
    );
    if (xacNhan != true || !mounted) return;
    final canhBao = await _luu(
      moi,
      baoBuChoSuKienId: {
        for (final sk in moi.suKien)
          if (sk.bat) sk.id,
      },
      baoBuTuDong: moi.cauHinh.coNhacTuDong,
    );
    _baoTin(canhBao ?? 'Đã nhập ${moi.suKien.length} sự kiện từ JSON');
  }

  // ----------------------------------------------------------------
  // Giao diện
  // ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final duLieu = _duLieu;
    return Scaffold(
      appBar: AppBar(title: const Text('Nhắc việc & giỗ')),
      body: duLieu == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _tieuMuc(context, 'Sự kiện của bạn'),
                if (duLieu.suKien.isEmpty)
                  _theRong(context)
                else
                  for (final sk in _sapXep(duLieu.suKien))
                    _theSuKien(context, sk),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => unawaited(_moForm()),
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm sự kiện'),
                ),
                const SizedBox(height: 16),
                _tieuMuc(context, 'Thêm nhanh từ mẫu'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mau in mauSuKienSan())
                      ActionChip(
                        label: Text(mau.ten),
                        onPressed: () => unawaited(_moForm(mau: mau)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _tieuMuc(context, 'Nhắc tự động'),
                _theNhacTuDong(context, duLieu.cauHinh),
                const SizedBox(height: 16),
                _tieuMuc(context, 'Để báo không bị trễ'),
                _theHuongDan(context),
                const SizedBox(height: 16),
                _tieuMuc(context, 'Sao lưu'),
                _theSaoLuu(context),
              ],
            ),
    );
  }

  Widget _tieuMuc(BuildContext context, String chu) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(chu, style: Theme.of(context).textTheme.titleMedium),
  );

  /// Đang bật + sắp tới trước, đã qua/tắt xếp sau.
  List<SuKienLich> _sapXep(List<SuKienLich> ds) {
    final keTiep = {
      for (final sk in ds) sk.id: suKienKeTiep(sk, bayGio: _bayGio),
    };
    int nhom(SuKienLich sk) => !sk.bat ? 2 : (keTiep[sk.id] == null ? 1 : 0);
    return [...ds]..sort((a, b) {
      final theoNhom = nhom(a).compareTo(nhom(b));
      if (theoNhom != 0) return theoNhom;
      final ngayA = keTiep[a.id]?.ngay;
      final ngayB = keTiep[b.id]?.ngay;
      if (ngayA != null && ngayB != null) {
        final theoNgay = ngayA.compareTo(ngayB);
        if (theoNgay != 0) return theoNgay;
      }
      return a.ten.compareTo(b.ten);
    });
  }

  Widget _theRong(BuildContext context) {
    final g = context.giayDo;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'Chưa có sự kiện nào. Thêm ngày giỗ, sinh nhật, kỷ niệm… '
          'để app nhắc trước (giỗ mặc định nhắc trước 1 ngày lúc '
          '7:00 sáng).',
          style: TextStyle(color: g.chuPhu),
        ),
      ),
    );
  }

  Widget _theSuKien(BuildContext context, SuKienLich sk) {
    final g = context.giayDo;
    final keTiep = suKienKeTiep(sk, bayGio: _bayGio);
    final (demNguoc, mauDem) = switch ((sk.bat, keTiep)) {
      (false, _) => ('Đang tắt nhắc', g.chuPhu),
      (true, null) => ('Đã qua', g.chuPhu),
      (true, (:final soNgayConLai, :final ngay)) => (
        switch (soNgayConLai) {
          0 => 'Hôm nay · ${ngayDuongNgan(ngay)}',
          1 => 'Ngày mai · ${ngayDuongNgan(ngay)}',
          _ => 'Còn $soNgayConLai ngày · ${ngayDuongNgan(ngay)}',
        },
        soNgayConLai <= 1 ? g.doSon : g.xanhTot,
      ),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.boGocThe),
        onTap: () => unawaited(_moForm(sua: sk)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sk.ten,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sk.moTa,
                      style: TextStyle(fontSize: 13, color: g.chuPhu),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      demNguoc,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: mauDem,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: sk.bat,
                onChanged: (bat) => unawaited(_batTatSuKien(sk, bat)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _theNhacTuDong(BuildContext context, CauHinhBao cauHinh) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Báo ngày rằm'),
            subtitle: const Text('Sáng 7:00 ngày 15 âm lịch (tháng thường)'),
            value: cauHinh.baoRam,
            onChanged: (bat) =>
                unawaited(_doiCauHinh(cauHinh.copyWith(baoRam: bat))),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Báo mùng một'),
            subtitle: const Text('Sáng 7:00 mùng 1 âm lịch (tháng thường)'),
            value: cauHinh.baoMungMot,
            onChanged: (bat) =>
                unawaited(_doiCauHinh(cauHinh.copyWith(baoMungMot: bat))),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Báo giao tiết khí'),
            subtitle: const Text(
              'Sáng 7:00 ngày giao tiết (24 tiết trong năm)',
            ),
            value: cauHinh.baoTietKhi,
            onChanged: (bat) =>
                unawaited(_doiCauHinh(cauHinh.copyWith(baoTietKhi: bat))),
          ),
        ],
      ),
    );
  }

  Widget _theHuongDan(BuildContext context) {
    final g = context.giayDo;
    Widget buoc(String chu) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(chu, style: const TextStyle(height: 1.35)),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Một số máy (realme/OPPO dùng ColorOS và hãng khác) tự '
              'tắt ứng dụng chạy nền, làm thông báo đến trễ hoặc '
              'không đến. Làm 3 bước sau một lần:',
              style: TextStyle(color: g.chuPhu, height: 1.35),
            ),
            const SizedBox(height: 8),
            buoc(
              '1. Bật tự khởi động: Cài đặt → Ứng dụng → Tinh Quẻ → '
              'Tự khởi động → bật.',
            ),
            buoc(
              '2. Pin không hạn chế: Cài đặt → Pin → Tinh Quẻ → chọn '
              '“Không hạn chế” (cho phép chạy nền).',
            ),
            buoc(
              '3. Khóa ứng dụng: mở màn hình ứng dụng gần đây, khóa '
              'Tinh Quẻ để máy không tự dọn khỏi bộ nhớ.',
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => unawaited(_xinQuyen()),
                  icon: const Icon(Icons.notifications_outlined),
                  label: const Text('Xin quyền thông báo'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      unawaited(_moCaiDat(_channel.moCaiDatPin, 'cài đặt pin')),
                  child: const Text('Mở cài đặt pin'),
                ),
                OutlinedButton(
                  onPressed: () => unawaited(
                    _moCaiDat(_channel.moCaiDatThongBao, 'cài đặt thông báo'),
                  ),
                  child: const Text('Mở cài đặt thông báo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _theSaoLuu(BuildContext context) {
    final g = context.giayDo;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xuất toàn bộ sự kiện + cấu hình thành JSON để lưu nơi '
              'khác, nhập lại khi đổi máy.',
              style: TextStyle(color: g.chuPhu, height: 1.35),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => unawaited(_xuatJson()),
                  icon: const Icon(Icons.upload_outlined),
                  label: const Text('Xuất JSON'),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_nhapJson()),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Nhập JSON'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kết quả form: lưu sự kiện, hoặc xóa sự kiện đang sửa.
class _KetQuaForm {
  const _KetQuaForm.luu(this.suKien) : xoa = false;
  const _KetQuaForm.xoa() : suKien = null, xoa = true;

  final SuKienLich? suKien;
  final bool xoa;
}

/// Form thêm/sửa sự kiện. [banDau] là sự kiện đang sửa hoặc mẫu điền
/// trước; [laSua] phân biệt hai trường hợp (mẫu thì cấp mã mới).
class _FormSuKien extends StatefulWidget {
  const _FormSuKien({
    required this.banDau,
    required this.laSua,
    required this.bayGio,
  });

  final SuKienLich? banDau;
  final bool laSua;
  final DateTime bayGio;

  @override
  State<_FormSuKien> createState() => _FormSuKienState();
}

class _FormSuKienState extends State<_FormSuKien> {
  late final TextEditingController _ten;
  late final TextEditingController _ngay;
  late final TextEditingController _thang;
  late final TextEditingController _nam;
  late LoaiSuKienLich _loai;
  late TimeOfDay _gioBao;
  late int _nhacTruoc;
  late bool _bat;
  String? _loi;

  static const _mucNhacTruoc = [0, 1, 2, 3, 5, 7, 14, 30];

  /// Mức nhắc hiện trong dropdown: tập chuẩn cộng giá trị hiện tại
  /// nếu nó nằm ngoài tập (vd nhập JSON nhắc trước 4 ngày) — giữ
  /// nguyên giá trị cũ thay vì tự đổi về 1 khi mở form sửa.
  List<int> get _mucNhacTruocHienThi => _mucNhacTruoc.contains(_nhacTruoc)
      ? _mucNhacTruoc
      : ([..._mucNhacTruoc, _nhacTruoc]..sort());

  @override
  void initState() {
    super.initState();
    final bd = widget.banDau;
    _ten = TextEditingController(text: bd?.ten ?? '');
    _loai = bd?.loai ?? LoaiSuKienLich.gioAm;
    _ngay = TextEditingController(text: '${bd?.ngay ?? 15}');
    _thang = TextEditingController(text: '${bd?.thang ?? 8}');
    _nam = TextEditingController(text: '${bd?.nam ?? widget.bayGio.year}');
    _gioBao = TimeOfDay(hour: bd?.gioBao ?? 7, minute: bd?.phutBao ?? 0);
    _nhacTruoc = bd?.nhacTruocNgay ?? (_loai == LoaiSuKienLich.gioAm ? 1 : 0);
    _bat = bd?.bat ?? true;
  }

  @override
  void dispose() {
    _ten.dispose();
    _ngay.dispose();
    _thang.dispose();
    _nam.dispose();
    super.dispose();
  }

  void _luu() {
    final ngay = int.tryParse(_ngay.text.trim());
    final thang = int.tryParse(_thang.text.trim());
    final nam = int.tryParse(_nam.text.trim());
    if (ngay == null ||
        (_loai.canThang && thang == null) ||
        (_loai.canNam && nam == null)) {
      setState(() => _loi = 'Ngày/tháng/năm phải là số.');
      return;
    }
    final sk = SuKienLich(
      id: widget.laSua
          ? widget.banDau!.id
          : 'sk-${DateTime.now().microsecondsSinceEpoch}',
      ten: _ten.text.trim(),
      loai: _loai,
      ngay: ngay,
      thang: thang ?? 1,
      nam: _loai.canNam ? nam : null,
      gioBao: _gioBao.hour,
      phutBao: _gioBao.minute,
      nhacTruocNgay: _nhacTruoc,
      bat: _bat,
    );
    try {
      sk.kiemTraHopLe();
    } on FormatException catch (e) {
      setState(() => _loi = e.message);
      return;
    }
    if (_loai == LoaiSuKienLich.motLan) {
      final homNay = DateTime(
        widget.bayGio.year,
        widget.bayGio.month,
        widget.bayGio.day,
      );
      if (DateTime(sk.nam!, sk.thang, sk.ngay).isBefore(homNay)) {
        setState(() => _loi = 'Ngày một lần đã qua, hãy chọn ngày sắp tới.');
        return;
      }
    }
    Navigator.of(context).pop(_KetQuaForm.luu(sk));
  }

  Future<void> _chonGio() async {
    final chon = await showTimePicker(
      context: context,
      initialTime: _gioBao,
      helpText: 'Giờ báo',
    );
    if (chon != null && mounted) setState(() => _gioBao = chon);
  }

  Future<void> _xoa() async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa sự kiện?'),
        content: Text(
          'Xóa "${widget.banDau?.ten}" khỏi danh sách nhắc? '
          'Không khôi phục được (trừ khi có bản sao lưu JSON).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (xacNhan == true && mounted) {
      Navigator.of(context).pop(const _KetQuaForm.xoa());
    }
  }

  Widget _oSo(TextEditingController dieuKhien, String nhan) => Expanded(
    child: TextField(
      controller: dieuKhien,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: nhan, isDense: true),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final gioChu =
        '${_gioBao.hour.toString().padLeft(2, '0')}:'
        '${_gioBao.minute.toString().padLeft(2, '0')}';
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(widget.laSua ? 'Sửa sự kiện' : 'Thêm sự kiện'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _ten,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Tên sự kiện',
                  hintText: 'Vd: Giỗ ông nội',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<LoaiSuKienLich>(
                initialValue: _loai,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Loại',
                  isDense: true,
                ),
                items: [
                  for (final loai in LoaiSuKienLich.values)
                    DropdownMenuItem(value: loai, child: Text(loai.nhan)),
                ],
                onChanged: (loai) {
                  if (loai == null) return;
                  setState(() {
                    _loai = loai;
                    // Giỗ mặc định nhắc trước 1 ngày (quyết đã chốt).
                    if (loai == LoaiSuKienLich.gioAm) _nhacTruoc = 1;
                    _loi = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _oSo(_ngay, _loai.laAm ? 'Ngày âm' : 'Ngày'),
                  if (_loai.canThang) ...[
                    const SizedBox(width: 8),
                    _oSo(_thang, _loai.laAm ? 'Tháng âm' : 'Tháng'),
                  ],
                  if (_loai.canNam) ...[
                    const SizedBox(width: 8),
                    _oSo(_nam, 'Năm'),
                  ],
                ],
              ),
              if (_loai == LoaiSuKienLich.gioAm ||
                  _loai == LoaiSuKienLich.hangThangAm)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Tháng âm thiếu (29 ngày) mà chọn ngày 30 thì báo '
                    'ngày 29; tháng nhuận không nhắc lặp.',
                    style: TextStyle(fontSize: 12, color: g.chuPhu),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Text('Giờ báo')),
                  OutlinedButton(
                    onPressed: () => unawaited(_chonGio()),
                    child: Text(gioChu),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              DropdownButtonFormField<int>(
                initialValue: _nhacTruoc,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Nhắc trước',
                  isDense: true,
                ),
                items: [
                  for (final muc in _mucNhacTruocHienThi)
                    DropdownMenuItem(
                      value: muc,
                      child: Text(muc == 0 ? 'Đúng ngày' : 'Trước $muc ngày'),
                    ),
                ],
                onChanged: (muc) {
                  if (muc != null) setState(() => _nhacTruoc = muc);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Bật nhắc'),
                value: _bat,
                onChanged: (bat) => setState(() => _bat = bat),
              ),
              if (_loi != null)
                Text(_loi!, style: TextStyle(color: g.doSon, fontSize: 13)),
              if (widget.laSua)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => unawaited(_xoa()),
                    icon: Icon(Icons.delete_outline, color: g.doSon),
                    label: Text(
                      'Xóa sự kiện',
                      style: TextStyle(color: g.doSon),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _luu, child: const Text('Lưu')),
      ],
    );
  }
}

/// Dialog dán JSON sao lưu để nhập; trả [DuLieuBao] đã kiểm tra.
class _DialogNhapJson extends StatefulWidget {
  const _DialogNhapJson({required this.store});

  final LichBaoStore store;

  @override
  State<_DialogNhapJson> createState() => _DialogNhapJsonState();
}

class _DialogNhapJsonState extends State<_DialogNhapJson> {
  final _dieuKhien = TextEditingController();
  String? _loi;

  @override
  void dispose() {
    _dieuKhien.dispose();
    super.dispose();
  }

  void _nhap() {
    try {
      final duLieu = widget.store.nhapJson(_dieuKhien.text);
      Navigator.of(context).pop(duLieu);
    } on FormatException catch (e) {
      setState(() => _loi = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Nhập JSON sao lưu'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _dieuKhien,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Dán JSON sao lưu vào đây',
                  alignLabelWithHint: true,
                ),
              ),
              if (_loi != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _loi!,
                    style: TextStyle(color: g.doSon, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _nhap, child: const Text('Nhập')),
      ],
    );
  }
}
