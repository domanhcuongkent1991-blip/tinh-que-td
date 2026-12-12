/// Bảng Thập Can Khắc Ứng Kỳ Môn — 81 tổ hợp can thiên bàn gia can
/// địa bàn (Giáp ẩn nên chỉ 9 can hiện trên bàn).
///
/// Tên cách theo hệ sách cổ, phân loại cát/bình/hung 16/12/53 đã đối
/// chiếu ma trận Vân Văn Tử (docs/nghien-cuu/thap-can-khac-ung-tra-cuu.md
/// mục 4 + mục 8, quyết chủ nhân 12/12/2026: theo sách cổ ở 3 cặp web
/// đặt tên lệch; Nhâm/Quý hiện “Âm Dương Trọng Địa”, tên cổ chỉ ghi
/// trong chi tiết). Ý chính tự viết lại từ ý gốc, không chép nguyên
/// văn lời đoán cổ. Lời đoán chỉ là nền — còn tùy môn/sao/thần cùng
/// cung, chỉ xem kỹ ở cung có dụng thần.
library;

import '../model/kymon_model.dart';

/// Tính cát / bình / hung của một tổ hợp khắc ứng.
enum TinhKhacUng { cat, binh, hung }

/// Nhãn tiếng Việt của [TinhKhacUng].
String tenTinhKhacUng(TinhKhacUng tinh) => switch (tinh) {
  TinhKhacUng.cat => 'Cát',
  TinhKhacUng.binh => 'Bình',
  TinhKhacUng.hung => 'Hung',
};

/// Một tổ hợp Thập Can Khắc Ứng.
class ThapCanKhacUng {
  const ThapCanKhacUng({
    required this.canThien,
    required this.canDia,
    required this.tenCach,
    required this.tinh,
    required this.yChinh,
    this.tenCo,
    this.ghiChu,
  });

  /// Can thiên bàn (bên khách/động).
  final ThienCan canThien;

  /// Can địa bàn (bên chủ/tĩnh). Thứ tự không hoán đổi được.
  final ThienCan canDia;

  /// Tên cách theo hệ sách cổ.
  final String tenCach;

  final TinhKhacUng tinh;

  /// Ý chính tự viết (1 câu).
  final String yChinh;

  /// Tên cổ nặng chỉ hiện trong chi tiết cung (Nhâm/Quý), không hiện
  /// ở bảng dưới bàn.
  final String? tenCo;

  /// Dị danh/dị bản đáng ghi (vd tên web chuẩn đặt lệch sách).
  final String? ghiChu;
}

/// Tra tổ hợp theo cặp can; null khi can là Giáp (ẩn, không hiện trên
/// bàn) hoặc cặp ngoài bảng 81.
ThapCanKhacUng? thapCanKhacUng(ThienCan canThien, ThienCan canDia) =>
    _bang[(canThien, canDia)];

/// Toàn bộ 81 tổ hợp (để test đếm/phân loại).
List<ThapCanKhacUng> get tatCaThapCanKhacUng => _bang.values.toList();

const Map<(ThienCan, ThienCan), ThapCanKhacUng> _bang = {
  (ThienCan.at, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.at,
    tenCach: 'Nhật Kỳ Phục Ngâm',
    tinh: TinhKhacUng.binh,
    yChinh: 'Yên ổn giữ nếp cũ, chưa thuận cầu danh hay nhờ người trên.',
  ),
  (ThienCan.at, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.binh,
    tenCach: 'Kỳ Nghi Thuận Toại',
    tinh: TinhKhacUng.cat,
    yChinh: 'Gặp sao tốt dễ tiến bước; gặp sao xấu dễ rạn nứt hôn nhân.',
  ),
  (ThienCan.at, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.dinh,
    tenCach: 'Kỳ Nghi Tương Tả',
    tinh: TinhKhacUng.cat,
    yChinh: 'Thuận văn thư, thi cử; nhiều việc có thể triển khai.',
  ),
  (ThienCan.at, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.mau,
    tenCach: 'Lợi Âm Hại Dương',
    tinh: TinhKhacUng.hung,
    yChinh: 'Gặp cửa xấu dễ tổn hại người và làm việc trục trặc.',
  ),
  (ThienCan.at, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.ky,
    tenCach: 'Nhật Kỳ Nhập Vụ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Tài năng bị che mờ; gặp Khai hoặc Sinh Môn mới hóa giải phần nào.',
  ),
  (ThienCan.at, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.canh,
    tenCach: 'Nhật Kỳ Bị Hình',
    tinh: TinhKhacUng.hung,
    yChinh: 'Dễ tranh chấp tài sản, vợ chồng sinh ngờ vực.',
  ),
  (ThienCan.at, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.tan,
    tenCach: 'Thanh Long Đào Tẩu',
    tinh: TinhKhacUng.hung,
    yChinh: 'Hao người tốn của, cấp dưới dễ rời bỏ.',
  ),
  (ThienCan.at, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.nham,
    tenCach: 'Nhật Kỳ Nhập Địa',
    tinh: TinhKhacUng.hung,
    yChinh: 'Trật tự dễ đảo lộn, dễ vướng kiện tụng và tai tiếng.',
  ),
  (ThienCan.at, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.at,
    canDia: ThienCan.quy,
    tenCach: 'Hoa Cái Bồng Tinh',
    tinh: TinhKhacUng.binh,
    yChinh: 'Hợp ẩn mình, tu dưỡng và tránh họa.',
  ),
  (ThienCan.binh, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.at,
    tenCach: 'Nhật Nguyệt Tịnh Hành',
    tinh: TinhKhacUng.cat,
    yChinh: 'Việc công lẫn việc tư đều thuận.',
  ),
  (ThienCan.binh, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.binh,
    tenCach: 'Nguyệt Kỳ Bột Soái',
    tinh: TinhKhacUng.hung,
    yChinh: 'Giấy tờ dồn ép, dễ hao tổn mất mát.',
  ),
  (ThienCan.binh, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.dinh,
    tenCach: 'Nguyệt Kỳ Chu Tước',
    tinh: TinhKhacUng.cat,
    yChinh: 'Văn thư hanh thông; có Sinh Môn càng đẹp.',
  ),
  (ThienCan.binh, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.mau,
    tenCach: 'Phi Điểu Điệt Huyệt',
    tinh: TinhKhacUng.cat,
    yChinh: 'Bỏ ít công mà thu kết quả lớn, làm được việc quan trọng.',
  ),
  (ThienCan.binh, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.ky,
    tenCach: 'Hỏa Bột Nhập Hình',
    tinh: TinhKhacUng.binh,
    yChinh: 'Giấy tờ tùy cửa tốt hay xấu đi kèm mà đổi chiều.',
  ),
  (ThienCan.binh, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.canh,
    tenCach: 'Huỳnh Nhập Thái Bạch',
    tinh: TinhKhacUng.hung,
    yChinh: 'Phòng mất của, trộm cắp; thế khách có lợi hơn chủ.',
  ),
  (ThienCan.binh, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.tan,
    tenCach: 'Mưu Sự Tựu Thành',
    tinh: TinhKhacUng.cat,
    yChinh: 'Mưu việc dễ thành, người bệnh không quá nặng.',
  ),
  (ThienCan.binh, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.nham,
    tenCach: 'Hỏa Nhập Thiên La',
    tinh: TinhKhacUng.hung,
    yChinh: 'Bên khách bất lợi, dễ mang tai tiếng.',
  ),
  (ThienCan.binh, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.binh,
    canDia: ThienCan.quy,
    tenCach: 'Hoa Cái Bột Soái',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đề phòng người giấu mặt gây hại, họa sinh dần.',
  ),
  (ThienCan.dinh, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.at,
    tenCach: 'Ngọc Nữ Kỳ Sinh',
    tinh: TinhKhacUng.cat,
    yChinh: 'Dễ thăng tiến, hôn nhân có tin vui.',
  ),
  (ThienCan.dinh, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.binh,
    tenCach: 'Tinh Tùy Nguyệt Chuyển',
    tinh: TinhKhacUng.cat,
    yChinh: 'Được người trên nâng đỡ; việc vui buồn đan xen.',
  ),
  (ThienCan.dinh, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.dinh,
    tenCach: 'Kỳ Nhập Thái Âm',
    tinh: TinhKhacUng.cat,
    yChinh: 'Có tin giấy tờ đến, việc mừng như ý.',
    ghiChu: 'Dị bản khác gọi Kỳ Thần Tương Địch.',
  ),
  (ThienCan.dinh, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.mau,
    tenCach: 'Thanh Long Chuyển Quang',
    tinh: TinhKhacUng.cat,
    yChinh: 'Người làm quan dễ lên chức, người thường hưng vượng.',
  ),
  (ThienCan.dinh, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.ky,
    tenCach: 'Hỏa Nhập Câu Trận',
    tinh: TinhKhacUng.hung,
    yChinh: 'Dễ vì chuyện nữ giới mà sinh oán.',
  ),
  (ThienCan.dinh, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.canh,
    tenCach: 'Văn Thư Trở Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Giấy tờ trắc trở; người đi xa dễ quay về.',
  ),
  (ThienCan.dinh, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.tan,
    tenCach: 'Chu Tước Nhập Ngục',
    tinh: TinhKhacUng.binh,
    yChinh: 'Người vướng tội có cơ hội thoát, quan chức dễ mất vị thế.',
  ),
  (ThienCan.dinh, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.nham,
    tenCach: 'Ngũ Thần Hỗ Hợp',
    tinh: TinhKhacUng.cat,
    yChinh: 'Được quý nhân coi trọng, tranh tụng công bằng.',
  ),
  (ThienCan.dinh, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.dinh,
    canDia: ThienCan.quy,
    tenCach: 'Chu Tước Đầu Giang',
    tinh: TinhKhacUng.hung,
    yChinh: 'Tin tức, văn thư dễ tắc, dễ sinh thị phi.',
  ),
  (ThienCan.mau, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.at,
    tenCach: 'Thanh Long Hợp Linh',
    tinh: TinhKhacUng.binh,
    yChinh: 'Tốt hay xấu tùy cửa đi kèm quyết định.',
    ghiChu: 'Web phongthuythanglong.vn ghi dị danh “Thanh Long Hòa Hội”; app theo hệ sách cổ.',
  ),
  (ThienCan.mau, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.binh,
    tenCach: 'Thanh Long Phản Thủ',
    tinh: TinhKhacUng.cat,
    yChinh: 'Mưu việc dễ thành, trừ khi gặp mộ, bức hoặc kích hình.',
  ),
  (ThienCan.mau, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.dinh,
    tenCach: 'Thanh Long Diệu Minh',
    tinh: TinhKhacUng.cat,
    yChinh: 'Cầu danh, gặp quý nhân thuận; gặp mộ/bức dễ thị phi.',
  ),
  (ThienCan.mau, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.mau,
    tenCach: 'Phục Ngâm',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc bế tắc, giữ tĩnh mới yên.',
  ),
  (ThienCan.mau, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.ky,
    tenCach: 'Quý Nhân Nhập Ngục',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc công lẫn việc tư đều bất lợi.',
  ),
  (ThienCan.mau, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.canh,
    tenCach: 'Trực Phù Phi Cung',
    tinh: TinhKhacUng.hung,
    yChinh: 'Điều tốt khó thành, điều xấu càng nặng thêm.',
  ),
  (ThienCan.mau, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.tan,
    tenCach: 'Thanh Long Chiết Túc',
    tinh: TinhKhacUng.hung,
    yChinh: 'Cửa tốt còn xoay xở được; cửa xấu mất của, đau chân.',
  ),
  (ThienCan.mau, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.nham,
    tenCach: 'Thanh Long Nhập Thiên Lao',
    tinh: TinhKhacUng.hung,
    yChinh: 'Âm dương đều không thuận.',
  ),
  (ThienCan.mau, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.mau,
    canDia: ThienCan.quy,
    tenCach: 'Thanh Long Hoa Cái',
    tinh: TinhKhacUng.cat,
    yChinh: 'Cửa tốt được hưởng phúc; cửa xấu dễ sai sót.',
  ),
  (ThienCan.ky, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.at,
    tenCach: 'Mộ Thần Bất Minh',
    tinh: TinhKhacUng.binh,
    yChinh: 'Hợp giấu mình, ẩn tích.',
  ),
  (ThienCan.ky, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.binh,
    tenCach: 'Hỏa Bột Địa Hộ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Người dương dễ oán hại lẫn nhau.',
  ),
  (ThienCan.ky, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.dinh,
    tenCach: 'Chu Tước Nhập Mộ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Giấy tờ, kiện cáo trước rối sau mới rõ.',
  ),
  (ThienCan.ky, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.mau,
    tenCach: 'Khuyển Ngộ Thanh Long',
    tinh: TinhKhacUng.binh,
    yChinh: 'Cửa tốt mưu việc như ý; cửa xấu phí công.',
  ),
  (ThienCan.ky, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.ky,
    tenCach: 'Địa Hộ Phùng Quỷ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Xem bệnh xấu, nhiều việc trái ý.',
  ),
  (ThienCan.ky, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.canh,
    tenCach: 'Hình Cách Phản Danh',
    tinh: TinhKhacUng.hung,
    yChinh: 'Kiện cáo mà chủ động trước thì bất lợi.',
  ),
  (ThienCan.ky, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.tan,
    tenCach: 'Du Hồn Nhập Mộ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đề phòng ám quấy, gia tiên bất an.',
  ),
  (ThienCan.ky, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.nham,
    tenCach: 'Địa Võng Cao Trương',
    tinh: TinhKhacUng.hung,
    yChinh: 'Trẻ dễ láu cá, việc tình cảm rắc rối.',
  ),
  (ThienCan.ky, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.ky,
    canDia: ThienCan.quy,
    tenCach: 'Địa Hình Huyền Vũ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Dễ vướng bệnh tật, kiện cáo, tù ngục.',
  ),
  (ThienCan.canh, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.at,
    tenCach: 'Thái Bạch Bồng Tinh',
    tinh: TinhKhacUng.hung,
    yChinh: 'Lui thì yên, tiến thì gặp họa.',
  ),
  (ThienCan.canh, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.binh,
    tenCach: 'Thái Bạch Nhập Huỳnh',
    tinh: TinhKhacUng.hung,
    yChinh: 'Phòng trộm cướp; khách lợi, chủ hao.',
  ),
  (ThienCan.canh, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.dinh,
    tenCach: 'Đình Đình Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Vì thân quen sinh việc quan; cửa tốt có cứu.',
  ),
  (ThienCan.canh, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.mau,
    tenCach: 'Thái Bạch Thiên Ất Phục Cung',
    tinh: TinhKhacUng.hung,
    yChinh: 'Khó mưu tính việc gì cho thành.',
  ),
  (ThienCan.canh, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.ky,
    tenCach: 'Hình Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc quan nặng hình, kiện tụng hao tài.',
  ),
  (ThienCan.canh, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.canh,
    tenCach: 'Thái Bạch Đồng Cung',
    tinh: TinhKhacUng.hung,
    yChinh: 'Dễ xung đột, quan nha ngăn trở.',
  ),
  (ThienCan.canh, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.tan,
    tenCach: 'Bạch Hổ Can Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đi xa xe cộ trục trặc, chủ khách hại nhau.',
    ghiChu: 'Web phongthuythanglong.vn ghi dị danh “Thái Bạch Trùng Phong”; app theo hệ sách cổ.',
  ),
  (ThienCan.canh, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.nham,
    tenCach: 'Tiểu Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đi xa dễ lạc đường, tin tức sai lạc.',
  ),
  (ThienCan.canh, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.canh,
    canDia: ThienCan.quy,
    tenCach: 'Đại Cách',
    tinh: TinhKhacUng.hung,
    yChinh: 'Nhiều việc xấu; sinh sản nguy hiểm cho mẹ con.',
  ),
  (ThienCan.tan, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.at,
    tenCach: 'Bạch Hổ Xương Cuồng',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đi xa tai nạn, nhà suy, hôn nhân dễ tan.',
  ),
  (ThienCan.tan, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.binh,
    tenCach: 'Can Hợp Bột Soái',
    tinh: TinhKhacUng.hung,
    yChinh: 'Vì tiền tài mà kiện nhau; ứng nghiệm mưa nắng.',
  ),
  (ThienCan.tan, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.dinh,
    tenCach: 'Ngục Thần Đắc Kỳ',
    tinh: TinhKhacUng.cat,
    yChinh: 'Buôn bán có lợi, người tù được tha.',
  ),
  (ThienCan.tan, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.mau,
    tenCach: 'Khôn Long Bị Thương',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc quan tan vỡ, vọng động dễ mắc họa.',
  ),
  (ThienCan.tan, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.ky,
    tenCach: 'Nhập Ngục Tự Hình',
    tinh: TinhKhacUng.hung,
    yChinh: 'Người dưới bội chủ, kiện tụng không tỏ rõ.',
  ),
  (ThienCan.tan, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.canh,
    tenCach: 'Bạch Hổ Xuất Lực',
    tinh: TinhKhacUng.hung,
    yChinh: 'Tranh chấp sắc bén; nhịn và lui mới yên.',
  ),
  (ThienCan.tan, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.tan,
    tenCach: 'Phục Ngâm Thiên Đình',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc công nên bỏ, việc tư nên làm; dễ tự chuốc thêm tội.',
  ),
  (ThienCan.tan, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.nham,
    tenCach: 'Hung Xà Nhập Ngục',
    tinh: TinhKhacUng.hung,
    yChinh: 'Kiện tụng dây dưa, động trước mất lý.',
  ),
  (ThienCan.tan, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.tan,
    canDia: ThienCan.quy,
    tenCach: 'Thiên Lao Hoa Cái',
    tinh: TinhKhacUng.hung,
    yChinh: 'Trời trăng mờ tối, dễ sa vào lưới.',
  ),
  (ThienCan.nham, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.at,
    tenCach: 'Tiểu Xà Đắc Thế',
    tinh: TinhKhacUng.hung,
    yChinh: 'Gái hiền, trai than thở; xem thai thì tốt.',
  ),
  (ThienCan.nham, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.binh,
    tenCach: 'Thủy Xà Nhập Hỏa',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc quan và tai nạn liên miên.',
  ),
  (ThienCan.nham, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.dinh,
    tenCach: 'Can Hợp Xà Hình',
    tinh: TinhKhacUng.binh,
    yChinh: 'Văn thư dây dưa; nam thuận, nữ nghịch.',
  ),
  (ThienCan.nham, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.mau,
    tenCach: 'Tiểu Xà Hóa Long',
    tinh: TinhKhacUng.binh,
    yChinh: 'Trai phát đạt, gái sinh con sáng dạ.',
  ),
  (ThienCan.nham, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.ky,
    tenCach: 'Hung Xà Nhập Ngục',
    tinh: TinhKhacUng.hung,
    yChinh: 'Họa lớn tới gần, kiện cáo đuối lý.',
    ghiChu: 'Web phongthuythanglong.vn ghi dị danh “Phản Ngâm Xà Hình”; app theo hệ sách cổ.',
  ),
  (ThienCan.nham, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.canh,
    tenCach: 'Thái Bạch Cầm Xà',
    tinh: TinhKhacUng.binh,
    yChinh: 'Hình ngục công bình, phân rõ tà chính.',
  ),
  (ThienCan.nham, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.tan,
    tenCach: 'Đằng Xà Tương Chiến',
    tinh: TinhKhacUng.hung,
    yChinh: 'Dù gặp cửa tốt vẫn bất an, dễ bị lừa.',
  ),
  (ThienCan.nham, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.nham,
    tenCach: 'Xà Nhập Địa La',
    tinh: TinhKhacUng.hung,
    yChinh: 'Việc trong rối ren; cửa, sao tốt đỡ được phần nào.',
  ),
  (ThienCan.nham, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.nham,
    canDia: ThienCan.quy,
    tenCach: 'Âm Dương Trọng Địa',
    tinh: TinhKhacUng.hung,
    yChinh: 'Nhà dễ mang tiếng xấu; cửa tốt chuyển họa thành phúc.',
    tenCo: 'Ấu Nữ Gian Dâm',
  ),
  (ThienCan.quy, ThienCan.at): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.at,
    tenCach: 'Hoa Cái Bồng Tinh',
    tinh: TinhKhacUng.binh,
    yChinh: 'Người quý ở ngôi lộc, người thường bình yên.',
  ),
  (ThienCan.quy, ThienCan.binh): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.binh,
    tenCach: 'Hoa Cái Bột Soái',
    tinh: TinhKhacUng.binh,
    yChinh: 'Kẻ quý người tiện gặp nhau.',
    ghiChu:
        'Web phongthuythanglong.vn ghi “Hoa Cái Bội Sư”; app theo hệ sách cổ.',
  ),
  (ThienCan.quy, ThienCan.dinh): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.dinh,
    tenCach: 'Đằng Xà Yêu Kiều',
    tinh: TinhKhacUng.hung,
    yChinh: 'Văn thư quan tư, đề phòng hỏa hoạn.',
  ),
  (ThienCan.quy, ThienCan.mau): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.mau,
    tenCach: 'Thiên Ất Hội Hợp',
    tinh: TinhKhacUng.cat,
    yChinh: 'Cửa tốt cầu tài được, có người giúp.',
  ),
  (ThienCan.quy, ThienCan.ky): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.ky,
    tenCach: 'Hoa Cái Địa Hộ',
    tinh: TinhKhacUng.hung,
    yChinh: 'Tin tức trắc trở; hợp trốn tai lánh họa.',
  ),
  (ThienCan.quy, ThienCan.canh): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.canh,
    tenCach: 'Thái Bạch Nhập Võng',
    tinh: TinhKhacUng.hung,
    yChinh: 'Lấy sức tranh kiện thì hòa.',
  ),
  (ThienCan.quy, ThienCan.tan): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.tan,
    tenCach: 'Võng Cái Thiên Lao',
    tinh: TinhKhacUng.hung,
    yChinh: 'Kiện tội khó tránh, xem bệnh xấu.',
  ),
  (ThienCan.quy, ThienCan.nham): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.nham,
    tenCach: 'Phục Kiến Đằng Xà',
    tinh: TinhKhacUng.hung,
    yChinh: 'Giá thú trùng hôn, tuổi thọ khó giữ.',
  ),
  (ThienCan.quy, ThienCan.quy): ThapCanKhacUng(
    canThien: ThienCan.quy,
    canDia: ThienCan.quy,
    tenCach: 'Thiên Võng Tứ Trương',
    tinh: TinhKhacUng.hung,
    yChinh: 'Đi xa mất bạn, bệnh và kiện đều xấu.',
  ),
};

/// Một dòng bảng khắc ứng dưới bàn.
class DongKhacUng {
  const DongKhacUng({
    required this.soCung,
    required this.nhanViTri,
    required this.toHop,
  });

  /// Cung gắn với dòng này (cung Cầm đóng / cung ký Khôn cho 2 dòng
  /// liên quan can giữa).
  final int soCung;

  /// Nhãn vị trí: “Cung Tốn 4”, “Cầm Quý tại Chấn 3”,
  /// “Trung cung ký Khôn 2”.
  final String nhanViTri;

  final ThapCanKhacUng toHop;
}

/// Bảng khắc ứng của một bàn như web chuẩn: 8 cung ngoài (thứ tự hiển
/// thị bàn) + 2 cặp liên quan can giữa — can giữa gia can địa tại cung
/// Thiên Cầm đóng, và can thiên tại cung ký Khôn 2 gia can giữa
/// (kiểm chứng bàn B7 + bàn 07:15 ngày 12/12/2026, đều đủ 10 dòng).
/// Dòng Cầm chèn ngay sau cung Cầm đóng; dòng ký trung cung ở cuối.
/// Cung thiếu can (bản ghi cũ) thì bỏ dòng tương ứng, không bịa.
List<DongKhacUng> bangKhacUngCuaBan(
  KyMonBan ban, {
  required String Function(int soCung) tenCungTheoSo,
  required String Function(ThienCan can) tenCanViet,
}) {
  final dong = <DongKhacUng>[];
  for (final so in const [4, 9, 2, 3, 7, 8, 1, 6]) {
    final cung = ban.cungTheoSo(so);
    if (cung == null) continue;
    final thien = cung.canThienBan;
    final dia = cung.canDiaBan;
    if (thien != null && dia != null) {
      final toHop = thapCanKhacUng(thien, dia);
      if (toHop != null) {
        dong.add(
          DongKhacUng(
            soCung: so,
            nhanViTri: 'Cung ${tenCungTheoSo(so)} $so',
            toHop: toHop,
          ),
        );
      }
    }
    // Cặp Cầm: can giữa gửi tới cung này gia can địa của cung.
    final canGui = cung.canGiuaGui;
    if (canGui != null && dia != null) {
      final toHop = thapCanKhacUng(canGui, dia);
      if (toHop != null) {
        dong.add(
          DongKhacUng(
            soCung: so,
            nhanViTri: 'Cầm ${tenCanViet(canGui)} tại ${tenCungTheoSo(so)} $so',
            toHop: toHop,
          ),
        );
      }
    }
  }
  // Cặp ký trung cung: can thiên tại Khôn 2 gia can giữa.
  final khon = ban.cungTheoSo(2);
  final thienKhon = khon?.canThienBan;
  if (thienKhon != null) {
    final toHop = thapCanKhacUng(thienKhon, ban.canGiua);
    if (toHop != null) {
      dong.add(
        DongKhacUng(soCung: 5, nhanViTri: 'Trung cung ký Khôn 2', toHop: toHop),
      );
    }
  }
  return dong;
}
