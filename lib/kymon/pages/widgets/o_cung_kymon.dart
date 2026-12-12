import 'package:material_ui/material_ui.dart';

import '../../model/kymon_model.dart';
import '../../model/kymon_ten.dart';
import 'dich_ma_horse_icon.dart';

/// Nhãn + ký hiệu hiển thị cho dấu hiệu trên cung (giá trị chuỗi trong
/// [CungKyMon.dauHieu] do model làn A định nghĩa: 'trucPhu' | 'trucSu' |
/// 'khongVong' | 'dichMa').
abstract final class KyMonDauHieuHienThi {
  static const trucPhu = 'trucPhu';
  static const trucSu = 'trucSu';
  static const khongVong = 'khongVong';
  static const dichMa = 'dichMa';

  static const Map<String, String> nhan = {
    trucPhu: 'Trực phù',
    trucSu: 'Trực sử',
    khongVong: 'Không vong',
    dichMa: 'Dịch mã',
  };

  static String kyHieu(String dau) => switch (dau) {
    trucPhu => '★',
    trucSu => '◆',
    khongVong => '○',
    // Dịch Mã KHÔNG còn ký hiệu chữ — vẽ hình ngựa
    // ([DichMaHorseIcon]) ở hàng huy hiệu; giữ '➤' ở đây chỉ làm
    // dự phòng cho nơi nào chưa chuyển sang icon.
    dichMa => '➤',
    _ => '•',
  };

  /// Màu huy hiệu CỐ ĐỊNH sáng trên nền ô luôn tối — không lấy theo
  /// theme: theme sáng cho tím đậm/xám, tương phản thấp trên nền
  /// xanh đen/nâu đen của ô (S7). [colors] giữ cho tương thích API.
  static Color mau(String dau, ColorScheme colors) => switch (dau) {
    trucPhu => KyMonMauOCung.huyHieuTrucPhu,
    trucSu => KyMonMauOCung.huyHieuTrucSu,
    khongVong => KyMonMauOCung.huyHieuKhongVong,
    // Dịch Mã: vàng cố định (hình ngựa), không theo tertiary của theme.
    dichMa => KyMonMauOCung.mauNguaDichMa,
    _ => KyMonMauOCung.huyHieuKhongVong,
  };
}

/// Token màu bản tối cho ô cung Kỳ Môn — nguồn duy nhất: phân tích mẫu
/// B7 `docs/nghien-cuu/mau-ban-ky-mon/phan-tich-ban-ky-mon.md` §3.4
/// (chuyển cấu trúc + hệ màu của mẫu tuvivietnam.vn sang bản tối).
///
/// Màu can theo đúng ngũ hành của can ([nguHanhCuaCan]) — KHÔNG copy
/// mù từng pixel ảnh mẫu (điểm Tân trong ảnh chưa khớp bảng, xem §2.3
/// của bản phân tích). Màu viền dùng màu hành của cung với alpha 0.35.
///
/// Token tập trung ở đây vì làn này chỉ được sửa file này; khi làn
/// khác mở `lib/core/theme/app_theme.dart` thì nên dời các hằng này
/// sang AppTheme để dùng chung toàn app.
abstract final class KyMonMauOCung {
  // Bát thần: vàng hổ phách, đậm.
  static const than = Color(0xFFF5B942);

  // Hình ngựa Dịch Mã: vàng tươi, nổi trên nền ô tối.
  static const mauNguaDichMa = Color(0xFFFBBF24);

  // Huy hiệu ★◆○: sáng cố định trên nền ô tối mọi theme (S7),
  // tương phản ≥ 4.5:1 với mọi nenTheoHanh (có test đo).
  static const huyHieuTrucPhu = Color(0xFFFDE68A);
  static const huyHieuTrucSu = Color(0xFFF9A8D4);
  static const huyHieuKhongVong = Color(0xFFE5E7EB);

  // Bát môn + cửu tinh thiên: hồng, đậm.
  static const monTinh = Color(0xFFF472B6);

  // Sao địa bàn + cung/số/cửa địa: xanh nhạt.
  static const dia = Color(0xFF93C5FD);

  // Dòng "Cầm ...": xanh dương, đậm.
  static const cam = Color(0xFF60A5FA);

  // Can giữa ở trung cung ("Quý"): xanh sáng, đậm.
  static const canGiua = Color(0xFF7CB3FF);

  /// Màu chữ của thiên can / can địa theo ngũ hành của can
  /// (null → xám Kim mặc định; chữ rỗng nên màu không hiện).
  static const Map<String, Color> mauCanTheoHanh = {
    'Mộc': Color(0xFF4ADE80),
    'Hỏa': Color(0xFFF87171),
    'Thổ': Color(0xFFFBBF24),
    'Thủy': Color(0xFF60A5FA),
    'Kim': Color(0xFFE5E7EB),
  };

  static Color mauCan(ThienCan? can) {
    if (can == null) return mauCanTheoHanh['Kim']!;
    return mauCanTheoHanh[nguHanhCuaCan(can)] ?? mauCanTheoHanh['Kim']!;
  }

  /// Nền ô: tint ngũ hành của cung trên nền tối.
  static const Map<String, Color> nenTheoHanh = {
    'Mộc': Color(0xFF16281C),
    'Hỏa': Color(0xFF2B1A20),
    'Thổ': Color(0xFF2B2513),
    'Kim': Color(0xFF23242B),
    'Thủy': Color(0xFF152238),
  };

  static Color nenCung(int soCung) =>
      nenTheoHanh[hanhCuaCung(soCung)] ?? const Color(0xFF23242B);

  /// Viền ô: màu ngũ hành của cung, alpha ~0.35.
  static Color vienCung(int soCung) =>
      (mauCanTheoHanh[hanhCuaCung(soCung)] ?? const Color(0xFFE5E7EB))
          .withValues(alpha: 0.35);
}

/// Ngũ hành của cung theo số Lạc Thư (lấy theo cung, không theo sao).
///
/// Cùng bảng với `_hanhTheoCung` trong `cung_chi_tiet_page.dart`
/// (bản sao ở đây vì làn này chỉ được sửa file này; khi có dịp nên
/// gom về một map dùng chung trong model).
String hanhCuaCung(int soCung) => switch (soCung) {
  1 => 'Thủy',
  2 => 'Thổ',
  3 => 'Mộc',
  4 => 'Mộc',
  5 => 'Thổ',
  6 => 'Kim',
  7 => 'Kim',
  8 => 'Thổ',
  9 => 'Hỏa',
  _ => 'Thổ',
};

/// 1 ô cung trong bàn 3×3 — bố cục mẫu B7 đã duyệt (phân tích mẫu
/// §3.2–§3.4; thiết kế §4.2 giữ nguyên thứ tự 6 lớp theo B7).
///
/// Từ trên xuống (8 cung ngoài):
/// 1. hàng huy hiệu riêng (★◆○ + hình ngựa vàng Dịch Mã, không đè chữ) ·
/// 2. bát thần (13sp đậm, vàng hổ phách) ·
/// 3. khối giữa 2 cột LỆCH ~68/32 — cột trái (bát môn + cửu tinh
/// thiên, căn trái, 11sp đậm, hồng), cột phải (thiên can + can địa,
/// căn phải, 11sp đậm, màu theo ngũ hành của can) ·
/// 4. dòng `Cầm <can>` (chỉ cung nhận gửi, 11sp đậm, xanh dương,
/// ngay dưới khối 2 cột) ·
/// 5. sao địa bàn + cung/số/cửa địa bàn (10.5sp, xanh nhạt).
///
/// Trung cung: chỉ can địa bàn ("Quý", 24sp đậm, xanh sáng) + số 5
/// nhỏ bên dưới — bỏ chữ "Trung cung".
///
/// Nền ô là tint ngũ hành của cung, viền màu ngũ hành alpha ~0.35,
/// KHÔNG bo tròn, KHÔNG khe hở (lưới viền chung do `ban_page` lo).
///
/// Quy tắc chữ (sửa P0 đối chiếu 12/12/2026 — "Nhâm" gãy giữa từ,
/// "Thương Môn"/"Thiên Nhậm" ngắt dòng trên máy thật cỡ chữ lớn):
/// MỘT cỡ chữ danh nghĩa từng tầng cho mọi ô, KHÔNG ellipsis, và
/// chữ TỰ CO vừa ô bằng HAI lớp chồng nhau cho chắc:
/// 1. cố định `textScaler` = 1.0 cho toàn ô — cỡ chữ hệ thống của
///    máy (vd đặt "Lớn" 1,3×) không còn phóng chữ trong bàn;
/// 2. mỗi dòng chữ bọc `FittedBox(fit: scaleDown)` + `softWrap:
///    false` — màn hẹp 320dp / zoom 80% thì chữ co nhỏ lại thay vì
///    gãy từ hay ngắt dòng (cách `_chuSao` lá số Tử Vi đã dùng).
/// Chỉ cố định textScaler thì màn 320dp vẫn vỡ (ô ~96dp, hàng
/// môn+can cần 99,5dp ở 11sp); chỉ FittedBox thì chữ vẫn bị cỡ
/// chữ hệ thống phóng rồi co không đều giữa các tầng. Hai lớp
/// cùng lúc mới bảo đảm tên luôn đủ 1 dòng ở mọi máy. Màu lấy qua
/// token [KyMonMauOCung], cấm hardcode hex trong code build.
///
/// LỆCH KHỎI PHÂN TÍCH §3.3 (12sp, cột 75/25) — có đo bằng font
/// thật của app (Inter Bold, đã nạp trong test hẹp):
/// - Tên dài nhất cột trái KHÔNG phải "Thiên Nhậm" (70.7dp ở 12sp)
///   mà là "Thương Môn" (74.0dp); can phải rộng nhất KHÔNG phải
///   "~12dp" như §3.2 ước mà là "Nhâm" (34.5dp ở 12sp).
/// - Ở 12sp, một hàng cần tối thiểu 74.0 + 34.5 = 108.5dp — lớn
///   hơn cả ô 105dp (màn 360dp, lưới còn khe 6dp), nên KHÔNG có
///   tỉ lệ cột nào vừa được ở 12sp, kể cả padding 0.
/// - Cỡ lớn nhất vừa ô: 11sp + `letterSpacing: 0` (bỏ 0.25 của
///   bodyMedium — ô dữ liệu dày đặc dùng ls 0) + cột 68/32:
///   "Thương Môn" 67.8dp, "Nhâm" 31.7dp (tổng 99.5dp). Độ dư ở
///   360dp chỉ 0,6–3,6dp nên máy thật cỡ chữ lớn là vỡ — từ
///   12/12/2026 chữ tự co (xem quy tắc chữ ở trên) và padding
///   ngang tăng 2dp → 4dp cho chữ khỏi sát viền (đính chính
///   "Đỗ Môn"/"Ất" sát mép trong bản đối chiếu).
class OCungKyMon extends StatelessWidget {
  const OCungKyMon({
    super.key,
    required this.cung,
    this.onTap,
    this.tiLeChu = 1,
  });

  final CungKyMon cung;
  final VoidCallback? onTap;

  /// Tỉ lệ phóng chữ theo mức zoom bàn (0,8–2,0): zoom to thì ô
  /// to VÀ chữ to theo, không chỉ thêm khoảng trống (soát 2010).
  /// FittedBox vẫn co chữ khi ô hẹp hơn chữ đã phóng.
  final double tiLeChu;

  // Cỡ chữ cố định từng tầng (phân tích mẫu §3.3, đã chỉnh 12sp →
  // 11sp cho môn/tinh/can theo số đo ở doc class — xem trên).
  static const double coThan = 13;
  static const double coMonTinhCan = 11;
  static const double coDia = 10.5;
  static const double coCam = 11;
  static const double coCanGiua = 24;
  static const double coSoTrung = 10.5;
  static const double coHuyHieu = 11;

  // Tỉ lệ 2 cột giữa: trái 68 / phải 32 (xem doc class — 75/25
  // không vừa can "Nhâm").
  static const int flexTrai = 17;
  static const int flexPhai = 8;

  @override
  Widget build(BuildContext context) {
    // Lớp 1 chống vỡ chữ: cố định textScaler = 1.0 cho toàn ô —
    // bàn là lưới dữ liệu dày đặc, cỡ chữ hệ thống của máy không
    // được phóng chữ trong ô (nguyên nhân gốc lỗi gãy "Nhâm"
    // 12/12/2026). Phần còn lại của app vẫn theo cỡ chữ hệ thống.
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.noScaling),
      child: Material(
        color: KyMonMauOCung.nenCung(cung.soCung),
        // Ô vuông, viền chung mỏng — KHÔNG bo tròn (RoundedRectangleBorder
        // với radius 0; Flutter không có lớp RectangleBorder riêng).
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: KyMonMauOCung.vienCung(cung.soCung)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: onTap != null,
          label: _nhanDocCung(),
          onTap: onTap,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: Padding(
                // Padding ngang 4dp (tăng từ 2dp ngày 12/12/2026): chữ
                // khỏi sát viền ô; phần hẹp đi được FittedBox co chữ bù.
                padding: EdgeInsets.symmetric(
                  horizontal: 4 * tiLeChu,
                  vertical: 6 * tiLeChu,
                ),
                child: cung.soCung == 5
                    ? _noiDungTrungCung(context)
                    : _noiDungCungNgoai(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Nhãn đọc màn hình cho cả ô: tên cung + thành phần chính + dấu
  /// hiệu, thay cho việc đọc rời từng mảnh chữ nhỏ trong ô dày.
  String _nhanDocCung() {
    final phan = <String>['Cung ${tenCung(cung.soCung)} ${cung.soCung}'];
    if (cung.soCung == 5) {
      if (cung.canDiaBan != null) {
        phan.add('can địa bàn ${tenViet(cung.canDiaBan!)}');
      }
    } else {
      if (cung.than != null) phan.add('thần ${tenVietThan(cung.than!)}');
      if (cung.monThienBan != null) {
        phan.add('${tenVietMon(cung.monThienBan!)} Môn');
      }
      if (cung.tinhThienBan != null) {
        phan.add('sao ${tenVietTinh(cung.tinhThienBan!)}');
      }
      if (cung.canThienBan != null) {
        phan.add('can thiên ${tenViet(cung.canThienBan!)}');
      }
      if (cung.canDiaBan != null) {
        phan.add('can địa ${tenViet(cung.canDiaBan!)}');
      }
    }
    for (final dau in cung.dauHieu) {
      phan.add(KyMonDauHieuHienThi.nhan[dau] ?? dau);
    }
    if (onTap != null) phan.add('Chạm để xem chi tiết cung');
    return phan.join(', ');
  }

  /// Trung cung: CHỈ can địa bàn (24sp đậm) + số 5 nhỏ bên dưới —
  /// không sao/cửa/thần, không chữ "Trung cung", không dòng `Cầm <can>`.
  Widget _noiDungTrungCung(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _chuCo(
          cung.canDiaBan == null ? '' : tenViet(cung.canDiaBan!),
          style: TextStyle(
            fontSize: coCanGiua * tiLeChu,
            fontWeight: FontWeight.w700,
            color: KyMonMauOCung.canGiua,
          ),
        ),
        SizedBox(height: 2 * tiLeChu),
        _chuCo(
          '5',
          style: TextStyle(
            fontSize: coSoTrung * tiLeChu,
            color: KyMonMauOCung.dia,
          ),
        ),
      ],
    );
  }

  Widget _noiDungCungNgoai(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final than = cung.than;
    final monThien = cung.monThienBan;
    final canThien = cung.canThienBan;
    final tinhThien = cung.tinhThienBan;
    final canDia = cung.canDiaBan;
    final tinhDia = cung.tinhDiaBan;
    final monDia = cung.monDiaBan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hàng huy hiệu — luôn giữ chiều cao để các ô thẳng hàng.
        // Dịch Mã vẽ hình ngựa vàng ([DichMaHorseIcon]), các dấu
        // còn lại vẫn là ký tự ★◆○.
        SizedBox(
          height: 14 * tiLeChu,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              for (final dau in cung.dauHieu)
                Padding(
                  padding: EdgeInsets.only(left: 2 * tiLeChu),
                  child: dau == KyMonDauHieuHienThi.dichMa
                      ? DichMaHorseIcon(kichThuoc: 13 * tiLeChu)
                      : Text(
                          KyMonDauHieuHienThi.kyHieu(dau),
                          style: TextStyle(
                            fontSize: coHuyHieu * tiLeChu,
                            color: KyMonDauHieuHienThi.mau(dau, colors),
                          ),
                          semanticsLabel: KyMonDauHieuHienThi.nhan[dau] ?? dau,
                        ),
                ),
            ],
          ),
        ),
        // Bát thần.
        _chuCo(
          than == null ? '' : tenVietThan(than),
          style: TextStyle(
            fontSize: coThan * tiLeChu,
            fontWeight: FontWeight.w700,
            color: KyMonMauOCung.than,
          ),
        ),
        // Khối giữa 2 cột LỆCH ~68/32: trái môn/tinh (căn trái),
        // phải can thiên/can địa (căn phải). Mỗi tên đứng riêng 1
        // Text, KHÔNG ellipsis — tên dài không bao giờ phải chen
        // với can trên cùng 1 dòng.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: flexTrai,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _tenMonTinh(
                    monThien == null ? '' : '${tenVietMon(monThien)} Môn',
                  ),
                  _tenMonTinh(tinhThien == null ? '' : tenVietTinh(tinhThien)),
                ],
              ),
            ),
            Expanded(
              flex: flexPhai,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [_tenCan(canThien), _tenCan(canDia)],
              ),
            ),
          ],
        ),
        // Dòng `Cầm <can>` — chỉ khi cung này nhận gửi can giữa,
        // ngay dưới khối 2 cột.
        if (cung.canGiuaGui != null)
          _chuCo(
            'Cầm ${tenViet(cung.canGiuaGui!)}',
            style: TextStyle(
              fontSize: coCam * tiLeChu,
              fontWeight: FontWeight.w700,
              color: KyMonMauOCung.cam,
            ),
          ),
        // Sao địa bàn.
        _chuCo(
          tinhDia == null ? '' : tenVietTinh(tinhDia),
          style: TextStyle(
            fontSize: coDia * tiLeChu,
            fontWeight: FontWeight.w400,
            color: KyMonMauOCung.dia,
          ),
        ),
        // Cung / số / cửa địa bàn.
        _chuCo(
          monDia == null
              ? ''
              : '${tenCung(cung.soCung)} · ${cung.soCung} · ${tenVietMon(monDia)}',
          style: TextStyle(
            fontSize: coDia * tiLeChu,
            fontWeight: FontWeight.w400,
            color: KyMonMauOCung.dia,
          ),
        ),
      ],
    );
  }

  /// Một dòng chữ tự co vừa bề ngang được cấp (lớp 2 chống vỡ
  /// chữ, xem doc class): `FittedBox(scaleDown)` thu nhỏ chữ khi
  /// ô hẹp, `softWrap: false` + `maxLines: 1` cấm gãy từ/ngắt
  /// dòng, không ellipsis — tên luôn hiện đủ trên 1 dòng.
  /// [alignment] giữ hướng căn gốc (trái/phải/giữa) khi co.
  Widget _chuCo(
    String text, {
    required TextStyle style,
    Alignment alignment = Alignment.center,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, maxLines: 1, softWrap: false, style: style),
  );

  /// Bát môn thiên / cửu tinh thiên: 11sp đậm, hồng, căn trái,
  /// tự co vừa cột trái. `letterSpacing: 0` (bỏ 0.25 kế thừa từ
  /// bodyMedium) để "Thương Môn" ít phải co nhất (xem doc class).
  Widget _tenMonTinh(String text) => _chuCo(
    text,
    alignment: Alignment.centerLeft,
    style: TextStyle(
      fontSize: coMonTinhCan * tiLeChu,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: KyMonMauOCung.monTinh,
    ),
  );

  /// Thiên can / can địa: 11sp đậm, căn phải, màu theo ngũ hành
  /// của can, tự co vừa cột phải ("Nhâm" không còn gãy "Nhâ/m").
  /// `letterSpacing: 0` như cột trái (xem doc class).
  Widget _tenCan(ThienCan? can) => _chuCo(
    can == null ? '' : tenViet(can),
    alignment: Alignment.centerRight,
    style: TextStyle(
      fontSize: coMonTinhCan * tiLeChu,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: KyMonMauOCung.mauCan(can),
    ),
  );
}
