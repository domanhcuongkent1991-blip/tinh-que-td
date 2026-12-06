/// Tên tiếng Việt cho lá số Tử Vi — map `key` của `ziwei_core` (pinyin
/// không dấu) sang tên tiếng Việt.
///
/// Nguồn tên (không tự chế):
/// - 105 sao có trong fixture nhatnguyet: `tu_vi_du_lieu.py`
///   (`TEN_CHINH_TINH`, `TEN_PHU_TINH`, `TEN_SAO_PHU_MOI_BA_THU`, 3 bảng vòng)
///   và `tu_vi_sao_phu_them.py` (`SAO_PHU_THEM`).
/// - Vòng Tướng Quân 12 (`*_jiangqian12`): không có trong nhatnguyet; tên Hán
///   chuẩn và thứ tự đã đối chiếu với vị trí thật trên 12 ca (chuỗi Tý→Hợi).
/// - Các sao lẻ còn lại: đối chiếu chữ Hán (Wikipedia 紫微斗數) với bảng
///   `SAO_PHU_THEM` của nhatnguyet.
///
/// Thứ tự trong mỗi vòng đã xác minh bằng vị trí thật: key thứ k của vòng
/// luôn cách key thứ k+1 đúng 1 chi theo chiều Tý→Hợi.
library;

/// Mười thiên can, chỉ số 0 = Giáp … 9 = Quý.
const List<String> tenCan = [
  'Giáp',
  'Ất',
  'Bính',
  'Đinh',
  'Mậu',
  'Kỷ',
  'Canh',
  'Tân',
  'Nhâm',
  'Quý',
];

/// Mười hai chi, chỉ số 0 = Tý … 11 = Hợi.
const List<String> tenChi = [
  'Tý',
  'Sửu',
  'Dần',
  'Mão',
  'Thìn',
  'Tỵ',
  'Ngọ',
  'Mùi',
  'Thân',
  'Dậu',
  'Tuất',
  'Hợi',
];

/// Tên 12 cung chức năng, đếm NGHỊCH từ cung Mệnh (nhatnguyet
/// `TEN_CUNG_THEO_OFFSET`).
const List<String> tenCung = [
  'Mệnh',
  'Huynh Đệ',
  'Phu Thê',
  'Tử Tức',
  'Tài Bạch',
  'Tật Ách',
  'Thiên Di',
  'Nô Bộc',
  'Quan Lộc',
  'Điền Trạch',
  'Phúc Đức',
  'Phụ Mẫu',
];

/// Độ sáng 5 mức của lối Việt (nhatnguyet `DIGNITY_LABEL`).
enum DoSong { mieu, vuong, dac, binh, ham }

/// Chữ viết tắt của độ sáng: M (Miếu), V (Vượng), Đ (Đắc), B (Bình), H (Hãm).
String chuDoSong(DoSong d) => switch (d) {
      DoSong.mieu => 'M',
      DoSong.vuong => 'V',
      DoSong.dac => 'Đ',
      DoSong.binh => 'B',
      DoSong.ham => 'H',
    };

/// Tên đầy đủ của độ sáng.
String tenDoSong(DoSong d) => switch (d) {
      DoSong.mieu => 'Miếu',
      DoSong.vuong => 'Vượng',
      DoSong.dac => 'Đắc',
      DoSong.binh => 'Bình',
      DoSong.ham => 'Hãm',
    };

/// Tên 5 cục theo số cục 2…6.
String tenCuc(int cuc) => switch (cuc) {
      2 => 'Thủy Nhị Cục',
      3 => 'Mộc Tam Cục',
      4 => 'Kim Tứ Cục',
      5 => 'Thổ Ngũ Cục',
      6 => 'Hỏa Lục Cục',
      _ => 'Không rõ',
    };

/// Viết tắt thiên can: Giáp → G, Ất → Ấ, Bính → B, Đinh → Đ, Mậu → M,
/// Kỷ → K, Canh → C, Tân → T, Nhâm → N, Quý → Q.
String vietTatCan(String can) {
  const map = {
    'Giáp': 'G',
    'Ất': 'Ấ',
    'Bính': 'B',
    'Đinh': 'Đ',
    'Mậu': 'M',
    'Kỷ': 'K',
    'Canh': 'C',
    'Tân': 'T',
    'Nhâm': 'N',
    'Quý': 'Q',
  };
  return map[can] ?? '';
}

/// Tứ hóa, theo thứ tự Lộc, Quyền, Khoa, Kỵ.
const List<String> tenTuHoa = ['Hóa Lộc', 'Hóa Quyền', 'Hóa Khoa', 'Hóa Kỵ'];

/// Tên tiếng Việt của 119 sao trong catalog của `ziwei_core`, theo `key`.
///
/// Lưu ý: vài tên trùng giữa 2 sao khác nhau (Hoa Cái = 華蓋 ở phụ tinh và ở
/// vòng Tướng Quân; Kiếp Sát = 劫煞 ở phụ tinh và ở vòng Tướng Quân) — đây là
/// đúng theo truyền thống, không phải lỗi map.
const Map<String, String> tenSao = {
  // ── 14 chính tinh ──────────────────────────────────────────────────────
  'ziwei': 'Tử Vi',
  'tianji': 'Thiên Cơ',
  'taiyang': 'Thái Dương',
  'wuqu': 'Vũ Khúc',
  'tiantong': 'Thiên Đồng',
  'lianzhen': 'Liêm Trinh',
  'tianfu': 'Thiên Phủ',
  'taiyin': 'Thái Âm',
  'tanlang': 'Tham Lang',
  'jumen': 'Cự Môn',
  'tianxiang': 'Thiên Tướng',
  'tianliang': 'Thiên Lương',
  'qisha': 'Thất Sát',
  'pojun': 'Phá Quân',
  // ── 8 phụ tinh thuận ───────────────────────────────────────────────────
  'zuofu': 'Tả Phù',
  'youbi': 'Hữu Bật',
  'wenchang': 'Văn Xương',
  'wenqu': 'Văn Khúc',
  'tiankui': 'Thiên Khôi',
  'tianyue': 'Thiên Việt',
  'lucun': 'Lộc Tồn',
  'tianma': 'Thiên Mã',
  // ── 6 phụ tinh hung ────────────────────────────────────────────────────
  'qingyang': 'Kình Dương',
  'tuoluo': 'Đà La',
  'huoxing': 'Hỏa Tinh',
  'lingxing': 'Linh Tinh',
  'dikong': 'Địa Không',
  'dijie': 'Địa Kiếp',
  // ── tạp diệu ──────────────────────────────────────────────────────────
  'hongluan': 'Hồng Loan',
  'tianxi': 'Thiên Hỷ',
  'tianyao': 'Thiên Diêu',
  'tianxing': 'Thiên Hình',
  'xianchi': 'Đào Hoa',
  'santai': 'Tam Thai',
  'bazuo': 'Bát Tọa',
  'enguang': 'Ân Quang',
  'tiangui': 'Thiên Quý',
  'taifu': 'Thai Phụ',
  'fenggao': 'Phong Cáo',
  'tiancai': 'Thiên Tài',
  'tianshou': 'Thiên Thọ',
  'longchi': 'Long Trì',
  'fengge': 'Phượng Các',
  'guchen': 'Cô Thần',
  'guasu': 'Quả Tú',
  'tiankong': 'Thiên Không',
  'tianshang': 'Thiên Thương',
  'tianshi': 'Thiên Sứ',
  'tianku': 'Thiên Khốc',
  'tianxu': 'Thiên Hư',
  'tianguan': 'Thiên Quan',
  'tianfu_minor': 'Thiên Phúc',
  'yinsha': 'Âm Sát',
  'tianwu': 'Thiên Vu',
  'tianyue_minor': 'Thiên Nguyệt',
  'posui': 'Phá Toái',
  'feilian': 'Phi Liêm',
  'tianchu': 'Thiên Trù',
  'jieshen': 'Giải Thần',
  'nianjie': 'Niên Giải',
  'tiande': 'Thiên Đức',
  'yuede': 'Nguyệt Đức',
  'dahao': 'Đại Hao',
  // ── Tuần / Triệt (4 sao đánh dấu cung Tuần và cung Triệt) ─────────────
  'xunkong': 'Tuần Không',
  'fuxun': 'Tuần Phù',
  'jiekong': 'Triệt Không',
  'fujie': 'Triệt Phù',
  // ── Vòng Tràng Sinh 12 (thứ tự Tý→Hợi) ───────────────────────────────
  'changsheng': 'Tràng Sinh',
  'muyu': 'Mộc Dục',
  'guandai': 'Quan Đới',
  'linguan': 'Lâm Quan',
  'diwang': 'Đế Vượng',
  'shuai': 'Suy',
  'bing': 'Bệnh',
  'si': 'Tử',
  'mu': 'Mộ',
  'jue': 'Tuyệt',
  'tai': 'Thai',
  'yang': 'Dưỡng',
  // ── Vòng Bác Sỹ 12 ────────────────────────────────────────────────────
  'boshi_boshi12': 'Bác Sỹ',
  'lishi_boshi12': 'Lực Sĩ',
  'qinglong_boshi12': 'Thanh Long',
  'xiaohao_boshi12': 'Tiểu Hao',
  'jiangjun_boshi12': 'Tướng Quân',
  'zoushu_boshi12': 'Tấu Thư',
  'feilian_boshi12': 'Phi Liêm',
  'xishen_boshi12': 'Hỷ Thần',
  'bingfu_boshi12': 'Bệnh Phù',
  'dahao_boshi12': 'Đại Hao',
  'fubing_boshi12': 'Phục Binh',
  'guanfu_boshi12': 'Quan Phủ',
  // ── Vòng Thái Tuế 12 ──────────────────────────────────────────────────
  'suijian_suijian12': 'Thái Tuế',
  'huiqi_suijian12': 'Thiếu Dương',
  'sangmen_suijian12': 'Tang Môn',
  'guansuo_suijian12': 'Thiếu Âm',
  'guanfu_suijian12': 'Quan Phù',
  'xiaohao_suijian12': 'Tử Phù',
  'suipo_suijian12': 'Tuế Phá',
  'longde_suijian12': 'Long Đức',
  'baihu_suijian12': 'Bạch Hổ',
  'tiande_suijian12': 'Phúc Đức',
  'diaoke_suijian12': 'Điếu Khách',
  'bingfu_suijian12': 'Trực Phù',
  // ── Vòng Tướng Quân 12 (Hán: 將星 攀鞍 碎衣 息神 華蓋 劫煞 災煞
  //            天煞 指背 咸池 月煞 亡神) ─────────────────────────────────
  'jiangxing_jiangqian12': 'Tướng Quân',
  'panan_jiangqian12': 'Phá An',
  'suiyi_jiangqian12': 'Suy Y',
  'xishen_jiangqian12': 'Tức Thần',
  'huagai_jiangqian12': 'Hoa Cái',
  'jiesha_jiangqian12': 'Kiếp Sát',
  'zaisha_jiangqian12': 'Tài Sát',
  'tiansha_jiangqian12': 'Thiên Sát',
  'zhibei_jiangqian12': 'Trực Bệnh',
  'xianchi_jiangqian12': 'Hàm Trì',
  'yuesha_jiangqian12': 'Nguyệt Sát',
  'wangshen_jiangqian12': 'Vong Thần',
  // ── 8 sao lưu hành (không an trên lá số) ─────────────────────────────
  'flow_lucun': 'Lộc Tồn',
  'flow_tiankui': 'Thiên Khôi',
  'flow_tianyue': 'Thiên Việt',
  'flow_wenchang': 'Văn Xương',
  'flow_wenqu': 'Văn Khúc',
  'flow_qingyang': 'Kình Dương',
  'flow_tuoluo': 'Đà La',
  'flow_tianma': 'Thiên Mã',
};

/// Tên tiếng Việt của 12 sao mà `ziwei_core` **không có** — app tự an theo
/// công thức nhatnguyet 0.4.0 (MIT).
///
/// Nguồn: `tu_vi_sao_phu_them.py` (`vi_tri_sao_phu_them`) và `tu_vi_lap_so.py`
/// (`vi_tri_thien_quy`, `vi_tri_dau_quan`). Công thức đã kiểm 144/144 ô khớp
/// fixture 12 ca.
///
/// Key ở đây KHÔNG phải key catalog của `ziwei_core` — đừng nhầm với
/// [tenSao]. Riêng `huagai`/`jiesha` là sao đứng riêng, khác vòng Tướng Quân
/// `huagai_jiangqian12`/`jiesha_jiangqian12` (vòng này app không an).
const Map<String, String> tenSaoTuAn = {
  'luuha': 'Lưu Hà',
  'quocan': 'Quốc Ấn',
  'duongphu': 'Đường Phù',
  'tiengiai': 'Thiên Giải',
  'diagiai': 'Địa Giải',
  'tieny': 'Thiên Y',
  'tienla': 'Thiên La',
  'luunienvantinh': 'Lưu Niên Văn Tinh',
  'dauquan': 'Đẩu Quân',
  'huagai': 'Hoa Cái',
  'jiesha': 'Kiếp Sát',
  'diavong': 'Địa Võng',
};
