import 'package:vnlunar/vnlunar.dart';

import '../ai/tuvi_ai_an_toan.dart';
import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';
import '../model/tuvi_input.dart';

/// Logic thuần thuật toán tháng của luận sâu mức A (thiết kế luận
/// văn chương phase 1, bản chốt 15/12/2026 mục 3/5/6).
///
/// Engine quyết sự kiện, thứ hạng và nhãn; lớp viết/AI chỉ chọn
/// cách nói. Không điểm cát hung một con số: mỗi tháng là một hồ
/// sơ sự kiện rời rạc (kích hoạt độc lập, trùng lớp, phía
/// thuận/vướng), xếp hạng từ điển theo khóa cố định, trần cứng 4
/// tháng nổi bật, nhãn mô tả sự hiện diện căn cứ kèm câu lý do.
///
/// Lưu nguyệt giữ Tân Biên cách 1 như engine hiện tại
/// ([TuViCung.thangTieuVan]); không tứ hóa lưu nguyệt, không phi
/// hóa. Tam phương chỉ là bối cảnh văn, không tính kích hoạt —
/// kích hoạt chỉ xét tại cung tháng hoặc xung chiếu của nó (sao
/// lưu chỉ tại cung tháng).

/// Nhãn khuynh hướng tháng — mô tả hiện diện căn cứ, không phải điểm.
enum NhanThang {
  thuan('Thuận', 'T'),
  thuanNhungVuong('Thuận nhưng vướng', 'V'),
  yen('Yên', 'Y'),
  canThanTrong('Cần thận trọng', '!');

  const NhanThang(this.nhan, this.kyTu);

  /// Nhãn đầy đủ hiện ở thẻ tháng.
  final String nhan;

  /// Ký tự một chữ cho dải nhịp thu gọn.
  final String kyTu;
}

/// Loại kích hoạt độc lập của tháng.
enum LoaiKichHoat { tuHoaLuu, saoLuu }

/// Một kích hoạt độc lập chạm tháng.
class KichHoatThang {
  const KichHoatThang({
    required this.loai,
    required this.ten,
    required this.taiCungThang,
    required this.tenCungDong,
    this.saoMangHoa,
    this.hoa,
  });

  final LoaiKichHoat loai;

  /// Tên hiển thị: "Lưu Hóa Lộc", "Kình Dương lưu"…
  final String ten;

  /// true = đóng tại cung tháng, false = xung chiếu cung tháng
  /// (chỉ tứ hóa lưu mới tính xung chiếu).
  final bool taiCungThang;

  /// Cung chức năng nơi kích hoạt đóng thật.
  final String tenCungDong;

  /// Sao mang lưu hóa (chỉ [LoaiKichHoat.tuHoaLuu]).
  final String? saoMangHoa;

  /// Loại lưu hóa (chỉ [LoaiKichHoat.tuHoaLuu]).
  final TuHoa? hoa;

  /// Mã căn cứ mục 5 thiết kế: `LH_*` lưu hóa, `SL_*` sao lưu.
  String get maCanCu => switch (loai) {
    LoaiKichHoat.tuHoaLuu => 'LH_${hoa!.name.toUpperCase()}',
    LoaiKichHoat.saoLuu => 'SL_${_maSaoLuu(ten)}',
  };

  /// Mã ASCII không dấu (`SL_KINH_DUONG`) để khớp regex mã căn
  /// cứ của dàn ý/validator làn AI; tên có dấu giữ ở [ten] cho
  /// tầng Vì sao.
  static String _maSaoLuu(String ten) =>
      chuanHoa(ten.replaceAll(' lưu', ''))
          .trim()
          .replaceAll(' ', '_')
          .toUpperCase();
}

/// Hồ sơ sự kiện của một tháng âm trong năm xem.
class HoSoThang {
  const HoSoThang({
    required this.thang,
    required this.laThangNhuan,
    required this.chi,
    required this.chiCung,
    required this.tenCung,
    required this.tenCungXungChieu,
    required this.kichHoat,
    required this.trungTieuHan,
    required this.trungDaiHan,
    required this.trungLuuNien,
    required this.tuoiTaiThang,
    required this.tenCungDaiHan,
    required this.canCuThuan,
    required this.canCuVuong,
    required this.nhan,
    required this.cauLyDo,
    required this.hang,
    required this.noiBat,
    required this.daQua,
    required this.chinhTinhTaiCung,
    required this.saoLuuTaiCung,
    required this.maCanCu,
  });

  /// Tháng âm 1–12. Thẻ tháng nhuận mang số tháng chính đứng trước.
  final int thang;

  /// Thẻ tháng nhuận: chung cung lưu nguyệt với tháng [thang],
  /// không tham gia xếp hạng/trần 4 (hồ sơ sao chép tháng chính).
  final bool laThangNhuan;

  /// Chi của cung tháng (0 = Tý … 11 = Hợi).
  final int chi;

  /// Cung chức năng của cung tháng (0 = Mệnh).
  final int chiCung;

  final String tenCung;
  final String tenCungXungChieu;

  /// Kích hoạt độc lập: lưu tứ hóa tại/xung cung tháng + sao lưu
  /// danh sách đóng băng tại cung tháng. Lưu Thái Tuế không nằm
  /// trong danh sách này: nó luôn trùng cung lưu niên nên đếm nữa
  /// là đếm hai lần một căn cứ (thiết kế mục 3); nó vẫn có trong
  /// [saoLuuTaiCung] làm bối cảnh tầng Vì sao.
  final List<KichHoatThang> kichHoat;

  final bool trungTieuHan;

  /// Trùng đại hạn của chính tháng này (năm chuyển đại hạn đổi
  /// nhịp từ tháng sinh nhật âm, xem [tuoiTaiThang]).
  final bool trungDaiHan;
  final bool trungLuuNien;

  /// Tuổi âm tại tháng này theo nhịp sinh nhật âm.
  final int tuoiTaiThang;

  /// Cung chức năng của đại hạn tại tháng này; null khi tuổi chưa
  /// vào đại hạn đầu hoặc đã qua chặng cuối engine cấp.
  final String? tenCungDaiHan;

  /// Căn cứ phía thuận/vướng dạng cụm lời (câu lý do lắp từ đây).
  /// Căn cứ Tang/Hổ/Khốc/Hư không nêu tên sao ở đây — chỉ cụm
  /// "mặt đời sống nhạy cảm hơn thường lệ" (thiết kế mục 3/6);
  /// tên sao nằm trong [kichHoat] cho tầng Vì sao.
  final List<String> canCuThuan;
  final List<String> canCuVuong;

  final NhanThang nhan;

  /// Một câu lý do nêu căn cứ sinh nhãn.
  final String cauLyDo;

  /// Hạng xếp hạng từ điển 1–12 trong 12 tháng chính (thẻ nhuận
  /// mang hạng của tháng chính).
  final int hang;

  /// Tháng nổi bật viết đoạn 80–140 chữ (trần cứng 4).
  final bool noiBat;

  /// Tháng đã qua so với mốc hôm nay cấp vào: viết thì nhìn lại.
  final bool daQua;

  /// Chính tinh tại cung tháng kèm độ sáng, dạng "Vũ Khúc (Đắc)";
  /// rỗng = vô chính diệu (mượn xung chiếu làm bối cảnh, không tự
  /// sinh phía).
  final List<String> chinhTinhTaiCung;

  /// Mọi sao lưu đóng tại cung tháng (kể cả Lưu Thái Tuế).
  final List<String> saoLuuTaiCung;

  /// Mã căn cứ của tháng (mục 5 thiết kế).
  final List<String> maCanCu;

  int get soKichHoat => kichHoat.length;
  int get soKichHoatTuHoa =>
      kichHoat.where((k) => k.loai == LoaiKichHoat.tuHoaLuu).length;
  bool get coTrungLop => trungTieuHan || trungDaiHan || trungLuuNien;
  bool get caHaiPhia => canCuThuan.isNotEmpty && canCuVuong.isNotEmpty;

  /// Khóa xếp hạng từ điển (giảm dần, tháng sớm hơn thắng hòa):
  /// (kích hoạt; kích hoạt tứ hóa; trùng tiểu hạn; trùng đại hạn;
  /// trùng lưu niên; cả hai phía; tháng sớm hơn).
  List<int> get khoaXepHang => [
    soKichHoat,
    soKichHoatTuHoa,
    trungTieuHan ? 1 : 0,
    trungDaiHan ? 1 : 0,
    trungLuuNien ? 1 : 0,
    caHaiPhia ? 1 : 0,
    -thang,
  ];

  /// Quý của tháng (1–4) cho báo phân bố theo quý.
  int get quy => (thang - 1) ~/ 3 + 1;
}

/// Kết quả thuật toán tháng cho một năm xem.
class KetQuaLuanSauThang {
  const KetQuaLuanSauThang({
    required this.namXem,
    required this.theThang,
    required this.namItDiemNhan,
    required this.thangNhuan,
  });

  final int namXem;

  /// 12 thẻ tháng chính theo thứ tự tháng; năm âm nhuận có thêm
  /// thẻ thứ 13 ngay sau tháng chính chung cung.
  final List<HoSoThang> theThang;

  /// Không tháng nào có kích hoạt độc lập + trùng lớp: chỉ chọn
  /// tối đa 2 tháng nổi bật và ghi rõ "năm ít điểm nhấn tháng".
  final bool namItDiemNhan;

  /// Tháng nhuận của năm âm xem (1–12) hoặc null.
  final int? thangNhuan;

  /// 12 tháng chính (không thẻ nhuận) — mẫu số phân bố.
  List<HoSoThang> get thangChinh =>
      theThang.where((t) => !t.laThangNhuan).toList();

  List<HoSoThang> get thangNoiBat => thangChinh.where((t) => t.noiBat).toList();

  /// Phân bố nhãn trên 12 tháng chính.
  Map<NhanThang, int> get phanBoNhan => {
    for (final n in NhanThang.values)
      n: thangChinh.where((t) => t.nhan == n).length,
  };

  /// Số tháng nổi bật theo quý (khóa 1–4).
  Map<int, int> get noiBatTheoQuy => {
    for (var q = 1; q <= 4; q++) q: thangNoiBat.where((t) => t.quy == q).length,
  };

  bool get coThangCanThanTrong =>
      thangChinh.any((t) => t.nhan == NhanThang.canThanTrong);
}

/// Sao lưu danh sách đóng băng (thiết kế mục 3). Lưu Thái Tuế có
/// trong danh sách nhưng không tính kích hoạt độc lập vì luôn
/// trùng cung lưu niên.
const List<String> saoLuuDongBang = [
  'Thái Tuế',
  'Lộc Tồn',
  'Kình Dương',
  'Đà La',
  'Thiên Mã',
  'Tang Môn',
  'Bạch Hổ',
  'Thiên Khốc',
  'Thiên Hư',
];

/// Sao lưu phía vướng nêu tên được ở thẻ tháng.
const Set<String> _saoLuuVuongNeuTen = {'Kình Dương', 'Đà La'};

/// Sao lưu phía vướng không nêu tên ở thẻ tháng (chỉ tầng Vì sao).
const Set<String> _saoLuuVuongAnTen = {
  'Tang Môn',
  'Bạch Hổ',
  'Thiên Khốc',
  'Thiên Hư',
};

/// Dòng quy ước đầu bài (thiết kế mục 2/3).
const String quyUocLuanSauThang = 'Lưu nguyệt: Tân Biên cách 1';

/// Câu an toàn cố định ở thẻ tháng nhãn Cần thận trọng (mục 6).
const String cauAnToanThang =
    'Nhãn này chỉ nói mặt đời sống nhạy cảm hơn trong tháng, '
    'không phải dự báo sự kiện; nếu đang lo âu nhiều, hãy ưu tiên '
    'nghỉ ngơi và chia sẻ với người tin cậy; nếu có ý nghĩ tự hại, '
    'hãy tìm hỗ trợ chuyên nghiệp hoặc người tin cậy ngay.';

/// Dòng an toàn ngắn ở phần luôn thấy khi có tháng "!" (mục 3).
const String cauAnToanNgan =
    'Nhãn ! chỉ nói mặt nhạy cảm hơn, không dự báo sự kiện.';

abstract final class TuViLuanSauThang {
  /// Trần cứng tháng nổi bật viết đoạn dài.
  static const int tranThangNoiBat = 4;

  /// Trần khi năm ít điểm nhấn tháng.
  static const int tranThangNoiBatItDiemNhan = 2;

  /// Tính hồ sơ 12/13 tháng của năm xem trên [chart].
  ///
  /// [homNay] là mốc dương lịch để xét tháng đã qua (mặc định hôm
  /// nay); test cấp mốc cố định để kết quả xác định. Năm xem quá
  /// khứ thì mọi tháng đều [HoSoThang.daQua].
  static KetQuaLuanSauThang tinh(TuViChart chart, {DateTime? homNay}) {
    final namXem = chart.namXem;
    final chiNamXem = (namXem - 4) % 12;
    final cungLuuNienChi = chiNamXem;
    final cungTieuHanChi = _chiCungTieuHan(chart, chiNamXem);

    // Vị trí lưu tứ hóa: sao mang hóa đóng cung nào.
    final hoaTaiChi = <TuHoa, ({int chi, String sao})>{};
    for (final e in chart.tuHoaLuu.entries) {
      for (final c in chart.cung) {
        if (c.sao.any((s) => s.ten == e.key)) {
          hoaTaiChi[e.value] = (chi: c.chi, sao: e.key);
        }
      }
    }

    TuViCung taiChi(int chi) => chart.cung.firstWhere((c) => c.chi == chi % 12);

    // Cung tháng theo Tân Biên cách 1 engine đã tính. Bản ghi cũ
    // thiếu thangTieuVan thì không đoán: ném lỗi rõ để lớp trên
    // lập lại lá thay vì luận sai cung tháng.
    final chiTheoThang = <int, int>{};
    for (final c in chart.cung) {
      if (c.thangTieuVan != null) chiTheoThang[c.thangTieuVan!] = c.chi;
    }
    if (chiTheoThang.length != 12) {
      throw StateError(
        'Lá số thiếu dữ kiện lưu nguyệt (thangTieuVan); '
        'cần lập lại lá bằng engine hiện tại.',
      );
    }

    final moc = _mocAm(homNay ?? DateTime.now());
    final thangNhuan = thangNhuanCuaNam(namXem);

    final hoSoTho = <HoSoThang>[];
    for (var thang = 1; thang <= 12; thang++) {
      final chi = chiTheoThang[thang]!;
      final cung = taiChi(chi);
      final xung = taiChi(chi + 6);
      final tuoiTaiThang = _tuoiTaiThang(chart, thang);
      final daiHan = _daiHanTaiTuoi(chart, tuoiTaiThang);

      final trungTieuHan = chi == cungTieuHanChi;
      final trungDaiHan = daiHan != null && chi == daiHan.chi;
      final trungLuuNien = chi == cungLuuNienChi;
      final coTrungLop = trungTieuHan || trungDaiHan || trungLuuNien;

      // Kích hoạt độc lập + phía thuận/vướng.
      final kichHoat = <KichHoatThang>[];
      final canCuThuan = <String>[];
      final canCuVuong = <String>[];
      var kyTaiCungThang = false;

      for (final hoa in TuHoa.values) {
        final viTri = hoaTaiChi[hoa];
        if (viTri == null) continue;
        final taiCung = viTri.chi == chi;
        final xungChieu = viTri.chi == (chi + 6) % 12;
        if (!taiCung && !xungChieu) continue;
        final ten = 'Lưu ${tenTuHoa[hoa.index]}';
        kichHoat.add(
          KichHoatThang(
            loai: LoaiKichHoat.tuHoaLuu,
            ten: ten,
            taiCungThang: taiCung,
            tenCungDong: tenCung[taiChi(viTri.chi).chiCung],
            saoMangHoa: viTri.sao,
            hoa: hoa,
          ),
        );
        final cum = taiCung
            ? '$ten tại cung tháng'
            : '$ten xung chiếu cung tháng';
        switch (hoa) {
          case TuHoa.loc || TuHoa.khoa:
            canCuThuan.add(cum);
          case TuHoa.ky:
            canCuVuong.add(cum);
            if (taiCung) kyTaiCungThang = true;
          case TuHoa.quyen:
            break; // Kích hoạt trung tính, không sinh phía.
        }
      }

      var coSaoVuongAnTen = false;
      for (final tenSao in cung.saoLuu) {
        if (!saoLuuDongBang.contains(tenSao)) continue;
        // Lưu Thái Tuế trùng cung lưu niên: không đếm lần hai.
        if (tenSao == 'Thái Tuế') continue;
        kichHoat.add(
          KichHoatThang(
            loai: LoaiKichHoat.saoLuu,
            ten: '$tenSao lưu',
            taiCungThang: true,
            tenCungDong: tenCung[cung.chiCung],
          ),
        );
        if (tenSao == 'Lộc Tồn') {
          canCuThuan.add('Lộc Tồn lưu tại cung tháng');
        } else if (_saoLuuVuongNeuTen.contains(tenSao)) {
          canCuVuong.add('$tenSao lưu tại cung tháng');
        } else if (_saoLuuVuongAnTen.contains(tenSao)) {
          coSaoVuongAnTen = true;
        }
        // Thiên Mã lưu: kích hoạt trung tính.
      }
      if (coSaoVuongAnTen) {
        canCuVuong.add('mặt đời sống nhạy cảm hơn thường lệ');
      }

      // Chính tinh tại cung tháng chỉ sinh phía khi kèm trùng
      // lớp; Đắc/Bình không sinh phía; vô chính diệu không mượn
      // xung chiếu sinh phía.
      final chinhTinh = cung.sao
          .where((s) => s.loai == LoaiSao.chinhTinh)
          .toList();
      if (coTrungLop) {
        for (final s in chinhTinh) {
          if (s.doSong == DoSong.mieu || s.doSong == DoSong.vuong) {
            canCuThuan.add(
              '${s.ten} ${tenDoSong(s.doSong!)} tại cung tháng '
              'trùng lớp vận hạn',
            );
          } else if (s.doSong == DoSong.ham) {
            canCuVuong.add('${s.ten} Hãm tại cung tháng trùng lớp vận hạn');
          }
        }
      }

      final nhan = _nhan(
        coThuan: canCuThuan.isNotEmpty,
        coVuong: canCuVuong.isNotEmpty,
        kyTaiCungThang: kyTaiCungThang,
      );

      hoSoTho.add(
        HoSoThang(
          thang: thang,
          laThangNhuan: false,
          chi: chi,
          chiCung: cung.chiCung,
          tenCung: tenCung[cung.chiCung],
          tenCungXungChieu: tenCung[xung.chiCung],
          kichHoat: kichHoat,
          trungTieuHan: trungTieuHan,
          trungDaiHan: trungDaiHan,
          trungLuuNien: trungLuuNien,
          tuoiTaiThang: tuoiTaiThang,
          tenCungDaiHan: daiHan == null
              ? null
              : tenCung[taiChi(daiHan.chi).chiCung],
          canCuThuan: canCuThuan,
          canCuVuong: canCuVuong,
          nhan: nhan,
          cauLyDo: '', // Lắp sau khi biết nổi bật hay không.
          hang: 0,
          noiBat: false,
          daQua: _daQua(
            namXem: namXem,
            thang: thang,
            nhuan: false,
            moc: moc,
            thangNhuanNamXem: thangNhuan,
          ),
          chinhTinhTaiCung: [
            for (final s in chinhTinh)
              s.doSong == null ? s.ten : '${s.ten} (${tenDoSong(s.doSong!)})',
          ],
          saoLuuTaiCung: cung.saoLuu,
          maCanCu: [
            'NGUYET_${thang.toString().padLeft(2, '0')}',
            if (trungTieuHan) 'TRUNG_TIEU_HAN',
            if (trungDaiHan) 'TRUNG_DAI_HAN',
            if (trungLuuNien) 'TRUNG_LUU_NIEN',
            for (final k in kichHoat) k.maCanCu,
          ],
        ),
      );
    }

    // Xếp hạng từ điển + chọn tháng nổi bật.
    final xepHang = [...hoSoTho]..sort(_soKhoa);
    final hangTheoThang = {
      for (var i = 0; i < xepHang.length; i++) xepHang[i].thang: i + 1,
    };
    final coKichHoatVaTrungLop = hoSoTho.any(
      (t) => t.soKichHoat > 0 && t.coTrungLop,
    );
    final namItDiemNhan = !coKichHoatVaTrungLop;
    final tran = namItDiemNhan ? tranThangNoiBatItDiemNhan : tranThangNoiBat;
    // Trùng lớp đơn thuần không tự thành nổi bật: tháng nổi bật
    // phải có ít nhất một kích hoạt độc lập.
    final thangNoiBat = xepHang
        .where((t) => t.soKichHoat > 0)
        .take(tran)
        .map((t) => t.thang)
        .toSet();

    final thangChinh = [
      for (final t in hoSoTho)
        HoSoThang(
          thang: t.thang,
          laThangNhuan: false,
          chi: t.chi,
          chiCung: t.chiCung,
          tenCung: t.tenCung,
          tenCungXungChieu: t.tenCungXungChieu,
          kichHoat: t.kichHoat,
          trungTieuHan: t.trungTieuHan,
          trungDaiHan: t.trungDaiHan,
          trungLuuNien: t.trungLuuNien,
          tuoiTaiThang: t.tuoiTaiThang,
          tenCungDaiHan: t.tenCungDaiHan,
          canCuThuan: t.canCuThuan,
          canCuVuong: t.canCuVuong,
          nhan: t.nhan,
          cauLyDo: _cauLyDo(t, noiBat: thangNoiBat.contains(t.thang)),
          hang: hangTheoThang[t.thang]!,
          noiBat: thangNoiBat.contains(t.thang),
          daQua: t.daQua,
          chinhTinhTaiCung: t.chinhTinhTaiCung,
          saoLuuTaiCung: t.saoLuuTaiCung,
          maCanCu: t.maCanCu,
        ),
    ];

    // Năm nhuận: thẻ 13 chung cung với tháng chính đứng trước,
    // đặt ngay sau tháng đó; không vào xếp hạng/trần/phân bố.
    final theThang = <HoSoThang>[];
    for (final t in thangChinh) {
      theThang.add(t);
      if (thangNhuan != null && t.thang == thangNhuan) {
        theThang.add(
          HoSoThang(
            thang: t.thang,
            laThangNhuan: true,
            chi: t.chi,
            chiCung: t.chiCung,
            tenCung: t.tenCung,
            tenCungXungChieu: t.tenCungXungChieu,
            kichHoat: t.kichHoat,
            trungTieuHan: t.trungTieuHan,
            trungDaiHan: t.trungDaiHan,
            trungLuuNien: t.trungLuuNien,
            tuoiTaiThang: t.tuoiTaiThang,
            tenCungDaiHan: t.tenCungDaiHan,
            canCuThuan: t.canCuThuan,
            canCuVuong: t.canCuVuong,
            nhan: t.nhan,
            cauLyDo:
                'Tháng nhuận chung cung với tháng ${t.thang}; ${t.cauLyDo}',
            hang: t.hang,
            noiBat: t.noiBat,
            daQua: _daQua(
              namXem: namXem,
              thang: t.thang,
              nhuan: true,
              moc: moc,
              thangNhuanNamXem: thangNhuan,
            ),
            chinhTinhTaiCung: t.chinhTinhTaiCung,
            saoLuuTaiCung: t.saoLuuTaiCung,
            maCanCu: t.maCanCu,
          ),
        );
      }
    }

    return KetQuaLuanSauThang(
      namXem: namXem,
      theThang: theThang,
      namItDiemNhan: namItDiemNhan,
      thangNhuan: thangNhuan,
    );
  }

  /// Tháng nhuận của năm âm [namAm] (1–12) hoặc null, kiểm khứ
  /// hồi qua vnlunar (âm lịch Việt, UTC+7).
  static int? thangNhuanCuaNam(int namAm) {
    for (var thang = 1; thang <= 12; thang++) {
      final r = convertLunar2Solar(1, thang, namAm, true, 7);
      if (r[0] == 0 || r[1] == 0 || r[2] == 0) continue;
      final back = convertSolar2Lunar(r[0], r[1], r[2], 7);
      if (back[0] == 1 &&
          back[1] == thang &&
          back[2] == namAm &&
          back[3] == 1) {
        return thang;
      }
    }
    return null;
  }

  /// Tháng ngược chiều kết luận năm thì bài bắt buộc có câu giải
  /// thích lớp nhỏ trong mặt bằng lớp lớn (cổng cứng mục 3/7).
  /// [ketLuanNamVuong] true = năm kết luận vướng, false = thuận.
  static bool canCauGiaiThichLopNho(
    NhanThang nhanThang, {
    required bool ketLuanNamVuong,
  }) {
    if (ketLuanNamVuong) return nhanThang == NhanThang.thuan;
    return nhanThang == NhanThang.canThanTrong;
  }

  static int _soKhoa(HoSoThang a, HoSoThang b) {
    final ka = a.khoaXepHang;
    final kb = b.khoaXepHang;
    for (var i = 0; i < ka.length; i++) {
      if (ka[i] != kb[i]) return kb[i].compareTo(ka[i]); // Giảm dần.
    }
    return 0;
  }

  static NhanThang _nhan({
    required bool coThuan,
    required bool coVuong,
    required bool kyTaiCungThang,
  }) {
    if (coThuan && coVuong) {
      return kyTaiCungThang
          ? NhanThang.canThanTrong
          : NhanThang.thuanNhungVuong;
    }
    if (coThuan) return NhanThang.thuan;
    if (coVuong) return NhanThang.canThanTrong;
    return NhanThang.yen;
  }

  static String _cauLyDo(HoSoThang t, {required bool noiBat}) {
    String noi(List<String> cum) => cum.join('; ');
    return switch (t.nhan) {
      NhanThang.thuan =>
        'Nhãn Thuận vì ${noi(t.canCuThuan)}, '
            'không thấy phía vướng có căn cứ trong tháng.',
      NhanThang.thuanNhungVuong =>
        'Nhãn Thuận nhưng vướng vì phía thuận có ${noi(t.canCuThuan)}, '
            'đồng thời phía vướng có ${noi(t.canCuVuong)}.',
      NhanThang.canThanTrong =>
        t.canCuThuan.isEmpty
            ? 'Nhãn Cần thận trọng vì ${noi(t.canCuVuong)}, '
                  'không thấy phía thuận có căn cứ trong tháng.'
            : 'Nhãn Cần thận trọng vì ${noi(t.canCuVuong)}; '
                  'phía thuận ${noi(t.canCuThuan)} vẫn hiện diện '
                  'nhưng mặt vướng chạm thẳng cung tháng.',
      NhanThang.yen =>
        t.soKichHoat > 0
            ? 'Nhãn Yên vì tháng có kích hoạt '
                  '(${t.kichHoat.map((k) => k.ten).join(', ')}) '
                  'nhưng không phía thuận/vướng rõ'
                  '${noiBat ? '; tháng vẫn nổi bật do nhiều lớp cùng chạm' : ''}.'
            : 'Nhãn Yên vì không kích hoạt độc lập nào chạm cung '
                  'tháng và không phía thuận/vướng có căn cứ.',
    };
  }

  /// Chi cung tiểu hạn năm xem: cung có `chiTieuHan` bằng chi năm
  /// xem (engine tính); bản ghi cũ thiếu thì suy từ công thức
  /// engine (tam hợp chi năm sinh, nam thuận nữ nghịch).
  static int _chiCungTieuHan(TuViChart chart, int chiNamXem) {
    for (final c in chart.cung) {
      if (c.chiTieuHan == chiNamXem) return c.chi;
    }
    final chiNamSinh = chart.truNam.chi;
    final cungKhoi = const [10, 7, 4, 1][chiNamSinh % 4];
    final chieu = chart.input.gioiTinh == GioiTinh.nam ? 1 : -1;
    return (cungKhoi + chieu * (chart.tuoi - 1)) % 12;
  }

  /// Tuổi âm tại tháng: đổi nhịp từ tháng sinh nhật âm (thiết kế
  /// mục 3, năm chuyển đại hạn). Tháng sinh nhuận tính như tháng
  /// chính cùng số.
  static int _tuoiTaiThang(TuViChart chart, int thang) =>
      thang >= chart.thangAm ? chart.tuoi : chart.tuoi - 1;

  static DaiVan? _daiHanTaiTuoi(TuViChart chart, int tuoi) {
    for (final d in chart.daiVan) {
      if (d.tuoiBatDau <= tuoi && tuoi <= d.tuoiKetThuc) return d;
    }
    return null;
  }

  static ({int nam, int thang, bool nhuan}) _mocAm(DateTime duong) {
    final r = convertSolar2Lunar(duong.day, duong.month, duong.year, 7);
    return (nam: r[2], thang: r[1], nhuan: r[3] == 1);
  }

  /// Tháng đã qua hẳn so với mốc âm hiện tại. Tháng đang diễn ra
  /// chưa tính đã qua; thẻ nhuận qua khi mốc đã sang tháng sau
  /// hoặc đang ở tháng nhuận đó thì chưa.
  static bool _daQua({
    required int namXem,
    required int thang,
    required bool nhuan,
    required ({int nam, int thang, bool nhuan}) moc,
    required int? thangNhuanNamXem,
  }) {
    if (namXem != moc.nam) return namXem < moc.nam;
    // Thứ tự trong năm: tháng chính m, rồi tháng nhuận m (nếu có).
    int thuTu(int t, bool n) => t * 2 + (n ? 1 : 0);
    return thuTu(thang, nhuan) < thuTu(moc.thang, moc.nhuan);
  }
}
