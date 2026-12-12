/// Gợi ý hướng + khung giờ — thang điểm tự đề xuất, không phải phép cổ truyền.
///
/// Điểm chỉ là biến nội bộ để xếp hạng, KHÔNG hiện điểm số ra UI.
/// Không chấm điểm số tuyệt đối, không % may mắn, không dự báo chắc chắn.
/// UI bắt buộc hiện kèm câu [cauGiaiThich] dưới danh sách gợi ý.
///
/// Thang điểm (§4.5 thiết kế thống nhất):
/// - Cửa thiên bàn: Hưu/Sinh/Khai +2, Cảnh +1, Đỗ 0, Thương/Kinh/Tử −2.
/// - Thần: Trực Phù/Thái Âm/Lục Hợp/Cửu Thiên +2, Đằng Xà/Cửu Địa 0,
///   Bạch Hổ/Huyền Vũ −2.
/// - Tinh thiên bàn: Thiên Tâm/Thiên Nhậm/Thiên Phụ/Thiên Bồng +1,
///   Thiên Nhuế/Thiên Trụ −1, còn lại 0.
/// - Can: can thiên bàn sinh can địa bàn +1, khắc −1 (ngũ hành của can).
/// Điểm cung được kẹp trong [−5, 5].
library;

import '../data/kymon_dien_giai_repository.dart';
import '../model/kymon_model.dart';
import '../model/kymon_ten.dart';

/// Đọc nhanh một cung: cửa thiên bàn + thần + tinh + quan hệ can.
/// Ghép từ `tomTat` của cửa thiên bàn; tối đa 320 ký tự.
abstract final class KyMonGoiY {
  /// Câu giải thích bắt buộc — UI phải hiện kèm mọi danh sách gợi ý.
  static const String cauGiaiThich =
      'Gợi ý hướng và khung giờ chỉ mang tính tham khảo, '
      'không thay quyết định của bạn.';

  /// Điểm một cung, kẹp trong [−5, 5]. Trung cung (5) không có
  /// thần/cửa/tinh nên điểm 0.
  static int diemCung(CungKyMon c) {
    var diem = 0;
    if (c.monThienBan != null) {
      diem += switch (c.monThienBan!) {
        BatMon.huu || BatMon.sinh || BatMon.khai => 2,
        BatMon.canh => 1,
        BatMon.doMon => 0,
        BatMon.thuong || BatMon.kinh || BatMon.tu => -2,
      };
    }
    if (c.than != null) {
      diem += switch (c.than!) {
        BatThan.trucPhu ||
        BatThan.thaiAm ||
        BatThan.lucHop ||
        BatThan.cuuThien => 2,
        BatThan.dangXa || BatThan.cuuDia => 0,
        BatThan.bachHo || BatThan.huyenVu => -2,
      };
    }
    if (c.tinhThienBan != null) {
      diem += switch (c.tinhThienBan!) {
        CuuTinh.thienTam ||
        CuuTinh.thienNham ||
        CuuTinh.thienPhu ||
        CuuTinh.thienBong => 1,
        CuuTinh.thienNhue || CuuTinh.thienTru => -1,
        _ => 0,
      };
    }
    final thien = c.canThienBan;
    final dia = c.canDiaBan;
    if (thien != null && dia != null) {
      if (canSinhCan(thien, dia)) {
        diem += 1;
      } else if (canKhacCan(thien, dia)) {
        diem -= 1;
      }
    }
    return diem.clamp(-5, 5);
  }

  /// Lý do chấm điểm của một cung (để UI giải thích từng hướng).
  static List<String> lyDoCung(CungKyMon c) {
    final lyDo = <String>[];
    if (c.monThienBan != null) {
      final d = switch (c.monThienBan!) {
        BatMon.huu || BatMon.sinh || BatMon.khai => 2,
        BatMon.canh => 1,
        BatMon.doMon => 0,
        BatMon.thuong || BatMon.kinh || BatMon.tu => -2,
      };
      lyDo.add(
        'Cửa ${tenVietMon(c.monThienBan!)} (${d >= 0 ? '+' : ''}$d)',
      );
    }
    if (c.than != null) {
      final d = switch (c.than!) {
        BatThan.trucPhu ||
        BatThan.thaiAm ||
        BatThan.lucHop ||
        BatThan.cuuThien => 2,
        BatThan.dangXa || BatThan.cuuDia => 0,
        BatThan.bachHo || BatThan.huyenVu => -2,
      };
      lyDo.add(
        'Thần ${tenVietThan(c.than!)} (${d >= 0 ? '+' : ''}$d)',
      );
    }
    if (c.tinhThienBan != null) {
      final d = switch (c.tinhThienBan!) {
        CuuTinh.thienTam ||
        CuuTinh.thienNham ||
        CuuTinh.thienPhu ||
        CuuTinh.thienBong => 1,
        CuuTinh.thienNhue || CuuTinh.thienTru => -1,
        _ => 0,
      };
      if (d != 0) {
        lyDo.add(
          'Sao ${tenVietTinh(c.tinhThienBan!)} (${d >= 0 ? '+' : ''}$d)',
        );
      }
    }
    final thien = c.canThienBan;
    final dia = c.canDiaBan;
    if (thien != null && dia != null) {
      if (canSinhCan(thien, dia)) {
        lyDo.add(
          'Can thiên ${tenViet(thien)} sinh can địa ${tenViet(dia)} (+1)',
        );
      } else if (canKhacCan(thien, dia)) {
        lyDo.add(
          'Can thiên ${tenViet(thien)} khắc can địa ${tenViet(dia)} (−1)',
        );
      }
    }
    return lyDo;
  }

  /// Xếp hạng 8 cung ngoài (trung cung không có hướng), điểm giảm dần;
  /// hòa điểm thì cung số nhỏ trước. UI lấy 3 đầu làm "3 hướng tốt nhất".
  static List<({int soCung, String huong, int diem, List<String> lyDo})>
  goiYPhuongHuong(KyMonBan ban) {
    final out = <({int soCung, String huong, int diem, List<String> lyDo})>[];
    for (final c in ban.cung) {
      if (c.soCung == 5) continue;
      out.add((
        soCung: c.soCung,
        huong: tenHuong(c.soCung),
        diem: diemCung(c),
        lyDo: lyDoCung(c),
      ));
    }
    out.sort((a, b) {
      final s = b.diem.compareTo(a.diem);
      return s != 0 ? s : a.soCung.compareTo(b.soCung);
    });
    return out;
  }

  /// 12 khung giờ chi của ngày lập bàn, nối nhau đủ 24 giờ.
  ///
  /// Tý mở ngày mới lúc 23:00 hôm trước (khớp quyết đổi ngày 23:00),
  /// nên khung đầu là 23:00 hôm trước → 01:00 ngày lập, khung cuối
  /// là 21:00 → 23:00 ngày lập. Điểm mỗi khung = điểm cao nhất trong
  /// 8 cung của bàn lập tại giữa khung. Trả về đủ 12 khung, điểm giảm
  /// dần; hòa điểm thì khung sớm trước. UI lấy 3 đầu làm "3 khung
  /// giờ tốt nhất".
  ///
  /// Khung chứa giờ giao tiết khí thì bàn đổi ngay trong khung: gợi ý
  /// chấm theo bàn giữa khung và ghi chú rõ điều đó trong `lyDo`
  /// (mục nhỏ 21).
  ///
  /// [lapBan] là hàm lập bàn của làn B (`KyMonEngine.lap`) — truyền
  /// vào từ nơi gọi, không tính bàn ở đây.
  static List<
    ({
      DateTime tu,
      DateTime den,
      int diem,
      String huongTotNhat,
      List<String> lyDo,
    })
  >
  goiYKhungGio(
    KyMonInput input, {
    required KyMonBan Function(DateTime thoiDiem) lapBan,
  }) {
    final d = input.thoiDiem;
    final batDau = DateTime(d.year, d.month, d.day, 23)
        .subtract(const Duration(days: 1));
    final out = <({
      DateTime tu,
      DateTime den,
      int diem,
      String huongTotNhat,
      List<String> lyDo,
    })>[];
    for (var i = 0; i < 12; i++) {
      final tu = batDau.add(Duration(hours: 2 * i));
      final den = tu.add(const Duration(hours: 2));
      final ban = lapBan(tu.add(const Duration(hours: 1)));
      // Bàn đầu/cuối khung khác bàn giữa khung → khung chứa điểm đổi
      // bàn (giao tiết khí); gợi ý chỉ đúng phần khung quanh giữa giờ.
      final banDoiTrongKhung =
          _chuKyBan(lapBan(tu)) != _chuKyBan(ban) ||
          _chuKyBan(lapBan(den.subtract(const Duration(minutes: 1)))) !=
              _chuKyBan(ban);
      var diemTotNhat = -5;
      var huongTotNhat = '';
      for (final c in ban.cung) {
        if (c.soCung == 5) continue;
        final diem = diemCung(c);
        if (diem > diemTotNhat) {
          diemTotNhat = diem;
          huongTotNhat = tenHuong(c.soCung);
        }
      }
      final gio = _gio(tu);
      out.add((
        tu: tu,
        den: den,
        diem: diemTotNhat,
        huongTotNhat: huongTotNhat,
        lyDo: [
          'Giờ $gio (${_hhmm(tu)}–${_hhmm(den)}): '
              'hướng tốt nhất $huongTotNhat.',
          if (banDoiTrongKhung)
            'Lưu ý: bàn đổi ngay trong khung giờ này (giao tiết khí) — '
                'gợi ý tính theo bàn giữa khung, giờ cụ thể có thể khác.',
        ],
      ));
    }
    out.sort((a, b) {
      final s = b.diem.compareTo(a.diem);
      return s != 0 ? s : a.tu.compareTo(b.tu);
    });
    return out;
  }

  /// Đọc nhanh một cung (1–2 câu, ≤ 320 ký tự): cửa thiên bàn tốt/xấu
  /// + thần + tinh + quan hệ can thiên/địa, ghép từ `tomTat` của cửa.
  static String docNhanh(CungKyMon c, KyMonDienGiai dg) {
    if (c.soCung == 5) {
      final can = c.canDiaBan == null ? '' : ' Can địa bàn ${tenViet(c.canDiaBan!)}.';
      return 'Trung cung: không có thần, cửa hay sao riêng.$can';
    }
    final buf = StringBuffer()
      ..write('Cung ${tenCung(c.soCung)} (${tenHuong(c.soCung)}): ');
    if (c.monThienBan != null) {
      final d = switch (c.monThienBan!) {
        BatMon.huu || BatMon.sinh || BatMon.khai => 'tốt',
        BatMon.canh => 'trung bình',
        BatMon.doMon => 'trung bình',
        BatMon.thuong || BatMon.kinh || BatMon.tu => 'xấu',
      };
      buf.write('cửa ${tenVietMon(c.monThienBan!)} ($d)');
    }
    if (c.than != null) {
      final d = switch (c.than!) {
        BatThan.trucPhu ||
        BatThan.thaiAm ||
        BatThan.lucHop ||
        BatThan.cuuThien => 'cát',
        BatThan.dangXa || BatThan.cuuDia => 'trung bình',
        BatThan.bachHo || BatThan.huyenVu => 'hung',
      };
      buf.write(', thần ${tenVietThan(c.than!)} ($d)');
    }
    if (c.tinhThienBan != null) {
      buf.write(', sao ${tenVietTinh(c.tinhThienBan!)}');
    }
    final thien = c.canThienBan;
    final dia = c.canDiaBan;
    if (thien != null && dia != null) {
      // Đủ 4 chiều sinh/khắc, không rơi ca ngược vào "cùng hành"
      // (mục nhỏ 7 báo cáo bug 12/12/2026).
      final quanHe = canSinhCan(thien, dia)
          ? 'can thiên ${tenViet(thien)} sinh can địa ${tenViet(dia)}'
          : canKhacCan(thien, dia)
          ? 'can thiên ${tenViet(thien)} khắc can địa ${tenViet(dia)}'
          : canSinhCan(dia, thien)
          ? 'can địa ${tenViet(dia)} sinh can thiên ${tenViet(thien)}'
          : canKhacCan(dia, thien)
          ? 'can địa ${tenViet(dia)} khắc can thiên ${tenViet(thien)}'
          : 'can thiên ${tenViet(thien)} cùng hành can địa ${tenViet(dia)}';
      buf.write('; $quanHe');
    }
    buf.write('.');
    final tomTatMon = c.monThienBan == null
        ? null
        : dg.dienGiaiMon(c.monThienBan!)?.tomTat;
    var ketQua = buf.toString();
    if (tomTatMon != null && tomTatMon.isNotEmpty) {
      final them = ' $tomTatMon';
      if ((ketQua + them).length <= 320) ketQua += them;
    }
    return ketQua;
  }

  /// Chữ ký bàn để so hai bàn có giống nhau không (cục + 9 cung).
  static String _chuKyBan(KyMonBan ban) => [
    '${ban.amDan}/${ban.cuc}/${ban.truc}',
    for (final c in ban.cung)
      '${c.soCung}:${c.than}/${c.monThienBan}/${c.tinhThienBan}/'
          '${c.canThienBan}/${c.canDiaBan}',
  ].join('|');

  static String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  /// Tên giờ chi theo giờ bắt đầu khung (23 = Tý, 1 = Sửu…).
  static String _gio(DateTime tu) =>
      tenChi[((tu.hour + 1) % 24) ~/ 2];
}
