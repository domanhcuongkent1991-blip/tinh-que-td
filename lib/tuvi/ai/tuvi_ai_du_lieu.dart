import 'dart:convert';

import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';

/// Dữ liệu lá số Lớp A gửi AI luận giải Tử Vi (chuyến 2012, làn T).
///
/// Tách bản quyền bằng KIỂU DỮ LIỆU: lớp này chỉ chứa sự kiện engine
/// tự tính (cung/sao/độ sáng/tứ hóa/vận). Nó không có trường họ tên,
/// ngày giờ sinh gốc, nơi sinh, và không có đường truy cập
/// `TuViDienGiaiLoader`/`dien_giai.json` (2.016 mục CC BY-NC không
/// bao giờ rời máy). Bộ dựng prompt chỉ nhận đối tượng này.
///
/// Một mã căn cứ engine cấp cho lá số (làn T6, chủ nhân chọn
/// luận theo cấu trúc mã căn cứ 15/12/2026): mỗi mã gắn với MỘT
/// sự kiện engine tự tính và khai rõ mã đó BAO PHỦ sao/cung/hóa
/// nào. Đầu ra AI là danh sách nhận định {ma, noiDung}; app kiểm
/// mọi sao/cung/hóa/Thân nhắc trong noiDung phải nằm trong bao
/// phủ của các mã gắn kèm nhận định đó, luận chiếu phải gắn mã
/// quan hệ QH của cung sao đóng. Dạng mã ngắn chữ+số (C01, QH01,
/// S03, TH4…) để model chép lại ít sai nhất; ý nghĩa từng mã nằm
/// ngay trong JSON lá số gửi đi (trường ev/evQuanHe) và [moTa]
/// dùng hiện căn cứ thân thiện cho người dùng, ẩn mã thô.
class TuViAiMaCanCu {
  const TuViAiMaCanCu({
    required this.ma,
    required this.moTa,
    this.sao = const {},
    this.cung = const {},
    this.hoa = const {},
    this.than = false,
    this.doSong = const {},
    this.quanHeTu,
    this.dichQuanHe = const {},
  });

  final String ma;

  /// Mô tả sự kiện thân thiện, vd "Thái Dương (Đắc) đóng cung
  /// Mệnh", "Cung Mệnh xung chiếu Thiên Di, tam hợp Tài Bạch và
  /// Quan Lộc". Hiện kèm nhận định đã qua kiểm, lưu vào lịch sử.
  final String moTa;

  /// Sao mã này bao phủ (được nhắc trong nhận định gắn mã).
  final Set<String> sao;

  /// Cung mã này bao phủ.
  final Set<String> cung;

  /// Tứ hóa/lưu hóa mã này bao phủ.
  final Set<String> hoa;

  /// Mã có bao phủ Thân cư không (chỉ mã THAN).
  final bool than;

  /// Độ sáng theo sao mà mã này xác nhận.
  final Map<String, Set<String>> doSong;

  /// Với mã quan hệ QHxx: cung nguồn của quan hệ xung/tam hợp.
  final String? quanHeTu;

  /// Với mã QHxx: các cung đích xung chiếu/tam hợp của [quanHeTu].
  final Set<String> dichQuanHe;
}

class TuViAiDuLieu {
  const TuViAiDuLieu._({
    required this.namXem,
    required this.khoangTuoi,
    required this.laSoJson,
    required this.maCanCu,
    required this.tenSaoTrongLa,
    required this.namHopLe,
    required this.khoangTuoiHopLe,
    required this.saoTheoCung,
    required this.hoaTheoCung,
    required this.saoDoSong,
    required this.thanCuCung,
    required this.quanHeCung,
    required this.bangMa,
    required this.cungTheoChi,
  });

  /// Năm xem lá số.
  final int namXem;

  /// Khoảng tuổi hiện tại dạng "31-40" (không gửi tuổi chính xác
  /// kèm ngày sinh; đại vận vẫn gửi khoảng tuổi của chặng).
  final String khoangTuoi;

  /// JSON gọn của lá số đã tính — toàn bộ dữ liệu gửi đi.
  final Map<String, dynamic> laSoJson;

  /// Tập mã căn cứ đã gửi (C01…C12 cung, QH01…QH12 quan hệ
  /// xung/tam hợp từng cung, S01… chính tinh đóng cung kèm độ
  /// sáng, TH1…TH4, LH1…LH4, DV, DVK, TV, TT, THAN, NM). Mã
  /// ngoài tập này trong bài luận = bịa.
  final Set<String> maCanCu;

  /// Bảng mã căn cứ đầy đủ kèm bao phủ sao/cung/hóa/Thân/độ
  /// sáng/quan hệ — lớp kiểm cấu trúc đối chiếu từng nhận định
  /// với bảng này (làn T6).
  final Map<String, TuViAiMaCanCu> bangMa;

  /// Mọi tên sao thật sự có trên lá số (kể cả sao lưu, chủ Mệnh/
  /// chủ Thân). Sao ngoài tập này bị nhắc trong bài = nghi bịa.
  final Set<String> tenSaoTrongLa;

  /// Năm dương lịch được phép nhắc trong bài (chỉ năm xem).
  final Set<int> namHopLe;

  /// Khoảng tuổi được phép nhắc: khoảng tuổi hiện tại, đại vận
  /// hiện tại và đại vận kế tiếp (nếu có).
  final Set<String> khoangTuoiHopLe;

  /// Bảng đối chiếu cặp sao–cung cho lớp kiểm (chặn C1): tên sao →
  /// các cung sao đó thật sự đóng (gồm sao lưu năm xem, tên trùng
  /// sao gốc thì hợp cả hai vị trí).
  final Map<String, Set<String>> saoTheoCung;

  /// Tứ hóa → cung đóng ("Hóa Lộc"…, gồm "Lưu Hóa Lộc"…).
  final Map<String, Set<String>> hoaTheoCung;

  /// Chính tinh → độ sáng thật (Miếu/Vượng/Đắc/Bình/Hãm).
  final Map<String, Set<String>> saoDoSong;

  /// Cung Thân cư thật.
  final String thanCuCung;

  /// Bảng quan hệ cung tính từ chi (làn T4, phản biện lại lần 2
  /// B1): tên cung → tập cung xung chiếu (chi đối diện, +6) và
  /// tam hợp (chi ±4) của cung đó. Chỉ là sự kiện cấu trúc engine
  /// cấp, không kèm diễn giải. Lớp kiểm dùng để miễn trừ luận
  /// chiếu CHỈ khi cung đích đúng là xung/tam hợp của cung sao
  /// đóng; prompt cũng nhận bảng này trong JSON từng cung
  /// (`xungChieu`/`tamHop`) để model luận chiếu đúng đích.
  final Map<String, Set<String>> quanHeCung;

  /// Tên chi → tên cung chức năng thật trên lá (làn T7, phản
  /// biện cấu trúc B1): model gọi cung theo chi ("cung Ngọ")
  /// thì lớp kiểm ánh xạ về cung thật để kiểm cặp/bao phủ,
  /// không để tên chi qua mặt kiểm tra. Khóa giữ dấu để phân
  /// biệt Tý/Tỵ.
  final Map<String, String> cungTheoChi;

  /// Trích Lớp A từ lá số engine đã lập. Chỉ đọc các trường đã tính
  /// của [chart]; cố ý không đọc `chart.input` (họ tên/ngày giờ sinh).
  factory TuViAiDuLieu.tuLaSo(TuViChart chart) {
    final maCanCu = <String>{};
    final tenSaoTrongLa = <String>{chart.chuMenh, chart.chuThan};
    final saoTheoCung = <String, Set<String>>{};
    final hoaTheoCung = <String, Set<String>>{};
    final saoDoSong = <String, Set<String>>{};

    String maCung(TuViCung c) =>
        'C${(c.chiCung + 1).toString().padLeft(2, '0')}';
    String maQuanHe(TuViCung c) =>
        'QH${(c.chiCung + 1).toString().padLeft(2, '0')}';
    String tenCungCua(TuViCung c) => tenCung[c.chiCung];
    final bangMa = <String, TuViAiMaCanCu>{};
    var soMaSao = 0;

    // Bảng quan hệ cung từ chi: xung chiếu = chi đối diện (+6),
    // tam hợp = chi ±4 (mod 12). Tên cung tra theo chi thật của
    // từng cung trên lá, không suy từ thứ tự chức năng.
    final tenCungTheoChi = {for (final c in chart.cung) c.chi: tenCungCua(c)};
    String cungTaiChi(int chi) => tenCungTheoChi[chi % 12]!;
    final quanHeCung = <String, Set<String>>{
      for (final c in chart.cung)
        tenCungCua(c): {
          cungTaiChi(c.chi + 6),
          cungTaiChi(c.chi + 4),
          cungTaiChi(c.chi + 8),
        },
    };

    // 12 cung rút gọn: chính tinh kèm độ sáng/tứ hóa, phụ tinh và
    // tạp diệu chỉ liệt kê tên, sao lưu năm xem.
    final cungJson = <Map<String, dynamic>>[];
    final cungTheoChiCung = <int, TuViCung>{};
    for (final c in chart.cung) {
      cungTheoChiCung[c.chiCung] = c;
      maCanCu.add(maCung(c));
      final chinhTinh = <Map<String, dynamic>>[];
      final saoKhac = <String>[];
      for (final s in c.sao) {
        tenSaoTrongLa.add(s.ten);
        saoTheoCung.putIfAbsent(s.ten, () => {}).add(tenCungCua(c));
        if (s.doSong != null) {
          saoDoSong.putIfAbsent(s.ten, () => {}).add(tenDoSong(s.doSong!));
        }
        for (final h in s.tuHoa) {
          hoaTheoCung
              .putIfAbsent(tenTuHoa[h.index], () => {})
              .add(tenCungCua(c));
        }
        if (s.loai == LoaiSao.chinhTinh) {
          chinhTinh.add({
            'ten': s.ten,
            if (s.doSong != null) 'sang': tenDoSong(s.doSong!),
            if (s.tuHoa.isNotEmpty)
              'hoa': [for (final h in s.tuHoa) tenTuHoa[h.index]],
          });
        } else {
          saoKhac.add(s.ten);
        }
      }
      tenSaoTrongLa.addAll(c.saoLuu);
      for (final ten in c.saoLuu) {
        saoTheoCung.putIfAbsent(ten, () => {}).add(tenCungCua(c));
      }
      // Mã Sxx cho từng chính tinh đóng cung kèm độ sáng (T6):
      // gắn mã S là bao phủ đúng sao đó + cung đóng + độ sáng.
      for (final ct in chinhTinh) {
        soMaSao++;
        final maSao = 'S${soMaSao.toString().padLeft(2, '0')}';
        ct['ev'] = maSao;
        maCanCu.add(maSao);
        bangMa[maSao] = TuViAiMaCanCu(
          ma: maSao,
          moTa:
              '${ct['ten']}${ct['sang'] != null ? ' (${ct['sang']})' : ''} '
              'đóng cung ${tenCungCua(c)}',
          sao: {ct['ten'] as String},
          cung: {tenCungCua(c)},
          hoa: {for (final h in (ct['hoa'] as List? ?? const [])) '$h'},
          doSong: {
            if (ct['sang'] != null) ct['ten'] as String: {'${ct['sang']}'},
          },
        );
      }
      // Mã cung Cxx bao phủ cung + mọi sao/hóa đóng cung đó;
      // mã QHxx bao phủ quan hệ xung/tam hợp của cung (chỉ cung,
      // luận chiếu phải gắn thêm mã cung/mã sao của sao đóng).
      final saoTrongCung = {for (final s in c.sao) s.ten, ...c.saoLuu};
      final hoaTrongCung = {
        for (final s in c.sao)
          for (final h in s.tuHoa) tenTuHoa[h.index],
      };
      bangMa[maCung(c)] = TuViAiMaCanCu(
        ma: maCung(c),
        moTa: 'Cung ${tenCungCua(c)} (${tenCan[c.can]} ${tenChi[c.chi]})',
        sao: saoTrongCung,
        cung: {tenCungCua(c)},
        hoa: hoaTrongCung,
        doSong: {
          for (final s in c.sao)
            if (s.doSong != null) s.ten: {tenDoSong(s.doSong!)},
        },
      );
      maCanCu.add(maQuanHe(c));
      bangMa[maQuanHe(c)] = TuViAiMaCanCu(
        ma: maQuanHe(c),
        moTa:
            'Cung ${tenCungCua(c)} xung chiếu ${cungTaiChi(c.chi + 6)}, '
            'tam hợp ${cungTaiChi(c.chi + 4)} và ${cungTaiChi(c.chi + 8)}',
        cung: {
          tenCungCua(c),
          cungTaiChi(c.chi + 6),
          cungTaiChi(c.chi + 4),
          cungTaiChi(c.chi + 8),
        },
        quanHeTu: tenCungCua(c),
        dichQuanHe: {
          cungTaiChi(c.chi + 6),
          cungTaiChi(c.chi + 4),
          cungTaiChi(c.chi + 8),
        },
      );
      cungJson.add({
        'ev': maCung(c),
        'evQuanHe': maQuanHe(c),
        'ten': tenCungCua(c),
        'canChi': '${tenCan[c.can]} ${tenChi[c.chi]}',
        if (c.laThan) 'than': true,
        if (c.tuanTrung) 'tuan': true,
        if (c.trietLo) 'triet': true,
        'chinhTinh': chinhTinh,
        // Quan hệ cấu trúc (T4): cung xung chiếu + hai cung tam
        // hợp của cung này, chỉ tên cung, không diễn giải.
        'xungChieu': cungTaiChi(c.chi + 6),
        'tamHop': [cungTaiChi(c.chi + 4), cungTaiChi(c.chi + 8)],
        if (saoKhac.isNotEmpty) 'saoKhac': saoKhac,
        if (c.saoLuu.isNotEmpty) 'saoLuu': c.saoLuu,
      });
    }
    cungJson.sort((a, b) => (a['ev'] as String).compareTo(b['ev'] as String));

    // Tứ hóa gốc: sao nào hóa gì, đóng cung nào.
    final tuHoaJson = <Map<String, dynamic>>[];
    for (final hoa in TuHoa.values) {
      for (final c in chart.cung) {
        for (final s in c.sao) {
          if (!s.tuHoa.contains(hoa)) continue;
          final ev = 'TH${hoa.index + 1}';
          maCanCu.add(ev);
          bangMa[ev] = TuViAiMaCanCu(
            ma: ev,
            moTa: '${s.ten} ${tenTuHoa[hoa.index]} đóng cung ${tenCungCua(c)}',
            sao: {s.ten},
            cung: {tenCungCua(c)},
            hoa: {tenTuHoa[hoa.index]},
          );
          tuHoaJson.add({
            'ev': ev,
            'loai': tenTuHoa[hoa.index],
            'sao': s.ten,
            'cung': tenCungCua(c),
          });
        }
      }
    }

    // Tứ hóa lưu năm xem (rỗng khi năm xem = năm sinh).
    final luuHoaJson = <Map<String, dynamic>>[];
    for (final e in chart.tuHoaLuu.entries) {
      final ev = 'LH${e.value.index + 1}';
      maCanCu.add(ev);
      tenSaoTrongLa.add(e.key);
      String? cungChua;
      for (final c in chart.cung) {
        if (c.sao.any((s) => s.ten == e.key)) cungChua = tenCungCua(c);
      }
      if (cungChua != null) {
        hoaTheoCung
            .putIfAbsent('Lưu ${tenTuHoa[e.value.index]}', () => {})
            .add(cungChua);
      }
      bangMa[ev] = TuViAiMaCanCu(
        ma: ev,
        moTa:
            '${e.key} Lưu ${tenTuHoa[e.value.index]} năm xem'
            '${cungChua != null ? ' tại cung $cungChua' : ''}',
        sao: {e.key},
        cung: {?cungChua},
        hoa: {'Lưu ${tenTuHoa[e.value.index]}'},
      );
      luuHoaJson.add({
        'ev': ev,
        'loai': 'Lưu ${tenTuHoa[e.value.index]}',
        'sao': e.key,
        'cung': ?cungChua,
      });
    }

    // Đại vận hiện tại + kỳ kế; tiểu vận rút gọn theo năm xem.
    Map<String, dynamic>? daiVanJson(DaiVan? dv, String ev) {
      if (dv == null) return null;
      maCanCu.add(ev);
      final cung = chart.cung.firstWhere((c) => c.chi == dv.chi);
      bangMa[ev] = TuViAiMaCanCu(
        ma: ev,
        moTa:
            'Đại vận ${ev == 'DV' ? 'hiện tại' : 'kế tiếp'} '
            '${dv.tuoiBatDau}-${dv.tuoiKetThuc} tuổi tại cung '
            '${tenCungCua(cung)}',
        cung: {tenCungCua(cung)},
      );
      return {
        'ev': ev,
        'tuoi': '${dv.tuoiBatDau}-${dv.tuoiKetThuc}',
        'cung': tenCungCua(cung),
      };
    }

    final dvHienTai = chart.daiVanHienTai;
    DaiVan? dvKe;
    if (dvHienTai != null) {
      final i = chart.daiVan.indexOf(dvHienTai);
      if (i >= 0 && i + 1 < chart.daiVan.length) dvKe = chart.daiVan[i + 1];
    }

    // Tam phương tứ chính của Mệnh: Mệnh–Tài Bạch–Quan Lộc–Thiên Di
    // (chiCung 0/4/8/6). Chỉ cấp tên cung + mã căn cứ, AI tự đọc
    // chi tiết sao từ mục cung tương ứng.
    maCanCu.add('TT');
    final tamPhuong = {
      'ev': 'TT',
      'cung': [
        for (final offset in [0, 4, 8, 6])
          if (cungTheoChiCung[offset] != null)
            {'ten': tenCung[offset], 'ev': maCung(cungTheoChiCung[offset]!)},
      ],
    };

    final cungThan = chart.cung.firstWhere((c) => c.laThan);
    maCanCu.addAll(['THAN', 'NM', 'TV']);
    bangMa['TT'] = TuViAiMaCanCu(
      ma: 'TT',
      moTa: 'Tam phương tứ chính của Mệnh: Mệnh, Tài Bạch, Quan Lộc, Thiên Di',
      cung: {'Mệnh', 'Tài Bạch', 'Quan Lộc', 'Thiên Di'},
    );
    bangMa['THAN'] = TuViAiMaCanCu(
      ma: 'THAN',
      moTa: 'Thân cư cung ${tenCungCua(cungThan)}',
      cung: {tenCungCua(cungThan)},
      than: true,
    );
    bangMa['NM'] = TuViAiMaCanCu(
      ma: 'NM',
      moTa:
          'Nền lá số: ${chart.napAmBanMenh}, ${chart.tenCuc}, '
          'chủ Mệnh ${chart.chuMenh}, chủ Thân ${chart.chuThan}',
      sao: {chart.chuMenh, chart.chuThan},
    );
    bangMa['TV'] = TuViAiMaCanCu(
      ma: 'TV',
      moTa: 'Năm xem ${chart.namXem} (sao lưu/lưu hóa trong từng cung)',
    );

    final batDauBand = ((chart.tuoi - 1) ~/ 10) * 10 + 1;
    final khoangTuoi = '$batDauBand-${batDauBand + 9}';

    final laSoJson = <String, dynamic>{
      'v': 2,
      'namXem': chart.namXem,
      'khoangTuoi': khoangTuoi,
      'nen': {
        'ev': 'NM',
        'napAmBanMenh': chart.napAmBanMenh,
        'cuc': chart.tenCuc,
        'chuMenh': chart.chuMenh,
        'chuThan': chart.chuThan,
      },
      'than': {'ev': 'THAN', 'cuCung': tenCungCua(cungThan)},
      'tamPhuongMenh': tamPhuong,
      'cung': cungJson,
      'tuHoa': tuHoaJson,
      if (luuHoaJson.isNotEmpty) 'luuHoaNamXem': luuHoaJson,
      if (daiVanJson(dvHienTai, 'DV') != null)
        'daiVanHienTai': daiVanJson(dvHienTai, 'DV'),
      if (daiVanJson(dvKe, 'DVK') != null) 'daiVanKe': daiVanJson(dvKe, 'DVK'),
      'namXemChiTiet': {
        'ev': 'TV',
        'nam': chart.namXem,
        'ghiChu': 'Sao lưu và lưu hóa của năm xem nằm trong từng cung.',
      },
    };

    return TuViAiDuLieu._(
      namXem: chart.namXem,
      khoangTuoi: khoangTuoi,
      laSoJson: laSoJson,
      maCanCu: maCanCu,
      tenSaoTrongLa: tenSaoTrongLa,
      namHopLe: {chart.namXem},
      khoangTuoiHopLe: {
        khoangTuoi,
        if (dvHienTai != null)
          '${dvHienTai.tuoiBatDau}-${dvHienTai.tuoiKetThuc}',
        if (dvKe != null) '${dvKe.tuoiBatDau}-${dvKe.tuoiKetThuc}',
      },
      saoTheoCung: saoTheoCung,
      hoaTheoCung: hoaTheoCung,
      saoDoSong: saoDoSong,
      thanCuCung: tenCungCua(cungThan),
      quanHeCung: quanHeCung,
      bangMa: bangMa,
      cungTheoChi: {for (final c in chart.cung) tenChi[c.chi]: tenCungCua(c)},
    );
  }

  /// Chuỗi JSON gửi trong prompt.
  String get laSoChuoiJson => jsonEncode(laSoJson);
}
