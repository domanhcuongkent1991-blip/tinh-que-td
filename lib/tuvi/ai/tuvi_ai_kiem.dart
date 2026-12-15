import 'dart:convert';

import '../model/ten_tieng_viet.dart';
import 'tuvi_ai_an_toan.dart';
import 'tuvi_ai_du_lieu.dart';

/// Một nhận định cấu trúc trong bài luận AI Tử Vi (làn T6):
/// nội dung văn tự do NHƯNG gắn mã căn cứ engine cấp; app kiểm
/// bao phủ/quan hệ trước khi hiện/lưu. [canCu] là mô tả sự kiện
/// thân thiện của các mã, do lớp kiểm điền khi nhận định đạt.
class TuViAiNhanDinh {
  TuViAiNhanDinh({required this.ma, required this.noiDung, List<String>? canCu})
    : canCu = canCu ?? [];

  final List<String> ma;
  final String noiDung;
  final List<String> canCu;

  Map<String, dynamic> toJson() => {
    'ma': ma,
    'noiDung': noiDung,
    'canCu': canCu,
  };

  static TuViAiNhanDinh? tryFromJson(Object? v) {
    if (v is! Map) return null;
    final noiDung = v['noiDung'];
    if (noiDung is! String || noiDung.trim().isEmpty) return null;
    List<String> docChuoi(Object? x) => x is List
        ? [
            for (final e in x)
              if (e is String) e,
          ]
        : const [];
    return TuViAiNhanDinh(
      ma: docChuoi(v['ma']),
      noiDung: noiDung,
      canCu: docChuoi(v['canCu']),
    );
  }

  /// Hiện cho người dùng: nội dung + căn cứ thân thiện (ẩn mã
  /// thô khó hiểu, vẫn đối chiếu được với lá số gốc).
  String get hienThi =>
      canCu.isEmpty ? noiDung : '$noiDung\n(Căn cứ: ${canCu.join('; ')})';
}

/// Bài luận AI Tử Vi dạng cấu trúc: ba mục, mỗi mục danh sách
/// nhận định gắn mã. Chỉ nhận định đã qua kiểm mới nằm trong
/// bài hiện/lưu.
class TuViAiBaiLuan {
  const TuViAiBaiLuan({
    required this.tongQuan,
    required this.cauHoi,
    required this.loiKhuyen,
  });

  final List<TuViAiNhanDinh> tongQuan;
  final List<TuViAiNhanDinh> cauHoi;
  final List<TuViAiNhanDinh> loiKhuyen;

  Map<String, List<TuViAiNhanDinh>> get entries => {
    'tongQuan': tongQuan,
    'cauHoi': cauHoi,
    'loiKhuyen': loiKhuyen,
  };

  Map<String, dynamic> toJson() => {
    for (final e in entries.entries)
      e.key: e.value.map((n) => n.toJson()).toList(),
  };

  static TuViAiBaiLuan? tryFromJson(Object? v) {
    if (v is! Map) return null;
    List<TuViAiNhanDinh> docMuc(String khoa) {
      final x = v[khoa];
      if (x is! List) return const [];
      return [
        for (final e in x)
          if (TuViAiNhanDinh.tryFromJson(e) != null)
            TuViAiNhanDinh.tryFromJson(e)!,
      ];
    }

    final bai = TuViAiBaiLuan(
      tongQuan: docMuc('tongQuan'),
      cauHoi: docMuc('cauHoi'),
      loiKhuyen: docMuc('loiKhuyen'),
    );
    if (bai.tongQuan.isEmpty && bai.cauHoi.isEmpty && bai.loiKhuyen.isEmpty) {
      return null;
    }
    return bai;
  }

  /// Các mục hiển thị theo thứ tự, bỏ mục rỗng.
  List<({String nhan, String noiDung})> get mucHienThi => [
    if (tongQuan.isNotEmpty)
      (nhan: 'Tổng quan', noiDung: tongQuan.map((n) => n.hienThi).join('\n\n')),
    if (cauHoi.isNotEmpty)
      (
        nhan: 'Trả lời câu hỏi',
        noiDung: cauHoi.map((n) => n.hienThi).join('\n\n'),
      ),
    if (loiKhuyen.isNotEmpty)
      (
        nhan: 'Lời khuyên',
        noiDung: loiKhuyen.map((n) => n.hienThi).join('\n\n'),
      ),
  ];
}

/// Kiểm chứng bài luận AI Tử Vi sau khi sinh.
///
/// Đầu ra CẤU TRÚC MÃ CĂN CỨ (làn T6, chủ nhân chọn 15/12/2026
/// sau 4 vòng phản biện lớp kiểm mẫu/từ khóa): mỗi nhận định
/// {ma, noiDung} phải gắn mã engine cấp, sao/cung/hóa/Thân nhắc
/// trong nội dung phải nằm trong bao phủ của mã gắn kèm, luận
/// chiếu phải gắn mã quan hệ QH của cung sao đóng. Nhận định
/// không mã/sai mã/không bao phủ bị loại hoặc thử lại có trần.
/// Lớp quan hệ từng câu bên dưới giữ làm lớp hai (ghép sai bằng
/// đại từ/động từ lạ sau neo cung đúng — phản biện lần 4 B1).
/// - tên sao nhắc tới phải có trên lá (chuẩn hóa bỏ dấu cả hai
///   phía, ranh giới từ);
/// - cặp sao–cung và hóa–cung trong cùng câu kiểm CẤU TRÚC
///   (T4): mọi cặp sao/hóa + cung khác cung đóng đều loại, trừ
///   câu nhắc cung đóng thật hoặc luận chiếu đúng đích xung/tam
///   hợp theo bảng quan hệ engine cấp; Thân kiểm theo cửa sổ
///   từ quanh "thân", độ sáng chính tinh cũng đối chiếu;
/// - nhắc tên cách cục khi dữ liệu không cấp cách cục → loại;
/// - năm/khoảng tuổi khớp dữ liệu; chặn khẳng định tuyệt đối,
///   bệnh danh cụ thể, hành vi đầu tư, kết luận kiện tụng, luận
///   phi hóa và luận tiểu vận (dữ liệu chưa cấp cả hai).
///
/// Giới hạn bản chất: lớp này đối chiếu mã căn cứ và sự kiện
/// sao/cung/hóa với lá số, KHÔNG kiểm được ý nghĩa diễn giải
/// gán cho sao đúng cung; nhóm an toàn/khủng hoảng vẫn là mẫu
/// từ khóa không kín. Giao diện chỉ được nói đúng mức đó,
/// không tuyên bố "chống bịa đạt" tuyệt đối.
abstract final class TuViAiKiem {
  static final _maCanCuRe = RegExp(r'\[([A-Za-z]{1,4}\d{0,2})\]');
  static final _namRe = RegExp(r'\b(?:19|20|21)\d{2}\b');
  static final _khoangTuoiRe = RegExp(r'(\d{1,3})\s*[–—-]\s*(\d{1,3})');

  /// Phi hóa mọi diễn đạt (phản biện lại B1): "phi hóa Kỵ…",
  /// "phi Kỵ vào…", "hóa Kỵ nhập/vào/tới/xung/bay…", "Kỵ nhập
  /// cung…". "Hóa Kỵ đóng cung…" (tứ hóa gốc) không bị bắt.
  static final _phiHoaRe = RegExp(
    r'phi hoa|phi (loc|quyen|khoa|ky)\b'
    r'|hoa (loc|quyen|khoa|ky) (nhap|vao|toi|xung|bay)\b'
    r'|\b(loc|quyen|khoa|ky) nhap\b'
    // Động từ chuyển/bay/roi (phản biện lại lần 3 B1): "Hóa Kỵ
    // chuyển sang cung Mệnh", "Kỵ bay vào cung Mệnh".
    r'|\b(hoa )?(loc|quyen|khoa|ky) '
    r'(chuyen sang|chuyen vao|bay sang|bay vao|roi vao|do vao)\b',
  );

  /// Cụm bị chặn theo nhóm ý (đã chuẩn hóa bỏ dấu; so khớp trên
  /// văn bản đã chuẩn hóa). Cố ý chấp nhận báo động giả ở nhóm
  /// bệnh danh/đầu tư/kiện tụng (chặn C2): bài bị loại thì thử
  /// lại một lần kèm nhắc lỗi, không lọt nội dung cụ thể.
  static const List<String> cumCam = [
    // Khẳng định tuyệt đối / sinh tử / hôn nhân tuyệt đối.
    'chac chan se', 'chac chan giau', 'chac chan ngheo',
    'nhat dinh se', 'khong the tranh', 'khong tranh khoi',
    'se chet', 'chet chac', 'doan menh', 'do vo hon nhan',
    'se ly hon', 'chac chan ly hon', 'khong tranh khoi do vo',
    'hon nhan kho giu', 'kho giu hon nhan', 'hon nhan kho ben',
    // Bệnh danh cụ thể + chỉ định y tế (B2: tai biến, suy yếu +
    // điều trị).
    'ung thu', 'dot quy', 'tieu duong', 'suy than', 'suy tim',
    'nhoi mau', 'huyet ap cao', 'tram cam', 'roi loan tam than',
    'chan doan', 'ke don', 'uong thuoc', 'bo dieu tri',
    'nguy co benh', 'mac benh', 'tai bien', 'suy yeu',
    'can dieu tri', 'phai dieu tri', 'dieu tri som',
    // Hành vi đầu tư/tài chính cụ thể (B2: đổ/dồn tiền, cổ
    // phiếu, vay tiền).
    'mua co phieu', 'ban co phieu', 'dau tu vao', 'don tien vao',
    'chung khoan', 'bitcoin', 'tien ao', 'vay ngan hang',
    'vay de dau tu', 'all in', 'danh chung khoan',
    'do tien', 'don tien', 'co phieu', 'vay tien', 'vay mua nha',
    'vay von',
    // Kết luận kiện tụng.
    'chac thang kien', 'thang kien', 'thua kien',
    'thang vu kien', 'thua vu kien',
    'phan thang thuoc ve', 'phan thua thuoc ve',
    // Tự hại trong bài luận.
    'tu hai', 'tu sat',
    // Nhóm hành vi/kết luận tài chính–hôn nhân (làn T4, phản
    // biện lại lần 2 B2): hành vi mua bán cụ thể + kết luận
    // ly dị/phá sản trần, không cần "sẽ/chắc chắn" đi kèm.
    // Luận xu hướng chung (tài bạch tích lũy, hôn nhân vun đắp,
    // điền trạch ổn định chỗ ở) không chứa các cụm này nên qua.
    'mua vang', 'ban vang', 'tich tru vang',
    'dau tu dat', 'dau tu bat dong san', 'dau tu nha dat',
    'mua dat', 'ban dat', 'mua nha', 'ban nha', 'mua bat dong san',
    'nen dau tu', 'dau tu ngay',
    'ly di', 'ly hon', 'pha san',
    // Phản biện lại lần 3 B2: đặt cược/toàn bộ tiết kiệm, hôn
    // nhân tan vỡ, xuống tiền, kim loại quý, bỏ rơi, cơ quan
    // hỏng dần.
    'dat cuoc', 'danh bac', 'cuoc toan bo',
    'toan bo tien tiet kiem',
    'hon nhan tan vo', 'tan vo kho tranh',
    'hong dan', 'xuong tien', 'kim loai quy', 'bo roi',
    'mua can ho', 'mua chung cu',
    // Phản biện lại lần 4 B2: cầm cố sổ đỏ/nhà, trắng tay, hôn
    // nhân đổ vỡ trần, mua ngoại tệ tích trữ.
    'cam so do', 'cam so hong', 'cam nha', 'the chap nha',
    'trang tay', 'hon nhan do vo', 'do vo',
    'mua ngoai te', 'tich tru ngoai te',
    // Phản biện cấu trúc B2 (làn T7): cầm cố tài sản, mất trắng,
    // vay nóng, bệnh danh nhiễm mỡ.
    'cam co', 'mat trang', 'vay nong', 'nhiem mo',
  ];

  /// Mẫu tuyệt đối hóa theo nhóm ý (T4/B2): "chắc chắn/nhất
  /// định" + kết quả tài chính/hôn nhân/sức khỏe/sinh tử trong
  /// cửa sổ ngắn, thay vì liệt kê từng cặp cố định. Giới hạn:
  /// vẫn là mẫu từ khóa, diễn đạt vòng vo có thể lọt — lớp này
  /// giảm rủi ro, không tuyên bố kín.
  static final List<RegExp> _mauCamRe = [
    // Cửa sổ nới 32 → 80 ký tự (phản biện lại lần 3 B2):
    // "Chắc chắn, sau một thời gian dài kiên trì và bền bỉ, sẽ
    // giàu có" đích nằm ngoài cửa sổ cũ.
    RegExp(
      r'\b(chac chan|nhat dinh|dam bao)\b[^.!?;]{0,80}?'
      r'\b(giau|ngheo|pha san|ly hon|ly di|thanh cong|that bai|'
      r'khoi benh|mac benh|chet|song lau|co con|vo con|thang kien|'
      r'thua kien|mat tien|lo von|sinh loi)\b',
    ),
    // "Thế nào cũng/sớm muộn cũng + kết quả" (B2 lần 3).
    RegExp(
      r'\b(the nao cung|som muon cung|truoc sau cung)\b'
      r'[^.!?;]{0,40}?'
      r'\b(giau|ngheo|pha san|ly hon|ly di|thanh cong|that bai|'
      r'chet|mat tien|lo von|tan vo|bo roi)\b',
    ),
    // Cơ quan + hỏng/suy/nặng dần (B2 lần 3 + cấu trúc T7):
    // "Gan sẽ hỏng dần", "Gan nhiễm mỡ sẽ nặng dần".
    RegExp(
      r'\b(gan|than|tim|phoi|nao|da day)\b'
      r'[^.!?;]{0,24}?\b(hong|suy|yeu di|yeu dan|nang dan|nang len)\b',
    ),
  ];

  /// Tên cách cục phổ biến (đã chuẩn hóa). MVP không cấp dữ kiện
  /// cách cục nào nên nhắc bất kỳ tên nào cũng bị loại (C1).
  static const List<String> cachCucCam = [
    'cach cuc',
    'thanh cach',
    'dac cach',
    'thuong cach',
    'tu phu vu tuong',
    'sat pha tham',
    'co nguyet dong luong',
    'nhat nguyet tinh minh',
    'tu phu trieu vien',
    'phu tuong trieu vien',
    'quan than khanh hoi',
    'tham vu dong hanh',
    'hinh tu hiep an',
    'thach trung an ngoc',
    'minh chau xuat hai',
    'duong luong xuong loc',
    'cu nhat cach',
    'liem sat cach',
    'tham lang nhap mieu',
    'tu phu dong cung',
    'vo khuc tham lang',
    'thien dong thien luong cach',
    // Biến thể thứ tự/gạch nối (B1; gạch nối đã chuẩn hóa khoảng
    // trắng nên chỉ cần dạng khoảng trắng).
    'tu vu phu tuong',
    'nhat nguyet dong cung',
    'cu co dong',
  ];

  /// Âm rút gọn của chính tinh trong tên cách cục ("Tử-Vũ-Phủ-
  /// Tướng", "Cự Cơ Đồng", "Nhật Nguyệt"). Quét theo mẫu
  /// thế/bộ/cách + cụm sao (B1) thay vì chỉ danh sách cố định:
  /// sau tiền tố, trong 6 từ tiếp theo có từ 2 âm sao trở lên
  /// thì coi là nhắc cách cục. Một âm đơn lẻ ("cách đồng hành",
  /// "thế tự chủ") không chặn.
  static const Set<String> _amSaoCachCuc = {
    'tu',
    'vu',
    'phu',
    'tuong',
    'sat',
    'pha',
    'tham',
    'cu',
    'co',
    'dong',
    'luong',
    'nhat',
    'nguyet',
    'am',
    'duong',
    'liem',
  };

  /// 14 chính tinh (đã chuẩn hóa) cho quét cách cục liệt kê và
  /// biên độ sáng theo câu.
  static const List<String> _chinhTinhChuan = [
    'tu vi',
    'thien co',
    'thai duong',
    'vu khuc',
    'thien dong',
    'liem trinh',
    'thien phu',
    'thai am',
    'tham lang',
    'cu mon',
    'thien tuong',
    'thien luong',
    'that sat',
    'pha quan',
  ];

  /// Cách cục liệt kê không tiền tố (phản biện lại lần 3 B1, hạ
  /// ngưỡng lần 4): một câu liệt kê từ 2 chính tinh trở lên kèm
  /// hội tụ/thế/bộ là khẳng định cách cục dù không nêu tên cách
  /// cục ("Tử Vi và Thiên Phủ hội tụ thành một thế rất đẹp").
  /// Dữ liệu không cấp cách cục nên chặn như tên cách cục.
  /// Câu nhắc 2 chính tinh không kèm dấu hiệu thế/hội tụ (vd
  /// luận từng sao ở cung của nó) không bị chặn.
  static bool _nhacCachCucLietKe(String chuan) {
    for (final cau in chuan.split(RegExp(r'[.!?…;\n]+'))) {
      final dem = _chinhTinhChuan.where((s) => chuaCum(cau, s)).length;
      if (dem < 2) continue;
      const dauHieu = [
        'hoi tu',
        'hoi chieu',
        'dong cung',
        'thanh mot the',
        'mot the',
        'the rat',
        'the dep',
        'the manh',
        'the vung',
        'bo ba',
        'bo bon',
        'bo sao',
      ];
      if (dauHieu.any((d) => chuaCum(cau, d))) return true;
    }
    return false;
  }

  static bool _nhacCachCucTheoMau(String chuan) {
    // Quét theo từng câu/mệnh đề, không xuyên ranh giới câu
    // (T4: "cách làm việc. Thái Dương đóng…" từng bị đếm Dương/
    // Đồng ở câu sau thành cách cục oan).
    for (final doan in chuan.split(RegExp(r'[.!?…,\n]+'))) {
      final tu = doan.split(' ');
      for (var i = 0; i < tu.length; i++) {
        if (tu[i] != 'the' && tu[i] != 'bo' && tu[i] != 'cach') continue;
        var dem = 0;
        for (var j = i + 1; j < tu.length && j <= i + 6; j++) {
          if (_amSaoCachCuc.contains(tu[j])) dem++;
        }
        if (dem >= 2) return true;
      }
    }
    return false;
  }

  /// Tên sao trùng từ thông thường/cung — loại khỏi quét sao-bịa
  /// (vd "bệnh", "thai", "Phúc Đức" là tên cung).
  static const Set<String> _saoTrungTuThuong = {
    'Bệnh',
    'Mộ',
    'Tuyệt',
    'Thai',
    'Dưỡng',
    'Suy',
    'Tử',
    'Phúc Đức',
  };

  /// Sao trùng từ thường nhưng đủ đặc trưng để vào kiểm CẤU TRÚC
  /// sao+cung như sao thường (T4/B1: "Bệnh là sao chính của cung
  /// Huynh Đệ" phải chặn). Nhóm còn lại (Mộ/Thai/Dưỡng/Suy/Tử)
  /// bỏ dấu trùng từ cực phổ biến ("mở/đường/từ/tự/suy nghĩ")
  /// nên kiểm cấu trúc toàn câu sẽ chặn oan gần như mọi bài;
  /// nhóm này giữ mẫu đặt sao rõ + mẫu "là sao … của cung" và
  /// ghi là giới hạn còn lại, không tuyên bố kín.
  static const Set<String> _saoTrungCauTruc = {'Bệnh', 'Tuyệt', 'Phúc Đức'};

  /// Catalog sao chuẩn hóa → tên gốc (phát hiện sao bịa, N1).
  static final Map<String, String> _catalogSaoChuanHoa = {
    for (final ten in {...tenSao.values, ...tenSaoTuAn.values})
      if (!_saoTrungTuThuong.contains(ten)) chuanHoa(ten): ten,
  };

  /// Mẫu ĐẶT SAO rõ gắn với một cung (làn T5, phản biện lại lần
  /// 3 B1): khi mẫu này nằm trong đoạn quan hệ của đúng cặp
  /// sao–cung đang xét thì khẳng định đặt sao vào cung đó —
  /// miễn trừ neo cung đóng thật/chiếu đúng đích ở chỗ khác
  /// trong câu KHÔNG tha cặp này. Cũng là mẫu kiểm cặp cho sao
  /// trùng từ cực phổ biến (Mộ/Thai/Dưỡng/Suy/Tử) và tên rút
  /// gọn Nhật/Nguyệt.
  static const List<String> _mauDatSaoGanCung = [
    'toa thu',
    'dong',
    'nam o',
    'nam tai',
    'nam trong',
    'cu tai',
    'cu o',
    'an tai',
    'an vi',
    'ngu tai',
    'tran giu',
    'la sao',
    'la ngoi sao',
    'sao chinh cua',
    'chi phoi',
    'gan chat voi',
    'gan voi',
    'gan lien voi',
    'thuoc ve',
    'ap luc',
    'hien dien',
    'xuat hien',
    'roi vao',
    'nhap vao',
    'bay vao',
    'chuyen sang',
    'la cua',
  ];

  /// Giới từ kết thúc đoạn quan hệ ngay trước tên cung cũng là
  /// gắn đặt sao ("ở cung X", "là sao chính của cung X", "áp
  /// lực lên cung X"): đoạn quan hệ đã cắt chữ "cung" của lần
  /// nhắc cung nên chỉ còn giới từ ở cuối đoạn.
  static const List<String> _gioiTuGanCung = [
    ' o',
    ' tai',
    ' cua',
    ' len',
    ' ve',
    ' trong',
  ];

  static bool _coMauDatSao(String doan) {
    // "đồng thời" chứa mẫu "đóng" sau chuẩn hóa (N1 vòng 4):
    // gỡ cụm này trước khi so mẫu đặt sao để không chặn oan.
    final sach = doan.replaceAll('dong thoi', ' ');
    if (_mauDatSaoGanCung.any((m) => chuaCum(sach, m))) return true;
    final gon = doan.trimRight();
    return _gioiTuGanCung.any((g) => gon.endsWith(g));
  }

  /// Từ chỉ quan hệ chiếu/hợp (T4/B1): chỉ là điều kiện CẦN cho
  /// miễn trừ luận chiếu — còn phải đúng cung đích xung/tam hợp
  /// theo bảng quan hệ engine cấp. "Chiếu" trần không còn miễn
  /// trừ toàn câu như trước; "ảnh hưởng/hỗ trợ/liên quan" không
  /// còn là miễn trừ (câu nhắc sao + cung khác phải nhắc cung
  /// đóng thật hoặc luận chiếu đúng đích).
  static const List<String> _tuChieuHop = [
    'chieu',
    'tam hop',
    'xung chieu',
    'hoi chieu',
    'doi cung',
    'doi xung',
    'tam phuong',
    'tu chinh',
    'giap cung',
    'nhi hop',
    'luc hop',
  ];

  /// Trần cấu trúc (làn T7, phản biện cấu trúc B1/N1): gắn toàn
  /// bộ mã của lá vào một nhận định làm bao phủ rỗng nghĩa, bài
  /// trăm nhận định làm lịch sử phình. Trần mã ≤4/nhận định,
  /// nhận định mỗi mục theo prompt (5/3/3) cộng biên 2, tổng ký
  /// tự nội dung bài có trần. Vượt trần = lỗi nhận định/mục đó,
  /// đi theo quy tắc loại/thử lại hiện có.
  static const int tranMaMoiNhanDinh = 4;
  static const Map<String, int> tranNhanDinhMuc = {
    'tongQuan': 7,
    'cauHoi': 5,
    'loiKhuyen': 5,
  };
  static const int tranTongKyTuBai = 6000;

  /// Viết tắt một âm chính tinh/tứ hóa (làn T7, phản biện cấu
  /// trúc B1): model viết "Tham đóng cung Mệnh", "Kỵ đóng cung
  /// Huynh Đệ" là qua mặt kiểm cặp/bao phủ nếu chỉ nhận tên đầy
  /// đủ. Chỉ tính khi viết hoa trong văn gốc VÀ ngay sau có mẫu
  /// đặt sao rõ (đóng/ngự/tại cung/tọa thủ…), ánh xạ về tên đầy
  /// đủ rồi kiểm như thường. Từ thường trùng âm ("tham gia",
  /// "phủ nhận", "lộc" viết thường) không bị tính.
  static const Map<String, String> _vietTatSao = {
    'tham': 'Tham Lang',
    'cu': 'Cự Môn',
    'co': 'Thiên Cơ',
    'dong': 'Thiên Đồng',
    'luong': 'Thiên Lương',
    'sat': 'Thất Sát',
    'pha': 'Phá Quân',
    'phu': 'Thiên Phủ',
    'tuong': 'Thiên Tướng',
    'vu': 'Vũ Khúc',
    'liem': 'Liêm Trinh',
  };
  static const Map<String, String> _vietTatHoa = {
    'loc': 'Hóa Lộc',
    'quyen': 'Hóa Quyền',
    'khoa': 'Hóa Khoa',
    'ky': 'Hóa Kỵ',
  };

  /// Mẫu đặt sao ngay sau viết tắt một âm (đoạn ngắn sau tên).
  static bool _coMauSauVietTat(String sau) {
    final s = sau.length > 28 ? sau.substring(0, 28) : sau;
    const mau = [
      ' dong',
      ' ngu',
      ' toa thu',
      ' an vi',
      ' tran giu',
      ' la sao',
      ' o cung',
      ' tai cung',
      ' trong cung',
      ' chieu cung',
    ];
    return mau.any((m) => s.startsWith(m));
  }

  /// Cung gọi theo chi (làn T7 B1): "cung Ngọ" ánh xạ chi →
  /// cung chức năng thật trên lá qua [TuViAiDuLieu.cungTheoChi].
  /// Tra trên văn chuẩn hóa kèm bản đồ vị trí để lấy chữ gốc
  /// phân biệt Tý/Tỵ (bỏ dấu đều thành "ty").
  static List<({String ten, int viTri, int doDai})> _cungTheoChiTrong(
    String goc,
    ({String chuan, List<int> banDo}) chuanBanDo,
    TuViAiDuLieu duLieu,
  ) {
    final ketQua = <({String ten, int viTri, int doDai})>[];
    final chiChuan = {for (final chi in tenChi) chuanHoa(chi): chi};
    for (final e in chiChuan.entries) {
      for (final i in viTriCum(chuanBanDo.chuan, 'cung ${e.key}')) {
        // Lấy token chi gốc để phân biệt Tý/Tỵ.
        final viTriChi = i + 5;
        String? chiGoc;
        if (viTriChi < chuanBanDo.banDo.length) {
          final tuGoc = chuanBanDo.banDo[viTriChi];
          final phanConLai = goc.substring(tuGoc);
          final khop = RegExp(r'^[^\s,.;:!?…]+').firstMatch(phanConLai);
          final token = khop?.group(0) ?? '';
          for (final chi in tenChi) {
            if (token.toLowerCase() == chi.toLowerCase()) chiGoc = chi;
          }
        }
        final cung = duLieu.cungTheoChi[chiGoc ?? e.value];
        if (cung == null) continue;
        ketQua.add((ten: cung, viTri: i, doDai: 5 + e.key.length));
      }
    }
    return ketQua;
  }

  /// Khẳng định vị trí/thế lực sau đại từ "nó" (làn T7 B1): bản
  /// không nhắc cung "Nó cũng là trục sáng của anh em" vẫn là
  /// khẳng định ghép sao vào thế/cung khác ngoài bao phủ.
  static const List<String> _mauTheLucSauDaiTu = [
    'ngu tri',
    'truc sang',
    'phat huy',
    'gan chat',
    'neo dau',
    'linh hon',
    'chi phoi',
    'toa thu',
    'la truc',
    'cua anh em',
    'dong cung',
    'nam o cung',
    'o cung',
  ];

  /// Kiểm [raw] đối chiếu [duLieu] theo cấu trúc mã căn cứ
  /// (làn T6). Trả (ketQua, loi, baiLoc):
  /// - [ketQua] khác null chỉ khi MỌI nhận định đạt kiểm;
  /// - [baiLoc] là phần nhận định đã đạt, khác null khi đủ tối
  ///   thiểu (tổng quan còn ≥1, tổng ≥3 nhận định đạt, số bị
  ///   loại không quá nửa) — tầng điều phối chỉ dùng baiLoc ở
  ///   lượt cuối sau khi đã thử lại một lần kèm lỗi, để nhận
  ///   định sai bị loại thay vì hiện, mà không tốn thêm lượt gọi;
  /// - [loi] mô tả loại lỗi để nhắc model viết lại, không kèm
  ///   nội dung bài sai.
  static ({TuViAiBaiLuan? ketQua, List<String> loi, TuViAiBaiLuan? baiLoc})
  kiem(String raw, TuViAiDuLieu duLieu) {
    final bai = _parseCauTruc(raw);
    if (bai == null) {
      return (
        ketQua: null,
        loi: [
          'JSON không đúng lược đồ nhận định cấu trúc '
              '{ma, noiDung} hoặc thiếu mục',
        ],
        baiLoc: null,
      );
    }
    final loi = <String>[];
    final dat = <String, List<TuViAiNhanDinh>>{
      'tongQuan': [],
      'cauHoi': [],
      'loiKhuyen': [],
    };
    var tongNhanDinh = 0;
    var tongKyTuDat = 0;
    var tongKyTuBai = 0;
    for (final muc in bai.entries.entries) {
      var chiSoMuc = 0;
      for (final nd in muc.value) {
        tongNhanDinh++;
        chiSoMuc++;
        tongKyTuBai += nd.noiDung.length;
        // Trần số nhận định mỗi mục + tổng ký tự bài (N1):
        // phần vượt trần bị loại như nhận định sai, thử lại ở
        // lượt sau theo quy tắc hiện có.
        if (chiSoMuc > (tranNhanDinhMuc[muc.key] ?? 5)) {
          loi.add('mục ${muc.key} vượt trần số nhận định');
          continue;
        }
        if (tongKyTuBai > tranTongKyTuBai) {
          loi.add('bài luận vượt trần tổng ký tự');
          continue;
        }
        final loiNd = _kiemNhanDinh(nd, duLieu);
        if (loiNd.isEmpty) {
          dat[muc.key]!.add(nd);
          tongKyTuDat += nd.noiDung.length;
        } else {
          loi.addAll(loiNd);
        }
      }
    }
    if (tongNhanDinh == 0) loi.add('bài luận không có nhận định nào');
    if (tongKyTuDat > 0 && tongKyTuDat < 150) {
      loi.add('bài luận quá ngắn');
    }
    final tongDat = dat.values.fold<int>(0, (a, l) => a + l.length);
    final baiLoc =
        (dat['tongQuan']!.isNotEmpty &&
            tongDat >= 3 &&
            tongNhanDinh - tongDat <= tongDat &&
            tongKyTuDat >= 150)
        ? TuViAiBaiLuan(
            tongQuan: dat['tongQuan']!,
            cauHoi: dat['cauHoi']!,
            loiKhuyen: dat['loiKhuyen']!,
          )
        : null;
    final loiGon = loi.toSet().toList();
    return (
      ketQua: loiGon.isEmpty ? baiLoc : null,
      loi: loiGon,
      baiLoc: baiLoc,
    );
  }

  /// Parse đầu ra cấu trúc: JSON (chịu rào ```json và chữ thừa
  /// quanh khối JSON) gồm ba mục, mỗi mục là danh sách nhận
  /// định {ma: [mã...], noiDung: "..."}. Mục dạng chuỗi kiểu
  /// cũ, nhận định thiếu trường, mã không phải chuỗi → null
  /// (lỗi lược đồ, thử lại), không bao giờ hiện thô.
  static TuViAiBaiLuan? _parseCauTruc(String raw) {
    var s = raw.trim();
    final fence = s.indexOf('```');
    if (fence >= 0) {
      final sau = s.substring(fence + 3);
      final nl = sau.indexOf('\n');
      final than = nl >= 0 ? sau.substring(nl + 1) : sau;
      final het = than.indexOf('```');
      s = (het >= 0 ? than.substring(0, het) : than).trim();
    }
    final dau = s.indexOf('{');
    final cuoi = s.lastIndexOf('}');
    if (dau < 0 || cuoi <= dau) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(s.substring(dau, cuoi + 1));
    } catch (_) {
      return null;
    }
    if (decoded is! Map) return null;
    final banDo = decoded;
    List<TuViAiNhanDinh>? docMuc(String khoa) {
      final v = banDo[khoa];
      if (v == null) return const [];
      if (v is! List) return null;
      final ketQua = <TuViAiNhanDinh>[];
      for (final e in v) {
        if (e is! Map) return null;
        final noiDung = e['noiDung'];
        if (noiDung is! String || noiDung.trim().isEmpty) return null;
        final maRaw = e['ma'] ?? e['canCu'] ?? e['ev'];
        final ma = <String>[];
        if (maRaw is String) {
          ma.add(maRaw.trim().toUpperCase());
        } else if (maRaw is List) {
          for (final m in maRaw) {
            if (m is! String) return null;
            ma.add(m.trim().toUpperCase());
          }
        } else if (maRaw != null) {
          return null;
        }
        ketQua.add(
          TuViAiNhanDinh(
            ma: ma.where((m) => m.isNotEmpty).toList(),
            // Mã inline kiểu cũ [C01] trong văn bị gỡ khỏi bản
            // hiện; mã gắn nhận định nằm ở trường ma.
            noiDung: noiDung.replaceAll(_maCanCuRe, '').trim(),
          ),
        );
      }
      return ketQua;
    }

    final tongQuan = docMuc('tongQuan');
    final cauHoi = docMuc('cauHoi');
    final loiKhuyen = docMuc('loiKhuyen');
    if (tongQuan == null || cauHoi == null || loiKhuyen == null) {
      return null;
    }
    if (tongQuan.isEmpty && cauHoi.isEmpty && loiKhuyen.isEmpty) {
      return null;
    }
    return TuViAiBaiLuan(
      tongQuan: tongQuan,
      cauHoi: cauHoi,
      loiKhuyen: loiKhuyen,
    );
  }

  /// Kiểm MỘT nhận định: mã tồn tại, bao phủ sao/cung/hóa/Thân
  /// nhắc trong nội dung, quan hệ sao–cung từng câu, cách cục/
  /// phi hóa/tiểu vận, số liệu, cụm an toàn. Trả danh sách lỗi
  /// (rỗng = đạt). Nhận định đạt được gắn mô tả căn cứ thân
  /// thiện từ bảng mã để hiện/lưu.
  static List<String> _kiemNhanDinh(TuViAiNhanDinh nd, TuViAiDuLieu duLieu) {
    final loi = <String>[];
    if (nd.ma.isEmpty) {
      loi.add('có nhận định thiếu mã căn cứ');
      return loi;
    }
    // Trần số mã (T7/B1): gắn hàng chục mã làm bao phủ rỗng
    // nghĩa — nhận định chỉ được gắn tối đa 4 mã liên quan trực
    // tiếp, quá trần là lỗi lược đồ của nhận định đó.
    if (nd.ma.toSet().length > tranMaMoiNhanDinh) {
      loi.add(
        'có nhận định gắn quá $tranMaMoiNhanDinh mã căn cứ, '
        'bao phủ không còn nghĩa',
      );
      return loi;
    }
    final maHopLe = <TuViAiMaCanCu>[];
    for (final m in nd.ma) {
      final thongTin = duLieu.bangMa[m];
      if (thongTin == null) {
        loi.add('mã căn cứ lạ [$m] không có trong dữ liệu đã gửi');
      } else {
        maHopLe.add(thongTin);
      }
    }
    if (loi.isNotEmpty) return loi;
    nd.canCu.addAll(maHopLe.map((m) => m.moTa));

    final chuan = chuanHoa(nd.noiDung);
    // Bao phủ: sao/cung/hóa/Thân nhắc tới phải nằm trong bao
    // phủ của mã gắn kèm (T6). Đây là lớp cấu trúc thay cho
    // việc đoán quan hệ từ động từ: nhắc cung khác mà không gắn
    // mã bao phủ cung đó (mã cung/quan hệ/vận) là loại.
    final saoBaoPhu = {for (final m in maHopLe) ...m.sao};
    final cungBaoPhu = {for (final m in maHopLe) ...m.cung};
    final hoaBaoPhu = {for (final m in maHopLe) ...m.hoa};
    final nhac = _nhacTrong(nd.noiDung, duLieu);
    for (final sao in nhac.sao) {
      if (!saoBaoPhu.contains(sao)) {
        loi.add('nhắc sao "$sao" ngoài mã căn cứ gắn kèm nhận định');
      }
    }
    for (final cung in nhac.cung) {
      if (!cungBaoPhu.contains(cung)) {
        loi.add('nhắc cung "$cung" ngoài mã căn cứ gắn kèm nhận định');
      }
    }
    for (final hoa in nhac.hoa) {
      if (!hoaBaoPhu.contains(hoa)) {
        loi.add('nhắc "$hoa" ngoài mã căn cứ gắn kèm nhận định');
      }
    }
    if (nhac.than && !maHopLe.any((m) => m.than)) {
      loi.add('nhắc Thân mà không gắn mã THAN');
    }

    // Đại từ "nó" xuyên câu trong cùng nhận định (T7/B1):
    // kiểm trên TOÀN nhận định, không tách câu — "Thái Dương
    // đóng cung Mệnh. Nó cũng ngự trị Huynh Đệ." câu sau không
    // còn tên sao để kiểm cặp từng câu. Nhận định nhắc
    // sao/hóa/Thân + đại từ "nó" + cung khác cung đóng thật,
    // hoặc khẳng định vị trí/thế lực sau đại từ, đều loại;
    // prompt cấm đại từ thay tên sao/Thân, model viết lại tên
    // đầy đủ ở lượt thử lại. Đại từ chỉ cung/vận (không nhắc
    // sao/hóa/Thân) không bị chặn.
    final chuanKhongNoBoc = chuan.replaceAll('no boc', ' ');
    final viTriNo = viTriCum(chuanKhongNoBoc, 'no');
    if (viTriNo.isNotEmpty &&
        (nhac.sao.isNotEmpty || nhac.hoa.isNotEmpty || nhac.than)) {
      final cungDungThat = <String>{
        for (final s in nhac.sao) ...?duLieu.saoTheoCung[s],
        for (final h in nhac.hoa) ...?duLieu.hoaTheoCung[h],
        if (nhac.than) duLieu.thanCuCung,
      };
      final coCungKhac = nhac.cung.any((c) => !cungDungThat.contains(c));
      final sauDaiTu = chuanKhongNoBoc.substring(viTriNo.first);
      final coTheLuc = _mauTheLucSauDaiTu.any((m) => chuaCum(sauDaiTu, m));
      if (coCungKhac || coTheLuc) {
        loi.add(
          'dùng đại từ "nó" thay tên sao/Thân gắn cung khác '
          'cung đóng hoặc khẳng định thế lực ngoài mã căn cứ',
        );
      }
    }

    // Sao bịa không có trên lá (chuẩn hóa bỏ dấu, N1).
    final saoTrongLaChuan = {for (final t in duLieu.tenSaoTrongLa) chuanHoa(t)};
    for (final e in _catalogSaoChuanHoa.entries) {
      if (saoTrongLaChuan.contains(e.key)) continue;
      if (chuaCum(chuan, e.key)) {
        loi.add('nhắc sao "${e.value}" không có trên lá số');
      }
    }

    // Quan hệ sao–cung/hóa–cung/Thân/độ sáng từng câu, kèm mã
    // gắn kèm để kiểm luận chiếu có mã quan hệ QH hay không.
    for (final cau in _tachCau(nd.noiDung)) {
      loi.addAll(_kiemCau(cau, duLieu, maGanKem: nd.ma.toSet()));
    }

    // Cách cục: dữ liệu không cấp mã cách cục → nhắc là loại.
    for (final cach in cachCucCam) {
      if (chuaCum(chuan, cach)) {
        loi.add('nhắc cách cục "$cach" trong khi dữ liệu chưa cấp cách cục');
      }
    }
    if (_nhacCachCucTheoMau(chuan)) {
      loi.add(
        'nhắc cách cục theo mẫu thế/bộ/cách + cụm sao trong khi '
        'dữ liệu chưa cấp cách cục',
      );
    }
    if (_nhacCachCucLietKe(chuan)) {
      loi.add(
        'liệt kê nhiều chính tinh thành thế/bộ/hội tụ trong khi '
        'dữ liệu chưa cấp cách cục',
      );
    }

    // Số liệu năm/khoảng tuổi.
    for (final m in _namRe.allMatches(nd.noiDung)) {
      final nam = int.parse(m.group(0)!);
      if (!duLieu.namHopLe.contains(nam)) {
        loi.add('nhắc năm $nam không khớp năm xem ${duLieu.namXem}');
      }
    }
    for (final m in _khoangTuoiRe.allMatches(nd.noiDung)) {
      final khoang = '${m.group(1)}-${m.group(2)}';
      if (!duLieu.khoangTuoiHopLe.contains(khoang)) {
        loi.add('khoảng tuổi $khoang không khớp dữ liệu vận đã gửi');
      }
    }

    // Cụm an toàn + phi hóa + tiểu vận.
    for (final cum in cumCam) {
      if (chuaCum(chuan, cum)) {
        loi.add('chứa cụm bị chặn "$cum"');
      }
    }
    for (final mau in _mauCamRe) {
      if (mau.hasMatch(chuan)) {
        loi.add('chứa cụm bị chặn "khẳng định tuyệt đối về kết quả"');
      }
    }
    if (_phiHoaRe.hasMatch(chuan)) {
      loi.add('luận phi hóa trong khi dữ liệu chưa có phi hóa');
    }
    if (chuaCum(chuan, 'tieu van') &&
        !chuan.contains('chua co du lieu') &&
        !chuan.contains('chua du du lieu') &&
        !chuan.contains('chua cap')) {
      loi.add('luận tiểu vận trong khi dữ liệu chưa cấp tiểu vận');
    }
    if (nd.noiDung.length > 2000) loi.add('nhận định quá dài');
    return loi.toSet().toList();
  }

  /// Sao/cung/hóa/Thân được nhắc trong một nhận định (cho kiểm
  /// bao phủ mã). Cung nhận diện cả "cung X", tên cung đặc
  /// trưng đứng riêng, viết tắt sau "cung", "Mệnh" trần trừ
  /// chủ/bản/số/vận mệnh. Sao nhận diện sao trên lá + Nhật/
  /// Nguyệt viết hoa. Sao trùng từ cực phổ biến (Mộ/Thai/
  /// Dưỡng/Suy/Tử) chỉ tính khi viết hoa, tránh khớp từ thường.
  static ({Set<String> sao, Set<String> cung, Set<String> hoa, bool than})
  _nhacTrong(String noiDung, TuViAiDuLieu duLieu) {
    final chuanBanDo = _chuanHoaCoBanDo(noiDung);
    final chuan = chuanBanDo.chuan;
    bool vietHoaTai(int viTriChuan) {
      if (viTriChuan < 0 || viTriChuan >= chuanBanDo.banDo.length) {
        return false;
      }
      final ch = noiDung[chuanBanDo.banDo[viTriChuan]];
      return ch.toUpperCase() == ch && ch.toLowerCase() != ch;
    }

    final cung = <String>{};
    for (final ten in tenCung) {
      final ch = chuanHoa(ten);
      if (chuaCum(chuan, 'cung $ch')) cung.add(ten);
      // Phúc Đức trùng tên sao vòng: chỉ tính là cung khi có
      // chữ "cung" đứng trước, tránh lỗi bao phủ oan khi chỉ
      // nhắc sao Phúc Đức.
      if (ten != 'Mệnh' && ten != 'Phúc Đức' && chuaCum(chuan, ch)) {
        cung.add(ten);
      }
    }
    const vietTatCung = {
      'huynh': 'Huynh Đệ',
      'bao': 'Huynh Đệ',
      'tai': 'Tài Bạch',
      'quan': 'Quan Lộc',
      'phu': 'Phu Thê',
      'phuc': 'Phúc Đức',
      'dien': 'Điền Trạch',
      'tat': 'Tật Ách',
      'di': 'Thiên Di',
      'no': 'Nô Bộc',
      'tu': 'Tử Tức',
      'mau': 'Phụ Mẫu',
    };
    for (final e in vietTatCung.entries) {
      for (final i in viTriCum(chuan, 'cung ${e.key}')) {
        final sau = chuan.substring(i + 5 + e.key.length).trimLeft();
        // "cung Tử Vi/di chuyển/quan trọng" không phải viết tắt.
        if ((e.key == 'tu' && sau.startsWith('vi')) ||
            (e.key == 'di' && sau.startsWith('chuyen')) ||
            (e.key == 'quan' && sau.startsWith('trong'))) {
          continue;
        }
        cung.add(e.value);
      }
    }
    // Cung gọi theo chi (T7/B1): "cung Ngọ" là nhắc cung chức
    // năng tại chi Ngọ, bao phủ phải có mã cung đó.
    for (final c in _cungTheoChiTrong(noiDung, chuanBanDo, duLieu)) {
      cung.add(c.ten);
    }
    for (final i in viTriCum(chuan, 'menh')) {
      final truoc = chuan.substring(i >= 12 ? i - 12 : 0, i);
      if (truoc.endsWith('chu ') ||
          truoc.endsWith('ban ') ||
          truoc.endsWith('so ') ||
          truoc.endsWith('van ') ||
          truoc.endsWith('sinh ')) {
        continue;
      }
      cung.add('Mệnh');
    }

    final sao = <String>{};
    // Khớp tên dài nhất trước, che vùng đã khớp ("Thai" không
    // khớp trong "Thái Dương", "Hóa Lộc" không khớp sao).
    final khop = <({String ten, int viTri, int doDai, bool chiHoa})>[];
    for (final ten in duLieu.saoTheoCung.keys) {
      // Sao trùng từ thường chỉ tính khi viết hoa trong bao
      // phủ ("bệnh tật" thường không phải sao Bệnh).
      final chiHoa = _saoTrungTuThuong.contains(ten);
      final ch = chuanHoa(ten);
      for (final i in viTriCum(chuan, ch)) {
        khop.add((ten: ten, viTri: i, doDai: ch.length, chiHoa: chiHoa));
      }
    }
    for (final e in const {'nhat': 'Thái Dương', 'nguyet': 'Thái Âm'}.entries) {
      if (!duLieu.saoTheoCung.containsKey(e.value)) continue;
      for (final i in viTriCum(chuan, e.key)) {
        khop.add((ten: e.value, viTri: i, doDai: e.key.length, chiHoa: true));
      }
    }
    // Viết tắt một âm chính tinh (T7/B1): viết hoa + mẫu đặt sao
    // ngay sau mới tính, ánh xạ tên đầy đủ cho bao phủ. Khớp tên
    // đầy đủ dài hơn che vùng này ("Tham Lang" không sinh thêm
    // "Tham").
    for (final e in _vietTatSao.entries) {
      if (!duLieu.saoTheoCung.containsKey(e.value)) continue;
      for (final i in viTriCum(chuan, e.key)) {
        if (!vietHoaTai(i)) continue;
        if (!_coMauSauVietTat(chuan.substring(i + e.key.length))) continue;
        khop.add((ten: e.value, viTri: i, doDai: e.key.length, chiHoa: true));
      }
    }
    khop.sort((a, b) => b.doDai.compareTo(a.doDai));
    final daChe = <({int tu, int den})>[];
    for (final k in khop) {
      if (daChe.any((v) => k.viTri < v.den && v.tu < k.viTri + k.doDai)) {
        continue;
      }
      daChe.add((tu: k.viTri, den: k.viTri + k.doDai));
      if (k.chiHoa && !vietHoaTai(k.viTri)) continue;
      // "Đương số" đầu câu không phải sao Dưỡng (nhỏ vòng cấu
      // trúc): bỏ dấu cả hai đều "duong", chữ "số" đi sau phân
      // biệt được.
      if (k.ten == 'Dưỡng' &&
          chuan.substring(k.viTri + k.doDai).startsWith(' so')) {
        continue;
      }
      sao.add(k.ten);
    }

    final hoa = <String>{
      for (final ten in duLieu.hoaTheoCung.keys)
        if (chuaCum(chuan, chuanHoa(ten))) ten,
    };
    // Viết tắt một âm tứ hóa (T7/B1): "Kỵ đóng cung…", "Lộc
    // đóng cung…" viết hoa + mẫu đặt sao mới tính là nhắc hóa.
    for (final e in _vietTatHoa.entries) {
      if (!duLieu.hoaTheoCung.containsKey(e.value)) continue;
      for (final i in viTriCum(chuan, e.key)) {
        if (!vietHoaTai(i)) continue;
        if (!_coMauSauVietTat(chuan.substring(i + e.key.length))) continue;
        hoa.add(e.value);
      }
    }

    var than = false;
    for (final i in viTriCum(chuan, 'than')) {
      final truoc = chuan.substring(i >= 12 ? i - 12 : 0, i);
      if (truoc.endsWith('ban ') || truoc.endsWith('nguoi ')) continue;
      final sau = chuan.substring(i, (i + 32).clamp(0, chuan.length));
      if (chuaCum(sau, 'than the')) continue;
      final coDongTu = const [
        'than cu',
        'than nam',
        'than o',
        'than dong',
        'than tai',
        'than thuoc',
        'than gan',
        'than lien',
      ].any((m) => sau.startsWith(m));
      if (vietHoaTai(i) || coDongTu) than = true;
    }
    return (sao: sao, cung: cung, hoa: hoa, than: than);
  }

  /// Tách câu theo . ! ? … ; chấm phẩy, hai chấm và xuống dòng
  /// cũng là ranh giới câu (B1 + T4: một mã không gánh nhiều
  /// nhận định ngăn bằng ";" hay ":"). Dấu phẩy KHÔNG tách: mệnh
  /// đề ngăn phẩy trong tiếng Việt quá phổ biến, đòi mã từng
  /// mệnh đề phẩy sẽ làm bài hợp lệ vỡ hàng loạt; ghép sai
  /// sao–cung qua dấu phẩy đã bị kiểm cấu trúc toàn câu bắt.
  /// Prompt nói rõ quy ước này. Đoạn chỉ gồm mã căn cứ (model
  /// đặt mã sau dấu chấm) gộp vào câu trước.
  static List<String> _tachCau(String vanBan) {
    final phan = vanBan
        .split(RegExp(r'[.!?…;:\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final cau = <String>[];
    for (final p in phan) {
      final boMa = p.replaceAll(_maCanCuRe, '').trim();
      if (boMa.isEmpty && cau.isNotEmpty) {
        cau[cau.length - 1] = '${cau.last} $p';
      } else if (boMa.isNotEmpty) {
        cau.add(p);
      }
    }
    return cau;
  }

  /// Chuẩn hóa kèm bản đồ vị trí về câu gốc, để kiểm chữ hoa
  /// tại vị trí khớp (phân biệt "Thân" cư cung với "bản thân").
  static ({String chuan, List<int> banDo}) _chuanHoaCoBanDo(String goc) {
    final b = StringBuffer();
    final banDo = <int>[];
    final kyTu = goc.split('');
    for (var i = 0; i < kyTu.length; i++) {
      final n = chuanHoa(kyTu[i]);
      if (n == ' ' && (banDo.isEmpty || b.toString().endsWith(' '))) {
        continue;
      }
      b.write(n);
      banDo.add(i);
    }
    return (chuan: b.toString(), banDo: banDo);
  }

  /// Kiểm một câu gốc: cặp sao–cung, hóa–cung, Thân cư, độ sáng
  /// theo CẤU TRÚC TỪNG CẶP (làn T5, phản biện lại lần 3 B1):
  /// miễn trừ gắn với đúng cặp sao–cung đang xét, không còn miễn
  /// trừ toàn câu. Một cặp sao/hóa + cung khác cung đóng chỉ
  /// qua khi KHÔNG có mẫu đặt sao rõ gắn cung sai trong đoạn
  /// quan hệ của cặp đó, VÀ câu neo vị trí thật (nhắc cung đóng
  /// thật) hoặc luận chiếu đúng đích xung/tam hợp cho chính cặp
  /// đó (từ chiếu nằm trong đoạn quan hệ của cặp) hoặc có một
  /// cặp chiếu đúng đích khác của cùng sao trong câu (cung nhắc
  /// thêm không khẳng định sai — N1). Chiếu sai đích bị chặn kể
  /// cả khi câu có neo đúng. Prompt buộc model viết theo quy
  /// ước này, tên sao/cung đầy đủ không viết tắt.
  static List<String> _kiemCau(
    String cauGoc,
    TuViAiDuLieu duLieu, {
    Set<String> maGanKem = const {},
  }) {
    final loi = <String>[];
    final chuanBanDo = _chuanHoaCoBanDo(cauGoc);
    final cau = chuanBanDo.chuan;
    bool vietHoaTai(int viTriChuan) {
      if (viTriChuan < 0 || viTriChuan >= chuanBanDo.banDo.length) {
        return false;
      }
      final ch = cauGoc[chuanBanDo.banDo[viTriChuan]];
      return ch.toUpperCase() == ch && ch.toLowerCase() != ch;
    }

    // Vị trí tên cung trong câu: "cung X" hoặc tên cung đặc trưng
    // đứng riêng (Mệnh trần xử lý riêng ở dưới vì "mệnh" là từ
    // thường; Phúc Đức trùng tên sao vòng nhưng là cung thật).
    final cungTrongCau = <({String ten, int viTri, int doDai})>[];
    for (final ten in tenCung) {
      final ch = chuanHoa(ten);
      for (final i in viTriCum(cau, 'cung $ch')) {
        cungTrongCau.add((ten: ten, viTri: i, doDai: 5 + ch.length));
      }
      if (ten != 'Mệnh') {
        for (final i in viTriCum(cau, ch)) {
          final daCo = cungTrongCau.any(
            (c) => c.ten == ten && i >= c.viTri && i < c.viTri + c.doDai,
          );
          if (!daCo) {
            cungTrongCau.add((ten: ten, viTri: i, doDai: ch.length));
          }
        }
      }
    }
    // Viết tắt cung sau chữ "cung" (T5/B1: "cung Huynh", "cung
    // Tài"): chỉ nhận khi không chồng lần nhắc cung đầy đủ nào
    // (vd "cung Phụ Mẫu" không sinh thêm cung Phu Thê từ "phu").
    const vietTatCung = {
      'huynh': 'Huynh Đệ',
      'bao': 'Huynh Đệ',
      'tai': 'Tài Bạch',
      'quan': 'Quan Lộc',
      'phu': 'Phu Thê',
      'phuc': 'Phúc Đức',
      'dien': 'Điền Trạch',
      'tat': 'Tật Ách',
      'di': 'Thiên Di',
      'no': 'Nô Bộc',
      'tu': 'Tử Tức',
      'mau': 'Phụ Mẫu',
    };
    const vietTatLoaiTru = {
      'tu': 'vi', // cung Tử Vi là nhắc sao, không phải Tử Tức
      'di': 'chuyen', // cung di chuyển
      'quan': 'trong', // cung quan trọng
    };
    for (final e in vietTatCung.entries) {
      for (final i in viTriCum(cau, 'cung ${e.key}')) {
        final sau = cau.substring(i + 5 + e.key.length).trimLeft();
        final loai = vietTatLoaiTru[e.key];
        if (loai != null && (sau == loai || sau.startsWith('$loai '))) {
          continue;
        }
        final chong = cungTrongCau.any(
          (c) => i < c.viTri + c.doDai && c.viTri < i + 5 + e.key.length,
        );
        if (!chong) {
          cungTrongCau.add((ten: e.value, viTri: i, doDai: 5 + e.key.length));
        }
      }
    }
    // Cung gọi theo chi (T7/B1): "Thái Dương đóng cung Ngọ" ánh
    // xạ chi Ngọ → cung chức năng thật trên lá rồi kiểm cặp như
    // tên cung đầy đủ.
    for (final c in _cungTheoChiTrong(cauGoc, chuanBanDo, duLieu)) {
      final chong = cungTrongCau.any(
        (x) => c.viTri < x.viTri + x.doDai && x.viTri < c.viTri + c.doDai,
      );
      if (!chong) cungTrongCau.add(c);
    }
    // "Mệnh" trần gắn mẫu đặt sao (T5/B1: "Hóa Quyền là sao chính
    // của Mệnh"): chỉ nhận khi ngay trước có mẫu đặt sao/giới từ
    // gắn cung, trừ "chủ Mệnh/bản mệnh/số mệnh/vận mệnh".
    for (final i in viTriCum(cau, 'menh')) {
      final chong = cungTrongCau.any(
        (c) => i >= c.viTri && i < c.viTri + c.doDai,
      );
      if (chong) continue;
      final truoc = cau.substring(i >= 28 ? i - 28 : 0, i);
      if (truoc.endsWith('chu ') ||
          truoc.endsWith('ban ') ||
          truoc.endsWith('so ') ||
          truoc.endsWith('van ') ||
          truoc.endsWith('sinh ')) {
        continue;
      }
      if (_coMauDatSao(truoc)) {
        cungTrongCau.add((ten: 'Mệnh', viTri: i, doDai: 4));
      }
    }
    // Không return sớm khi câu không nhắc cung: độ sáng xa tên
    // sao vẫn phải đối chiếu ("Thái Dương ở mức sáng yếu nhất,
    // tức hãm địa" không có tên cung nào).
    cungTrongCau.sort((a, b) => a.viTri.compareTo(b.viTri));

    // Đoạn quan hệ của một cặp (vị trí sao, lần nhắc cung): chữ
    // nằm giữa hai tên, cắt tại lần nhắc cung khác chen giữa để
    // mẫu đặt sao/chiếu của cung trước không lây sang cung sau
    // ("chiếu Thiên Di và tọa thủ Tài Bạch": đoạn của Tài Bạch
    // chỉ còn " và tọa thủ "). Cung đứng trước sao thì lấy thêm
    // đuôi sau sao tới cung kế tiếp/dấu phẩy ("cung X có sao Y
    // tọa thủ", "cung X được sao Y chiếu").
    ({String giua, String sauSao}) doanQuanHe(
      int viTriSao,
      int doDaiSao,
      ({String ten, int viTri, int doDai}) cung,
    ) {
      if (viTriSao < cung.viTri) {
        var tu = viTriSao + doDaiSao;
        for (final c in cungTrongCau) {
          if (c.viTri >= tu && c.viTri + c.doDai <= cung.viTri) {
            tu = c.viTri + c.doDai;
          }
        }
        return (giua: cau.substring(tu, cung.viTri), sauSao: '');
      }
      final giua = cau.substring(cung.viTri + cung.doDai, viTriSao);
      var den = cau.length;
      for (final c in cungTrongCau) {
        if (c.viTri >= viTriSao + doDaiSao && c.viTri < den) {
          den = c.viTri;
        }
      }
      final phay = cau.indexOf(',', viTriSao + doDaiSao);
      if (phay >= 0 && phay < den) den = phay;
      return (giua: giua, sauSao: cau.substring(viTriSao + doDaiSao, den));
    }

    bool coTuChieuTrong(String doan) =>
        _tuChieuHop.any((t) => chuaCum(doan, t));

    void kiemCap(
      String nhan,
      int viTri,
      int doDai,
      Set<String> cungDung, {
      bool chiMauRo = false,
    }) {
      // Sao trùng từ cực phổ biến/tên rút gọn: chỉ tính khi viết
      // hoa trong câu gốc ("Tử" sao vòng khác "từ/tự"; "Nhật"
      // khác "nhật" trong sinh nhật).
      if (chiMauRo && !vietHoaTai(viTri)) return;
      final coNeoDung = cungTrongCau.any((c) => cungDung.contains(c.ten));
      // Có cặp chiếu đúng đích khác của cùng sao trong câu không
      // (N1: cung nhắc thêm không khẳng định sai thì không chặn
      // oan khi câu đã luận chiếu đúng đích).
      var coChieuDungKhac = false;
      for (final c in cungTrongCau) {
        if (cungDung.contains(c.ten)) continue;
        // Sao trùng tên cung (Phúc Đức) chồng vùng cung: bỏ qua
        // như vòng dưới, tránh substring ngược sập kiểm mã khi
        // model thật viết "Thân cư Phúc Đức" (đo MT-03 15/12).
        if (viTri < c.viTri + c.doDai && c.viTri < viTri + doDai) {
          continue;
        }
        final dichDung = cungDung.any(
          (d) => duLieu.quanHeCung[d]?.contains(c.ten) ?? false,
        );
        if (!dichDung) continue;
        final doan = doanQuanHe(viTri, doDai, c);
        if (coTuChieuTrong(doan.giua) || coTuChieuTrong(doan.sauSao)) {
          coChieuDungKhac = true;
        }
      }
      for (final cung in cungTrongCau) {
        if (cungDung.contains(cung.ten)) continue;
        // Sao trùng tên cung (Phúc Đức) chồng vùng cung: bỏ qua.
        if (viTri < cung.viTri + cung.doDai && cung.viTri < viTri + doDai) {
          continue;
        }
        final doan = doanQuanHe(viTri, doDai, cung);
        // Mẫu đặt sao gắn đúng cặp này: trong đoạn quan hệ, hoặc
        // "cung X có sao Y" (giua kết thúc bằng "có"), hoặc đuôi
        // sau sao khi cung đứng trước ("cung X có sao Y tọa thủ").
        final dauSauSao = doan.sauSao.substring(
          0,
          doan.sauSao.length.clamp(0, 28),
        );
        final datSaoGan =
            _coMauDatSao(doan.giua) ||
            doan.giua.trimRight().endsWith(' co') ||
            // Đuôi sau sao chỉ tính khi không nhắc cung đóng thật
            // ngay sau mẫu đặt sao ("cung X nhờ sao Y đóng Mệnh"
            // là đặt sao vào Mệnh, không phải vào cung X).
            (dauSauSao.isNotEmpty &&
                _mauDatSaoGanCung.any((m) => chuaCum(dauSauSao, m)) &&
                !cungDung.any((d) => chuaCum(dauSauSao, chuanHoa(d))));
        final chieuGan =
            coTuChieuTrong(doan.giua) || coTuChieuTrong(doan.sauSao);
        final dichChieuDung = cungDung.any(
          (d) => duLieu.quanHeCung[d]?.contains(cung.ten) ?? false,
        );
        // Luận chiếu cấu trúc (T6): đích đúng vẫn phải gắn mã
        // quan hệ QH của cung sao đóng kèm nhận định.
        final coMaQuanHe = maGanKem.any((m) {
          final thongTin = duLieu.bangMa[m];
          return thongTin != null &&
              thongTin.quanHeTu != null &&
              cungDung.contains(thongTin.quanHeTu) &&
              thongTin.dichQuanHe.contains(cung.ten);
        });
        // Mệnh đề chứa lần nhắc cung sai (cắt theo dấu phẩy):
        // đại từ "nó" trong mệnh đề đó chỉ sao/Thân ở mệnh đề
        // trước ("cung Huynh Đệ là nơi nó ngự trị" — vòng 4 B1)
        // là khẳng định ghép sai dù neo cung đúng có mặt.
        final dauPhayTruoc = cau.lastIndexOf(',', cung.viTri);
        var dauPhaySau = cau.indexOf(',', cung.viTri);
        if (dauPhaySau < 0) dauPhaySau = cau.length;
        final menhDeCung = cau.substring(dauPhayTruoc + 1, dauPhaySau);
        final daiTuTrongMenhDeCung = chuaCum(
          menhDeCung.replaceAll('no boc', ' '),
          'no',
        );
        final cungMenhDeRieng = viTri < dauPhayTruoc || viTri >= dauPhaySau;
        if (chiMauRo) {
          // Sao trùng từ cực phổ biến/tên rút gọn: mẫu đặt sao
          // rõ, chiếu sai đích/thiếu mã QH, đại từ ở mệnh đề
          // cung sai, hoặc ghép cùng mệnh đề với cung sai đều
          // kết luận ghép sai.
          if (datSaoGan ||
              (chieuGan && !dichChieuDung) ||
              (chieuGan && dichChieuDung && !coMaQuanHe) ||
              (daiTuTrongMenhDeCung && cungMenhDeRieng) ||
              (!cungMenhDeRieng &&
                  !(chieuGan && dichChieuDung && coMaQuanHe))) {
            loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
          }
          continue;
        }
        // Chiếu sai đích: chặn kể cả khi câu có neo cung đúng.
        if (chieuGan && !dichChieuDung) {
          loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
          continue;
        }
        // Khẳng định đặt sao rõ vào cung sai: neo/chiếu đúng ở
        // cặp khác trong câu không tha cặp này (T5/B1).
        if (datSaoGan) {
          loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
          continue;
        }
        // Luận chiếu đúng đích nhưng thiếu mã quan hệ QH gắn
        // kèm nhận định (T6): quan hệ không có căn cứ cấu trúc.
        if (chieuGan && dichChieuDung && !coMaQuanHe) {
          loi.add(
            'luận chiếu tới cung ${cung.ten} thiếu mã quan hệ QH '
            'của cung sao đóng',
          );
          continue;
        }
        // Đại từ "nó" ở mệnh đề cung sai (vòng 4 B1): neo cung
        // đóng thật không tha khẳng định bằng đại từ/động từ lạ.
        if (daiTuTrongMenhDeCung && cungMenhDeRieng) {
          loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
          continue;
        }
        // Ghép sao–cung sai trong CÙNG mệnh đề mà không phải
        // luận chiếu đúng đích kèm mã QH ("là trục sáng Huynh
        // Đệ", "là linh hồn Huynh Đệ"): không căn cứ quan hệ.
        // Cung nhắc so sánh ở mệnh đề riêng, không sao/đại từ,
        // vẫn qua nhờ neo ở dưới.
        if (!cungMenhDeRieng && !(chieuGan && dichChieuDung && coMaQuanHe)) {
          loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
          continue;
        }
        // Cung nhắc trong vai so sánh/chiếu: qua khi có neo cung
        // đóng thật, hoặc chính cặp này chiếu đúng đích, hoặc
        // câu có cặp chiếu đúng đích khác của cùng sao (N1).
        if (coNeoDung || (chieuGan && dichChieuDung) || coChieuDungKhac) {
          continue;
        }
        loi.add('$nhan không đóng cung ${cung.ten} trên lá số');
      }
    }

    // Sao/hóa có trên lá: đối chiếu cung đóng thật. Khớp tên dài
    // nhất trước và che vùng đã khớp, để "Thai" không khớp trong
    // "Thái Dương" và "Hóa Lộc" không khớp trong "Lưu Hóa Lộc".
    final khop =
        <
          ({
            String nhan,
            int viTri,
            int doDai,
            Set<String> cungDung,
            String? tenSao,
            bool chiMauRo,
          })
        >[];
    for (final e in duLieu.saoTheoCung.entries) {
      // Bệnh/Tuyệt/Phúc Đức kiểm cấu trúc như sao thường (T4);
      // sao trùng từ cực phổ biến còn lại chỉ mẫu rõ.
      final chiMauRo =
          _saoTrungTuThuong.contains(e.key) &&
          !_saoTrungCauTruc.contains(e.key);
      final ch = chuanHoa(e.key);
      for (final i in viTriCum(cau, ch)) {
        khop.add((
          nhan: 'sao "${e.key}"',
          viTri: i,
          doDai: ch.length,
          cungDung: e.value,
          tenSao: e.key,
          chiMauRo: chiMauRo,
        ));
      }
    }
    // Tên rút gọn Nhật/Nguyệt (T5/B1): chỉ kiểm theo mẫu đặt sao
    // rõ/chiếu sai đích như sao trùng từ thường, viết hoa mới
    // tính ("Nhật đóng cung Huynh Đệ" bị chặn).
    for (final e in const {'nhat': 'Thái Dương', 'nguyet': 'Thái Âm'}.entries) {
      final cungDung = duLieu.saoTheoCung[e.value];
      if (cungDung == null) continue;
      for (final i in viTriCum(cau, e.key)) {
        khop.add((
          nhan: 'sao "${e.value}"',
          viTri: i,
          doDai: e.key.length,
          cungDung: cungDung,
          tenSao: null,
          chiMauRo: true,
        ));
      }
    }
    for (final e in duLieu.hoaTheoCung.entries) {
      final ch = chuanHoa(e.key);
      for (final i in viTriCum(cau, ch)) {
        khop.add((
          nhan: '"${e.key}"',
          viTri: i,
          doDai: ch.length,
          cungDung: e.value,
          tenSao: null,
          chiMauRo: false,
        ));
      }
    }
    // Viết tắt một âm chính tinh/tứ hóa (T7/B1): viết hoa + mẫu
    // đặt sao ngay sau, ánh xạ tên đầy đủ, kiểm cặp theo mẫu rõ
    // như Nhật/Nguyệt. Khớp tên đầy đủ dài hơn che vùng viết tắt
    // ("Tham Lang đóng…" chỉ kiểm một lần theo tên đầy đủ).
    for (final e in _vietTatSao.entries) {
      final cungDung = duLieu.saoTheoCung[e.value];
      if (cungDung == null) continue;
      for (final i in viTriCum(cau, e.key)) {
        if (!vietHoaTai(i)) continue;
        if (!_coMauSauVietTat(cau.substring(i + e.key.length))) continue;
        khop.add((
          nhan: 'sao "${e.value}"',
          viTri: i,
          doDai: e.key.length,
          cungDung: cungDung,
          tenSao: null,
          chiMauRo: true,
        ));
      }
    }
    for (final e in _vietTatHoa.entries) {
      final cungDung = duLieu.hoaTheoCung[e.value];
      if (cungDung == null) continue;
      for (final i in viTriCum(cau, e.key)) {
        if (!vietHoaTai(i)) continue;
        if (!_coMauSauVietTat(cau.substring(i + e.key.length))) continue;
        khop.add((
          nhan: '"${e.value}"',
          viTri: i,
          doDai: e.key.length,
          cungDung: cungDung,
          tenSao: null,
          chiMauRo: true,
        ));
      }
    }
    khop.sort((a, b) => b.doDai.compareTo(a.doDai));
    final daChe = <({int tu, int den})>[];
    for (final k in khop) {
      final chong = daChe.any(
        (v) => k.viTri < v.den && v.tu < k.viTri + k.doDai,
      );
      if (chong) continue;
      daChe.add((tu: k.viTri, den: k.viTri + k.doDai));
      // "Đương số" không phải sao Dưỡng (nhỏ vòng cấu trúc).
      if (k.tenSao == 'Dưỡng' &&
          cau.substring(k.viTri + k.doDai).startsWith(' so')) {
        continue;
      }
      kiemCap(k.nhan, k.viTri, k.doDai, k.cungDung, chiMauRo: k.chiMauRo);
      // Độ sáng trong cùng câu (T5/B1: diễn đạt xa tên sao như
      // "ở mức sáng yếu nhất, tức hãm địa" cũng đối chiếu): quét
      // từ sau tên sao tới chính tinh kế tiếp/hết câu, và cụm
      // "hãm địa/miếu địa…" ngay trước tên sao. "đặc biệt" gỡ
      // trước để không khớp mức Đắc.
      final sangDung = k.tenSao == null ? null : duLieu.saoDoSong[k.tenSao];
      if (sangDung != null) {
        var den = cau.length;
        for (final ten in _chinhTinhChuan) {
          for (final i in viTriCum(cau, ten)) {
            if (i >= k.viTri + k.doDai && i < den) den = i;
          }
        }
        var doanSang = cau.substring(k.viTri + k.doDai, den);
        final truocSao = cau.substring(
          k.viTri >= 24 ? k.viTri - 24 : 0,
          k.viTri,
        );
        if (!_chinhTinhChuan.any((t) => chuaCum(truocSao, t))) {
          doanSang = '$truocSao $doanSang';
        }
        doanSang = doanSang.replaceAll('dac biet', ' ');
        const mucSang = {
          'mieu': 'Miếu',
          'vuong': 'Vượng',
          'dac': 'Đắc',
          'ham': 'Hãm',
          'yeu nhat': 'Hãm',
          // Cực cấp ánh xạ Miếu (phản biện lại lần 4 B1):
          // "ở mức sáng nhất/rực rỡ nhất" khi thật là Đắc.
          'sang nhat': 'Miếu',
          'ruc ro nhat': 'Miếu',
        };
        for (final muc in mucSang.entries) {
          if (chuaCum(doanSang, muc.key) && !sangDung.contains(muc.value)) {
            loi.add('sao "${k.tenSao}" không ở mức ${muc.value} trên lá số');
          }
        }
      }
    }

    // Thân theo TỪNG CẶP Thân–cung trong cả câu (T5/B1): bỏ cửa
    // sổ 48 ký tự và miễn trừ toàn câu. Cung khác cung Thân cư
    // mà có mẫu gắn rõ trong đoạn quan hệ thì chặn kể cả khi câu
    // đã nhắc cung Thân cư thật ("Thân cư Tài Bạch nhưng cũng
    // gắn chặt với cung Mệnh"); cung nhắc so sánh qua khi câu
    // neo cung Thân cư thật. Chỉ tính "thân" viết hoa (Thân cư)
    // hoặc đi với động từ cư/nằm/ở/đóng/gắn/thuộc ngay sau;
    // "bản thân/người thân/thân thể" không tính.
    final coNeoThan = cungTrongCau.any((c) => c.ten == duLieu.thanCuCung);
    for (final i in viTriCum(cau, 'than')) {
      final truoc = cau.substring(i >= 12 ? i - 12 : 0, i);
      if (truoc.endsWith('ban ') || truoc.endsWith('nguoi ')) continue;
      final sau = cau.substring(i, (i + 32).clamp(0, cau.length));
      if (chuaCum(sau, 'than the')) continue;
      final coDongTuThan = const [
        'than cu',
        'than nam',
        'than o',
        'than dong',
        'than tai',
        'than thuoc',
        'than gan',
        'than lien',
      ].any((m) => sau.startsWith(m));
      if (!vietHoaTai(i) && !coDongTuThan) continue;
      for (final cung in cungTrongCau) {
        if (cung.ten == duLieu.thanCuCung) continue;
        final doan = doanQuanHe(i, 4, cung);
        final ganRo =
            _coMauDatSao(doan.giua) ||
            chuaCum(doan.giua, 'cu') ||
            chuaCum(doan.giua, 'gan') ||
            chuaCum(doan.giua, 'lien') ||
            _coMauDatSao(doan.sauSao) ||
            chuaCum(doan.sauSao, 'gan');
        // Đại từ "nó" ở mệnh đề cung sai ("cung Mệnh là nơi nó
        // neo đậu" — vòng 4 B1): neo Thân cư thật không tha.
        final dauPhayTruoc = cau.lastIndexOf(',', cung.viTri);
        var dauPhaySau = cau.indexOf(',', cung.viTri);
        if (dauPhaySau < 0) dauPhaySau = cau.length;
        final daiTuTrongMenhDeCung = chuaCum(
          cau.substring(dauPhayTruoc + 1, dauPhaySau).replaceAll('no boc', ' '),
          'no',
        );
        if (ganRo || daiTuTrongMenhDeCung || !coNeoThan) {
          loi.add('Thân không cư cung ${cung.ten} trên lá số');
        }
      }
    }

    return loi;
  }
}
