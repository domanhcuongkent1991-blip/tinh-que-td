/// Bộ sinh nội dung xuất file bài luận AI — giai đoạn 1
/// (thiết kế 16/12/2026, bản `383672ab…ef1` qua Hỗ trợ kiểm
/// độc lập phản biện + audit 0 chặn).
///
/// Một bộ sinh chung, hai vỏ định dạng: TXT UTF-8 BOM + CRLF
/// (mặc định) và Markdown không BOM + LF (lựa chọn phụ).
/// Bộ sinh nhận DANH SÁCH TRẮNG theo kiểu dữ liệu
/// ([BaiXuatLuanSau]/[BaiXuatTuViAi]): không có đường truy
/// cập kho diễn giải CC BY-NC (`dien_giai.json`), khóa API,
/// prompt, endpoint hay nhật ký chẩn đoán — các trường đó
/// không tồn tại trong kiểu đầu vào nên không thể lọt ra.
///
/// Mặc định không kèm họ tên/ngày giờ sinh/câu hỏi gốc/tên
/// model; người dùng bật từng mục trong hộp xuất, công tắc
/// reset tắt mỗi lần mở hộp (tầng UI giữ). Luôn kèm nhãn thử
/// nghiệm + miễn trừ đầu/cuối file, nguồn từng đoạn, quy ước
/// lối Việt, cảnh báo suy ngược lá số và dòng nguồn nguyên
/// văn riêng theo loại bài kèm ghi công dự phòng CC BY-NC
/// (chưa có hồ sơ biên soạn sạch nên không tuyên bố nguồn
/// sạch hơn bằng chứng — thiết kế mục 4/13).
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Định dạng file xuất giai đoạn 1.
enum DinhDangXuat {
  txt('txt', 'text/plain'),
  markdown('md', 'text/markdown');

  const DinhDangXuat(this.duoi, this.mime);

  /// Đuôi file, dấu chấm duy nhất trong tên nằm trước đuôi này.
  final String duoi;

  /// MIME truyền cho SAF `ACTION_CREATE_DOCUMENT`.
  final String mime;
}

/// Loại bài xuất — quyết dòng nguồn nguyên văn cuối file.
enum LoaiBaiXuat { luanSau, tuViAi }

/// Trần cứng chia sẻ text giai đoạn 1: 65.536 byte UTF-8 của
/// đúng snapshot (không BOM). Bằng trần thì gửi, vượt 1 byte
/// thì không gửi text, hướng lưu file SAF, không cắt ngắn.
const int kTranChiaSeTextByte = 65536;

/// Nhãn thử nghiệm + miễn trừ, đầu và cuối file, không tắt được.
const String kNhanThuNghiemXuat =
    'Bản thử nghiệm — chưa qua duyệt chuyên gia. Nội dung luận '
    'giải chỉ để tham khảo, không thay tư vấn y tế, tài chính '
    'hay pháp lý.';

/// Nhãn nguồn AI duy nhất trong file xuất.
const String kNhanNguonAiXuat = 'AI (model người dùng cấu hình)';

/// Dòng nguồn nguyên văn đóng băng cho luận sâu (thiết kế
/// mục 4). Cấm dùng cho bài Tử Vi AI và ngược lại; test
/// golden khóa cả hai nguyên văn.
const String kDongNguonLuanSau =
    'Nguồn nội dung: ý chính, căn cứ và gợi ý Nguyên tắc do ứng '
    'dụng dựng từ lá số; đoạn nối ghi nguồn từng đoạn '
    '(AI (model người dùng cấu hình), offline của ứng dụng, '
    'hoặc chưa có đoạn nối đạt kiểm). Ghi công dự phòng: phần '
    'câu mẫu của ứng dụng trong file này ghi công nguồn diễn '
    'giải Tử Vi nhatnguyet/ziwei-knowledge theo giấy phép '
    'CC BY-NC 4.0 (https://creativecommons.org/licenses/by-nc/4.0/), '
    'đã được rút gọn và biên tập lại; chỉ dùng phi thương mại.';

/// Dòng nguồn nguyên văn đóng băng cho Tử Vi AI lịch sử.
const String kDongNguonTuViAi =
    'Nguồn nội dung: các nhận định trong Tổng quan, Trả lời câu '
    'hỏi và Lời khuyên do AI (model người dùng cấu hình) viết và '
    'đã qua kiểm mã căn cứ của ứng dụng; phần mô tả căn cứ do '
    'ứng dụng dựng từ lá số. Ghi công dự phòng: phần câu mẫu '
    'của ứng dụng trong file này ghi công nguồn diễn giải Tử Vi '
    'nhatnguyet/ziwei-knowledge theo giấy phép CC BY-NC 4.0 '
    '(https://creativecommons.org/licenses/by-nc/4.0/), đã được '
    'rút gọn và biên tập lại; chỉ dùng phi thương mại.';

/// Bốn công tắc mục kèm theo, mặc định tắt hết.
class LuaChonKemTheo {
  const LuaChonKemTheo({
    this.hoTen = false,
    this.ngayGioSinh = false,
    this.cauHoi = false,
    this.tenModel = false,
  });

  final bool hoTen;
  final bool ngayGioSinh;
  final bool cauHoi;
  final bool tenModel;

  LuaChonKemTheo copyWith({
    bool? hoTen,
    bool? ngayGioSinh,
    bool? cauHoi,
    bool? tenModel,
  }) => LuaChonKemTheo(
    hoTen: hoTen ?? this.hoTen,
    ngayGioSinh: ngayGioSinh ?? this.ngayGioSinh,
    cauHoi: cauHoi ?? this.cauHoi,
    tenModel: tenModel ?? this.tenModel,
  );

  @override
  bool operator ==(Object other) =>
      other is LuaChonKemTheo &&
      other.hoTen == hoTen &&
      other.ngayGioSinh == ngayGioSinh &&
      other.cauHoi == cauHoi &&
      other.tenModel == tenModel;

  @override
  int get hashCode => Object.hash(hoTen, ngayGioSinh, cauHoi, tenModel);
}

/// Giá trị các mục nhạy cảm tầng nối cấp sẵn; bộ sinh CHỈ ghi
/// mục nào công tắc bật và giá trị không rỗng. Giá trị cấp mà
/// công tắc tắt thì không vào file (vẫn dùng để quét cảnh báo
/// thân bài tự lộ thông tin ở [canhBaoLoThongTin]).
class ThongTinKemTheo {
  const ThongTinKemTheo({
    this.hoTen,
    this.ngayGioSinh,
    this.cauHoi,
    this.tenModel,
  });

  final String? hoTen;
  final String? ngayGioSinh;
  final String? cauHoi;
  final String? tenModel;
}

/// Nguồn đoạn nối đang hiện của một khung luận sâu.
enum NguonDoanXuat { ai, offline, rong, khongSlot }

/// Một khung luận sâu trong danh sách trắng xuất: nhãn, gạch
/// ý chính, gạch căn cứ, đoạn nối đang hiện + nguồn. Khung
/// gợi ý Nguyên tắc mang [NguonDoanXuat.khongSlot].
class KhungXuat {
  const KhungXuat({
    required this.nhan,
    required this.gachYChinh,
    this.gachCanCu = const [],
    this.doanNoi = '',
    this.nguon = NguonDoanXuat.offline,
  });

  final String nhan;
  final String gachYChinh;
  final List<String> gachCanCu;
  final String doanNoi;
  final NguonDoanXuat nguon;

  bool get coSlot => nguon != NguonDoanXuat.khongSlot;
}

/// Bài luận sâu đang hiện, chụp đúng trạng thái màn hình
/// (kể cả AI một phần/hủy/lỗi đã rơi offline từng đoạn).
class BaiXuatLuanSau {
  const BaiXuatLuanSau({
    required this.namXem,
    required this.lop2,
    required this.thangNoiBat,
    this.daChayAi = true,
    this.thangDangAn = false,
  });

  final int namXem;

  /// Đã chạy lượt AI cho bài đang hiện chưa. Chưa chạy thì
  /// slot rỗng nghĩa là chưa có đoạn nối AI, KHÔNG phải AI
  /// đã chạy và hỏng — dòng trạng thái phải nói đúng.
  final bool daChayAi;

  /// Phần luận tháng đang ẩn theo lựa chọn trên màn hình nên
  /// không xuất: file ghi một dòng trạng thái, tránh người
  /// nhận hiểu bài chỉ có luận tổng năm (N3/S5).
  final bool thangDangAn;
  final List<KhungXuat> lop2;

  /// Khung các tháng nổi bật theo thứ tự hiện trên màn hình.
  final List<KhungXuat> thangNoiBat;

  List<KhungXuat> get tatCa => [...lop2, ...thangNoiBat];
  int get tongSlot => tatCa.where((k) => k.coSlot).length;
  int get soDoanAi => tatCa.where((k) => k.nguon == NguonDoanXuat.ai).length;
  int get soDoanOffline =>
      tatCa.where((k) => k.nguon == NguonDoanXuat.offline).length;
  int get soDoanRong =>
      tatCa.where((k) => k.nguon == NguonDoanXuat.rong).length;
}

/// Bài Tử Vi AI trong lịch sử: các mục hiển thị (nhãn + nội
/// dung nhận định kèm căn cứ thân thiện) như màn hình.
class BaiXuatTuViAi {
  const BaiXuatTuViAi({required this.muc, this.daQuaKiemMa = false});

  final List<({String nhan, String noiDung})> muc;

  /// Bài cấu trúc đã qua kiểm mã căn cứ. Bài lưu dạng cũ
  /// (trước kiểm mã) mang false: đầu file/dòng nguồn không
  /// khẳng định đã qua kiểm.
  final bool daQuaKiemMa;
}

/// Dòng nguồn bài Tử Vi AI dạng cũ chưa qua kiểm mã căn cứ.
const String kDongNguonTuViAiCu =
    'Nguồn nội dung: các nhận định trong Tổng quan, Trả lời câu '
    'hỏi và Lời khuyên do AI (model người dùng cấu hình) viết, '
    'lưu từ bản ứng dụng cũ chưa có kiểm mã căn cứ; phần mô tả '
    'căn cứ do ứng dụng dựng từ lá số. Ghi công dự phòng: phần '
    'câu mẫu của ứng dụng trong file này ghi công nguồn diễn '
    'giải Tử Vi nhatnguyet/ziwei-knowledge theo giấy phép '
    'CC BY-NC 4.0 (https://creativecommons.org/licenses/by-nc/4.0/), '
    'đã được rút gọn và biên tập lại; chỉ dùng phi thương mại.';

/// Đầu vào bộ sinh: đúng một trong hai loại bài.
sealed class BaiXuat {
  const BaiXuat();
  LoaiBaiXuat get loai;
}

class BaiXuatLuanSauWrap extends BaiXuat {
  const BaiXuatLuanSauWrap(this.bai);
  final BaiXuatLuanSau bai;
  @override
  LoaiBaiXuat get loai => LoaiBaiXuat.luanSau;
}

class BaiXuatTuViAiWrap extends BaiXuat {
  const BaiXuatTuViAiWrap(this.bai);
  final BaiXuatTuViAi bai;
  @override
  LoaiBaiXuat get loai => LoaiBaiXuat.tuViAi;
}

// ── Làm sạch thân bài ────────────────────────────────────────

/// Gỡ ký tự điều khiển (trừ \n, \t) và ký tự bidi/định dạng
/// ẩn (U+200B–200F, U+202A–202E, U+2060–2064, U+FEFF giữa
/// bài) khỏi mọi chuỗi thân bài, cả TXT lẫn Markdown.
String goKyTuAn(String s) {
  final buf = StringBuffer();
  for (final r in s.runes) {
    if (r == 0x0A || r == 0x09) {
      buf.writeCharCode(r);
    } else if (r < 0x20 || (r >= 0x7F && r <= 0x9F)) {
      continue;
    } else if ((r >= 0x200B && r <= 0x200F) ||
        (r >= 0x202A && r <= 0x202E) ||
        (r >= 0x2060 && r <= 0x206F) ||
        r == 0x061C ||
        r == 0x00AD ||
        r == 0x034F ||
        r == 0x180E ||
        (r >= 0xFE00 && r <= 0xFE0F) ||
        (r >= 0xE0100 && r <= 0xE01EF) ||
        (r >= 0xFFF9 && r <= 0xFFFB) ||
        r == 0x2028 ||
        r == 0x2029 ||
        (r >= 0xE0000 && r <= 0xE007F) ||
        r == 0xFEFF) {
      continue;
    } else {
      buf.writeCharCode(r);
    }
  }
  return buf.toString();
}

/// Chuẩn hóa NFC cho tiếng Việt: ghép dấu tổ hợp (sắc/huyền/
/// hỏi/ngã/nặng + mũ/trăng/móc) vào nguyên âm gốc. Chuỗi đã
/// NFC giữ nguyên. Không ghép được thì giữ nguyên ký tự.
String chuanHoaNfc(String s) {
  if (!s.runes.any((r) => r >= 0x0300 && r <= 0x036F)) return s;
  // Bảng ghép: nguyên âm gốc + dấu mũ/trăng/móc → nguyên âm
  // có dấu phụ; nguyên âm (gốc hoặc đã có dấu phụ) + dấu
  // thanh → chữ cuối. Chỉ phủ tiếng Việt.
  const phu = <String, Map<int, String>>{
    'a': {0x0302: 'â', 0x0306: 'ă'},
    'e': {0x0302: 'ê'},
    'o': {0x0302: 'ô', 0x031B: 'ơ'},
    'u': {0x031B: 'ư'},
    'A': {0x0302: 'Â', 0x0306: 'Ă'},
    'E': {0x0302: 'Ê'},
    'O': {0x0302: 'Ô', 0x031B: 'Ơ'},
    'U': {0x031B: 'Ư'},
  };
  const thanh = <String, List<String>>{
    // [sắc 0301, huyền 0300, hỏi 0309, ngã 0303, nặng 0323]
    'a': ['á', 'à', 'ả', 'ã', 'ạ'],
    'ă': ['ắ', 'ằ', 'ẳ', 'ẵ', 'ặ'],
    'â': ['ấ', 'ầ', 'ẩ', 'ẫ', 'ậ'],
    'e': ['é', 'è', 'ẻ', 'ẽ', 'ẹ'],
    'ê': ['ế', 'ề', 'ể', 'ễ', 'ệ'],
    'i': ['í', 'ì', 'ỉ', 'ĩ', 'ị'],
    'o': ['ó', 'ò', 'ỏ', 'õ', 'ọ'],
    'ô': ['ố', 'ồ', 'ổ', 'ỗ', 'ộ'],
    'ơ': ['ớ', 'ờ', 'ở', 'ỡ', 'ợ'],
    'u': ['ú', 'ù', 'ủ', 'ũ', 'ụ'],
    'ư': ['ứ', 'ừ', 'ử', 'ữ', 'ự'],
    'y': ['ý', 'ỳ', 'ỷ', 'ỹ', 'ỵ'],
    'A': ['Á', 'À', 'Ả', 'Ã', 'Ạ'],
    'Ă': ['Ắ', 'Ằ', 'Ẳ', 'Ẵ', 'Ặ'],
    'Â': ['Ấ', 'Ầ', 'Ẩ', 'Ẫ', 'Ậ'],
    'E': ['É', 'È', 'Ẻ', 'Ẽ', 'Ẹ'],
    'Ê': ['Ế', 'Ề', 'Ể', 'Ễ', 'Ệ'],
    'I': ['Í', 'Ì', 'Ỉ', 'Ĩ', 'Ị'],
    'O': ['Ó', 'Ò', 'Ỏ', 'Õ', 'Ọ'],
    'Ô': ['Ố', 'Ồ', 'Ổ', 'Ỗ', 'Ộ'],
    'Ơ': ['Ớ', 'Ờ', 'Ở', 'Ỡ', 'Ợ'],
    'U': ['Ú', 'Ù', 'Ủ', 'Ũ', 'Ụ'],
    'Ư': ['Ứ', 'Ừ', 'Ử', 'Ữ', 'Ự'],
    'Y': ['Ý', 'Ỳ', 'Ỷ', 'Ỹ', 'Ỵ'],
  };
  const chiSoThanh = {0x0301: 0, 0x0300: 1, 0x0309: 2, 0x0303: 3, 0x0323: 4};
  final kyTu = s.runes.map(String.fromCharCode).toList();
  final ra = <String>[];
  var i = 0;
  while (i < kyTu.length) {
    var goc = kyTu[i];
    var j = i + 1;
    // Ghép tối đa một dấu phụ rồi một dấu thanh (thứ tự nào
    // cũng nhận: thanh trước phụ vẫn ghép được).
    int? thanhCho;
    while (j < kyTu.length) {
      final r = kyTu[j].runes.first;
      if (phu[goc]?[r] != null) {
        goc = phu[goc]![r]!;
        j++;
      } else if (chiSoThanh.containsKey(r) && thanhCho == null) {
        thanhCho = chiSoThanh[r];
        j++;
      } else {
        break;
      }
    }
    if (thanhCho != null && thanh[goc] != null) {
      ra.add(thanh[goc]![thanhCho]);
    } else {
      ra.add(goc);
      if (thanhCho != null) {
        // Không ghép được: trả dấu thanh về dạng tổ hợp.
        ra.add(
          String.fromCharCode(
            chiSoThanh.entries.firstWhere((e) => e.value == thanhCho).key,
          ),
        );
      }
    }
    i = j;
  }
  return ra.join();
}

/// Làm sạch một đoạn thân bài cho vỏ Markdown: gỡ HTML/ảnh/
/// link thành chữ thường, escape ký tự cấu trúc Markdown.
/// Chỉ cấu trúc do app sinh mới là Markdown thật.
String lamSachMarkdown(String s) {
  var t = goKyTuAn(s);
  // Ảnh ![alt](url) → alt; link [text](url) → text.
  t = t.replaceAllMapped(RegExp(r'!\[([^\]]*)\]\([^)]*\)'), (m) => m[1] ?? '');
  t = t.replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (m) => m[1] ?? '');
  // Autolink <https://…>/<ten@…> → giữ chữ thường (escape
  // :// và @ phía dưới nên không thành link bấm được), không
  // để bước gỡ thẻ HTML xóa mất nội dung (N4).
  t = t.replaceAllMapped(
    RegExp(r'<((?:[A-Za-z][A-Za-z0-9+.-]*://|www\.|mailto:)[^>\s]+)>'),
    (m) => m[1] ?? '',
  );
  t = t.replaceAllMapped(
    RegExp(r'<([\w.+-]+@[\w-]+\.[\w.-]+)>'),
    (m) => m[1] ?? '',
  );
  // Thẻ HTML → bỏ thẻ, giữ chữ bên trong.
  t = t.replaceAll(RegExp(r'</?[A-Za-z][^>]*>'), '');
  // Escape ký tự cấu trúc Markdown trong thân bài (gồm ~
  // cho gạch ngang/fence).
  t = t.replaceAllMapped(RegExp(r'([\\`*_\[\]<>#|~])'), (m) => '\\${m[1]}');
  // URL trần không thành link bấm được (autolink GFM).
  t = t.replaceAll('://', ':\\/\\/');
  // www. ở mọi vị trí + email: autolink GFM không thành link.
  t = t.replaceAllMapped(
    RegExp(r'(www)\.', caseSensitive: false),
    (m) => '${m[1]}\\.',
  );
  t = t.replaceAllMapped(
    RegExp(r'([\w.+-]+)@([\w-]+\.[\w.-]+)'),
    (m) => '${m[1]}\\@${m[2]}',
  );
  // Đầu dòng: -, +, >, số. / số) tránh thành danh sách/trích;
  // ===/--- tránh setext/thematic; tab/4+ khoảng trắng đầu
  // dòng tránh khối mã.
  t = t.replaceAllMapped(
    RegExp(r'(^|\n)(\s*)([-+])(\s)'),
    (m) => '${m[1]}${m[2]}\\${m[3]}${m[4]}',
  );
  // Danh sách số: escape đúng dấu . / ) (1\. mục), không đặt
  // gạch chéo trước chữ số (hiện \1. trong bản render — N4).
  t = t.replaceAllMapped(
    RegExp(r'(^|\n)(\s*)(\d+)([.)])(\s)'),
    (m) => '${m[1]}${m[2]}${m[3]}\\${m[4]}${m[5]}',
  );
  // >trích không khoảng trắng vẫn là blockquote.
  t = t.replaceAllMapped(RegExp(r'(^|\n)(\s*)>'), (m) => '${m[1]}${m[2]}\\>');
  // Thực thể HTML &#35; / &amp; không giải mã thành cấu trúc.
  t = t.replaceAllMapped(RegExp(r'&(?=#?\w+;)'), (m) => '\\&');
  // Gộp thụt tab/4+ TRƯỚC escape setext: nếu escape trước,
  // dòng thụt tab chứa ---/=== bị gộp thành 1 khoảng trắng
  // mà không escape, vẫn thành tiêu đề/gạch ngang.
  t = t.replaceAllMapped(RegExp(r'(^|\n)([ \t]*\t| {4,})'), (m) => '${m[1]} ');
  t = t.replaceAllMapped(
    RegExp(r'(^|\n)( {0,3})(=+|-{3,})(\s*)$', multiLine: true),
    (m) => '${m[1]}${m[2]}\\${m[3]}${m[4]}',
  );
  return chuanHoaNfc(t);
}

/// Làm sạch thân bài cho vỏ TXT: gỡ ký tự ẩn + NFC, giữ
/// nguyên dấu câu/chữ thường.
String lamSachTxt(String s) => chuanHoaNfc(goKyTuAn(s));

String _sach(String s, DinhDangXuat dd) =>
    dd == DinhDangXuat.markdown ? lamSachMarkdown(s) : lamSachTxt(s);

/// Một dòng an toàn cho trường kèm theo (họ tên/model…):
/// gộp xuống dòng thành khoảng trắng, cắt trần ký tự.
String _motDong(String s, {int tran = 200}) {
  final t = goKyTuAn(s).replaceAll(RegExp(r'\s+'), ' ').trim();
  final nfc = chuanHoaNfc(t);
  final runes = nfc.runes.toList();
  return runes.length <= tran ? nfc : String.fromCharCodes(runes.take(tran));
}

// ── Sinh nội dung ────────────────────────────────────────────

String _haiSo(int n) => n.toString().padLeft(2, '0');

String _dongThoiGian(DateTime t, String phienBan) =>
    'Xuất lúc ${_haiSo(t.hour)}:${_haiSo(t.minute)} ngày '
    '${_haiSo(t.day)}/${_haiSo(t.month)}/${t.year} · '
    'Phiên bản ứng dụng $phienBan · Quy ước lối Việt, GMT+7, '
    'giờ Tý từ 23h, tháng nhuận đọc như tháng trước.';

/// Dòng riêng tư đầu file theo công tắc đã bật thật (mục bật
/// nhưng giá trị rỗng coi như không kèm).
String _dongRiengTu(LuaChonKemTheo chon, ThongTinKemTheo tt, LoaiBaiXuat loai) {
  bool co(bool bat, String? v) => bat && (v?.trim().isNotEmpty ?? false);
  final kem = <String>[
    if (co(chon.hoTen, tt.hoTen)) 'họ tên',
    if (co(chon.ngayGioSinh, tt.ngayGioSinh)) 'ngày giờ sinh',
    if (co(chon.cauHoi, tt.cauHoi)) 'câu hỏi gốc',
    if (co(chon.tenModel, tt.tenModel)) 'tên model',
  ];
  final khongKem = <String>[
    if (!co(chon.hoTen, tt.hoTen)) 'họ tên',
    if (!co(chon.ngayGioSinh, tt.ngayGioSinh)) 'ngày giờ sinh',
    if (!co(chon.cauHoi, tt.cauHoi)) 'câu hỏi gốc',
    if (!co(chon.tenModel, tt.tenModel)) 'tên model',
  ];
  const canhBao =
      'Thân bài luận có thể tự nhắc một phần thông tin này và '
      'vẫn có thể suy ngược khoảng tuổi/lá số, hãy cân nhắc '
      'trước khi gửi cho người khác.';
  if (kem.isEmpty) {
    return 'File này không kèm ${khongKem.join(', ')} ở phần '
        'thông tin kèm theo. $canhBao';
  }
  final phanKhongKem = khongKem.isEmpty
      ? ''
      : '; không kèm ${khongKem.join(', ')} ở phần thông tin '
            'kèm theo';
  return 'File này có kèm ${kem.join(', ')} theo lựa chọn của '
      'bạn$phanKhongKem. $canhBao File '
      'chứa nội dung luận giải, hãy cân nhắc trước khi gửi '
      'cho người khác.';
}

List<String> _dongKemTheo(
  LuaChonKemTheo chon,
  ThongTinKemTheo tt,
  DinhDangXuat dd,
) {
  String? lay(bool bat, String? v) =>
      bat && (v?.trim().isNotEmpty ?? false) ? _motDong(v!) : null;
  final hoTen = lay(chon.hoTen, tt.hoTen);
  final ngayGio = lay(chon.ngayGioSinh, tt.ngayGioSinh);
  final model = lay(chon.tenModel, tt.tenModel);
  final cauHoi = chon.cauHoi && (tt.cauHoi?.trim().isNotEmpty ?? false)
      ? _sach(tt.cauHoi!.trim(), dd)
      : null;
  return [
    if (hoTen != null) 'Họ tên: ${_sach(hoTen, dd)}',
    if (ngayGio != null) 'Ngày giờ sinh: ${_sach(ngayGio, dd)}',
    if (cauHoi != null) 'Câu hỏi gốc: $cauHoi',
    if (model != null) 'Tên model: ${_sach(model, dd)}',
  ];
}

String _trangThaiLuanSau(BaiXuatLuanSau bai) {
  final ai = bai.soDoanAi;
  final off = bai.soDoanOffline;
  final rong = bai.soDoanRong;
  final tong = bai.tongSlot;
  if (!bai.daChayAi) {
    return 'Trạng thái bài: bản offline trên máy, chưa dùng '
        'AI. Đoạn nối AI 0/$tong slot có đoạn nối (mục Nguyên '
        'tắc không có slot đoạn nối nên không tính vào mẫu số).';
  }
  final moTa = switch ((ai > 0, off > 0, rong > 0)) {
    (true, false, false) => 'AI toàn bộ đoạn nối đạt kiểm',
    (true, true, false) => 'hỗn hợp AI và offline',
    (true, false, true) =>
      'AI một phần, phần còn lại chưa có đoạn nối đạt kiểm',
    (true, true, true) =>
      'hỗn hợp AI và offline, một phần chưa có đoạn nối đạt kiểm',
    (false, true, false) => 'offline toàn bộ sau lượt AI',
    (false, true, true) =>
      'offline một phần, phần còn lại chưa có đoạn nối đạt kiểm',
    _ => 'chưa có đoạn nối đạt kiểm ở mọi mục sau lượt AI',
  };
  return 'Trạng thái bài: $moTa. Đoạn nối AI $ai/$tong slot '
      'có đoạn nối (mục Nguyên tắc không có slot đoạn nối nên '
      'không tính vào mẫu số).';
}

/// Sinh nội dung file (chưa BOM/CRLF — vỏ byte ở
/// [SnapshotXuat.dongBang]). [thoiDiemXuat] giờ địa phương
/// máy người dùng; [phienBanApp] vd `1.0.0-2018`.
String sinhNoiDungXuat({
  required BaiXuat bai,
  required DinhDangXuat dinhDang,
  required LuaChonKemTheo luaChon,
  required ThongTinKemTheo thongTin,
  required DateTime thoiDiemXuat,
  required String phienBanApp,
}) {
  final md = dinhDang == DinhDangXuat.markdown;
  String tieuDe1(String s) => md ? '# $s' : s.toUpperCase();
  String tieuDe2(String s) => md ? '## $s' : s.toUpperCase();
  String tieuDe3(String s) => md ? '### $s' : s.toUpperCase();
  String gach(String s) => md ? '- $s' : '• $s';

  final dong = <String>[];
  void trong() => dong.add('');

  switch (bai) {
    case BaiXuatLuanSauWrap(:final bai):
      dong.add(tieuDe1('Tinh Quẻ — Luận sâu Tử Vi năm ${bai.namXem}'));
      trong();
      dong.add(kNhanThuNghiemXuat);
      dong.add(_dongThoiGian(thoiDiemXuat, phienBanApp));
      dong.add(_trangThaiLuanSau(bai));
      dong.add(
        'Phạm vi file: luận tổng năm và tháng nổi bật đang '
        'hiện trên màn hình; không gồm luận nhanh, tháng '
        'thường và phần giải thích Vì sao.',
      );
      if (bai.thangDangAn) {
        dong.add(
          'Phần luận tháng nổi bật đang ẩn theo lựa chọn trên '
          'màn hình nên không kèm trong file này.',
        );
      }
      if (bai.tatCa.isEmpty) {
        dong.add(
          'Bài này chưa có nội dung luận giải để xuất; file '
          'chỉ gồm phần khung thông tin.',
        );
      }
      dong.add(_dongRiengTu(luaChon, thongTin, LoaiBaiXuat.luanSau));
      final kem = _dongKemTheo(luaChon, thongTin, dinhDang);
      if (kem.isNotEmpty) {
        trong();
        dong.addAll(kem);
      }

      // Gạch ý chính tháng tổng hợp nối nhiều ý bằng '\n• ':
      // chuẩn hoá thành danh sách gạch riêng từng ý (Markdown
      // không vỡ danh sách, TXT cùng một quy ước).
      List<String> gachYChinhChuan(String gachYChinh) {
        final y = gachYChinh
            .split('\n')
            .map((d) => d.trim().replaceFirst(RegExp(r'^[•-]\s*'), ''))
            .where((d) => d.isNotEmpty)
            .toList();
        if (y.isEmpty) return [gach('Ý chính: ')];
        return [
          gach('Ý chính: ${_sach(y.first, dinhDang)}'),
          for (final d in y.skip(1)) gach(_sach(d, dinhDang)),
        ];
      }

      void vietKhung(List<KhungXuat> danhSach) {
        for (var i = 0; i < danhSach.length; i++) {
          final k = danhSach[i];
          trong();
          dong.add(tieuDe3('${i + 1}. ${_sach(k.nhan, dinhDang)}'));
          trong();
          if (k.coSlot) {
            dong.addAll(gachYChinhChuan(k.gachYChinh));
            for (final cc in k.gachCanCu) {
              if (cc.trim().isEmpty) continue;
              dong.add(gach('Căn cứ: ${_sach(cc, dinhDang)}'));
            }
            trong();
            final (nhanNguon, noiDung) = switch (k.nguon) {
              NguonDoanXuat.ai => ('Đoạn nối ($kNhanNguonAiXuat)', k.doanNoi),
              NguonDoanXuat.offline => (
                'Đoạn nối (offline của ứng dụng)',
                k.doanNoi,
              ),
              NguonDoanXuat.rong =>
                bai.daChayAi
                    ? (
                        'Đoạn nối (chưa có đoạn nối đạt kiểm)',
                        'Chưa có đoạn nối đạt kiểm cho mục này.',
                      )
                    : (
                        'Đoạn nối (chưa dùng AI)',
                        'Chưa có đoạn nối offline cho mục này; '
                            'chưa dùng AI.',
                      ),
              NguonDoanXuat.khongSlot => ('', ''),
            };
            dong.add('$nhanNguon: ${_sach(noiDung, dinhDang)}');
          } else {
            // Gợi ý Nguyên tắc nguyên văn, không slot đoạn nối.
            dong.addAll(gachYChinhChuan(k.gachYChinh));
            trong();
            dong.add(
              'Mục Nguyên tắc không có đoạn nối; nội dung trên '
              'là gợi ý đóng băng của ứng dụng.',
            );
          }
        }
      }

      trong();
      dong.add(tieuDe2('Luận tổng năm'));
      vietKhung(bai.lop2);
      if (bai.thangNoiBat.isNotEmpty) {
        trong();
        dong.add(tieuDe2('Tháng nổi bật'));
        vietKhung(bai.thangNoiBat);
      }
    case BaiXuatTuViAiWrap(:final bai):
      dong.add(tieuDe1('Tinh Quẻ — Luận giải Tử Vi bằng AI'));
      trong();
      dong.add(kNhanThuNghiemXuat);
      dong.add(_dongThoiGian(thoiDiemXuat, phienBanApp));
      dong.add(
        bai.daQuaKiemMa
            ? 'Trạng thái bài: bài AI đã qua kiểm mã căn cứ, lưu '
                  'trong lịch sử. Nguồn bài: $kNhanNguonAiXuat.'
            : 'Trạng thái bài: bài AI lưu từ bản ứng dụng cũ, '
                  'chưa qua kiểm mã căn cứ. Nguồn bài: '
                  '$kNhanNguonAiXuat.',
      );
      if (bai.muc.every((m) => m.noiDung.trim().isEmpty)) {
        dong.add(
          'Bài này chưa có nội dung luận giải để xuất; file '
          'chỉ gồm phần khung thông tin.',
        );
      }
      dong.add(_dongRiengTu(luaChon, thongTin, LoaiBaiXuat.tuViAi));
      final kem = _dongKemTheo(luaChon, thongTin, dinhDang);
      if (kem.isNotEmpty) {
        trong();
        dong.addAll(kem);
      }
      for (final muc in bai.muc) {
        if (muc.noiDung.trim().isEmpty) continue;
        trong();
        dong.add(tieuDe2(_sach(muc.nhan, dinhDang)));
        trong();
        // Nhận định + dòng (Căn cứ: …) giữ nguyên từng đoạn
        // như màn hình, chỉ làm sạch ký tự ẩn/Markdown.
        final doan = muc.noiDung.trim().split(RegExp(r'\n\s*\n'));
        for (var i = 0; i < doan.length; i++) {
          if (i > 0) trong();
          dong.add(_sach(doan[i].trim(), dinhDang));
        }
      }
  }

  trong();
  dong.add('— Hết bài —');
  dong.add(kNhanThuNghiemXuat);
  dong.add(switch (bai) {
    BaiXuatLuanSauWrap() => kDongNguonLuanSau,
    BaiXuatTuViAiWrap(:final bai) =>
      bai.daQuaKiemMa ? kDongNguonTuViAi : kDongNguonTuViAiCu,
  });
  return '${dong.join('\n')}\n';
}

/// Quét cảnh báo thân bài tự lộ thông tin nhạy cảm dù công
/// tắc tắt (thiết kế mục 10): khớp họ tên/ngày giờ sinh
/// (kể cả biến thể - . viết chữ)/câu hỏi/tên model trong nội
/// dung đã sinh khi mục tương ứng
/// không bật. Trả danh sách tên mục bị lộ để UI cảnh báo
/// thêm trước khi lưu/chia sẻ.
List<String> canhBaoLoThongTin({
  required String noiDung,
  required LuaChonKemTheo luaChon,
  required ThongTinKemTheo thongTin,
}) {
  // Chuẩn hóa bỏ dấu/hoa thường để bắt biến thể rút gọn.
  String chuan(String v) {
    var t = chuanHoaNfc(v).toLowerCase();
    const bang = {
      'à': 'a',
      'á': 'a',
      'ả': 'a',
      'ã': 'a',
      'ạ': 'a',
      'ă': 'a',
      'ằ': 'a',
      'ắ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'ặ': 'a',
      'â': 'a',
      'ầ': 'a',
      'ấ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ậ': 'a',
      'è': 'e',
      'é': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ẹ': 'e',
      'ê': 'e',
      'ề': 'e',
      'ế': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ệ': 'e',
      'ì': 'i',
      'í': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ị': 'i',
      'ò': 'o',
      'ó': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ọ': 'o',
      'ô': 'o',
      'ồ': 'o',
      'ố': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ộ': 'o',
      'ơ': 'o',
      'ờ': 'o',
      'ớ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ợ': 'o',
      'ù': 'u',
      'ú': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ụ': 'u',
      'ư': 'u',
      'ừ': 'u',
      'ứ': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ự': 'u',
      'ỳ': 'y',
      'ý': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'ỵ': 'y',
      'đ': 'd',
    };
    t = t.split('').map((c) => bang[c] ?? c).join();
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  final than = chuan(noiDung);
  bool chua(String mau) => mau.length >= 4 && than.contains(chuan(mau));

  bool loHoTen() {
    if (luaChon.hoTen) return false;
    final v = thongTin.hoTen?.trim() ?? '';
    if (v.isEmpty) return false;
    if (chua(v)) return true;
    // Từng phần tên từ 2 từ trở lên (vd "Văn Mẫu").
    final phan = v.split(RegExp(r'\s+'));
    for (var i = 0; i + 1 < phan.length; i++) {
      if (chua('${phan[i]} ${phan[i + 1]}')) return true;
    }
    return false;
  }

  bool loNgayGio() {
    if (luaChon.ngayGioSinh) return false;
    final v = thongTin.ngayGioSinh?.trim() ?? '';
    if (v.isEmpty) return false;
    if (chua(v)) return true;
    // Biến thể ngày: / - . , có/không số 0 đầu, viết chữ
    // "ngày 15 tháng 6 năm 1990", ISO yyyy-mm-dd, và cụm
    // "sinh năm …" (năm đứng riêng không quét — trùng năm
    // hạn/năm xem gây cảnh báo giả).
    final m = RegExp(r'(\d{1,2})/(\d{1,2})/(\d{4})').firstMatch(v);
    if (m == null) return false;
    final d = int.parse(m[1]!), th = int.parse(m[2]!), nam = m[3]!;
    final d2 = d.toString().padLeft(2, '0');
    final th2 = th.toString().padLeft(2, '0');
    final bienThe = [
      '$d/$th/$nam',
      '$d2/$th2/$nam',
      '$d-$th-$nam',
      '$d2-$th2-$nam',
      '$d.$th.$nam',
      '$d2.$th2.$nam',
      '$nam-$th2-$d2',
      'ngày $d tháng $th năm $nam',
      '$d tháng $th năm $nam',
      'sinh năm $nam',
      'năm sinh $nam',
    ];
    return bienThe.any(chua);
  }

  bool loTenModel() =>
      !luaChon.tenModel &&
      (thongTin.tenModel?.trim().isNotEmpty ?? false) &&
      chua(thongTin.tenModel!.trim());

  bool loCauHoi() =>
      !luaChon.cauHoi &&
      (thongTin.cauHoi?.trim().isNotEmpty ?? false) &&
      chua(thongTin.cauHoi!.trim());

  return [
    if (loHoTen()) 'họ tên',
    if (loNgayGio()) 'ngày giờ sinh',
    if (loCauHoi()) 'câu hỏi gốc',
    if (loTenModel()) 'tên model',
  ];
}

// ── Tên file + snapshot ──────────────────────────────────────

/// Mã ngắn 4 ký tự ngẫu nhiên thật (không băm dữ liệu nhạy
/// cảm) phân biệt hai bài xuất cùng giây.
String maNgauNhienXuat([Random? ngauNhien]) {
  final r = ngauNhien ?? Random.secure();
  const bang = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(4, (_) => bang[r.nextInt(bang.length)]).join();
}

/// Tên file một dấu chấm duy nhất trước đuôi, không dấu
/// tiếng Việt, không họ tên/ngày sinh:
/// `TinhQue-LuanSau-20261216-143005-a1b2.txt`.
String tenFileXuat({
  required LoaiBaiXuat loai,
  required DateTime thoiDiem,
  required String maNgauNhien,
  required DinhDangXuat dinhDang,
}) {
  assert(RegExp(r'^[a-z0-9]{4}$').hasMatch(maNgauNhien));
  final tienTo = loai == LoaiBaiXuat.luanSau ? 'LuanSau' : 'TuViAI';
  final ngay =
      '${thoiDiem.year}${_haiSo(thoiDiem.month)}${_haiSo(thoiDiem.day)}';
  final gio =
      '${_haiSo(thoiDiem.hour)}${_haiSo(thoiDiem.minute)}'
      '${_haiSo(thoiDiem.second)}';
  return 'TinhQue-$tienTo-$ngay-$gio-$maNgauNhien.${dinhDang.duoi}';
}

/// Snapshot đóng băng của một lượt xem trước: nội dung, byte
/// đúng vỏ định dạng (TXT BOM + CRLF, Markdown không BOM +
/// LF), tên file, dung lượng thật, mã băm SHA-256 nội bộ.
/// Lưu/chia sẻ chỉ dùng snapshot còn hiệu lực và kiểm mã băm
/// khớp trước khi ghi/gửi (thiết kế mục 12 B3).
class SnapshotXuat {
  const SnapshotXuat._({
    required this.noiDung,
    required this.bytes,
    required this.tenFile,
    required this.dinhDang,
    required this.loai,
    required this.luaChon,
    required this.maBam,
  });

  factory SnapshotXuat.dongBang({
    required BaiXuat bai,
    required DinhDangXuat dinhDang,
    required LuaChonKemTheo luaChon,
    required ThongTinKemTheo thongTin,
    required DateTime thoiDiemXuat,
    required String phienBanApp,
    String? maNgauNhien,
  }) {
    final noiDung = sinhNoiDungXuat(
      bai: bai,
      dinhDang: dinhDang,
      luaChon: luaChon,
      thongTin: thongTin,
      thoiDiemXuat: thoiDiemXuat,
      phienBanApp: phienBanApp,
    );
    final bytes = dinhDang == DinhDangXuat.txt
        ? Uint8List.fromList([
            0xEF, 0xBB, 0xBF, // BOM UTF-8 cho trình mở cũ
            ...utf8.encode(noiDung.replaceAll('\n', '\r\n')),
          ])
        : Uint8List.fromList(utf8.encode(noiDung));
    return SnapshotXuat._(
      noiDung: noiDung,
      bytes: bytes.asUnmodifiableView(),
      tenFile: tenFileXuat(
        loai: bai.loai,
        thoiDiem: thoiDiemXuat,
        maNgauNhien: maNgauNhien ?? maNgauNhienXuat(),
        dinhDang: dinhDang,
      ),
      dinhDang: dinhDang,
      loai: bai.loai,
      luaChon: luaChon,
      maBam: sha256Hex(bytes),
    );
  }

  /// Nội dung xem trước đúng từng ký tự sẽ rời máy (TXT khác
  /// byte ở BOM/CRLF, ký tự nội dung giữ nguyên).
  final String noiDung;
  final Uint8List bytes;
  final String tenFile;
  final DinhDangXuat dinhDang;
  final LoaiBaiXuat loai;
  final LuaChonKemTheo luaChon;
  final String maBam;

  int get dungLuongByte => bytes.length;

  /// Byte UTF-8 của nội dung chia sẻ text (không BOM, LF như
  /// [noiDung]) — đo đúng trần [kTranChiaSeTextByte].
  int get byteChiaSeText => utf8.encode(noiDung).length;

  bool get chiaSeTextDuoc => byteChiaSeText <= kTranChiaSeTextByte;

  /// Kiểm mã băm khớp byte hiện tại trước khi ghi/gửi.
  bool get maBamKhop => sha256Hex(bytes) == maBam;
}

// ── SHA-256 thuần Dart (không nạp package ngoài) ─────────────

/// SHA-256 hex của [bytes]. Tự viết vì app chưa có package
/// crypto và chuyến này không nạp ngoài; test khóa vector
/// chuẩn NIST.
String sha256Hex(List<int> bytes) {
  const k = [
    0x428a2f98,
    0x71374491,
    0xb5c0fbcf,
    0xe9b5dba5,
    0x3956c25b,
    0x59f111f1,
    0x923f82a4,
    0xab1c5ed5,
    0xd807aa98,
    0x12835b01,
    0x243185be,
    0x550c7dc3,
    0x72be5d74,
    0x80deb1fe,
    0x9bdc06a7,
    0xc19bf174,
    0xe49b69c1,
    0xefbe4786,
    0x0fc19dc6,
    0x240ca1cc,
    0x2de92c6f,
    0x4a7484aa,
    0x5cb0a9dc,
    0x76f988da,
    0x983e5152,
    0xa831c66d,
    0xb00327c8,
    0xbf597fc7,
    0xc6e00bf3,
    0xd5a79147,
    0x06ca6351,
    0x14292967,
    0x27b70a85,
    0x2e1b2138,
    0x4d2c6dfc,
    0x53380d13,
    0x650a7354,
    0x766a0abb,
    0x81c2c92e,
    0x92722c85,
    0xa2bfe8a1,
    0xa81a664b,
    0xc24b8b70,
    0xc76c51a3,
    0xd192e819,
    0xd6990624,
    0xf40e3585,
    0x106aa070,
    0x19a4c116,
    0x1e376c08,
    0x2748774c,
    0x34b0bcb5,
    0x391c0cb3,
    0x4ed8aa4a,
    0x5b9cca4f,
    0x682e6ff3,
    0x748f82ee,
    0x78a5636f,
    0x84c87814,
    0x8cc70208,
    0x90befffa,
    0xa4506ceb,
    0xbef9a3f7,
    0xc67178f2,
  ];
  var h = [
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
  ];
  int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xFFFFFFFF;

  final bitLen = bytes.length * 8;
  final padded = [...bytes, 0x80];
  while (padded.length % 64 != 56) {
    padded.add(0);
  }
  for (var i = 7; i >= 0; i--) {
    padded.add((bitLen >> (8 * i)) & 0xFF);
  }

  final w = List<int>.filled(64, 0);
  for (var khoi = 0; khoi < padded.length; khoi += 64) {
    for (var t = 0; t < 16; t++) {
      final j = khoi + t * 4;
      w[t] =
          (padded[j] << 24) |
          (padded[j + 1] << 16) |
          (padded[j + 2] << 8) |
          padded[j + 3];
    }
    for (var t = 16; t < 64; t++) {
      final s0 = rotr(w[t - 15], 7) ^ rotr(w[t - 15], 18) ^ (w[t - 15] >> 3);
      final s1 = rotr(w[t - 2], 17) ^ rotr(w[t - 2], 19) ^ (w[t - 2] >> 10);
      w[t] = (w[t - 16] + s0 + w[t - 7] + s1) & 0xFFFFFFFF;
    }
    var [a, b, c, d, e, f, g, hh] = h;
    for (var t = 0; t < 64; t++) {
      final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      final ch = (e & f) ^ (~e & g);
      final t1 = (hh + s1 + ch + k[t] + w[t]) & 0xFFFFFFFF;
      final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xFFFFFFFF;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xFFFFFFFF;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xFFFFFFFF;
    }
    h = [
      (h[0] + a) & 0xFFFFFFFF,
      (h[1] + b) & 0xFFFFFFFF,
      (h[2] + c) & 0xFFFFFFFF,
      (h[3] + d) & 0xFFFFFFFF,
      (h[4] + e) & 0xFFFFFFFF,
      (h[5] + f) & 0xFFFFFFFF,
      (h[6] + g) & 0xFFFFFFFF,
      (h[7] + hh) & 0xFFFFFFFF,
    ];
  }
  return h.map((x) => x.toRadixString(16).padLeft(8, '0')).join();
}
