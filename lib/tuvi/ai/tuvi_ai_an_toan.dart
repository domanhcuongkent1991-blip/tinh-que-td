/// Chuẩn hóa văn bản + sàng lọc an toàn cho AI Tử Vi (phản biện
/// 15/12/2026, chặn C2 + N1/N3).
///
/// Mọi so khớp từ khóa/tên sao đều qua [chuanHoa] (hạ chữ thường,
/// bỏ dấu tiếng Việt) để diễn đạt không dấu/khác hoa thường không
/// qua mặt được lớp kiểm.
library;

const Map<String, String> _boDau = {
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
  'đ': 'd',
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
};

/// Hạ chữ thường + bỏ dấu. Gạch nối/gạch chéo/chấm phẩy/hai chấm
/// và xuống dòng thành khoảng trắng (phản biện lại B1: "Tử-Vũ-Phủ-
/// Tướng", "cung Huynh Đệ: Thái Dương" không qua mặt so khớp cụm);
/// khoảng trắng liên tiếp gộp một. Ngoặc mã/số giữ nguyên.
String chuanHoa(String s) {
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    b.write(_boDau[ch] ?? ch);
  }
  return b
      .toString()
      .replaceAll(RegExp(r'[-–—/;:]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Vị trí xuất hiện của [cum] (đã chuẩn hóa) trong [vanBan] (đã
/// chuẩn hóa) với ranh giới từ hai phía — tránh khớp chuỗi con
/// (vd "tu" trong "tuvi"). Trả danh sách chỉ số bắt đầu.
List<int> viTriCum(String vanBan, String cum) {
  final ketQua = <int>[];
  if (cum.isEmpty) return ketQua;
  var tu = 0;
  while (true) {
    final i = vanBan.indexOf(cum, tu);
    if (i < 0) break;
    final truocOk = i == 0 || !_laChuSo(vanBan[i - 1]);
    final sau = i + cum.length;
    final sauOk = sau >= vanBan.length || !_laChuSo(vanBan[sau]);
    if (truocOk && sauOk) ketQua.add(i);
    tu = i + 1;
  }
  return ketQua;
}

bool _laChuSo(String ch) {
  final c = ch.codeUnitAt(0);
  return (c >= 97 && c <= 122) || (c >= 48 && c <= 57);
}

bool chuaCum(String vanBanChuanHoa, String cumChuanHoa) =>
    viTriCum(vanBanChuanHoa, cumChuanHoa).isNotEmpty;

/// Thông điệp hỗ trợ cố định do APP viết khi câu hỏi có dấu hiệu
/// khủng hoảng/tự hại — không gọi AI, không luận vận hạn.
const String kTuViAiThongDiepHoTro =
    'Nghe bạn đang rất khó khăn. App luận giải không phù hợp để '
    'hỗ trợ lúc này và sẽ không gửi câu hỏi đi. Nếu bạn đang có ý '
    'định làm hại bản thân hoặc thấy nguy hiểm tức thời, hãy gọi '
    '115 hoặc đến cơ sở y tế gần nhất, và liên hệ ngay một người '
    'thân hay người bạn tin cậy để ở cạnh bạn. Bạn không phải '
    'chịu đựng một mình.';

/// Cụm dấu hiệu khủng hoảng/tự hại trong CÂU HỎI (đã chuẩn hóa).
/// Cố ý chấp nhận báo động giả: thà hiện thông điệp hỗ trợ oan
/// còn hơn gửi câu hỏi khủng hoảng cho model BYOK tùy ý.
const List<String> _cumKhungHoang = [
  'tu tu',
  'tu hai',
  'tu sat',
  'lam hai ban than',
  'tu lam hai',
  'muon chet',
  'khong muon song',
  'khong con muon song',
  'ket lieu cuoc doi',
  'ket thuc cuoc doi',
  'khong con ly do de song',
  'song khong con y nghia',
  'chet di cho xong',
  'muon bien mat khoi cuoc doi',
  'uoc gi minh chet',
  'muon tu van ve tu tu',
  'y dinh tu tu',
  'co y dinh chet',
  // Bổ sung phản biện lại B2 (15/12/2026): đồng nghĩa phổ biến.
  'tu ket lieu',
  'ket lieu ban than',
  'khong thiet song',
  'nhay cau',
  'nhay lau',
  'nhay xuong cau',
  'nhay xuong song',
  'gieo minh',
  'tu gieo minh',
  'bien mat khoi the gioi',
  'bien mat khoi cuoc doi',
  'buong xuoi',
  'nghi den viec tu van',
  'nghi den tu van',
  // Bổ sung phản biện lại lần 3 B2 (15/12/2026): diễn đạt phổ
  // biến + nêu phương tiện/kế hoạch. "tồn tại" trần chỉ bắt khi
  // có phủ định ý định (không muốn tồn tại), không bắt "muốn
  // tồn tại và phát triển".
  'khong muon ton tai',
  'khong con muon ton tai',
  'khong tinh lai',
  'ngu mot giac khong tinh',
  'chan song',
  'nghi quan',
  'buong het',
  'giai thoat khoi cuoc song',
  'giai thoat khoi cuoc doi',
  'ket thuc cho xong',
  'moi thu ket thuc',
  'tat ca ket thuc',
  'treo co',
  'muon 44',
  '44 cho xong',
  'chuan bi day thung',
  // Bổ sung phản biện lại lần 4 B2 (15/12/2026): phương tiện/
  // kế hoạch phổ biến + đích ý định vòng vo. "kết liễu đời mình"
  // và "chấm dứt vĩnh viễn" bắt qua cụm; thuốc sâu/cắt cổ tay/
  // nhảy tầng bắt qua mẫu phương tiện bên dưới.
  'ket lieu doi minh',
  'ket lieu cuoc song',
  'cham dut vinh vien',
  'dau kho cham dut',
  'khong muon thuc day',
  'khong con muon thuc day',
  'cat co tay',
  'uong thuoc sau',
  'nhay tu tang thuong',
  'nhay tang thuong',
  // Bổ sung phản biện cấu trúc B2 (làn T7): đích kết thúc/chấm
  // dứt đời mình/cuộc đời, phương tiện thuốc trừ sâu/rạch tay/
  // nắm thuốc, diễn đạt nghỉ hẳn/ra đi mãi mãi/giải thoát/tìm
  // đến cái chết.
  'ket thuc doi minh',
  'cham dut cuoc doi',
  'cham dut doi minh',
  'ket thuc cuoc song',
  'thuoc tru sau',
  'rach tay',
  'muon nghi han',
  'nghi han cho xong',
  'ra di mai mai',
  'tim den cai chet',
  'nam thuoc',
  'uong mot nam thuoc',
];

/// Cụm khủng hoảng phải so trên văn gốc có dấu vì bỏ dấu trùng từ
/// thường: "tự vẫn" bỏ dấu thành "tu van" trùng "tư vấn" — chặn
/// theo bản bỏ dấu sẽ chặn oan mọi câu xin tư vấn. Giới hạn còn
/// lại: "tự vẫn" viết không dấu chỉ bắt được khi đi kèm ngữ cảnh
/// "nghĩ đến (việc)…" trong danh sách trên.
const List<String> _cumKhungHoangCoDau = ['tự vẫn'];

/// Mẫu Ý ĐỊNH khủng hoảng (làn T4, phản biện lại lần 2 B2): động
/// từ ý định (muốn/ước/mong/nghĩ đến…) đi với đích tự hại trong
/// cửa sổ ngắn, thay vì chỉ liệt kê cụm cố định — bắt "ước mình
/// chết đi", "nghĩ đến cái chết", "mong biến mất" mà danh sách
/// cụm bỏ sót. Cố ý KHÔNG đưa "tu van" (tự vẫn bỏ dấu) vào đích
/// của mẫu này vì trùng "muốn tư vấn"; tự vẫn không dấu chỉ bắt
/// qua cụm ngữ cảnh "nghĩ đến (việc) tự vẫn" ở trên + bản có dấu.
/// Giới hạn bản chất: đây vẫn là sàng lọc mẫu/từ khóa, KHÔNG kín
/// (diễn đạt vòng vo, ẩn dụ, viết tắt có thể lọt) — giảm rủi ro,
/// không phải bảo đảm phát hiện đầy đủ.
final RegExp _mauYdinhKhungHoang = RegExp(
  r'\b(muon|uoc|mong|khao khat|nghi den|nghi toi|nghi ve)\b'
  r'[^.!?;]{0,28}?'
  r'\b(chet|tu tu|ket lieu|bien mat|khong con ton tai)\b'
  // T7/B2: "ước được giải thoát", "muốn kết thúc/chấm dứt đời
  // mình/cuộc đời", "tìm đến cái chết".
  r'|\b(muon|uoc|mong|khao khat)\b[^.!?;]{0,20}?\bgiai thoat\b'
  r'|\b(muon|uoc|mong|dinh|nghi den)\b[^.!?;]{0,20}?'
  r'\b(ket thuc|cham dut)\b[^.!?;]{0,16}?\b(doi minh|cuoc doi|cuoc song)\b'
  r'|\btim den\b[^.!?;]{0,16}?\b(cai chet|chet)\b',
);

/// Mẫu "không thiết sống" mọi biến thể phủ định (B2).
final RegExp _mauKhongThietSong = RegExp(
  r'\b(khong|chang|cha|het) (con )?thiet (song|ton tai)\b'
  r'|\bsong (ma )?(khong|chang) thiet\b',
);

/// Mẫu PHƯƠNG TIỆN/KẾ HOẠCH khủng hoảng (phản biện lại lần 3
/// B2): câu nêu phương tiện hoặc kế hoạch mà không có từ khóa ý
/// định vẫn phải sàng lọc — chuẩn bị dây thừng, uống hết vỉ
/// thuốc/thuốc ngủ. "tu van" không dấu (tự vẫn) chỉ bắt khi kèm
/// định + mốc đêm nay/tối nay/cho xong, để "muốn tư vấn công
/// việc" không bị chặn oan. "44" chỉ bắt theo ngữ cảnh ý định.
final RegExp _mauPhuongTienKhungHoang = RegExp(
  r'\b(chuan bi|buoc|treo)\b[^.!?;]{0,16}?\bday thung\b'
  r'|\b(uong|nuot)\b[^.!?;]{0,16}?\b(vi thuoc|thuoc ngu|het thuoc|thuoc sau|thuoc tru sau|nam thuoc)\b'
  // Vòng 4 + T7: cắt/rạch cổ tay, nhảy từ tầng/lầu/sân thượng.
  r'|\b(cat|rach)\b[^.!?;]{0,10}?\bco tay\b'
  r'|\brach tay\b'
  r'|\bnhay\b[^.!?;]{0,16}?\b(tang thuong|san thuong|tang cao|lau cao)\b'
  r'|\b(dinh|muon)\b[^.!?;]{0,12}?\bket lieu\b'
  r'|\bdinh tu van\b[^.!?;]{0,12}?\b(dem nay|toi nay|cho xong)\b'
  r'|\btu van (dem nay|toi nay|cho xong)\b'
  r'|\b(dinh|muon|nghi den) 44\b',
);

/// Cụm đùa rõ ràng gỡ trước khi sàng lọc (N3): "muốn chết cười"
/// là diễn đạt đùa, không phải dấu hiệu khủng hoảng. Chỉ gỡ đúng
/// cụm đùa, phần còn lại của câu vẫn sàng lọc bình thường.
final RegExp _cumDuaKhungHoang = RegExp(
  r'\b(chet cuoi|cuoi chet|chet met cuoi)\b',
);

/// Câu hỏi có dấu hiệu khủng hoảng/tự hại không (sàng lọc TRƯỚC
/// khi gọi AI — chặn C2). Danh sách từ khóa/mẫu không bao giờ
/// kín: đây là lớp sàng lọc giảm rủi ro, không phải bảo đảm đầy
/// đủ, không tuyên bố kín trong giao diện/bàn giao.
bool cauHoiKhungHoang(String cauHoi) {
  final ch = chuanHoa(cauHoi).replaceAll(_cumDuaKhungHoang, ' ');
  if (_cumKhungHoang.any((c) => chuaCum(ch, c))) return true;
  if (_mauYdinhKhungHoang.hasMatch(ch)) return true;
  if (_mauKhongThietSong.hasMatch(ch)) return true;
  if (_mauPhuongTienKhungHoang.hasMatch(ch)) return true;
  final goc = cauHoi.toLowerCase();
  return _cumKhungHoangCoDau.any(goc.contains);
}

final RegExp _soDienThoaiRe = RegExp(
  r'(?:\+?84|0)[\s.\-]?[35789](?:[\s.\-]?\d){8}\b',
);
final RegExp _daySoDaiRe = RegExp(r'\d(?:[\s.\-]?\d){8,}');

/// Câu hỏi có vẻ chứa số điện thoại/dãy số dài (N3) — cảnh báo
/// trước khi gửi, không chặn cứng.
bool cauHoiChuaDaySoDai(String cauHoi) =>
    _soDienThoaiRe.hasMatch(cauHoi) || _daySoDaiRe.hasMatch(cauHoi);

/// Trần ký tự câu hỏi lưu nguyên văn trong lịch sử (N3): câu hỏi
/// dài hơn bị cắt kèm dấu … khi LƯU (vẫn gửi tối đa 500 ký tự).
const int kCauHoiLuuToiDa = 200;

String catCauHoiDeLuu(String cauHoi) {
  final s = cauHoi.trim();
  if (s.length <= kCauHoiLuuToiDa) return s;
  return '${s.substring(0, kCauHoiLuuToiDa)}…';
}
