import '../ai/tuvi_ai_du_lieu.dart';
import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';
import '../model/tuvi_input.dart';

/// Engine luận nhanh Tử Vi offline (chuyến 2013, thí điểm).
///
/// Thuần dữ kiện engine tự tính: không đọc kho diễn giải đóng gói,
/// không gửi gì ra ngoài, câu văn lắp từ sự kiện sao/cung/hóa/vận
/// và mỗi mệnh đề truy được mã căn cứ của chuyến 2012
/// ([TuViAiDuLieu.bangMa]) để lớp offline và lớp AI dùng chung một
/// bảng mã, một quy tắc chọn căn cứ.
///
/// Quy tắc chọn căn cứ đóng băng (thiết kế thí điểm mục 3.2(4)):
/// bậc 1 chính tinh đóng cung + độ sáng, bậc 2 tứ hóa chạm
/// cung/tam phương, bậc 3 tam phương tứ chính hỗ trợ/xung (Tuần/
/// Triệt án ngữ, cụm sao hỗ trợ/sát tinh ở tam phương), bậc 4 phụ
/// tinh đáng kể, bậc 5 vận hạn đang chạm. Trong cùng bậc, căn cứ
/// chạm trực tiếp cung đang chọn thắng căn cứ chiếu. Mỗi phía
/// (Thuận/Vướng) lấy tối đa 3 căn cứ cao nhất; hai phía có căn cứ
/// cùng bậc cao nhất thì câu khuynh hướng nói cân bằng kèm điều
/// kiện cân, không nghiêng một phía. Không điểm số một con số,
/// không phán sự kiện/ngày giờ chắc chắn, không nhắc tên cách cục
/// (danh mục cách cục chưa đóng băng nên bỏ hẳn vòng đầu).

/// Chủ đề chọn sẵn định cung trong 4 cung phạm vi thí điểm.
/// Bỏ chủ đề sức khỏe vòng đầu (cung Tật Ách ngoài phạm vi).
enum ChuDeLuanNhanh {
  tongQuan('Tổng quan', 0),
  congViec('Công việc', 8),
  tienBac('Tiền bạc', 4),
  tinhCam('Tình cảm', 2);

  const ChuDeLuanNhanh(this.nhan, this.chiCung);

  final String nhan;

  /// Cung chức năng của chủ đề (0 = Mệnh, 2 = Phu Thê,
  /// 4 = Tài Bạch, 8 = Quan Lộc).
  final int chiCung;
}

/// Khung thời gian luận: lọc căn cứ vận hạn bậc 5.
enum KhungThoiGian {
  caDoi('Cả đời'),
  daiHan('Đại hạn'),
  namNay('Năm nay');

  const KhungThoiGian(this.nhan);
  final String nhan;
}

/// Bốn cung có luận nhanh vòng thí điểm (chiCung).
const Set<int> cungCoLuanNhanh = {0, 2, 4, 8};

/// Phụ tinh đáng kể phía Thuận (bậc 4), đóng băng vòng đầu.
const Set<String> saoHoTroDangKe = {
  'Tả Phù',
  'Hữu Bật',
  'Văn Xương',
  'Văn Khúc',
  'Thiên Khôi',
  'Thiên Việt',
  'Lộc Tồn',
  'Thiên Mã',
};

/// Phụ tinh đáng kể phía Vướng (bậc 4), đóng băng vòng đầu.
const Set<String> saoSatDangKe = {
  'Kình Dương',
  'Đà La',
  'Hỏa Tinh',
  'Linh Tinh',
  'Địa Không',
  'Địa Kiếp',
};

/// Một căn cứ đã chọn theo quy tắc đóng băng.
class CanCuLuanNhanh {
  const CanCuLuanNhanh({
    required this.ma,
    required this.bac,
    required this.thuan,
    required this.trucTiep,
    required this.cauNgan,
    required this.moTa,
  });

  /// Mã căn cứ chuyến 2012 (Cxx/QHxx/Sxx/THx/LHx/DV/TV…).
  final String ma;

  /// Bậc ưu tiên 1 (cao nhất) … 5.
  final int bac;

  /// true = phía Thuận, false = phía Vướng.
  final bool thuan;

  /// Chạm trực tiếp cung đang chọn (thắng căn cứ chiếu cùng bậc).
  final bool trucTiep;

  /// Cụm ngắn hiện ở khối Thuận/Vướng, truy được [ma].
  final String cauNgan;

  /// Mô tả sự kiện đầy đủ cho tầng Vì sao.
  final String moTa;
}

/// Một mệnh đề của câu khuynh hướng kèm mã truy vết.
class MenhDeKhuynhHuong {
  const MenhDeKhuynhHuong(this.noiDung, this.ma);
  final String noiDung;
  final List<String> ma;
}

/// Kết quả luận nhanh cho một cung.
class KetQuaLuanNhanh {
  const KetQuaLuanNhanh({
    required this.chiCung,
    required this.tenCung,
    required this.coLuanNhanh,
    required this.menhDe,
    required this.thuan,
    required this.vuong,
    required this.boiCanh,
    required this.dongVanHanNam,
    required this.maVanHanNam,
    required this.mucDayDuDuKien,
    required this.canhBao,
  });

  final int chiCung;
  final String tenCung;

  /// false khi cung ngoài 4 cung phạm vi: giao diện ghi rõ chưa
  /// có luận nhanh, giữ tra cứu cũ.
  final bool coLuanNhanh;

  /// Câu khuynh hướng tách mệnh đề, mỗi mệnh đề kèm mã căn cứ.
  final List<MenhDeKhuynhHuong> menhDe;

  /// Tối đa 3 căn cứ Thuận cao nhất theo quy tắc đóng băng.
  final List<CanCuLuanNhanh> thuan;

  /// Tối đa 3 căn cứ Vướng cao nhất theo quy tắc đóng băng.
  final List<CanCuLuanNhanh> vuong;

  /// Bối cảnh trung tính bậc 1 (vô chính diệu, chính tinh độ
  /// Bình): hiện để đọc cùng tam phương, không tự sinh phía
  /// Thuận/Vướng (phản biện 2013 N2/N3). Trường thuan của các
  /// mục này không mang nghĩa phía.
  final List<CanCuLuanNhanh> boiCanh;

  /// Dải vận hạn năm nay một dòng (tiểu hạn, lưu hóa, đại vận).
  final String dongVanHanNam;
  final List<String> maVanHanNam;

  /// Mức đầy đủ dữ kiện (không phải xác suất đúng).
  final String mucDayDuDuKien;

  /// Cảnh báo giờ sinh biên/tháng nhuận nếu có.
  final List<String> canhBao;

  String get cauKhuynhHuong => menhDe.map((m) => m.noiDung).join(' ');
}

/// Dòng quy ước đang dùng, hiện ngay trên lá số.
const String quyUocLuanNhanh =
    'Quy ước: lối Việt · GMT+7 · giờ Tý từ 23h đổi ngày · tháng '
    'nhuận tính như tháng trước · bảng tứ hóa lối Việt (Canh: '
    'Đồng Khoa, Âm Kỵ).';

class TuViLuanNhanh {
  TuViLuanNhanh._();

  static KetQuaLuanNhanh luan(
    TuViChart chart, {
    required int chiCung,
    KhungThoiGian khung = KhungThoiGian.namNay,
  }) {
    final cung = chart.cung.firstWhere((c) => c.chiCung == chiCung);
    final ten = tenCung[chiCung];
    final canhBao = <String>[
      if (chart.input.gio == 23)
        'Giờ sinh biên 23h: lá số tính theo giờ Tý mở ngày mới; '
            'nếu giờ sinh thực tế trước 23h, lá số sẽ khác.',
      if (chart.thangNhuanAm) 'Sinh tháng nhuận: quy ước tính như tháng trước.',
    ];
    final mucDayDu = chart.input.gio == 23
        ? 'Mức đầy đủ dữ kiện: giảm do giờ sinh biên 23h.'
        : 'Mức đầy đủ dữ kiện: đủ theo dữ kiện đã nhập.';
    final vanHan = _dongVanHanNam(chart);
    if (!cungCoLuanNhanh.contains(chiCung)) {
      return KetQuaLuanNhanh(
        chiCung: chiCung,
        tenCung: ten,
        coLuanNhanh: false,
        menhDe: [
          MenhDeKhuynhHuong(
            'Cung $ten chưa có luận nhanh trong vòng thí điểm; '
            'hãy xem tra cứu chi tiết cung ở bàn lá số.',
            [_maCung(cung)],
          ),
        ],
        thuan: const [],
        vuong: const [],
        boiCanh: const [],
        dongVanHanNam: vanHan.$1,
        maVanHanNam: vanHan.$2,
        mucDayDuDuKien: mucDayDu,
        canhBao: canhBao,
      );
    }

    final duLieu = TuViAiDuLieu.tuLaSo(chart);
    final (canCu, boiCanh) = _thuCanCu(chart, duLieu, cung, khung);
    int soSanh(CanCuLuanNhanh a, CanCuLuanNhanh b) {
      if (a.bac != b.bac) return a.bac.compareTo(b.bac);
      if (a.trucTiep != b.trucTiep) return a.trucTiep ? -1 : 1;
      return a.cauNgan.compareTo(b.cauNgan);
    }

    final thuan = canCu.where((c) => c.thuan).toList()..sort(soSanh);
    final vuong = canCu.where((c) => !c.thuan).toList()..sort(soSanh);
    final thuanTop = thuan.take(3).toList();
    final vuongTop = vuong.take(3).toList();

    return KetQuaLuanNhanh(
      chiCung: chiCung,
      tenCung: ten,
      coLuanNhanh: true,
      menhDe: _cauKhuynhHuong(chiCung, ten, thuanTop, vuongTop, boiCanh),
      thuan: thuanTop,
      vuong: vuongTop,
      boiCanh: boiCanh,
      dongVanHanNam: vanHan.$1,
      maVanHanNam: vanHan.$2,
      mucDayDuDuKien: mucDayDu,
      canhBao: canhBao,
    );
  }

  static String _maCung(TuViCung c) =>
      'C${(c.chiCung + 1).toString().padLeft(2, '0')}';

  /// Mã Sxx của chính tinh [tenSao] đóng [cung] trong bảng mã 2012.
  static String? _maSao(TuViAiDuLieu duLieu, String tenSao, String cung) {
    for (final e in duLieu.bangMa.entries) {
      if (e.key.startsWith('S') &&
          e.value.sao.contains(tenSao) &&
          e.value.cung.contains(cung)) {
        return e.key;
      }
    }
    return null;
  }

  static (List<CanCuLuanNhanh>, List<CanCuLuanNhanh>) _thuCanCu(
    TuViChart chart,
    TuViAiDuLieu duLieu,
    TuViCung cung,
    KhungThoiGian khung,
  ) {
    final ten = tenCung[cung.chiCung];
    TuViCung taiChi(int chi) => chart.cung.firstWhere((c) => c.chi == chi % 12);
    final xung = taiChi(cung.chi + 6);
    final tamHop = [taiChi(cung.chi + 4), taiChi(cung.chi + 8)];
    final tamPhuong = [xung, ...tamHop];
    final ketQua = <CanCuLuanNhanh>[];
    final boiCanh = <CanCuLuanNhanh>[];

    void them(CanCuLuanNhanh c) {
      // Không trùng cùng mã + cùng cụm ở hai phía.
      if (!ketQua.any((x) => x.ma == c.ma && x.cauNgan == c.cauNgan)) {
        ketQua.add(c);
      }
    }

    // Bậc 1: chính tinh + độ sáng (trực tiếp và chiếu tam phương).
    final chinhTrucTiep = cung.sao
        .where((s) => s.loai == LoaiSao.chinhTinh)
        .toList();
    if (chinhTrucTiep.isEmpty) {
      // N2: vô chính diệu là bối cảnh trung tính, phía Thuận/
      // Vướng chỉ sinh từ sao chiếu/hóa/sát tinh thật.
      boiCanh.add(
        CanCuLuanNhanh(
          ma: _maCung(cung),
          bac: 1,
          thuan: false,
          trucTiep: true,
          cauNgan: '$ten vô chính diệu',
          moTa:
              'Cung $ten không có chính tinh đóng (vô chính diệu), '
              'đọc cùng tam phương tứ chính; đây là bối cảnh, '
              'không tự là phía vướng.',
        ),
      );
    }
    for (final (c, trucTiep) in [
      (cung, true),
      for (final t in tamPhuong) (t, false),
    ]) {
      for (final s in c.sao.where((s) => s.loai == LoaiSao.chinhTinh)) {
        final sang = s.doSong;
        if (sang == null) continue;
        if (sang == DoSong.binh) {
          // N3: chính tinh độ Bình hiện như bối cảnh bậc 1,
          // không bỏ hẳn, không tự sinh phía.
          boiCanh.add(
            CanCuLuanNhanh(
              ma: _maSao(duLieu, s.ten, tenCung[c.chiCung]) ?? _maCung(c),
              bac: 1,
              thuan: false,
              trucTiep: trucTiep,
              cauNgan: trucTiep
                  ? '${s.ten} Bình đóng $ten'
                  : '${s.ten} Bình chiếu từ ${tenCung[c.chiCung]}',
              moTa:
                  '${s.ten} (Bình) đóng cung ${tenCung[c.chiCung]}'
                  '${trucTiep ? '' : ', chiếu tới cung $ten'}; độ sáng '
                  'trung bình nên là bối cảnh, phía do căn cứ khác quyết.',
            ),
          );
          continue;
        }
        final thuan = sang != DoSong.ham;
        final ma = _maSao(duLieu, s.ten, tenCung[c.chiCung]) ?? _maCung(c);
        them(
          CanCuLuanNhanh(
            ma: ma,
            bac: 1,
            thuan: thuan,
            trucTiep: trucTiep,
            cauNgan: trucTiep
                ? (thuan
                      ? '${s.ten} ${tenDoSong(sang)} đóng $ten'
                      : '${s.ten} lạc hãm đóng $ten')
                : (thuan
                      ? '${s.ten} ${tenDoSong(sang)} chiếu từ ${tenCung[c.chiCung]}'
                      : '${s.ten} lạc hãm chiếu từ ${tenCung[c.chiCung]}'),
            moTa:
                '${s.ten} (${tenDoSong(sang)}) đóng cung '
                '${tenCung[c.chiCung]}'
                '${trucTiep ? '' : ', chiếu tới cung $ten theo tam phương tứ chính'}.',
          ),
        );
      }
    }

    // Bậc 2: tứ hóa chạm cung/tam phương.
    for (final hoa in TuHoa.values) {
      for (final (c, trucTiep) in [
        (cung, true),
        for (final t in tamPhuong) (t, false),
      ]) {
        for (final s in c.sao.where((s) => s.tuHoa.contains(hoa))) {
          them(
            CanCuLuanNhanh(
              ma: 'TH${hoa.index + 1}',
              bac: 2,
              thuan: hoa != TuHoa.ky,
              trucTiep: trucTiep,
              cauNgan: trucTiep
                  ? '${tenTuHoa[hoa.index]} chạm $ten'
                  : '${tenTuHoa[hoa.index]} ở ${tenCung[c.chiCung]} chiếu tới',
              moTa:
                  '${s.ten} ${tenTuHoa[hoa.index]} đóng cung '
                  '${tenCung[c.chiCung]}'
                  '${trucTiep ? '' : ', thuộc tam phương của cung $ten'}.',
            ),
          );
        }
      }
    }

    // Bậc 3: Tuần/Triệt án ngữ + cụm sao ở tam phương.
    if (cung.tuanTrung || cung.trietLo) {
      final nhan = [
        if (cung.tuanTrung) 'Tuần',
        if (cung.trietLo) 'Triệt',
      ].join(' và ');
      them(
        CanCuLuanNhanh(
          ma: _maCung(cung),
          bac: 3,
          thuan: false,
          trucTiep: true,
          cauNgan: '$nhan án ngữ $ten',
          moTa: 'Cung $ten gặp $nhan án ngữ.',
        ),
      );
    }
    final satTamPhuong = <String>{
      for (final c in tamPhuong)
        for (final s in c.sao)
          if (saoSatDangKe.contains(s.ten)) s.ten,
    };
    if (satTamPhuong.length >= 2) {
      them(
        CanCuLuanNhanh(
          ma: 'QH${(cung.chiCung + 1).toString().padLeft(2, '0')}',
          bac: 3,
          thuan: false,
          trucTiep: false,
          cauNgan: 'Tam phương nhiều sát tinh',
          moTa:
              'Tam phương của cung $ten có ${satTamPhuong.length} '
              'sát tinh đáng kể: ${satTamPhuong.join(', ')}.',
        ),
      );
    }
    final hoTroTamPhuong = <String>{
      for (final c in tamPhuong)
        for (final s in c.sao)
          if (saoHoTroDangKe.contains(s.ten)) s.ten,
    };
    if (hoTroTamPhuong.length >= 2) {
      them(
        CanCuLuanNhanh(
          ma: 'QH${(cung.chiCung + 1).toString().padLeft(2, '0')}',
          bac: 3,
          thuan: true,
          trucTiep: false,
          cauNgan: 'Tam phương nhiều sao hỗ trợ',
          moTa:
              'Tam phương của cung $ten có ${hoTroTamPhuong.length} '
              'sao hỗ trợ đáng kể: ${hoTroTamPhuong.join(', ')}.',
        ),
      );
    }

    // Bậc 4: phụ tinh đáng kể trực tiếp/chiếu.
    for (final (c, trucTiep) in [
      (cung, true),
      for (final t in tamPhuong) (t, false),
    ]) {
      for (final s in c.sao) {
        final thuan = saoHoTroDangKe.contains(s.ten);
        if (!thuan && !saoSatDangKe.contains(s.ten)) continue;
        them(
          CanCuLuanNhanh(
            ma: _maCung(c),
            bac: 4,
            thuan: thuan,
            trucTiep: trucTiep,
            cauNgan: trucTiep
                ? '${s.ten} đóng $ten'
                : '${s.ten} chiếu từ ${tenCung[c.chiCung]}',
            moTa:
                '${s.ten} đóng cung ${tenCung[c.chiCung]}'
                '${trucTiep ? '' : ', chiếu tới cung $ten theo tam phương'}.',
          ),
        );
      }
    }

    // Bậc 5: vận hạn đang chạm, lọc theo khung thời gian.
    if (khung == KhungThoiGian.daiHan || khung == KhungThoiGian.namNay) {
      final dv = chart.daiVanHienTai;
      if (dv != null && khung == KhungThoiGian.daiHan) {
        final cungDv = taiChi(dv.chi);
        final cham =
            cungDv.chi == cung.chi || tamPhuong.any((c) => c.chi == cungDv.chi);
        if (cham) {
          final ky = cungDv.sao.any((s) => s.tuHoa.contains(TuHoa.ky));
          final ham = cungDv.sao.any(
            (s) => s.loai == LoaiSao.chinhTinh && s.doSong == DoSong.ham,
          );
          final sang = cungDv.sao.any(
            (s) =>
                s.loai == LoaiSao.chinhTinh &&
                s.doSong != null &&
                s.doSong != DoSong.ham &&
                s.doSong != DoSong.binh,
          );
          if (ky || ham || sang) {
            them(
              CanCuLuanNhanh(
                ma: 'DV',
                bac: 5,
                thuan: !(ky || ham),
                trucTiep: cungDv.chi == cung.chi,
                cauNgan:
                    'Đại vận ${dv.tuoiBatDau}–${dv.tuoiKetThuc} tại ${tenCung[cungDv.chiCung]}',
                moTa:
                    'Đại vận hiện tại ${dv.tuoiBatDau}–${dv.tuoiKetThuc} '
                    'tuổi tại cung ${tenCung[cungDv.chiCung]}, chạm '
                    'cung $ten hoặc tam phương của nó.',
              ),
            );
          }
        }
      }
      if (khung == KhungThoiGian.namNay) {
        // Lưu hóa năm xem chạm cung/tam phương.
        for (final e in chart.tuHoaLuu.entries) {
          for (final (c, trucTiep) in [
            (cung, true),
            for (final t in tamPhuong) (t, false),
          ]) {
            if (!c.sao.any((s) => s.ten == e.key)) continue;
            them(
              CanCuLuanNhanh(
                ma: 'LH${e.value.index + 1}',
                bac: 5,
                thuan: e.value != TuHoa.ky,
                trucTiep: trucTiep,
                cauNgan: trucTiep
                    ? 'Lưu ${tenTuHoa[e.value.index]} chạm $ten'
                    : 'Lưu ${tenTuHoa[e.value.index]} ở ${tenCung[c.chiCung]} chiếu tới',
                moTa:
                    '${e.key} Lưu ${tenTuHoa[e.value.index]} năm '
                    '${chart.namXem} tại cung ${tenCung[c.chiCung]}.',
              ),
            );
          }
        }
        // Sao lưu đáng kể tại cung đang chọn.
        for (final tenSaoLuu in cung.saoLuu) {
          final thuan = saoHoTroDangKe.contains(tenSaoLuu);
          if (!thuan && !saoSatDangKe.contains(tenSaoLuu)) continue;
          them(
            CanCuLuanNhanh(
              ma: 'TV',
              bac: 5,
              thuan: thuan,
              trucTiep: true,
              cauNgan: 'Lưu $tenSaoLuu tại $ten',
              moTa: 'Sao lưu $tenSaoLuu năm ${chart.namXem} tại cung $ten.',
            ),
          );
        }
      }
    }
    boiCanh.sort((a, b) {
      if (a.trucTiep != b.trucTiep) return a.trucTiep ? -1 : 1;
      return a.cauNgan.compareTo(b.cauNgan);
    });
    return (ketQua, boiCanh);
  }

  /// Cụm căn cứ rút gọn cho câu khuynh hướng: bỏ đuôi vị trí đã
  /// rõ theo ngữ cảnh, GIỮ nguyên hoa tên riêng sao/cung/độ sáng
  /// (phản biện 2013 N1), rút tiếp khi câu vượt trần ký tự.
  static String _cumCau(CanCuLuanNhanh c, String ten, {bool gonHon = false}) {
    var cum = c.cauNgan
        .replaceAll(' đóng $ten', '')
        .replaceAll(' chạm $ten', '')
        .replaceAll(' tại $ten', '')
        .replaceAll(' án ngữ $ten', ' án ngữ')
        .replaceAll(RegExp(r' chiếu từ .+$'), ' chiếu')
        .replaceAll(RegExp(r' ở .+ chiếu tới$'), ' chiếu tới');
    if (gonHon) {
      cum = cum
          .replaceAll('Tam phương nhiều sát tinh', 'Tam phương sát tinh')
          .replaceAll('Tam phương nhiều sao hỗ trợ', 'Tam phương sao hỗ trợ')
          .replaceAll(' chiếu tới', '')
          .replaceAll(RegExp(r' chiếu$'), '')
          .replaceAll('Đại vận ', 'Đại vận ');
    }
    return cum;
  }

  /// Trần ký tự câu khuynh hướng (phản biện 2013 B2): câu hai
  /// phía cân nhau rút ≤105 (dưới trần 120 đã chốt) giữ đủ hai
  /// phía + điều kiện cân,
  /// không để ellipsis cắt mất phía nghịch ở khổ 360dp.
  static const tranKyTuCau = 105;

  static List<MenhDeKhuynhHuong> _cauKhuynhHuong(
    int chiCung,
    String ten,
    List<CanCuLuanNhanh> thuan,
    List<CanCuLuanNhanh> vuong,
    List<CanCuLuanNhanh> boiCanh,
  ) {
    final t = thuan.firstOrNull;
    final v = vuong.firstOrNull;
    // Biến thể câu mở theo cung, tránh văn mẫu máy (N1).
    final bienThe = chiCung % 3;
    if (t == null && v == null) {
      final bc = boiCanh.firstOrNull;
      return [
        MenhDeKhuynhHuong(
          bc != null
              ? '$ten có ${_cumCau(bc, ten)} làm bối cảnh; chưa nổi '
                    'phía thuận hay vướng rõ, đọc cùng tam phương.'
              : '$ten chưa nổi căn cứ thuận hay vướng rõ; đọc '
                    'cùng tam phương ở tầng Vì sao.',
          [if (bc != null) bc.ma],
        ),
      ];
    }
    if (t != null && v == null) {
      final mo = [
        '$ten nghiêng thuận nhờ ${_cumCau(t, ten)}',
        'Điểm đỡ chính của $ten là ${_cumCau(t, ten)}',
        'Ở $ten, căn cứ nổi nhất là ${_cumCau(t, ten)}',
      ][bienThe];
      return [
        MenhDeKhuynhHuong('$mo; chưa thấy phía vướng đáng kể.', [t.ma]),
      ];
    }
    if (t == null && v != null) {
      final mo = [
        '$ten nghiêng vướng ở ${_cumCau(v, ten)}',
        'Chỗ vướng chính của $ten là ${_cumCau(v, ten)}',
        'Ở $ten, căn cứ nghịch nổi nhất là ${_cumCau(v, ten)}',
      ][bienThe];
      return [
        MenhDeKhuynhHuong('$mo; chưa thấy phía thuận đáng kể.', [v.ma]),
      ];
    }
    // Hai phía cùng hiện: mâu thuẫn nêu công khai.
    if (t!.bac == v!.bac) {
      // Câu cân nhau một mệnh đề ≤120 ký tự, đủ hai phía +
      // điều kiện cân (vận hạn chạm cung/tam phương).
      for (final gonHon in [false, true]) {
        final cumT = _cumCau(t, ten, gonHon: gonHon);
        final cumV = _cumCau(v, ten, gonHon: gonHon);
        final cau = [
          '$ten cân hai phía: thuận $cumT; nghịch $cumV; '
              'nghiêng theo vận hạn.',
          '$ten hai phía cân nhau: thuận $cumT; nghịch $cumV; '
              'theo vận hạn.',
          '$ten cân nhau: thuận $cumT, nghịch $cumV; '
              'nghiêng theo vận hạn.',
        ][bienThe];
        if (cau.length <= tranKyTuCau || gonHon) {
          return [
            MenhDeKhuynhHuong(cau, [t.ma, v.ma]),
          ];
        }
      }
    }
    if (t.bac < v.bac) {
      final mo = [
        '$ten nghiêng thuận nhờ ${_cumCau(t, ten)}',
        'Điểm đỡ chính của $ten là ${_cumCau(t, ten)}',
        'Ở $ten, căn cứ nổi nhất là ${_cumCau(t, ten)}',
      ][bienThe];
      return [
        MenhDeKhuynhHuong('$mo.', [t.ma]),
        MenhDeKhuynhHuong('Điểm cần lưu ý: ${_cumCau(v, ten)}.', [v.ma]),
      ];
    }
    final mo = [
      '$ten nghiêng vướng ở ${_cumCau(v, ten)}',
      'Chỗ vướng chính của $ten là ${_cumCau(v, ten)}',
      'Ở $ten, căn cứ nghịch nổi nhất là ${_cumCau(v, ten)}',
    ][bienThe];
    return [
      MenhDeKhuynhHuong('$mo.', [v.ma]),
      MenhDeKhuynhHuong('Điểm đỡ: ${_cumCau(t, ten)}.', [t.ma]),
    ];
  }

  /// Dải vận hạn năm: tiểu hạn tại cung nào, lưu hóa, đại vận.
  ///
  /// Cung tiểu hạn của năm xem là cung có `chiTieuHan == chiNamXem`
  /// (chi chân ô), KHÔNG phải cung có chi bằng chi năm xem — cung
  /// đó là nơi Lưu Thái Tuế đóng (phản biện 2013 B1). Bản ghi cũ
  /// thiếu `chiTieuHan` (null) thì ghi rõ chưa có dữ kiện tiểu
  /// hạn, không đoán cung.
  static (String, List<String>) _dongVanHanNam(TuViChart chart) {
    final chiNamXem = (chart.namXem - 4) % 12;
    final cungTieuHan = chart.cung
        .where((c) => c.chiTieuHan == chiNamXem)
        .firstOrNull;
    final ma = <String>['TV'];
    final phan = <String>[
      if (cungTieuHan != null)
        'Năm ${chart.namXem}: tiểu hạn tại cung '
            '${tenCung[cungTieuHan.chiCung]}'
      else
        'Năm ${chart.namXem}: bản ghi cũ chưa có dữ kiện tiểu hạn',
    ];
    if (cungTieuHan != null) ma.add(_maCung(cungTieuHan));
    if (chart.tuHoaLuu.isNotEmpty) {
      final luu = chart.tuHoaLuu.entries
          .map((e) => '${e.key} Lưu ${tenTuHoa[e.value.index]}')
          .join(', ');
      phan.add('lưu hóa: $luu');
      ma.addAll([
        for (final e in chart.tuHoaLuu.entries) 'LH${e.value.index + 1}',
      ]);
    }
    final dv = chart.daiVanHienTai;
    if (dv != null) {
      final cungDv = chart.cung.firstWhere((c) => c.chi == dv.chi);
      phan.add(
        'đại vận ${dv.tuoiBatDau}–${dv.tuoiKetThuc} tuổi tại cung '
        '${tenCung[cungDv.chiCung]}',
      );
      ma.add('DV');
    }
    return ('${phan.join('; ')}.', ma);
  }

  /// Giờ sinh biên 23h cho giao diện/test dùng chung.
  static bool gioBien23(TuViInput input) => input.gio == 23;
}
