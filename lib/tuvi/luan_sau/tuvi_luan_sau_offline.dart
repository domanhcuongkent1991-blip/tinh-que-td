import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';
import 'tuvi_luan_sau_ai.dart';
import 'tuvi_luan_sau_thang.dart';

/// Tích hợp mức A — dàn ý + văn offline thật của luận sâu
/// năm/tháng (thiết kế luận văn chương phase 1, mục 3/5/6).
///
/// Engine + thuật toán tháng là nguồn sự thật: file này lắp nhận
/// định `ND-…` từ sự kiện engine tính (đại hạn, tiểu hạn, lưu
/// niên, lưu tứ hóa, sao lưu, hồ sơ tháng), viết văn offline đủ
/// đọc ngay không cần AI, và cấp [DanYLuanSau] khóa cho làn AI
/// diễn đạt lại lớp 2 + tháng nổi bật. Mọi nhận định offline qua
/// đúng [ValidatorLuanSau.kiemMuc] như bản AI, không ngoại lệ;
/// lỗi kiểm (nếu có) nằm ở [BaiLuanSauOffline.loiKiem] để test/
/// nhật ký bắt, không âm thầm hiện bài hỏng.
///
/// Mã căn cứ truy được qua [BaiLuanSauOffline.bangMaCanCu]:
/// `DV`/`DV_KE` đại hạn hiện tại/kế tiếp, `TH` tiểu hạn,
/// `TH_LOC|QUYEN|KHOA|KY` tứ hóa gốc, `LN` lưu niên,
/// `LH_LOC|QUYEN|KHOA|KY` lưu tứ hóa, `SL_*` sao lưu (ASCII
/// không dấu), `NGUYET_xx` cung tháng, `TRUNG_*` trùng lớp.
/// Sao Tang Môn/Bạch Hổ/Thiên Khốc/Thiên Hư lưu không nêu tên
/// trong văn chính (chỉ cụm mặt nhạy cảm), tên nằm ở tầng Vì
/// sao của giao diện; cung Tật Ách chỉ đọc nhịp sinh hoạt.

/// Một nhận định đã có văn offline, kèm dàn ý khóa của nó.
class NhanDinhOffline {
  const NhanDinhOffline({required this.danY, required this.noiDung});

  final NhanDinhDanYLuanSau danY;
  final String noiDung;

  String get ma => danY.ma;
  int get soChu => demChuLuanSau(noiDung);

  NhanDinhAiLuanSau get mucKiem => NhanDinhAiLuanSau(
    ma: danY.ma,
    maCanCu: danY.maCanCu,
    noiDung: noiDung,
    quanHeCauTruc: danY.quanHeBatBuoc,
  );
}

/// Đếm chữ theo tách khoảng trắng (cùng cách đếm bài mẫu tay).
int demChuLuanSau(String van) =>
    van.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

/// Một thẻ tháng offline: hồ sơ thuật toán + nhận định/văn.
/// Tháng nổi bật có 3–4 nhận định trong dàn ý AI; tháng thường
/// một đoạn 1–2 câu không gửi AI; thẻ nhuận chung cung tháng
/// chính, văn riêng ngắn, không vào dàn ý.
class ThangOffline {
  const ThangOffline({
    required this.hoSo,
    required this.nhanDinh,
    required this.noiDung,
    required this.canCuViSao,
  });

  final HoSoThang hoSo;

  /// Nhận định tháng nổi bật (rỗng ở tháng thường/nhuận).
  final List<NhanDinhOffline> nhanDinh;

  /// Văn hiện ở thẻ: nối nhận định (nổi bật) hoặc đoạn ngắn.
  final String noiDung;

  /// Căn cứ bằng lời cho tầng Vì sao (tên sao đầy đủ ở đây).
  final List<String> canCuViSao;
}

/// Toàn bộ bài luận sâu offline + dàn ý khóa cho AI.
class BaiLuanSauOffline {
  const BaiLuanSauOffline({
    required this.namXem,
    required this.ketQuaThang,
    required this.cauKhuynhHuong,
    required this.thuanNhat,
    this.nhanThuanNhat = 'Thuận nhất',
    required this.canChuY,
    required this.quyUoc,
    required this.lop1,
    required this.lop2,
    required this.thang,
    required this.danY,
    required this.bangMaCanCu,
    required this.loiKiem,
    this.thangAiRoiKhuon = const [],
  });

  final int namXem;
  final KetQuaLuanSauThang ketQuaThang;

  /// Lớp 1 luôn thấy: câu khuynh hướng ≤90 ký tự, Thuận nhất/
  /// Cần chú ý mỗi mục ≤55 ký tự gồm nhãn (giao diện cộng nhãn).
  final String cauKhuynhHuong;
  final String thuanNhat;

  /// Nhãn của [thuanNhat]: "Thuận nhất" khi năm có tháng
  /// Thuận; không có tháng Thuận nào thì "Đỡ nhất" để không
  /// gọi tháng Thuận-nhưng-vướng là Thuận (nên sửa 8).
  final String nhanThuanNhat;
  final String canChuY;
  final String quyUoc;

  /// Lớp 1 phần cuộn: đúng 3 nhận định, 85–145 chữ.
  final List<NhanDinhOffline> lop1;

  /// Lớp 2 luận tổng năm: 10–14 nhận định, 650–950 chữ.
  final List<NhanDinhOffline> lop2;

  /// Lớp 3: 12 thẻ, 13 khi năm âm nhuận.
  final List<ThangOffline> thang;

  /// Dàn ý khóa gửi AI (lớp 2 + tháng nổi bật).
  final DanYLuanSau danY;

  /// Bảng mã căn cứ → mô tả sự kiện engine, để truy vết.
  final Map<String, String> bangMaCanCu;

  /// Lỗi validator/dàn ý/mã lạ của chính bản offline; rỗng là
  /// đạt. Không rỗng thì không gửi AI (dàn ý hỏng rơi offline
  /// ở làn AI) và test tích hợp phải bắt.
  final List<String> loiKiem;

  /// Tháng âm (1–12) của tháng nổi bật AI bị rơi về offline
  /// vì khuôn mở tháng vượt 2 lần/bài sau gộp (chặn C5 vòng 2
  /// 15/12/2026); rỗng ở bản offline thuần và bản gộp đạt
  /// khuôn. UI dùng để báo phần AI chưa đạt kiểm, không hiện
  /// lặng lẽ như thể mọi tháng đều là văn AI.
  final List<int> thangAiRoiKhuon;

  String get doanNhinNhanh => lop1.map((n) => n.noiDung).join(' ');

  /// Căn cứ lớp 2 bằng lời theo đúng thứ tự nhận định trong
  /// bài, cho tầng "Vì sao — luận tổng năm" (nên sửa 7).
  List<String> get canCuLop2 => [
    for (var i = 0; i < lop2.length; i++)
      lop2[i].danY.loai == LoaiNhanDinhLuanSau.goiYNguyenTac
          ? 'Nhận định ${i + 1}: gợi ý nguyên tắc trong danh sách '
                'đóng băng, gắn với nhận định ngay trước.'
          : 'Nhận định ${i + 1}: '
                '${lop2[i].danY.maCanCu.map((m) => bangMaCanCu[m] ?? m).join('; ')}.',
  ];

  int get soChuLop2 => lop2.fold(0, (t, n) => t + n.soChu);

  /// Lớp 2 chia 5 đoạn mạch cho giao diện: khung đại hạn, cung
  /// của năm, dòng chảy lưu hóa, phương diện động, điều kiện +
  /// nguyên tắc. Nhận định AI thay văn vẫn giữ nguyên cách chia.
  List<String> get doanLuanNam {
    final van = [for (final n in lop2) n.noiDung];
    if (van.length < 5) return [van.join(' ')];
    // Chia đều theo tỉ lệ 2-2-3-2-phần còn lại của 12 nhận định;
    // số nhận định khác vẫn giữ 5 đoạn, không đoạn rỗng.
    final moc = <int>[
      (van.length * 2 / 12).round().clamp(1, van.length - 4),
      (van.length * 4 / 12).round(),
      (van.length * 7 / 12).round(),
      (van.length * 9 / 12).round(),
    ];
    final doan = <String>[];
    var dau = 0;
    for (final cuoi in [...moc, van.length]) {
      final c = cuoi.clamp(dau + 1, van.length);
      doan.add(van.sublist(dau, c).join(' '));
      dau = c;
      if (dau >= van.length) break;
    }
    return doan;
  }

  /// Gộp bản AI đã qua validator vào bài: nhận định AI đạt thay
  /// văn offline cùng mã, nhận định thiếu/hỏng giữ offline,
  /// tháng AI thiếu tối thiểu (không có trong kết quả) giữ
  /// offline cả tháng. Lớp 1/tháng thường không đổi.
  ///
  /// Sau gộp kiểm khuôn mở tháng trên đúng 12 thẻ hiển thị
  /// (thẻ nhuận không tính, như bản offline): mẫu mở dùng quá
  /// 2 lần/bài thì tháng AI gây vượt rơi về offline cả tháng
  /// (chặn C5 vòng 2 15/12/2026 — validator từng nhóm không
  /// thấy khuôn lặp giữa các tháng AI với nhau và với tháng
  /// thường offline). Mỗi vòng rơi tháng AI ở cuối bài nhất
  /// mang mẫu đang vượt, giữ tối đa 2 lần mẫu đó theo thứ tự
  /// hiển thị; rơi một tháng có thể làm mẫu offline của nó
  /// vượt do tháng AI khác đã mượn mẫu đó, vòng lặp xét lại
  /// tới khi đạt — luôn kết thúc vì mỗi vòng bớt một tháng
  /// AI, và bài offline gốc đã đạt khuôn (loiKiem rỗng) nên
  /// trạng thái cuối cùng luôn đạt. Tháng bị rơi ghi ở
  /// [BaiLuanSauOffline.thangAiRoiKhuon] để UI báo rõ.
  BaiLuanSauOffline voiVanAi(KetQuaAiLuanSau ai) {
    final vanLop2 = {for (final m in ai.lop2) m.ma: m.noiDung};
    final vanThang = <String, String>{
      for (final muc in ai.thangNoiBat.values)
        for (final m in muc) m.ma: m.noiDung,
    };
    NhanDinhOffline thay(NhanDinhOffline n, Map<String, String> van) =>
        van.containsKey(n.ma)
        ? NhanDinhOffline(danY: n.danY, noiDung: van[n.ma]!)
        : n;
    final thangGop = <ThangOffline>[
      for (final t in thang)
        if (t.nhanDinh.isEmpty ||
            !t.nhanDinh.any((n) => vanThang.containsKey(n.ma)))
          t
        else
          ThangOffline(
            hoSo: t.hoSo,
            nhanDinh: [for (final n in t.nhanDinh) thay(n, vanThang)],
            noiDung: [for (final n in t.nhanDinh) vanThang[n.ma] ?? n.noiDung]
                .join(' '),
            canCuViSao: t.canCuViSao,
          ),
    ];
    // Chỉ số thẻ AI thật sự đổi mẫu mở so với offline (tháng
    // AI chỉ thay nhận định sau, mở đầu vẫn mẫu offline thì
    // không phải tháng gây vượt, không rơi oan); thẻ nhuận
    // không bao giờ có văn AI nên không nằm trong tập này.
    final chiSoAi = <int>{
      for (var i = 0; i < thangGop.length; i++)
        if (!identical(thangGop[i], thang[i]) &&
            ValidatorLuanSau.mauMoThang(thangGop[i].noiDung) !=
                ValidatorLuanSau.mauMoThang(thang[i].noiDung))
          i,
    };
    final roiKhuon = <int>[];
    while (true) {
      final demMau = <String, int>{};
      for (final t in thangGop) {
        if (t.hoSo.laThangNhuan) continue;
        final mau = ValidatorLuanSau.mauMoThang(t.noiDung);
        demMau[mau] = (demMau[mau] ?? 0) + 1;
      }
      final mauVuot = {
        for (final e in demMau.entries)
          if (e.value > 2) e.key,
      };
      if (mauVuot.isEmpty) break;
      // Tháng AI cuối bài nhất mượn mẫu vượt là tháng gây
      // vượt; mẫu vượt luôn có ít nhất một thẻ AI mượn nó
      // (thẻ mang mẫu gốc offline là tập con của bài offline
      // đã đạt khuôn), nên không tìm thấy chỉ khi bài
      // offline gốc vốn đã vượt — khi đó dừng, loiKiem đã
      // ghi lỗi.
      int? chiSoRoi;
      for (var i = thangGop.length - 1; i >= 0; i--) {
        if (chiSoAi.contains(i) &&
            mauVuot.contains(
              ValidatorLuanSau.mauMoThang(thangGop[i].noiDung),
            )) {
          chiSoRoi = i;
          break;
        }
      }
      if (chiSoRoi == null) break;
      thangGop[chiSoRoi] = thang[chiSoRoi];
      chiSoAi.remove(chiSoRoi);
      roiKhuon.add(thang[chiSoRoi].hoSo.thang);
    }
    roiKhuon.sort();
    return BaiLuanSauOffline(
      namXem: namXem,
      ketQuaThang: ketQuaThang,
      cauKhuynhHuong: cauKhuynhHuong,
      thuanNhat: thuanNhat,
      nhanThuanNhat: nhanThuanNhat,
      canChuY: canChuY,
      quyUoc: quyUoc,
      lop1: lop1,
      lop2: [for (final n in lop2) thay(n, vanLop2)],
      thang: thangGop,
      danY: danY,
      bangMaCanCu: bangMaCanCu,
      loiKiem: loiKiem,
      thangAiRoiKhuon: roiKhuon,
    );
  }
}

/// Mặt đời sống của từng cung chức năng (chiCung 0 = Mệnh),
/// dùng trong văn chính thay cho thuật ngữ cung trần.
const List<String> matDoiSongCung = [
  'bản thân và hướng đi chung',
  'anh em và bạn bè thân',
  'tình cảm và chuyện nhà',
  'con cái và việc mình gây dựng',
  'tiền bạc và nguồn thu',
  'nhịp sinh hoạt và sức bền',
  'ra ngoài, đi lại và giao tiếp',
  'bạn bè, đồng nghiệp và người hợp tác',
  'công việc và vị thế nghề nghiệp',
  'nhà cửa, nơi ở và tài sản cố định',
  'tinh thần, phúc đức và họ hàng',
  'gia đình phía người lớn tuổi',
];

/// Sao lưu không nêu tên trong văn chính.
const Set<String> _saoLuuAnTen = {
  'Tang Môn',
  'Bạch Hổ',
  'Thiên Khốc',
  'Thiên Hư',
};

abstract final class TuViLuanSauOffline {
  /// Dựng bài offline + dàn ý từ lá số. Ném [StateError] khi lá
  /// thiếu dữ kiện lưu nguyệt (bản ghi cũ) — nơi gọi hiện thông
  /// báo lập lại lá, không luận sai cung tháng.
  static BaiLuanSauOffline dung(TuViChart chart, {DateTime? homNay}) =>
      _Dung(chart, homNay: homNay).chay();
}

class _Dung {
  _Dung(this.chart, {DateTime? homNay})
    : ketQua = TuViLuanSauThang.tinh(chart, homNay: homNay);

  final TuViChart chart;
  final KetQuaLuanSauThang ketQua;
  final bangMa = <String, String>{};

  int get namXem => chart.namXem;
  int get chiNamXem => (namXem - 4) % 12;

  TuViCung taiChi(int chi) => chart.cung.firstWhere((c) => c.chi == chi % 12);
  TuViCung taiChiCung(int chiCung) =>
      chart.cung.firstWhere((c) => c.chiCung == chiCung);
  String ten(TuViCung c) => tenCung[c.chiCung];
  String mat(TuViCung c) => matDoiSongCung[c.chiCung];

  List<TuViSao> chinhTinh(TuViCung c) =>
      c.sao.where((s) => s.loai == LoaiSao.chinhTinh).toList();

  /// "Thiên Cơ Đắc, Thiên Lương Vượng" hoặc "vô chính diệu".
  String moTaChinhTinh(TuViCung c) {
    final ds = chinhTinh(c);
    if (ds.isEmpty) return 'vô chính diệu';
    return ds
        .map(
          (s) => s.doSong == null ? s.ten : '${s.ten} ${tenDoSong(s.doSong!)}',
        )
        .join(', ');
  }

  /// Phía của cung theo chính tinh: Miếu/Vượng/Đắc nghiêng
  /// thuận, Hãm nghiêng vướng, còn lại trung tính.
  PhiaNhanDinhLuanSau phiaCung(TuViCung c) {
    var thuan = 0;
    var vuong = 0;
    for (final s in chinhTinh(c)) {
      switch (s.doSong) {
        case DoSong.mieu || DoSong.vuong || DoSong.dac:
          thuan++;
        case DoSong.ham:
          vuong++;
        case DoSong.binh || null:
          break;
      }
    }
    if (thuan > vuong) return PhiaNhanDinhLuanSau.thuan;
    if (vuong > thuan) return PhiaNhanDinhLuanSau.vuong;
    return PhiaNhanDinhLuanSau.trungTinh;
  }

  String cumPhiaCung(TuViCung c) => switch (phiaCung(c)) {
    PhiaNhanDinhLuanSau.thuan => 'điểm đỡ ở mặt này rõ hơn mặt bằng thường lệ',
    PhiaNhanDinhLuanSau.vuong =>
      'mặt này nhạy cảm hơn thường lệ, nhịp việc dễ có đoạn chậm',
    PhiaNhanDinhLuanSau.trungTinh =>
      'mặt này ở mức cân, phía rõ hay vướng do lớp vận của năm quyết',
  };

  /// Tứ hóa gốc tại cung: [(hóa, sao)].
  List<(TuHoa, String)> hoaGocTai(TuViCung c) => [
    for (final hoa in TuHoa.values)
      for (final s in c.sao)
        if (s.tuHoa.contains(hoa)) (hoa, s.ten),
  ];

  String maHoaGoc(TuHoa hoa) => 'TH_${hoa.name.toUpperCase()}';
  String maLuuHoa(TuHoa hoa) => 'LH_${hoa.name.toUpperCase()}';
  String maSaoLuu(String tenSao) => KichHoatThang(
    loai: LoaiKichHoat.saoLuu,
    ten: '$tenSao lưu',
    taiCungThang: true,
    tenCungDong: '',
  ).maCanCu;

  /// Cung đóng của sao mang lưu hóa [hoa], null khi năm xem
  /// trùng năm sinh (không lưu tứ hóa riêng).
  (TuViCung, String)? luuHoaTai(TuHoa hoa) {
    for (final e in chart.tuHoaLuu.entries) {
      if (e.value != hoa) continue;
      for (final c in chart.cung) {
        if (c.sao.any((s) => s.ten == e.key)) return (c, e.key);
      }
    }
    return null;
  }

  /// Cung đóng của sao mang tứ hóa gốc [hoa].
  (TuViCung, String)? hoaGocDong(TuHoa hoa) {
    for (final c in chart.cung) {
      for (final s in c.sao) {
        if (s.tuHoa.contains(hoa)) return (c, s.ten);
      }
    }
    return null;
  }

  DaiVan? get dv => chart.daiVanHienTai;
  TuViCung? get cungDv => dv == null ? null : taiChi(dv!.chi);

  /// Đại hạn kế tiếp sau chặng hiện tại (năm chuyển khung).
  DaiVan? get dvKe {
    final hienTai = dv;
    if (hienTai == null) return null;
    for (final d in chart.daiVan) {
      if (d.tuoiBatDau == hienTai.tuoiKetThuc + 1) return d;
    }
    return null;
  }

  /// Năm chuyển đại hạn: tuổi năm xem là tuổi cuối chặng hoặc
  /// tuổi đầu chặng (nhịp đổi từ tháng sinh nhật âm).
  bool get namChuyenDaiHan {
    final hienTai = dv;
    if (hienTai == null) return false;
    return chart.tuoi == hienTai.tuoiBatDau ||
        chart.tuoi == hienTai.tuoiKetThuc;
  }

  TuViCung get cungTieuHan {
    for (final c in chart.cung) {
      if (c.chiTieuHan == chiNamXem) return c;
    }
    // Bản ghi cũ thiếu chiTieuHan: lấy cung tháng trùng tiểu hạn
    // từ thuật toán tháng (đã có công thức dự phòng).
    final t = ketQua.thangChinh.firstWhere((t) => t.trungTieuHan);
    return taiChi(t.chi);
  }

  TuViCung get cungLuuNien => taiChi(chiNamXem);

  /// Sao lưu tại cung, tách nêu tên được / ẩn tên.
  (List<String>, bool) saoLuuTai(TuViCung c) {
    final neuTen = <String>[];
    var anTen = false;
    for (final s in c.saoLuu) {
      if (_saoLuuAnTen.contains(s)) {
        anTen = true;
      } else if (s != 'Thái Tuế') {
        neuTen.add('$s lưu');
      }
    }
    return (neuTen, anTen);
  }

  void dangKyMa() {
    final hienTai = dv;
    if (hienTai != null && cungDv != null) {
      bangMa['DV'] =
          'Đại hạn ${hienTai.tuoiBatDau}–${hienTai.tuoiKetThuc} tuổi '
          'tại cung ${ten(cungDv!)} (${moTaChinhTinh(cungDv!)})';
      final ke = dvKe;
      if (ke != null) {
        bangMa['DV_KE'] =
            'Đại hạn kế tiếp ${ke.tuoiBatDau}–${ke.tuoiKetThuc} tuổi '
            'tại cung ${ten(taiChi(ke.chi))} '
            '(${moTaChinhTinh(taiChi(ke.chi))})';
      }
    } else {
      bangMa['DV'] = 'Tuổi năm xem ngoài các chặng đại hạn engine cấp';
    }
    bangMa['TH'] =
        'Tiểu hạn năm $namXem tại cung ${ten(cungTieuHan)} '
        '(${moTaChinhTinh(cungTieuHan)})';
    bangMa['LN'] =
        'Lưu niên năm $namXem tại cung ${ten(cungLuuNien)} '
        '(${moTaChinhTinh(cungLuuNien)}), Lưu Thái Tuế đóng tại đây';
    for (final hoa in TuHoa.values) {
      final goc = hoaGocDong(hoa);
      if (goc != null) {
        bangMa[maHoaGoc(hoa)] =
            '${goc.$2} ${tenTuHoa[hoa.index]} gốc tại cung ${ten(goc.$1)}';
      }
      final luu = luuHoaTai(hoa);
      if (luu != null) {
        bangMa[maLuuHoa(hoa)] =
            '${luu.$2} Lưu ${tenTuHoa[hoa.index]} năm $namXem '
            'tại cung ${ten(luu.$1)}';
      }
    }
    for (final c in chart.cung) {
      for (final s in c.saoLuu) {
        if (saoLuuDongBang.contains(s)) {
          bangMa[maSaoLuu(s)] = '$s lưu năm $namXem tại cung ${ten(c)}';
        }
      }
    }
    for (final t in ketQua.thangChinh) {
      bangMa['NGUYET_${t.thang.toString().padLeft(2, '0')}'] =
          'Cung tháng ${t.thang} âm lịch là ${t.tenCung} '
          '(chi ${tenChi[t.chi]}), nhãn ${t.nhan.nhan}';
    }
    bangMa['TRUNG_TIEU_HAN'] = 'Cung tháng trùng cung tiểu hạn của năm';
    bangMa['TRUNG_DAI_HAN'] = 'Cung tháng trùng cung đại hạn tại tháng đó';
    bangMa['TRUNG_LUU_NIEN'] = 'Cung tháng trùng cung lưu niên của năm';
  }

  NhanDinhOffline nd(
    String ma,
    LoaiNhanDinhLuanSau loai,
    PhiaNhanDinhLuanSau phia,
    List<String> maCanCu,
    Map<String, Object?> duKien,
    String noiDung, {
    String? maMe,
    String? maGoiY,
    List<QuanHeCauTruc> quanHe = const [],
    int tranChu = 90,
  }) => NhanDinhOffline(
    danY: NhanDinhDanYLuanSau(
      ma: ma,
      loai: loai,
      phia: phia,
      // Tối đa 4 mã, bỏ trùng, giữ thứ tự.
      maCanCu: maCanCu.toSet().take(4).toList(),
      duKien: duKien,
      maMe: maMe,
      maGoiY: maGoiY,
      quanHeBatBuoc: quanHe.toSet().take(10).toList(),
      tranChu: tranChu,
    ),
    noiDung: noiDung,
  );

  // Quan hệ cấu trúc bắt buộc (mục 2.1) — engine cấp, AI trả
  // nguyên văn và câu văn không ghép ngoài bảng này.
  QuanHeCauTruc qhLop(
    String lop,
    TuViCung c, [
    String lopThoiGian = 'nam-xem',
  ]) => QuanHeCauTruc(lop, 'tại', ten(c), lopThoiGian);
  QuanHeCauTruc qhSao(
    String sao,
    TuViCung c, [
    String lopThoiGian = 'nam-xem',
  ]) => QuanHeCauTruc(sao, 'đóng tại', ten(c), lopThoiGian);
  List<QuanHeCauTruc> qhChinhTinh(
    TuViCung c, [
    String lopThoiGian = 'nam-xem',
  ]) => [for (final s in chinhTinh(c)) qhSao(s.ten, c, lopThoiGian)];
  String tenHoaDong(TuHoa hoa, bool luu) =>
      luu ? 'Lưu ${tenTuHoa[hoa.index]}' : '${tenTuHoa[hoa.index]} gốc';
  List<QuanHeCauTruc> qhHoa(TuHoa hoa, (TuViCung, String) dong, bool luu) => [
    QuanHeCauTruc(tenHoaDong(hoa, luu), 'đóng tại', ten(dong.$1), 'nam-xem'),
    QuanHeCauTruc(dong.$2, 'mang', tenHoaDong(hoa, luu), 'nam-xem'),
  ];

  /// Quan hệ của một kích hoạt tháng: lưu hóa đóng tại cung
  /// thật + sao mang; sao lưu nêu tên được đóng tại cung
  /// tháng (sao nhạy cảm ẩn tên không vào bảng gửi AI).
  List<QuanHeCauTruc> qhKichHoat(KichHoatThang k, TuViCung cungThang) {
    if (k.hoa != null && k.saoMangHoa != null) {
      final cungDong = chart.cung.firstWhere((c) => ten(c) == k.tenCungDong);
      return qhHoa(k.hoa!, (cungDong, k.saoMangHoa!), true);
    }
    final sao = k.ten.replaceAll(' lưu', '');
    if (_saoLuuAnTen.contains(sao)) return const [];
    return [qhSao(sao, cungThang, 'thang-am')];
  }

  /// Đếm thẻ tháng đã mở để xoay kho mẫu mở tháng (chặn C5:
  /// cùng mẫu mở tối đa 2 lần/bài).
  int _demMoThang = 0;

  /// Mệnh đề mở thẻ tháng từ kho 6 mẫu xoay vòng theo thứ tự
  /// thẻ trong bài — 12 tháng cho mỗi mẫu đúng 2 lần, tháng
  /// đã qua đọc nhìn lại. Mẫu kết thúc ở tên cung để mệnh đề
  /// sau nối tiếp được.
  String moThang(HoSoThang t) {
    final mau = _demMoThang++ % 6;
    final thang = t.thang;
    final cung = t.tenCung;
    if (t.daQua) {
      return switch (mau) {
        0 => 'Nhìn lại tháng $thang âm lịch, cung tháng đã vào $cung',
        1 => 'Tháng $thang âm lịch đã qua rơi vào cung $cung',
        2 => 'Nhìn lại tháng $thang, nhịp tháng đã chạm cung $cung',
        3 => 'Tháng $thang âm lịch đã đặt trọng tâm vào cung $cung',
        4 => 'Đi qua tháng $thang âm lịch, nhịp tháng đã dừng ở cung $cung',
        _ => 'Mạch tháng $thang âm lịch đã mở ở cung $cung',
      };
    }
    return switch (mau) {
      0 => 'Tháng $thang âm lịch, cung tháng vào $cung',
      1 => 'Cung tháng của tháng $thang âm lịch là $cung',
      2 => 'Ở tháng $thang âm lịch, nhịp tháng chạm cung $cung',
      3 => 'Tháng $thang âm lịch đặt trọng tâm vào cung $cung',
      4 => 'Đi qua tháng $thang âm lịch, nhịp tháng dừng ở cung $cung',
      _ => 'Mạch tháng $thang âm lịch mở ở cung $cung',
    };
  }

  Map<String, Object?> duKienCung(
    TuViCung c, {
    String lopThoiGian = 'nam-xem',
    List<String> hoa = const [],
    String? quanHe,
    int? thangAm,
    String? nhanThang,
  }) => {
    'cung': [ten(c)],
    'sao': [for (final s in chinhTinh(c)) s.ten],
    if (hoa.isNotEmpty) 'hoa': hoa,
    'lopThoiGian': lopThoiGian,
    'phuongDien': mat(c),
    'quanHe': ?quanHe,
    'thangAm': ?thangAm,
    'nhanThang': ?nhanThang,
  };

  /// Câu giới hạn dùng chung, đổi mặt theo cung để tránh lặp
  /// nguyên văn nhiều nhận định.
  String cauGioiHan(TuViCung c) =>
      'Nhận định này chỉ nói khuynh hướng của mặt ${mat(c)} '
      'trong năm, không gắn với một sự kiện hay mốc ngày cụ thể nào.';

  List<NhanDinhOffline> dungLop2() {
    final ds = <NhanDinhOffline>[];
    String maSo(int i) => 'ND-NAM-${i.toString().padLeft(2, '0')}';
    var i = 0;
    String maTiep() => maSo(++i);

    // ND1–2: khung đại hạn.
    final hienTai = dv;
    final cDv = cungDv;
    if (hienTai != null && cDv != null) {
      final namThu = chart.tuoi - hienTai.tuoiBatDau + 1;
      final hoaTaiDv = hoaGocTai(cDv);
      final anNgu = [
        if (cDv.tuanTrung) 'Tuần án ngữ',
        if (cDv.trietLo) 'Triệt án ngữ',
      ];
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.suKien,
          phiaCung(cDv),
          ['DV', for (final h in hoaTaiDv) maHoaGoc(h.$1)],
          duKienCung(cDv, lopThoiGian: 'dai-han'),
          'Năm $namXem nằm trong đại hạn ${hienTai.tuoiBatDau}–'
          '${hienTai.tuoiKetThuc} tuổi tại cung ${ten(cDv)}, khung '
          'mười năm dồn trọng tâm vào mặt ${mat(cDv)}. Cung đại hạn '
          'có ${moTaChinhTinh(cDv)}'
          '${hoaTaiDv.isEmpty ? '' : ', kèm ${hoaTaiDv.map((h) => '${h.$2} ${tenTuHoa[h.$1.index]} gốc').join(', ')}'}'
          '${anNgu.isEmpty ? '' : ', gặp ${anNgu.join(' và ')}'}'
          '${cDv.laThan ? ', Thân cư đúng cung này' : ''}, cho thấy '
          '${cumPhiaCung(cDv)} trong cả khung. Tuổi ${chart.tuoi} '
          'là năm thứ $namThu của khung, '
          '${namThu <= 2
              ? 'đoạn đặt móng cho chặng mười năm'
              : namThu >= 9
              ? 'đoạn cuối của khung, trước khi khung sau mở ra'
              : 'đoạn giữa, việc của khung vào nhịp rõ nhất'}.',
          quanHe: [
            qhLop('Đại hạn', cDv, 'dai-han'),
            ...qhChinhTinh(cDv, 'dai-han'),
            for (final h in hoaTaiDv) ...qhHoa(h.$1, (cDv, h.$2), false),
          ],
          tranChu: 85,
        ),
      );
      final ke = dvKe;
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.khuynhHuong,
          phiaCung(cDv),
          ['DV', if (namChuyenDaiHan && ke != null) 'DV_KE'],
          duKienCung(cDv, lopThoiGian: 'dai-han'),
          namChuyenDaiHan && ke != null
              ? 'Đây là năm chuyển khung: nhịp đại hạn ${ten(cDv)} '
                    'khép dần, khung ${ten(taiChi(ke.chi))} mở ra từ '
                    'tháng sinh nhật âm, trọng tâm dời sang mặt '
                    '${mat(taiChi(ke.chi))}. Đọc năm nay như năm bản '
                    'lề, nửa khép việc khung cũ, nửa đặt móng khung '
                    'mới, đúng hơn đọc như năm thường; tốc độ năm '
                    'chuyển khung cũng không phải chuẩn cho mười năm sau.'
              : 'Đặt năm nay trong khung ${ten(cDv)} trước rồi mới '
                    'nhìn lớp năm: việc thuộc mặt ${mat(cDv)} có xu '
                    'hướng là trục chính, các mặt khác đổi nhịp theo '
                    'trục này. Trục chính đi đều thì cả năm dễ tích '
                    'lũy kết quả nhìn thấy; trục chính vướng thì cảm '
                    'giác vướng lan sang mặt khác dù căn cứ riêng của '
                    'chúng không xấu.',
          quanHe: [
            qhLop('Đại hạn', cDv, 'dai-han'),
            if (namChuyenDaiHan && ke != null)
              qhLop('Đại hạn kế tiếp', taiChi(ke.chi), 'dai-han'),
          ],
          tranChu: 85,
        ),
      );
    } else {
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.suKien,
          PhiaNhanDinhLuanSau.trungTinh,
          ['DV'],
          const {'lopThoiGian': 'dai-han'},
          'Tuổi ${chart.tuoi} của năm $namXem nằm ngoài các chặng '
          'đại hạn engine cấp, bài luận không gán năm nay vào một '
          'khung mười năm cụ thể. Phần đọc vững nhất là lớp năm: '
          'tiểu hạn, lưu niên và dòng chảy lưu hóa của riêng năm '
          '$namXem, các nhận định dưới đây giữ đúng phạm vi đó.',
          quanHe: [
            qhLop('Tiểu hạn', cungTieuHan),
            qhLop('Lưu niên', cungLuuNien),
          ],
          tranChu: 85,
        ),
      );
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.khuynhHuong,
          PhiaNhanDinhLuanSau.trungTinh,
          ['DV', 'TH'],
          duKienCung(cungTieuHan),
          'Khi khung dài chưa có dữ kiện, cách đọc an toàn là coi '
          'năm $namXem như một nhịp riêng: mặt ${mat(cungTieuHan)} '
          'được kích hoạt rõ nhất qua tiểu hạn, mặt còn lại đọc '
          'theo lưu hóa của năm. Khuynh hướng chung gắn với việc '
          'của một năm, không mở rộng thành kết luận cả giai đoạn.',
          quanHe: [
            qhLop('Tiểu hạn', cungTieuHan),
            qhLop('Lưu niên', cungLuuNien),
          ],
          tranChu: 85,
        ),
      );
    }

    // ND3: tiểu hạn. ND4: lưu niên. ND5: chuyển mạch.
    final cTh = cungTieuHan;
    final trungDvTh = cDv != null && cTh.chi == cDv.chi;
    final trungLnTh = cTh.chi == cungLuuNien.chi;
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.suKien,
        phiaCung(cTh),
        ['TH', if (trungDvTh) 'DV', if (trungLnTh) 'LN'],
        duKienCung(cTh),
        'Cung của năm là tiểu hạn ${ten(cTh)}, mặt ${mat(cTh)} '
        'được kích hoạt rõ hơn thường lệ, trên mặt bằng '
        '${moTaChinhTinh(cTh)} tại cung'
        '${trungDvTh ? '; tiểu hạn trùng cung đại hạn, mặt này là trục chính của năm ở cả hai lớp' : ''}'
        '${trungLnTh ? '; tiểu hạn cũng trùng lưu niên, hai lớp năm dồn về một mặt' : ''}. '
        '${cTh.chiCung == 5 ? 'Mặt này chỉ đọc ở nhịp sinh hoạt; có triệu chứng thật thì đi khám thay vì tự suy đoán. ' : ''}'
        '${cauGioiHan(cTh)}',
        quanHe: [
          qhLop('Tiểu hạn', cTh),
          ...qhChinhTinh(cTh),
          if (trungDvTh) qhLop('Đại hạn', cTh, 'dai-han'),
          if (trungLnTh) qhLop('Lưu niên', cTh),
        ],
        tranChu: 90,
      ),
    );
    final cLn = cungLuuNien;
    final (saoLn, anTenLn) = saoLuuTai(cLn);
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.khuynhHuong,
        phiaCung(cLn),
        [
          'LN',
          for (final s in cLn.saoLuu)
            if (saoLuuDongBang.contains(s) && s != 'Thái Tuế') maSaoLuu(s),
        ],
        duKienCung(cLn),
        'Lưu niên năm $namXem rơi cung ${ten(cLn)}, mặt '
        '${mat(cLn)} là trọng tâm bên ngoài của năm, nơi Lưu '
        'Thái Tuế đóng, trên mặt bằng ${moTaChinhTinh(cLn)}'
        '${saoLn.isEmpty ? '' : ', kèm ${saoLn.join(', ')}'}'
        '${anTenLn ? ', mặt đời sống ở đây nhạy cảm hơn thường lệ' : ''}. '
        '${cLn.chi == cTh.chi ? 'Lưu niên trùng tiểu hạn làm trọng tâm năm dồn hẳn về một mặt. ' : 'Đặt cạnh tiểu hạn ${ten(cTh)}, năm nay có hai trọng tâm song song ở lớp trong và lớp ngoài. '}'
        '${cauGioiHan(cLn)}',
        quanHe: [
          qhLop('Lưu niên', cLn),
          qhSao('Thái Tuế', cLn),
          ...qhChinhTinh(cLn),
          for (final s in saoLn) qhSao(s.replaceAll(' lưu', ''), cLn),
          qhLop('Tiểu hạn', cTh),
        ],
        tranChu: 95,
      ),
    );
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.chuyenMach,
        PhiaNhanDinhLuanSau.trungTinh,
        ['LN'],
        {
          'cung': [ten(cTh)],
          'lopThoiGian': 'nam-xem',
        },
        'Từ trọng tâm bên ngoài nhìn vào trong, mạch luận dời về '
        'cung ${ten(cTh)} và mặt ${mat(cTh)}, nơi dòng chảy lưu '
        'hóa dưới đây chạm tới rõ nhất.',
        quanHe: [qhLop('Tiểu hạn', cTh)],
        tranChu: 50,
      ),
    );

    // ND6–8: dòng chảy lưu hóa (hóa gốc khi trùng năm sinh).
    final coLuuHoa = chart.tuHoaLuu.isNotEmpty;
    (TuViCung, String)? dong(TuHoa hoa) =>
        coLuuHoa ? luuHoaTai(hoa) : hoaGocDong(hoa);
    String maDong(TuHoa hoa) => coLuuHoa ? maLuuHoa(hoa) : maHoaGoc(hoa);
    String tenDong(TuHoa hoa) =>
        coLuuHoa ? 'Lưu ${tenTuHoa[hoa.index]}' : '${tenTuHoa[hoa.index]} gốc';

    final loc = dong(TuHoa.loc);
    if (loc != null) {
      final cLocTon = chart.cung
          .where((c) => c.saoLuu.contains('Lộc Tồn'))
          .firstOrNull;
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.khuynhHuong,
          PhiaNhanDinhLuanSau.thuan,
          [maDong(TuHoa.loc), if (cLocTon != null) maSaoLuu('Lộc Tồn')],
          duKienCung(loc.$1, hoa: [tenTuHoa[TuHoa.loc.index]]),
          '${coLuuHoa ? '' : 'Năm xem trùng năm sinh, đọc theo tứ hóa gốc. '}'
          '${tenDong(TuHoa.loc)} rơi cung ${ten(loc.$1)} do '
          '${loc.$2} mang, trên mặt bằng ${moTaChinhTinh(loc.$1)}: '
          'mặt ${mat(loc.$1)} có cửa mở rõ nhất của năm, việc '
          'thuộc mặt này có xu hướng thuận tay hơn mặt bằng gần đây'
          '${cLocTon != null ? '; Lộc Tồn lưu tại cung ${ten(cLocTon)} đỡ thêm mặt ${mat(cLocTon)}' : ''}. '
          'Nhận định nói khuynh hướng dòng việc, không nói một '
          'kết quả cụ thể nào.',
          quanHe: [
            ...qhHoa(TuHoa.loc, loc, coLuuHoa),
            ...qhChinhTinh(loc.$1),
            if (cLocTon != null) qhSao('Lộc Tồn', cLocTon),
          ],
          tranChu: coLuuHoa ? 90 : 100,
        ),
      );
    }
    final quyen = dong(TuHoa.quyen);
    final khoa = dong(TuHoa.khoa);
    if (quyen != null && khoa != null) {
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.khuynhHuong,
          PhiaNhanDinhLuanSau.thuan,
          [maDong(TuHoa.quyen), maDong(TuHoa.khoa)],
          {
            'cung': [ten(quyen.$1), ten(khoa.$1)],
            'hoa': [tenTuHoa[TuHoa.quyen.index], tenTuHoa[TuHoa.khoa.index]],
            'lopThoiGian': 'nam-xem',
          },
          '${tenDong(TuHoa.quyen)} rơi cung ${ten(quyen.$1)} do '
          '${quyen.$2} mang, quyền quyết định ở mặt '
          '${mat(quyen.$1)} nặng hơn thường lệ; '
          '${tenDong(TuHoa.khoa)} rơi cung ${ten(khoa.$1)} do '
          '${khoa.$2} mang, đỡ mặt ${mat(khoa.$1)} ở danh tiếng '
          'và giấy tờ. Hai điểm đỡ này hiện rõ hơn khi việc thuộc '
          'hai mặt đó có mốc quyết định cụ thể; việc để trôi thì '
          'nhịp quyết định dễ bị người khác lấy mất.',
          quanHe: [
            ...qhHoa(TuHoa.quyen, quyen, coLuuHoa),
            ...qhHoa(TuHoa.khoa, khoa, coLuuHoa),
          ],
          tranChu: 90,
        ),
      );
    }
    final ky = dong(TuHoa.ky);
    if (ky != null) {
      final (saoKy, anTenKy) = saoLuuTai(ky.$1);
      ds.add(
        nd(
          maTiep(),
          LoaiNhanDinhLuanSau.khuynhHuong,
          PhiaNhanDinhLuanSau.vuong,
          [
            maDong(TuHoa.ky),
            for (final s in ky.$1.saoLuu)
              if (saoLuuDongBang.contains(s) && s != 'Thái Tuế') maSaoLuu(s),
          ],
          duKienCung(ky.$1, hoa: [tenTuHoa[TuHoa.ky.index]]),
          'Chiều ngược lại, ${tenDong(TuHoa.ky)} rơi cung '
          '${ten(ky.$1)} do ${ky.$2} mang, trên mặt bằng '
          '${moTaChinhTinh(ky.$1)}'
          '${saoKy.isEmpty ? '' : ', kèm ${saoKy.join(', ')}'}'
          '${anTenKy ? ', mặt đời sống ở đây nhạy cảm hơn thường lệ' : ''}. '
          'Mặt ${mat(ky.$1)} là điểm vướng rõ nhất của năm: khúc '
          'mắc nhỏ để dồn lâu dễ thành lớn hơn bản chất, nhịp việc '
          'ở mặt này chậm và nhạy hơn các mặt còn lại'
          '${ky.$1.chiCung == 5 ? '; bài luận chỉ đọc mặt này ở nhịp sinh hoạt, có triệu chứng thật thì đi khám thay vì tự suy đoán' : ''}.',
          quanHe: [
            ...qhHoa(TuHoa.ky, ky, coLuuHoa),
            ...qhChinhTinh(ky.$1),
            for (final s in saoKy) qhSao(s.replaceAll(' lưu', ''), ky.$1),
          ],
          tranChu: 100,
        ),
      );
    }

    // ND9: phương diện động nhất theo số tín hiệu chạm cung.
    final diemCung = <int, int>{};
    void cham(TuViCung c, int diem) =>
        diemCung[c.chi] = (diemCung[c.chi] ?? 0) + diem;
    cham(cTh, 2);
    cham(cLn, 2);
    if (cDv != null) cham(cDv, 1);
    for (final hoa in TuHoa.values) {
      final d = dong(hoa);
      if (d != null) cham(d.$1, 1);
    }
    final cungDong = chart.cung.reduce(
      (a, b) => (diemCung[b.chi] ?? 0) > (diemCung[a.chi] ?? 0) ? b : a,
    );
    final maDongCung = <String>[
      if (cungDong.chi == cTh.chi) 'TH',
      if (cungDong.chi == cLn.chi) 'LN',
      if (cDv != null && cungDong.chi == cDv.chi) 'DV',
      for (final hoa in TuHoa.values)
        if (dong(hoa)?.$1.chi == cungDong.chi) maDong(hoa),
    ];
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.khuynhHuong,
        phiaCung(cungDong),
        maDongCung.isEmpty ? ['TH'] : maDongCung,
        duKienCung(cungDong),
        'Phương diện động nhất của năm là mặt ${mat(cungDong)} '
        'gắn với cung ${ten(cungDong)}, nơi nhiều lớp vận cùng '
        'chạm nhất, trên mặt bằng ${moTaChinhTinh(cungDong)}. '
        'Khi một mặt vừa là trọng tâm vừa có hai phía, cách đọc '
        'đúng là tách phần thuận và phần vướng trong cùng một '
        'việc, không gộp thành tốt hẳn hay xấu hẳn; mặt không có '
        'tín hiệu riêng, bài này không liệt kê thêm.',
        quanHe: [
          if (cungDong.chi == cTh.chi) qhLop('Tiểu hạn', cungDong),
          if (cungDong.chi == cLn.chi) qhLop('Lưu niên', cungDong),
          if (cDv != null && cungDong.chi == cDv.chi)
            qhLop('Đại hạn', cungDong, 'dai-han'),
          for (final hoa in TuHoa.values)
            if (dong(hoa)?.$1.chi == cungDong.chi)
              ...qhHoa(hoa, dong(hoa)!, coLuuHoa),
          ...qhChinhTinh(cungDong),
        ],
        tranChu: 85,
      ),
    );

    // ND10: nhịp tháng + câu giải thích lớp nhỏ khi ngược chiều.
    final phanBo = ketQua.phanBoNhan;
    final noiBat = ketQua.thangNoiBat;
    final namVuong = ky != null && phiaCung(ky.$1) == PhiaNhanDinhLuanSau.vuong;
    final thangNguoc = ketQua.thangChinh.where(
      (t) => TuViLuanSauThang.canCauGiaiThichLopNho(
        t.nhan,
        ketLuanNamVuong: namVuong,
      ),
    );
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.dieuKienDoiChieu,
        PhiaNhanDinhLuanSau.trungTinh,
        [
          for (final t in noiBat.take(2))
            'NGUYET_${t.thang.toString().padLeft(2, '0')}',
          if (noiBat.isEmpty) 'NGUYET_01',
        ],
        {
          'lopThoiGian': 'nam-xem',
          'trangThai': ketQua.namItDiemNhan
              ? 'nam-it-diem-nhan'
              : 'co-diem-nhan',
        },
        ketQua.namItDiemNhan
            ? 'Nhịp tháng năm $namXem phẳng hơn thường lệ, đây là '
                  'năm ít điểm nhấn tháng: ${phanBo[NhanThang.thuan]} '
                  'tháng Thuận, ${phanBo[NhanThang.thuanNhungVuong]} '
                  'tháng Thuận nhưng vướng, ${phanBo[NhanThang.yen]} '
                  'tháng Yên, ${phanBo[NhanThang.canThanTrong]} tháng '
                  'Cần thận trọng. Năm phẳng không có nghĩa năm '
                  'trống; điểm động dồn ở lớp năm nhiều hơn từng tháng.'
            : 'Mười hai tháng gồm ${phanBo[NhanThang.thuan]} tháng '
                  'Thuận, ${phanBo[NhanThang.thuanNhungVuong]} tháng '
                  'Thuận nhưng vướng, ${phanBo[NhanThang.yen]} tháng '
                  'Yên, ${phanBo[NhanThang.canThanTrong]} tháng Cần '
                  'thận trọng; tháng nổi bật là '
                  '${noiBat.map((t) => 'tháng ${t.thang}').join(', ')}. '
                  '${thangNguoc.isEmpty ? 'Nhãn tháng đi cùng chiều kết luận năm, không tháng nào ngược hẳn mạch chung. ' : 'Tháng ${thangNguoc.first.thang} nhãn ${thangNguoc.first.nhan.nhan} ngược chiều kết luận năm; đó là lớp nhỏ trong mặt bằng lớp lớn, một tháng lệch nhịp không đổi trục cả năm. '}'
                  'Tháng Yên viết ngắn là có chủ ý: không gán ý nghĩa '
                  'cho tháng không kích hoạt.',
        quanHe: [
          for (final t
              in (noiBat.isEmpty ? ketQua.thangChinh.take(1) : noiBat.take(2)))
            QuanHeCauTruc('Cung tháng', 'tại', t.tenCung, 'thang-am'),
        ],
        tranChu: 90,
      ),
    );

    // ND11: điều kiện đối chiếu tổng. ND12: gợi ý đóng băng.
    final cungThuan = loc?.$1 ?? cTh;
    final cungVuong = ky?.$1 ?? cLn;
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.dieuKienDoiChieu,
        PhiaNhanDinhLuanSau.trungTinh,
        [maDong(TuHoa.loc), maDong(TuHoa.ky)],
        {
          'cung': [ten(cungThuan), ten(cungVuong)],
          'lopThoiGian': 'nam-xem',
        },
        'Điểm căng nhất của năm nằm ở nhịp giữa mặt '
        '${mat(cungThuan)} đang được đỡ và mặt ${mat(cungVuong)} '
        'đang nhạy cảm. Phần thuận chạy nhanh trong khi mặt nhạy '
        'cảm bị bỏ quên thì kết quả cuối năm dễ bị trừ ngược; khi '
        'hai mặt cùng được tính trong một quyết định, năm này '
        'tích lũy được cả kết quả lẫn vị thế. Đó là điều kiện đối '
        'chiếu của bài, không phải một mốc sự kiện riêng.',
        quanHe: [
          if (loc != null) ...qhHoa(TuHoa.loc, loc, coLuuHoa),
          if (ky != null) ...qhHoa(TuHoa.ky, ky, coLuuHoa),
          if (loc == null) qhLop('Tiểu hạn', cungThuan),
          if (ky == null) qhLop('Lưu niên', cungVuong),
        ],
        tranChu: 95,
      ),
    );
    final maGoiY = switch (cungVuong.chiCung) {
      5 => 'GY-04',
      2 || 11 || 1 => 'GY-03',
      4 || 8 || 9 => 'GY-02',
      _ => 'GY-01',
    };
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.goiYNguyenTac,
        PhiaNhanDinhLuanSau.trungTinh,
        const [],
        const {'lopThoiGian': 'nam-xem'},
        GoiYLuanSau.theoMa(maGoiY)!.noiDung,
        maMe: maSo(i - 1),
        maGoiY: maGoiY,
        tranChu: 20,
      ),
    );
    return ds;
  }

  /// Cụm kích hoạt đọc trong văn tháng: giữ tên nêu được, ẩn
  /// tên sao nhạy cảm thành cụm mặt đời sống.
  String cumKichHoat(HoSoThang t) {
    final cum = <String>[];
    var anTen = false;
    for (final k in t.kichHoat) {
      if (k.loai == LoaiKichHoat.saoLuu &&
          _saoLuuAnTen.any((s) => k.ten == '$s lưu')) {
        anTen = true;
      } else {
        cum.add(
          k.taiCungThang
              ? '${k.ten} tại cung tháng'
              : '${k.ten} xung chiếu từ cung ${k.tenCungDong}',
        );
      }
    }
    if (anTen) cum.add('mặt đời sống nhạy cảm hơn thường lệ tại cung tháng');
    return cum.join(', ');
  }

  String cumTrungLop(HoSoThang t) {
    final lop = [
      if (t.trungTieuHan) 'trùng tiểu hạn của năm',
      if (t.trungDaiHan) 'trùng đại hạn tại tháng này',
      if (t.trungLuuNien) 'trùng lưu niên của năm',
    ];
    return lop.isEmpty ? '' : ', ${lop.join(', ')}';
  }

  String goiYChoThang(HoSoThang t) => switch (t.chiCung) {
    5 => 'GY-04',
    2 || 11 || 1 => 'GY-03',
    4 || 8 || 9 => 'GY-02',
    _ => t.nhan == NhanThang.canThanTrong ? 'GY-01' : 'GY-05',
  };

  List<NhanDinhOffline> dungNhanDinhThangNoiBat(HoSoThang t) {
    final khoa = 'T${t.thang.toString().padLeft(2, '0')}';
    String maSo(int i) => 'ND-$khoa-${i.toString().padLeft(2, '0')}';
    final cung = taiChi(t.chi);
    final ds = <NhanDinhOffline>[];
    var i = 0;
    String maTiep() => maSo(++i);

    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.suKien,
        switch (t.nhan) {
          NhanThang.thuan => PhiaNhanDinhLuanSau.thuan,
          NhanThang.canThanTrong => PhiaNhanDinhLuanSau.vuong,
          _ => PhiaNhanDinhLuanSau.trungTinh,
        },
        t.maCanCu
            .where((m) => !m.startsWith('SL_') && !m.startsWith('LH_'))
            .toList(),
        duKienCung(cung, thangAm: t.thang, nhanThang: t.nhan.nhan),
        '${moThang(t)}${cumTrungLop(t)}, chạm mặt ${mat(cung)}, '
        'mặt bằng '
        '${t.chinhTinhTaiCung.isEmpty ? 'vô chính diệu, đọc cùng cung xung chiếu ${t.tenCungXungChieu}' : t.chinhTinhTaiCung.join(', ')}.',
        quanHe: [
          QuanHeCauTruc('Cung tháng', 'tại', t.tenCung, 'thang-am'),
          ...qhChinhTinh(cung, 'thang-am'),
          if (t.trungTieuHan) qhLop('Tiểu hạn', cung),
          if (t.trungDaiHan) qhLop('Đại hạn', cung, 'dai-han'),
          if (t.trungLuuNien) qhLop('Lưu niên', cung),
        ],
        tranChu: 55,
      ),
    );

    String rutCum(String cum) => cum
        .replaceAll(' tại cung tháng trùng lớp vận hạn', ' trùng lớp vận')
        .replaceAll(' tại cung tháng', '')
        .replaceAll(' xung chiếu cung tháng', ' xung chiếu');
    String cumDau(List<String> ds) => ds.take(2).map(rutCum).join('; ');
    final cumChinh = switch (t.nhan) {
      NhanThang.thuan => cumDau(t.canCuThuan),
      NhanThang.canThanTrong => cumDau(t.canCuVuong),
      NhanThang.thuanNhungVuong =>
        'phía thuận có ${rutCum(t.canCuThuan.first)}, phía vướng '
            'có ${rutCum(t.canCuVuong.first)}',
      NhanThang.yen =>
        'kích hoạt ${cumKichHoat(t)} là trung tính, không phía rõ',
    };
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.khuynhHuong,
        switch (t.nhan) {
          NhanThang.thuan => PhiaNhanDinhLuanSau.thuan,
          NhanThang.canThanTrong => PhiaNhanDinhLuanSau.vuong,
          _ => PhiaNhanDinhLuanSau.trungTinh,
        },
        [
          'NGUYET_${t.thang.toString().padLeft(2, '0')}',
          for (final k in t.kichHoat) k.maCanCu,
        ],
        duKienCung(
          cung,
          thangAm: t.thang,
          nhanThang: t.nhan.nhan,
          hoa: [
            for (final k in t.kichHoat)
              if (k.hoa != null) tenTuHoa[k.hoa!.index],
          ],
        ),
        'Căn cứ của nhãn ${t.nhan.nhan}: $cumChinh. '
        'Mặt ${mat(cung)} trong tháng này ${switch (t.nhan) {
          NhanThang.thuan => 'có xu hướng thuận hơn mặt bằng năm, việc thuộc mặt này dễ vào nhịp',
          NhanThang.canThanTrong => 'nhạy cảm hơn thường lệ, nhịp việc dễ có đoạn chậm',
          NhanThang.thuanNhungVuong => 'vừa có điểm đỡ vừa có chỗ vướng, hai mặt không triệt tiêu nhau',
          NhanThang.yen => 'động ở nhịp thay đổi hơn là nghiêng hẳn thuận hay vướng',
        }}'
        '${t.chiCung == 5 ? '; chỉ đọc nhịp sinh hoạt, có triệu chứng thật thì đi khám' : ''}.'
        '${t.caHaiPhia ? '' : ' Khuynh hướng này gắn với cả tháng, không gắn với một ngày riêng lẻ nào.'}',
        quanHe: [
          QuanHeCauTruc('Cung tháng', 'tại', t.tenCung, 'thang-am'),
          for (final k in t.kichHoat) ...qhKichHoat(k, cung),
        ],
        tranChu: 80,
      ),
    );

    // Nhận định điều kiện luôn có để tháng nổi bật đủ 80–140
    // chữ kể cả mẫu mở ngắn: hai phía thì giữ cả hai, một
    // phía rõ thì nói rõ phía còn lại không căn cứ riêng.
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.dieuKienDoiChieu,
        PhiaNhanDinhLuanSau.trungTinh,
        [
          'NGUYET_${t.thang.toString().padLeft(2, '0')}',
          for (final k in t.kichHoat) k.maCanCu,
        ],
        duKienCung(cung, thangAm: t.thang, nhanThang: t.nhan.nhan),
        t.caHaiPhia
            ? 'Chỉ nhìn phía thuận thì tháng dễ bị đọc quá tay, chỉ '
                  'nhìn phía vướng thì bỏ mất điểm đỡ thật; giữ cả hai '
                  'phía trong một quyết định là cách đọc khớp căn cứ.'
            : 'Tháng này đọc theo một phía rõ trong hồ sơ kích hoạt; '
                  'phía còn lại không có căn cứ riêng, bài luận không '
                  'gán thêm ý nghĩa cho phần không có dữ kiện.',
        quanHe: [QuanHeCauTruc('Cung tháng', 'tại', t.tenCung, 'thang-am')],
        tranChu: 45,
      ),
    );

    final maGoiY = goiYChoThang(t);
    ds.add(
      nd(
        maTiep(),
        LoaiNhanDinhLuanSau.goiYNguyenTac,
        PhiaNhanDinhLuanSau.trungTinh,
        const [],
        {'thangAm': t.thang, 'lopThoiGian': 'thang-am'},
        GoiYLuanSau.theoMa(maGoiY)!.noiDung,
        maMe: maSo(i - 1),
        maGoiY: maGoiY,
        tranChu: 20,
      ),
    );
    return ds;
  }

  /// Văn tháng thường 1–2 câu, không gửi AI.
  String vanThangThuong(HoSoThang t) {
    final cung = taiChi(t.chi);
    final mo = moThang(t);
    if (t.soKichHoat == 0 && !t.coTrungLop) {
      return '$mo, không kích hoạt độc lập nào chạm tới'
          '${t.chinhTinhTaiCung.isEmpty ? '' : ' trên mặt bằng ${t.chinhTinhTaiCung.join(', ')}'}. '
          'Mặt ${mat(cung)} nhịp đều trong tháng này; tháng phẳng, '
          'không có điểm nhấn riêng trong mạch năm.';
    }
    final cum = cumKichHoat(t);
    return '$mo${cumTrungLop(t)}${cum.isEmpty ? '' : ', có $cum'}. '
        'Nhãn ${t.nhan.nhan} nói mặt ${mat(cung)} '
        '${switch (t.nhan) {
          NhanThang.thuan => 'có điểm đỡ nhẹ hơn mặt bằng năm trong tháng này',
          NhanThang.canThanTrong => 'nhạy cảm hơn thường lệ trong tháng này, nhãn này không phải dự báo sự kiện',
          NhanThang.thuanNhungVuong => 'vừa có điểm đỡ vừa có chỗ vướng trong tháng này',
          NhanThang.yen => 'động ở nhịp thay đổi, không phía thuận hay vướng rõ',
        }}'
        '${t.chiCung == 5 ? '; chỉ đọc nhịp sinh hoạt, có triệu chứng thật thì đi khám' : ''}.';
  }

  List<String> canCuViSao(HoSoThang t) {
    final cung = taiChi(t.chi);
    return [
      'Tháng ${t.thang} âm lịch${t.laThangNhuan ? ' nhuận' : ''} rơi vào '
          'cung ${t.tenCung} (chi ${tenChi[t.chi]}) theo lưu nguyệt '
          'Tân Biên cách 1${t.laThangNhuan ? ', chung cung với tháng ${t.thang} chính' : ''}.',
      t.chinhTinhTaiCung.isEmpty
          ? 'Cung tháng vô chính diệu; cung xung chiếu là '
                '${t.tenCungXungChieu}, chỉ là bối cảnh đọc kèm.'
          : 'Chính tinh tại cung tháng: ${t.chinhTinhTaiCung.join(', ')}; '
                'cung xung chiếu là ${t.tenCungXungChieu}.',
      if (t.trungTieuHan) 'Cung tháng trùng cung tiểu hạn của năm $namXem.',
      if (t.trungDaiHan)
        'Cung tháng trùng cung đại hạn tại tháng này'
            '${t.tenCungDaiHan == null ? '' : ' (đại hạn ${t.tenCungDaiHan}, tuổi ${t.tuoiTaiThang})'}.',
      if (t.trungLuuNien) 'Cung tháng trùng cung lưu niên của năm $namXem.',
      for (final k in t.kichHoat)
        k.loai == LoaiKichHoat.tuHoaLuu
            ? '${k.saoMangHoa} mang ${k.ten} năm $namXem đóng cung '
                  '${k.tenCungDong}${k.taiCungThang ? ', đúng cung tháng' : ', xung chiếu cung tháng'}.'
            : '${k.ten} năm $namXem đóng tại cung tháng ${t.tenCung}.',
      if (t.saoLuuTaiCung.isNotEmpty)
        'Sao lưu của năm tại cung tháng: ${t.saoLuuTaiCung.join(', ')}.',
      if (t.canCuThuan.isNotEmpty)
        'Căn cứ phía thuận: ${t.canCuThuan.join('; ')}.',
      if (t.canCuVuong.isNotEmpty)
        'Căn cứ phía vướng: ${t.canCuVuong.join('; ')}.',
      'Hạng kích hoạt của tháng trong năm: ${t.hang}/12'
          '${t.noiBat ? ', thuộc nhóm tháng nổi bật viết đoạn dài' : ''}; '
          'mặt đời sống của cung là ${mat(cung)}.',
    ];
  }

  List<ThangOffline> dungThang() => [
    for (final t in ketQua.theThang)
      if (t.laThangNhuan)
        ThangOffline(
          hoSo: t,
          nhanDinh: const [],
          noiDung:
              'Tháng nhuận chung cung ${t.tenCung} với tháng '
              '${t.thang} chính, đọc cùng nhịp và cùng nhãn '
              '${t.nhan.nhan} của tháng đó. Bài luận không tách '
              'tháng nhuận thành một kết luận riêng, vì quy ước '
              'lưu nguyệt của app dùng chung một cung tháng cho '
              'cả hai.',
          canCuViSao: canCuViSao(t),
        )
      else if (t.noiBat)
        () {
          final ndThang = dungNhanDinhThangNoiBat(t);
          return ThangOffline(
            hoSo: t,
            nhanDinh: ndThang,
            noiDung: ndThang.map((n) => n.noiDung).join(' '),
            canCuViSao: canCuViSao(t),
          );
        }()
      else
        ThangOffline(
          hoSo: t,
          nhanDinh: const [],
          noiDung: vanThangThuong(t),
          canCuViSao: canCuViSao(t),
        ),
  ];

  List<NhanDinhOffline> dungLop1() {
    final cDv = cungDv;
    final loc = chart.tuHoaLuu.isEmpty
        ? hoaGocDong(TuHoa.loc)
        : luuHoaTai(TuHoa.loc);
    final ky = chart.tuHoaLuu.isEmpty
        ? hoaGocDong(TuHoa.ky)
        : luuHoaTai(TuHoa.ky);
    final noiBat = ketQua.thangNoiBat;
    return [
      nd(
        'ND-NHIN-01',
        LoaiNhanDinhLuanSau.khuynhHuong,
        PhiaNhanDinhLuanSau.trungTinh,
        ['DV', 'TH'],
        duKienCung(cungTieuHan),
        cDv != null
            ? 'Mạch chính năm $namXem nằm trong khung đại hạn '
                  '${ten(cDv)}, mặt ${mat(cDv)} là trục dài hạn; lớp '
                  'năm kích hoạt rõ nhất mặt ${mat(cungTieuHan)} qua '
                  'tiểu hạn ${ten(cungTieuHan)}.'
            : 'Mạch chính năm $namXem đọc theo lớp năm: tiểu hạn '
                  '${ten(cungTieuHan)} kích hoạt mặt '
                  '${mat(cungTieuHan)}, lưu niên ${ten(cungLuuNien)} '
                  'là trọng tâm bên ngoài.',
        quanHe: [
          if (cDv != null) qhLop('Đại hạn', cDv, 'dai-han'),
          qhLop('Tiểu hạn', cungTieuHan),
          qhLop('Lưu niên', cungLuuNien),
        ],
        tranChu: 50,
      ),
      nd(
        'ND-NHIN-02',
        LoaiNhanDinhLuanSau.khuynhHuong,
        PhiaNhanDinhLuanSau.trungTinh,
        [
          if (loc != null)
            chart.tuHoaLuu.isEmpty ? maHoaGoc(TuHoa.loc) : maLuuHoa(TuHoa.loc),
          if (ky != null)
            chart.tuHoaLuu.isEmpty ? maHoaGoc(TuHoa.ky) : maLuuHoa(TuHoa.ky),
        ],
        {
          'cung': [if (loc != null) ten(loc.$1), if (ky != null) ten(ky.$1)],
          'lopThoiGian': 'nam-xem',
        },
        loc != null && ky != null
            ? 'Điểm đỡ rõ nhất ở mặt ${mat(loc.$1)} gắn cung '
                  '${ten(loc.$1)}; mặt nhạy cảm nhất là ${mat(ky.$1)} '
                  'gắn cung ${ten(ky.$1)}. Hai mặt cùng hiện, kết '
                  'luận đúng là cân hai phía kèm điều kiện.'
            : 'Điểm đỡ và điểm vướng phân bố theo tiểu hạn và lưu '
                  'niên, không dồn một dòng chảy duy nhất; kết luận '
                  'đúng là cân hai phía kèm điều kiện.',
        quanHe: [
          if (loc != null) ...qhHoa(TuHoa.loc, loc, chart.tuHoaLuu.isNotEmpty),
          if (ky != null) ...qhHoa(TuHoa.ky, ky, chart.tuHoaLuu.isNotEmpty),
        ],
        tranChu: 50,
      ),
      nd(
        'ND-NHIN-03',
        LoaiNhanDinhLuanSau.dieuKienDoiChieu,
        PhiaNhanDinhLuanSau.trungTinh,
        [
          for (final t in noiBat.take(2))
            'NGUYET_${t.thang.toString().padLeft(2, '0')}',
          if (noiBat.isEmpty) 'NGUYET_01',
        ],
        {'lopThoiGian': 'nam-xem'},
        noiBat.isEmpty
            ? 'Nhịp tháng của năm phẳng, không tháng nào đủ kích '
                  'hoạt thành điểm nhấn riêng; phần động nằm ở lớp '
                  'năm nhiều hơn từng tháng.'
            : 'Tháng nổi bật là '
                  '${noiBat.map((t) => 'tháng ${t.thang} (${t.tenCung}, ${t.nhan.nhan})').join(', ')}'
                  '${ketQua.namItDiemNhan ? '; năm ít điểm nhấn tháng, bài viết dài tối đa hai tháng' : ''}. '
                  'Tháng còn lại là mặt bằng để đặt điểm nhấn vào '
                  'đúng tỉ lệ năm.',
        quanHe: [
          for (final t in (noiBat.isEmpty ? ketQua.thangChinh.take(1) : noiBat))
            QuanHeCauTruc('Cung tháng', 'tại', t.tenCung, 'thang-am'),
        ],
        tranChu: 55,
      ),
    ];
  }

  HoSoThang thangThuanNhat() {
    final chinh = ketQua.thangChinh;
    for (final nhan in [
      NhanThang.thuan,
      NhanThang.thuanNhungVuong,
      NhanThang.yen,
      NhanThang.canThanTrong,
    ]) {
      final ung = chinh.where((t) => t.nhan == nhan).toList()
        ..sort((a, b) => a.hang.compareTo(b.hang));
      if (ung.isNotEmpty) return ung.first;
    }
    return chinh.first;
  }

  HoSoThang thangCanChuY() {
    final chinh = ketQua.thangChinh;
    for (final nhan in [
      NhanThang.canThanTrong,
      NhanThang.thuanNhungVuong,
      NhanThang.yen,
      NhanThang.thuan,
    ]) {
      final ung = chinh.where((t) => t.nhan == nhan).toList()
        ..sort((a, b) => a.hang.compareTo(b.hang));
      if (ung.isNotEmpty) return ung.first;
    }
    return chinh.first;
  }

  BaiLuanSauOffline chay() {
    dangKyMa();
    final lop1 = dungLop1();
    final lop2 = dungLop2();
    final thang = dungThang();
    final danY = DanYLuanSau(
      namXem: namXem,
      quyUocPhai: quyUocLuanSauThang,
      lop2: [for (final n in lop2) n.danY],
      thangNoiBat: {
        for (final t in thang)
          if (t.nhanDinh.isNotEmpty)
            'T${t.hoSo.thang.toString().padLeft(2, '0')}': [
              for (final n in t.nhanDinh) n.danY,
            ],
      },
    );

    // Tự kiểm toàn bộ bằng đúng validator của bản AI.
    final loi = <String>[];
    loi.addAll(DanYLuanSauKiem.kiemDanY(danY).map((e) => 'dan-y:$e'));
    void kiemNhom(String tenNhom, List<NhanDinhOffline> nhom) {
      final kq = ValidatorLuanSau.kiemMuc(
        [for (final n in nhom) n.mucKiem],
        [for (final n in nhom) n.danY],
      );
      loi.addAll(kq.loi.map((e) => '$tenNhom:$e'));
    }

    kiemNhom('lop1', lop1);
    kiemNhom('lop2', lop2);
    for (final t in thang) {
      if (t.nhanDinh.isNotEmpty) {
        kiemNhom('thang-${t.hoSo.thang}', t.nhanDinh);
      }
    }
    // Mã lạ: mọi mã căn cứ dùng trong dàn ý/lớp 1 phải truy
    // được trong bảng mã.
    final maDung = <String>{
      for (final n in [...lop1, ...lop2]) ...n.danY.maCanCu,
      for (final t in thang)
        for (final n in t.nhanDinh) ...n.danY.maCanCu,
    };
    for (final ma in maDung) {
      if (!bangMa.containsKey(ma)) loi.add('ma-la:$ma');
    }
    // Khuôn mở tháng ≤2 lần/bài (12 tháng chính; thẻ nhuận
    // văn riêng không tính) + văn tháng thường/nhuận qua cùng
    // kiểm phán chắc/khuyên như nhận định dàn ý (chặn C5).
    loi.addAll(
      ValidatorLuanSau.kiemKhuonMoThang([
        for (final t in thang)
          if (!t.hoSo.laThangNhuan) t.noiDung,
      ]).map((e) => 'khuon:$e'),
    );
    for (final t in thang) {
      if (t.nhanDinh.isEmpty) {
        loi.addAll(
          ValidatorLuanSau.kiemVanThuong(t.noiDung)
              .map((e) => 'thang-${t.hoSo.thang}:$e'),
        );
      }
    }

    final tThuan = thangThuanNhat();
    final tChuY = thangCanChuY();
    final cDv = cungDv;
    var cauKhuynh =
        'Năm $namXem: trục chính mặt ${cDv == null ? mat(cungTieuHan) : mat(cDv)}, '
        'tháng nổi bật ${ketQua.thangNoiBat.map((t) => t.thang).join(', ')}.';
    if (cauKhuynh.length > 90) {
      cauKhuynh =
          'Năm $namXem: trục chính cung ${cDv == null ? ten(cungTieuHan) : ten(cDv)}, '
          'đọc cân hai phía theo tháng.';
    }
    if (cauKhuynh.length > 90) {
      cauKhuynh = 'Năm $namXem: đọc cân hai phía, điểm nhấn ở tháng nổi bật.';
    }

    return BaiLuanSauOffline(
      namXem: namXem,
      ketQuaThang: ketQua,
      cauKhuynhHuong: cauKhuynh,
      thuanNhat:
          'tháng ${tThuan.thang} · ${tThuan.tenCung} · ${tThuan.nhan.nhan}',
      nhanThuanNhat: tThuan.nhan == NhanThang.thuan ? 'Thuận nhất' : 'Đỡ nhất',
      canChuY: 'tháng ${tChuY.thang} · ${tChuY.tenCung} · ${tChuY.nhan.nhan}',
      quyUoc:
          '$quyUocLuanSauThang · tháng nhuận chung cung '
          'với tháng chính',
      lop1: lop1,
      lop2: lop2,
      thang: thang,
      danY: danY,
      bangMaCanCu: Map.unmodifiable(bangMa),
      loiKiem: loi,
    );
  }
}
