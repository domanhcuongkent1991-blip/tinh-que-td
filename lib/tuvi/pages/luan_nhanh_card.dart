import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/tuvi/luan_nhanh/tuvi_luan_nhanh.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';

/// Thẻ Luận nhanh đầu trang lá số (chuyến 2013, thí điểm).
///
/// Khối luôn thấy (khóa [khoaKhoiLuonThay]) chỉ gồm nhãn thử
/// nghiệm, câu khuynh hướng tối đa 3 dòng, Thuận mạnh nhất/Vướng
/// lớn nhất mỗi mục tối đa 2 dòng — ngân sách dọc 320dp ở phóng
/// chữ 100%, 420dp ở 130% trên màn 360×640dp, đo bằng widget
/// test. Phần còn lại (chủ đề/khung thời gian, hai cột đầy đủ,
/// dải vận hạn, tầng Vì sao, nút Hỏi AI) nằm dưới khối luôn thấy.
class LuanNhanhCard extends StatefulWidget {
  const LuanNhanhCard({
    super.key,
    required this.chart,
    required this.chiCungChon,
    required this.onChonCung,
    required this.onHoiAI,
    required this.onChiTietCung,
  });

  final TuViChart chart;

  /// Cung đang chọn (chiCung), mặc định Mệnh (0).
  final int chiCungChon;
  final ValueChanged<int> onChonCung;
  final VoidCallback onHoiAI;

  /// Mở chi tiết tra cứu cung đang chọn (tầng 3).
  final VoidCallback onChiTietCung;

  static const khoaKhoiLuonThay = ValueKey('luan-nhanh-khoi-luon-thay');

  @override
  State<LuanNhanhCard> createState() => _LuanNhanhCardState();
}

class _LuanNhanhCardState extends State<LuanNhanhCard> {
  /// Chủ đề chỉ là lối tắt đặt cung (MT-02 + phản biện 2014 N1):
  /// KHÔNG giữ trạng thái chủ đề riêng; chủ đề hiện trên tóm
  /// tắt/chip selected suy thuần từ cung đang xem thật, nên cùng
  /// một cung cho cùng một tóm tắt dù đổi bằng chip chủ đề, chip
  /// cung hay ô cung trên bàn lá số. Luận dùng cung + khung.
  KhungThoiGian _khung = KhungThoiGian.namNay;
  bool _moViSao = false;

  /// Thanh lựa chọn mặc định đóng; sống trong State nên rời trang
  /// (pop) vào lại về đóng, cuộn/rebuild không reset, đổi lựa
  /// chọn giữ mở.
  bool _moLuaChon = false;
  final _focusThanh = FocusNode(debugLabel: 'thanh-lua-chon-luan-nhanh');
  final _focusChuDe = FocusNode(debugLabel: 'nhom-chu-de-luan-nhanh');

  @override
  void dispose() {
    _focusThanh.dispose();
    _focusChuDe.dispose();
    super.dispose();
  }

  /// Chủ đề hiện trên tóm tắt/chip selected: suy thuần từ cung
  /// đang xem thật (N1); cung ngoài bốn cung thí điểm thì null,
  /// tóm tắt ghi "Tùy chọn".
  ChuDeLuanNhanh? get _chuDeKhop {
    for (final cd in ChuDeLuanNhanh.values) {
      if (cd.chiCung == widget.chiCungChon) return cd;
    }
    return null;
  }

  void _batTatLuaChon() {
    setState(() => _moLuaChon = !_moLuaChon);
    // Thứ tự tiêu điểm: mở thì vào nhóm Chủ đề, đóng quay về thanh.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (_moLuaChon ? _focusChuDe : _focusThanh).requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final ketQua = TuViLuanNhanh.luan(
      widget.chart,
      chiCung: widget.chiCungChon,
      khung: _khung,
    );
    final phongChu = MediaQuery.textScalerOf(context).scale(1);
    // Phóng chữ lớn: Thuận/Vướng xếp dọc, giảm số gạch hiển thị
    // thay vì thu chữ dưới sàn đọc (thiết kế mục 3.1).
    final xepDoc = phongChu > 1.15;
    final chuPhu = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      height: 20 / 14,
      color: g.chuPhuDam,
    );

    Widget cotPhia(String nhan, List<CanCuLuanNhanh> danhSach, Color mau) {
      final hien = xepDoc ? danhSach.take(2) : danhSach.take(3);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nhan, style: theme.textTheme.titleSmall?.copyWith(color: mau)),
          const SizedBox(height: 2),
          if (danhSach.isEmpty)
            Text('Chưa nổi căn cứ rõ.', style: chuPhu)
          else
            for (final c in hien)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '• ${c.cauNgan}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ),
        ],
      );
    }

    Widget hangPhia(String nhan, List<CanCuLuanNhanh> ds, Color mau) {
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$nhan: ',
              style: TextStyle(fontWeight: FontWeight.w700, color: mau),
            ),
            TextSpan(
              text: ds.isEmpty ? 'Chưa nổi căn cứ rõ.' : ds.first.cauNgan,
            ),
          ],
        ),
        // Giảm gạch hiển thị còn 1 dòng để khối luôn thấy trong
        // ngân sách (căn cứ đầy đủ ở hai cột dưới), không thu
        // chữ dưới sàn đọc.
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, height: 20 / 14),
      );
    }

    final khoiLuonThay = Column(
      key: LuanNhanhCard.khoaKhoiLuonThay,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Luận nhanh — cung ${ketQua.tenCung}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            height: 23 / 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Thử nghiệm — chưa duyệt chuyên gia · kiểm mã căn cứ',
          style: chuPhu?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        // Không ellipsis: câu cân nhau ≤105 ký tự phải hiện đủ
        // hai phía ở khổ 360dp phóng chữ 130% (phản biện B2).
        Text(
          ketQua.cauKhuynhHuong,
          style: const TextStyle(fontSize: 15, height: 21 / 15),
        ),
        if (_chuThichThuatNgu(ketQua) != null) ...[
          const SizedBox(height: 2),
          Text(
            _chuThichThuatNgu(ketQua)!,
            style: const TextStyle(fontSize: 12, height: 15 / 12),
          ),
        ],
        if (ketQua.coLuanNhanh) ...[
          const SizedBox(height: 6),
          if (xepDoc)
            // Phóng chữ lớn: giảm gạch tóm tắt còn một dòng gộp
            // (căn cứ đầy đủ ở hai cột dưới khối luôn thấy).
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Thuận: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: g.xanhTot,
                    ),
                  ),
                  TextSpan(
                    text: ketQua.thuan.isEmpty
                        ? 'chưa nổi căn cứ rõ'
                        : ketQua.thuan.first.cauNgan,
                  ),
                  TextSpan(
                    text: ' · Vướng: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: g.doSonDam,
                    ),
                  ),
                  TextSpan(
                    text: ketQua.vuong.isEmpty
                        ? 'chưa nổi căn cứ rõ'
                        : ketQua.vuong.first.cauNgan,
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, height: 20 / 14),
            )
          else ...[
            hangPhia('Thuận mạnh nhất', ketQua.thuan, g.xanhTot),
            const SizedBox(height: 2),
            hangPhia('Vướng lớn nhất', ketQua.vuong, g.doSonDam),
          ],
        ],
      ],
    );

    return PaperCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          khoiLuonThay,
          const SizedBox(height: 12),
          // MT-02/MT-05: thanh tóm tắt mặc định đóng, toàn thanh
          // là một nút ≥48dp; mở ra ba nhóm có nhãn. Tóm tắt suy
          // từ cung thật, cung ngoài bốn cung thí điểm ghi "Tùy
          // chọn", trọn bề ngang dòng trên không ellipsis; chữ
          // "Lựa chọn" nằm dòng dưới tóm tắt (MT-05, thay "Đổi"
          // cạnh tóm tắt bị lệch dòng trên máy thật).
          _thanhLuaChon(context, chuPhu),
          if (_moLuaChon) ...[
            const SizedBox(height: 4),
            _nhomLuaChon('Chủ đề', [
              for (final cd in ChuDeLuanNhanh.values)
                _chipLuaChon(
                  nhan: cd.nhan,
                  selected: _chuDeKhop == cd,
                  onSelected: () => widget.onChonCung(cd.chiCung),
                ),
            ], focusNode: _focusChuDe),
            _nhomLuaChon('Thời gian', [
              for (final k in KhungThoiGian.values)
                _chipLuaChon(
                  nhan: k.nhan,
                  selected: _khung == k,
                  onSelected: () => setState(() => _khung = k),
                ),
            ]),
            _nhomLuaChon('Cung đang xem', [
              for (final chiCung in [0, 4, 8, 2])
                _chipLuaChon(
                  nhan: 'Cung ${tenCung[chiCung]}',
                  selected: widget.chiCungChon == chiCung,
                  // Chủ đề suy từ cung thật (N1): bấm chip Cung
                  // Quan Lộc cho tóm tắt "Công việc" như bấm chip
                  // chủ đề Công việc.
                  onSelected: () => widget.onChonCung(chiCung),
                ),
            ]),
            Text(
              'Bấm ô cung trên bàn lá số cũng chọn cung đang xem.',
              style: chuPhu,
            ),
          ],
          if (ketQua.coLuanNhanh) ...[
            const SizedBox(height: 12),
            if (xepDoc) ...[
              cotPhia('Thuận', ketQua.thuan, g.xanhTot),
              const SizedBox(height: 8),
              cotPhia('Vướng', ketQua.vuong, g.doSonDam),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cotPhia('Thuận', ketQua.thuan, g.xanhTot)),
                  const SizedBox(width: 12),
                  Expanded(child: cotPhia('Vướng', ketQua.vuong, g.doSonDam)),
                ],
              ),
          ],
          const SizedBox(height: 10),
          Text(ketQua.dongVanHanNam, style: chuPhu),
          const SizedBox(height: 6),
          Text(ketQua.mucDayDuDuKien, style: chuPhu),
          for (final cb in ketQua.canhBao) ...[
            const SizedBox(height: 4),
            Text(cb, style: chuPhu?.copyWith(color: g.doSonDam)),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _moViSao = !_moViSao),
                child: Text(_moViSao ? 'Thu gọn Vì sao' : 'Vì sao'),
              ),
              OutlinedButton(
                onPressed: widget.onChiTietCung,
                child: const Text('Chi tiết tra cứu cung'),
              ),
              OutlinedButton.icon(
                onPressed: widget.onHoiAI,
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: const Text('Hỏi AI về lá số này'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('AI diễn đạt · kiểm mã căn cứ (bản thử nghiệm).', style: chuPhu),
          if (_moViSao) ...[
            const SizedBox(height: 12),
            Text(
              'Vì sao — căn cứ theo quy tắc chọn căn cứ',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            if (!ketQua.coLuanNhanh)
              Text(
                'Cung này chưa có luận nhanh; phần tra cứu chi tiết '
                'ở bàn lá số vẫn dùng như cũ.',
                style: chuPhu,
              ),
            for (final c in ketQua.boiCanh)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Bối cảnh · bậc ${c.bac} · ${c.moTa} (mã ${c.ma})',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ),
            for (final c in [...ketQua.thuan, ...ketQua.vuong])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${c.thuan ? 'Thuận' : 'Vướng'} · bậc ${c.bac} · '
                  '${c.moTa} (mã ${c.ma})',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(quyUocLuanNhanh, style: chuPhu),
          ],
        ],
      ),
    );
  }

  /// Thanh tóm tắt lựa chọn (MT-02/MT-05): một nút duy nhất cao
  /// tối thiểu 48dp, TalkBack đọc đủ lựa chọn + trạng thái thu
  /// gọn/mở rộng. Dòng trên là tóm tắt trọn bề ngang; dòng dưới
  /// là "Lựa chọn ▾"/"Thu gọn ▴" (MT-05: thay chữ "Đổi" đứng
  /// cạnh tóm tắt bị lệch dòng trên máy thật).
  Widget _thanhLuaChon(BuildContext context, TextStyle? chuPhu) {
    final g = context.giayDo;
    final chuDeHien = _chuDeKhop?.nhan ?? 'Tùy chọn';
    final tomTat =
        '$chuDeHien · ${_khung.nhan} · Cung ${tenCung[widget.chiCungChon]}';
    return Semantics(
      button: true,
      expanded: _moLuaChon,
      label:
          'Lựa chọn luận nhanh, $chuDeHien, ${_khung.nhan}, '
          'Cung ${tenCung[widget.chiCungChon]}, '
          '${_moLuaChon ? 'đang mở rộng, bấm để thu gọn' : 'đang thu gọn, bấm để mở lựa chọn'}',
      onTap: _batTatLuaChon,
      child: ExcludeSemantics(
        child: InkWell(
          key: const ValueKey('luan-nhanh-thanh-lua-chon'),
          focusNode: _focusThanh,
          onTap: _batTatLuaChon,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tomTat,
                  // Trọn bề ngang dòng trên; xuống hai dòng ở
                  // phóng chữ lớn, không ellipsis mất lựa chọn.
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 21 / 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _moLuaChon ? 'Thu gọn' : 'Lựa chọn',
                      style: TextStyle(
                        fontSize: 15,
                        height: 21 / 15,
                        fontWeight: FontWeight.w700,
                        color: g.doSonDam,
                      ),
                    ),
                    Icon(
                      _moLuaChon ? Icons.expand_less : Icons.expand_more,
                      size: 20,
                      color: g.doSonDam,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Một nhóm lựa chọn có nhãn (Chủ đề/Thời gian/Cung đang xem).
  Widget _nhomLuaChon(String nhan, List<Widget> chips, {FocusNode? focusNode}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Focus(
            focusNode: focusNode,
            child: Semantics(
              header: true,
              child: Text(
                nhan,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }

  /// Chip lựa chọn vùng chạm ≥48dp; trạng thái đã chọn do
  /// ChoiceChip khai cho TalkBack (không chỉ màu).
  Widget _chipLuaChon({
    required String nhan,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: ChoiceChip(
        label: Text(nhan),
        selected: selected,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) => onSelected(),
      ),
    );
  }

  /// Chú thích ngắn thuật ngữ lần đầu ở màn đầu (N5): chỉ giải
  /// thích thuật ngữ thật sự xuất hiện trong khối luôn thấy.
  String? _chuThichThuatNgu(KetQuaLuanNhanh ketQua) {
    final vanBan = ketQua.cauKhuynhHuong;
    final giaiThich = <String>[
      if (vanBan.contains('Miếu')) 'miếu: sao sáng',
      if (vanBan.contains('Đắc')) 'đắc: sao sáng',
      if (vanBan.contains('Vượng')) 'vượng: sao sáng',
      if (vanBan.contains('lạc hãm') || vanBan.contains('Hãm'))
        'lạc hãm: sao yếu',
      if (vanBan.contains('tam phương')) 'tam phương: cung liên quan',
      if (vanBan.contains('vô chính diệu'))
        'vô chính diệu: không sao chính đóng',
      if (vanBan.contains('án ngữ')) 'án ngữ: sao chặn',
      if (vanBan.contains('Bình')) 'Bình: độ sáng trung bình',
    ];
    if (giaiThich.isEmpty) return null;
    return '(${giaiThich.join('; ')}.)';
  }
}
