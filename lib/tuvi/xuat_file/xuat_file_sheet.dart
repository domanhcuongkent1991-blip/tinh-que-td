/// Hộp xuất file bài luận (thiết kế 16/12/2026 mục 6/12 B3):
/// định dạng TXT mặc định/Markdown lựa chọn phụ, 4 công tắc
/// kèm theo mặc định tắt reset mỗi lần mở hộp, xem trước
/// nguyên văn đóng băng snapshot, đổi lựa chọn làm snapshot
/// mất hiệu lực, cảnh báo riêng tư cố định trên nút
/// Lưu/Chia sẻ (cảnh báo cố định rút 1 câu ngắn đọc trọn ở
/// phóng 200% không cuộn nội bộ, giải thích dài nằm trong
/// danh sách cuộn chính — B1), nút chính ≥56dp, live region
/// báo kết quả, tiêu điểm quay lại nút Xuất sau khi đóng hộp
/// (tầng gọi giữ FocusNode, truyền qua [moHopXuatFile]).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/theme/app_theme.dart';
import 'xuat_bai_luan.dart';
import 'xuat_file_native.dart';

/// Mở hộp xuất cho một bài đang hiện. [bai] chụp đúng trạng
/// thái màn hình lúc bấm Xuất; [thongTin] giá trị mục nhạy
/// cảm (chỉ ghi khi công tắc bật). Trả câu kết quả cuối
/// (đã lưu/hủy/lỗi) để tầng gọi hiện SnackBar, null khi
/// người dùng đóng hộp không lưu/chia sẻ.
Future<String?> moHopXuatFile(
  BuildContext context, {
  required BaiXuat bai,
  required ThongTinKemTheo thongTin,
  XuatFileNative native = const XuatFileNative(),
  DateTime Function()? bayGio,

  /// FocusNode của nút Xuất ở tầng gọi: hộp đóng (kể cả sau
  /// SAF lưu xong tự đóng) thì tiêu điểm quay lại nút đó
  /// (N1/S1). Null = không khôi phục.
  FocusNode? focusQuayLai,
}) async {
  final ketQua = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    // S7: không vuốt/bấm ngoài để đóng — tránh đóng hộp giữa
    // lượt lưu/chia sẻ đang xử lý (kết quả không còn nơi
    // hiện); đóng bằng nút X (khóa khi đang xử lý) hoặc nút
    // quay lại hệ thống (PopScope chặn khi đang xử lý).
    isDismissible: false,
    enableDrag: false,
    builder: (context) => _HopXuatFile(
      bai: bai,
      thongTin: thongTin,
      native: native,
      bayGio: bayGio ?? DateTime.now,
    ),
  );
  if (focusQuayLai != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (focusQuayLai.canRequestFocus) focusQuayLai.requestFocus();
    });
  }
  return ketQua;
}

class _HopXuatFile extends StatefulWidget {
  const _HopXuatFile({
    required this.bai,
    required this.thongTin,
    required this.native,
    required this.bayGio,
  });

  final BaiXuat bai;
  final ThongTinKemTheo thongTin;
  final XuatFileNative native;
  final DateTime Function() bayGio;

  @override
  State<_HopXuatFile> createState() => _HopXuatFileState();
}

class _HopXuatFileState extends State<_HopXuatFile> {
  DinhDangXuat _dinhDang = DinhDangXuat.txt;

  /// Công tắc reset tắt mỗi lần mở hộp, không nhớ lựa chọn.
  LuaChonKemTheo _luaChon = const LuaChonKemTheo();

  /// Snapshot đóng băng ở lần xem trước gần nhất; null =
  /// chưa xem trước hoặc lựa chọn đã đổi sau xem trước.
  SnapshotXuat? _snapshot;
  bool _dangXuLy = false;
  String? _thongBao;
  bool _luotDoTruoc = false;

  @override
  void initState() {
    super.initState();
    // Mở hộp: quét nháp mồ côi + báo lượt xuất trước bị hủy
    // do khởi động lại nếu còn cờ dở.
    NhapXuatFile.kiemLuotDoTuTruoc().then((doTruoc) async {
      if (!doTruoc) await NhapXuatFile.quetMoCoi();
      if (mounted && doTruoc) setState(() => _luotDoTruoc = true);
    });
  }

  void _doiLuaChon({DinhDangXuat? dinhDang, LuaChonKemTheo? luaChon}) {
    setState(() {
      if (dinhDang != null) _dinhDang = dinhDang;
      if (luaChon != null) _luaChon = luaChon;
      // Đổi định dạng/công tắc sau xem trước: snapshot mất
      // hiệu lực, khóa Lưu/Chia sẻ tới khi xem trước bản mới.
      _snapshot = null;
      _thongBao = null;
    });
  }

  void _xemTruoc() {
    setState(() {
      _snapshot = SnapshotXuat.dongBang(
        bai: widget.bai,
        dinhDang: _dinhDang,
        luaChon: _luaChon,
        thongTin: widget.thongTin,
        thoiDiemXuat: widget.bayGio(),
        phienBanApp: kAppVersion,
      );
      _thongBao = null;
    });
  }

  Future<void> _luu() async {
    final snapshot = _snapshot;
    if (snapshot == null || _dangXuLy) return;
    setState(() => _dangXuLy = true);
    KetQuaLuuSaf kq;
    try {
      kq = await widget.native.luuSaf(snapshot);
    } catch (_) {
      kq = const KetQuaLuuSaf(
        TrangThaiLuuSaf.loi,
        'Chưa lưu được file. Hãy thử chọn nơi lưu khác.',
      );
    }
    if (!mounted) return;
    setState(() {
      _dangXuLy = false;
      _thongBao = kq.thongBao;
    });
    if (kq.trangThai == TrangThaiLuuSaf.daLuu) {
      Navigator.of(context).pop(kq.thongBao);
    }
  }

  Future<void> _chiaSe() async {
    final snapshot = _snapshot;
    if (snapshot == null || _dangXuLy) return;
    setState(() => _dangXuLy = true);
    String? loi;
    try {
      loi = await widget.native.chiaSeText(snapshot);
    } catch (_) {
      loi = 'Không mở được hộp chia sẻ của hệ thống.';
    }
    if (!mounted) return;
    setState(() {
      _dangXuLy = false;
      _thongBao = loi ?? 'Đã mở hộp chia sẻ.';
    });
  }

  bool _coGiaTri(String? v) => v?.trim().isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final snapshot = _snapshot;
    final canhBaoLo = snapshot == null
        ? const <String>[]
        : canhBaoLoThongTin(
            noiDung: snapshot.noiDung,
            luaChon: _luaChon,
            thongTin: widget.thongTin,
          );
    final phongChu = MediaQuery.textScalerOf(context).scale(1);
    // Phóng chữ lớn: hộp cao gần toàn màn + trần cỡ chữ cho
    // phần khung cố định (tiêu đề/cảnh báo/nút) để cảnh báo
    // cố định đọc trọn, danh sách cuộn vẫn còn chỗ (B1).
    // Cỡ hiệu dụng ở phóng 200% vẫn 21-30dp, lớn hơn mặc định.
    final chuLon = phongChu >= 1.5;
    final chieuCao = MediaQuery.sizeOf(context).height * (chuLon ? 0.98 : 0.92);

    Widget congTac({
      required String nhan,
      required bool bat,
      required bool coTheBat,
      required ValueChanged<bool> onDoi,
      String? ghiChu,
    }) {
      final giaTri = bat && coTheBat;
      return Semantics(
        toggled: giaTri,
        label: ghiChu == null ? nhan : '$nhan. $ghiChu',
        onTap: coTheBat && !_dangXuLy ? () => onDoi(!giaTri) : null,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: coTheBat && !_dangXuLy ? () => onDoi(!giaTri) : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Expanded(
                    // Chữ đã nằm trong Semantics label phía ngoài;
                    // loại khỏi cây semantics tránh TalkBack đọc
                    // nhãn nhân đôi (S2).
                    child: ExcludeSemantics(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(nhan, style: theme.textTheme.bodyLarge),
                          if (ghiChu != null)
                            Text(ghiChu, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  Switch(
                    value: giaTri,
                    onChanged: coTheBat && !_dangXuLy ? onDoi : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget dongDinhDang(DinhDangXuat giaTri, String nhan) {
      return Semantics(
        selected: _dinhDang == giaTri,
        label: nhan,
        onTap: _dangXuLy ? null : () => _doiLuaChon(dinhDang: giaTri),
        child: ExcludeSemantics(
          child: InkWell(
            onTap: _dangXuLy ? null : () => _doiLuaChon(dinhDang: giaTri),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Radio<DinhDangXuat>(
                      value: giaTri,
                      enabled: !_dangXuLy,
                    ),
                  ),
                  Expanded(child: Text(nhan, style: theme.textTheme.bodyLarge)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: !_dangXuLy,
      child: SafeArea(
        child: SizedBox(
          height: chieuCao,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Xuất file bài luận',
                          style: chuLon
                              ? theme.textTheme.titleLarge?.copyWith(
                                  fontSize: 15,
                                )
                              : theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('xuat-file-dong'),
                      tooltip: 'Đóng hộp xuất',
                      onPressed: _dangXuLy
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    // Giải thích riêng tư đầy đủ trong danh sách
                    // cuộn chính; vùng cố định trên nút chỉ giữ
                    // 1 câu ngắn đọc trọn ở phóng 200% (B1).
                    Text(
                      'Lưu ý riêng tư: file chứa nội dung luận '
                      'giải, hãy cân nhắc trước khi gửi cho người '
                      'khác. Xóa bài trong ứng dụng không xóa '
                      'file đã lưu/chia sẻ ngoài ứng dụng. Khi '
                      'chia sẻ text, ứng dụng đích có thể cắt '
                      'ngắn hoặc tải nội dung lên đám mây.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    if (_luotDoTruoc) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Lượt xuất trước đã bị hủy do ứng dụng '
                          'khởi động lại. Hãy xuất lại từ đầu.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: g.doSonDam,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text('Định dạng', style: theme.textTheme.titleSmall),
                    RadioGroup<DinhDangXuat>(
                      groupValue: _dinhDang,
                      onChanged: (v) {
                        if (!_dangXuLy) _doiLuaChon(dinhDang: v);
                      },
                      child: Column(
                        children: [
                          dongDinhDang(
                            DinhDangXuat.txt,
                            'TXT — mở được mọi máy',
                          ),
                          dongDinhDang(
                            DinhDangXuat.markdown,
                            'Markdown (.md) — cho ghi chú/Word',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mục kèm theo (mặc định tắt)',
                      style: theme.textTheme.titleSmall,
                    ),
                    congTac(
                      nhan: 'Kèm họ tên',
                      bat: _luaChon.hoTen,
                      coTheBat: _coGiaTri(widget.thongTin.hoTen),
                      ghiChu: _coGiaTri(widget.thongTin.hoTen)
                          ? null
                          : 'Lá số chưa có họ tên',
                      onDoi: (v) =>
                          _doiLuaChon(luaChon: _luaChon.copyWith(hoTen: v)),
                    ),
                    congTac(
                      nhan: 'Kèm ngày giờ sinh',
                      bat: _luaChon.ngayGioSinh,
                      coTheBat: _coGiaTri(widget.thongTin.ngayGioSinh),
                      onDoi: (v) => _doiLuaChon(
                        luaChon: _luaChon.copyWith(ngayGioSinh: v),
                      ),
                    ),
                    congTac(
                      nhan: 'Kèm câu hỏi gốc',
                      bat: _luaChon.cauHoi,
                      coTheBat: _coGiaTri(widget.thongTin.cauHoi),
                      ghiChu: widget.bai.loai == LoaiBaiXuat.luanSau
                          ? 'Bài luận sâu không có câu hỏi gốc'
                          : null,
                      onDoi: (v) =>
                          _doiLuaChon(luaChon: _luaChon.copyWith(cauHoi: v)),
                    ),
                    congTac(
                      nhan: 'Kèm tên model',
                      bat: _luaChon.tenModel,
                      coTheBat: _coGiaTri(widget.thongTin.tenModel),
                      ghiChu:
                          'Mặc định chỉ ghi "AI (model người dùng '
                          'cấu hình)"',
                      onDoi: (v) =>
                          _doiLuaChon(luaChon: _luaChon.copyWith(tenModel: v)),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('xuat-file-xem-truoc'),
                      onPressed: _dangXuLy ? null : _xemTruoc,
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      label: Text(
                        snapshot == null
                            ? 'Xem trước nguyên văn'
                            : 'Xem trước lại',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                    ),
                    if (snapshot != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Tên file: ${snapshot.tenFile} · '
                        '${snapshot.dungLuongByte} byte'
                        '${_dinhDang == DinhDangXuat.txt ? ' · TXT có dấu BOM + xuống dòng CRLF, nội dung chữ đúng bản xem trước' : ''}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (canhBaoLo.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            'Cảnh báo: thân bài tự nhắc '
                            '${canhBaoLo.join(', ')} dù mục kèm '
                            'theo đang tắt. Hãy đọc kỹ bản xem '
                            'trước trước khi lưu/chia sẻ.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: g.doSonDam,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (!snapshot.chiaSeTextDuoc) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Bài dài ${snapshot.byteChiaSeText} '
                          'byte, vượt trần chia sẻ text '
                          '$kTranChiaSeTextByte byte — chỉ lưu '
                          'file, không chia sẻ text để tránh bị '
                          'cắt ngắn.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 320),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: g.theNoi,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: g.vienThe),
                        ),
                        child: SingleChildScrollView(
                          child: SelectableText(
                            snapshot.noiDung,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Cảnh báo riêng tư cố định ngay trên nút
              // Lưu/Chia sẻ: 1 câu ngắn, chiều cao tự nhiên,
              // KHÔNG trần chiều cao/cuộn nội bộ — đọc trọn ở
              // khổ 360x640 phóng 200%, danh sách phía trên
              // (Expanded) co lại (B1). Giải thích dài ở đầu
              // danh sách cuộn chính.
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: g.vienThe)),
                ),
                child: Text(
                  'Cảnh báo: cân nhắc trước khi gửi file; xóa '
                  'trong ứng dụng không xóa file ngoài.',
                  key: const ValueKey('xuat-file-canh-bao-co-dinh'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: chuLon ? 11 : null,
                  ),
                ),
              ),
              if (_thongBao != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _thongBao!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: chuLon ? 11.5 : null,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: chuLon
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OutlinedButton.icon(
                            key: const ValueKey('xuat-file-chia-se'),
                            onPressed:
                                snapshot != null &&
                                    snapshot.chiaSeTextDuoc &&
                                    !_dangXuLy
                                ? _chiaSe
                                : null,
                            icon: const Icon(Icons.share_outlined, size: 20),
                            label: const Text('Chia sẻ text'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 56),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            key: const ValueKey('xuat-file-luu'),
                            onPressed: snapshot != null && !_dangXuLy
                                ? _luu
                                : null,
                            icon: const Icon(Icons.save_alt_outlined, size: 20),
                            label: const Text('Chọn nơi lưu…'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 56),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('xuat-file-chia-se'),
                              onPressed:
                                  snapshot != null &&
                                      snapshot.chiaSeTextDuoc &&
                                      !_dangXuLy
                                  ? _chiaSe
                                  : null,
                              icon: const Icon(Icons.share_outlined, size: 20),
                              label: const Text('Chia sẻ text'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 56),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('xuat-file-luu'),
                              onPressed: snapshot != null && !_dangXuLy
                                  ? _luu
                                  : null,
                              icon: const Icon(
                                Icons.save_alt_outlined,
                                size: 20,
                              ),
                              label: const Text('Chọn nơi lưu…'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 56),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
