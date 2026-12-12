import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/logic/kymon_goi_y.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

import 'kymon_ban_mau.dart';

CungKyMon cungDiem({
  BatMon? mon,
  BatThan? than,
  CuuTinh? tinh,
  ThienCan? canThien,
  ThienCan? canDia,
}) => CungKyMon(
  soCung: 1,
  than: than,
  monThienBan: mon,
  canThienBan: canThien,
  tinhThienBan: tinh,
  canDiaBan: canDia,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('điểm cung luôn trong [−5, 5], kể cả tổ hợp cực đoan', () {
    // Tối đa lý thuyết: +2 +2 +1 +1 = +6 → kẹp về 5.
    expect(
      KyMonGoiY.diemCung(
        cungDiem(
          mon: BatMon.khai,
          than: BatThan.trucPhu,
          tinh: CuuTinh.thienTam,
          canThien: ThienCan.mau, // Thổ sinh Kim
          canDia: ThienCan.canh,
        ),
      ),
      5,
    );
    // Tối thiểu lý thuyết: −2 −2 −1 −1 = −6 → kẹp về −5.
    expect(
      KyMonGoiY.diemCung(
        cungDiem(
          mon: BatMon.tu,
          than: BatThan.bachHo,
          tinh: CuuTinh.thienNhue,
          canThien: ThienCan.mau, // Thổ khắc Thủy
          canDia: ThienCan.nham,
        ),
      ),
      -5,
    );
    // Trung cung không có thành phần → 0.
    expect(KyMonGoiY.diemCung(const CungKyMon(soCung: 5)), 0);
    // Cung trống (mọi thành phần null) → 0.
    expect(KyMonGoiY.diemCung(const CungKyMon(soCung: 1)), 0);
    // Từng thành phần đúng thang §4.5.
    expect(KyMonGoiY.diemCung(cungDiem(mon: BatMon.canh)), 1);
    expect(KyMonGoiY.diemCung(cungDiem(mon: BatMon.doMon)), 0);
    expect(KyMonGoiY.diemCung(cungDiem(than: BatThan.dangXa)), 0);
    expect(KyMonGoiY.diemCung(cungDiem(than: BatThan.huyenVu)), -2);
    expect(KyMonGoiY.diemCung(cungDiem(tinh: CuuTinh.thienAnh)), 0);
    expect(
      KyMonGoiY.diemCung(
        cungDiem(canThien: ThienCan.binh, canDia: ThienCan.ky),
      ),
      1,
      reason: 'Bính Hỏa sinh Kỷ Thổ',
    );
    expect(
      KyMonGoiY.diemCung(
        cungDiem(canThien: ThienCan.binh, canDia: ThienCan.canh),
      ),
      -1,
      reason: 'Bính Hỏa khắc Canh Kim',
    );
    expect(
      KyMonGoiY.diemCung(
        cungDiem(canThien: ThienCan.mau, canDia: ThienCan.ky),
      ),
      0,
      reason: 'cùng hành Thổ thì không sinh không khắc',
    );
  });

  test('điểm mọi cung của bàn mẫu trong [−5, 5]', () {
    for (final c in banMau().cung) {
      final d = KyMonGoiY.diemCung(c);
      expect(d, inInclusiveRange(-5, 5), reason: 'cung ${c.soCung}');
    }
  });

  test('gợi ý hướng: đủ 8 cung, xếp điểm giảm, có lý do', () {
    final goiY = KyMonGoiY.goiYPhuongHuong(banMau());
    expect(goiY.length, 8);
    expect(goiY.map((g) => g.soCung).toSet().length, 8);
    expect(goiY.any((g) => g.soCung == 5), isFalse, reason: 'trừ trung cung');
    for (var i = 0; i < goiY.length - 1; i++) {
      expect(
        goiY[i].diem,
        greaterThanOrEqualTo(goiY[i + 1].diem),
        reason: 'xếp giảm',
      );
    }
    for (final g in goiY) {
      expect(g.huong, isNotEmpty);
      expect(g.lyDo, isNotEmpty, reason: 'cung ${g.soCung}');
    }
    // 3 hướng đầu là 3 hướng tốt nhất — cung 3 (Sinh + Lục Hợp +
    // Thiên Nhậm, trừ Đinh khắc Canh) phải đứng đầu.
    expect(goiY.first.soCung, 3);
    expect(goiY.first.huong, 'Đông');
  });

  test('gợi ý khung giờ: 12 khung nối nhau đủ 24 giờ', () {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18));
    final khung = KyMonGoiY.goiYKhungGio(
      input,
      lapBan: (_) => banMau(),
    );
    expect(khung.length, 12);
    final theoGio = [...khung]..sort((a, b) => a.tu.compareTo(b.tu));
    // Khung đầu mở ngày mới lúc 23:00 hôm trước.
    expect(theoGio.first.tu, DateTime(2026, 12, 4, 23));
    expect(theoGio.last.den, DateTime(2026, 12, 5, 23));
    for (var i = 0; i < 12; i++) {
      expect(
        theoGio[i].den.difference(theoGio[i].tu),
        const Duration(hours: 2),
      );
      if (i > 0) {
        expect(theoGio[i].tu, theoGio[i - 1].den, reason: 'nối nhau');
      }
      expect(theoGio[i].lyDo, isNotEmpty);
    }
    expect(
      theoGio.last.den.difference(theoGio.first.tu),
      const Duration(hours: 24),
    );
  });

  test('gợi ý khung giờ xếp theo điểm, khung tốt nhất lên đầu', () {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18));
    // Hàm lập giả: giữa khung (tu + 1h) trước 12h trưa thì bàn tốt
    // (bàn mẫu), sau đó thì bàn xấu — kiểm tra việc chấm theo bàn
    // từng khung, không phải chấm theo giờ nhập.
    KyMonBan lapGia(DateTime t) {
      final ban = banMau();
      if (t.hour < 12) return ban;
      // Bàn xấu: mọi cung ngoài đều Tử + Bạch Hổ + Thiên Nhuế
      // + can thiên khắc can địa → điểm kẹp −5.
      final cungXau = [
        for (var so = 1; so <= 9; so++)
          if (so == 5)
            const CungKyMon(soCung: 5, canDiaBan: ThienCan.mau)
          else
            CungKyMon(
              soCung: so,
              than: BatThan.bachHo,
              monThienBan: BatMon.tu,
              tinhThienBan: CuuTinh.thienNhue,
              canThienBan: ThienCan.mau,
              canDiaBan: ThienCan.nham,
            ),
      ];
      return KyMonBan(
        input: ban.input,
        truNam: ban.truNam,
        truThang: ban.truThang,
        truNgay: ban.truNgay,
        truGio: ban.truGio,
        khongVong: ban.khongVong,
        tiet: ban.tiet,
        gioGiaoTiet: ban.gioGiaoTiet,
        amDan: ban.amDan,
        nguyen: ban.nguyen,
        cuc: ban.cuc,
        truc: ban.truc,
        cungTrucPhu: ban.cungTrucPhu,
        cungGio: ban.cungGio,
        cungTrucSu: ban.cungTrucSu,
        trucPhuTinh: ban.trucPhuTinh,
        trucSuMon: ban.trucSuMon,
        trucSuGui: ban.trucSuGui,
        canGiua: ban.canGiua,
        cung: cungXau,
      );
    }

    final khung = KyMonGoiY.goiYKhungGio(input, lapBan: lapGia);
    expect(khung.length, 12);
    // 6 khung tốt (giữa khung 0h–10h) lên đầu, 6 khung xấu xuống cuối.
    // Bàn mẫu tốt nhất ở cung 3: +2 +2 +1 −1 (Đinh Hỏa khắc Canh Kim) = 4.
    expect(khung.first.diem, 4);
    expect(khung.last.diem, -5);
    expect(khung.take(6).every((k) => k.diem == 4), isTrue);
    expect(khung.skip(6).every((k) => k.diem == -5), isTrue);
    for (var i = 0; i < khung.length - 1; i++) {
      expect(
        khung[i].diem,
        greaterThanOrEqualTo(khung[i + 1].diem),
        reason: 'xếp giảm',
      );
    }
  });

  test('khung chứa điểm đổi bàn: lyDo có ghi chú giao tiết khí (mục 21)',
      () {
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18));
    // Bàn đổi lúc 10:30 — nằm trong khung 09:00–11:00.
    KyMonBan lapGia(DateTime t) {
      final ban = banMau();
      if (t.isBefore(DateTime(2026, 12, 5, 10, 30))) return ban;
      return KyMonBan(
        input: ban.input,
        truNam: ban.truNam,
        truThang: ban.truThang,
        truNgay: ban.truNgay,
        truGio: ban.truGio,
        khongVong: ban.khongVong,
        tiet: ban.tiet,
        gioGiaoTiet: ban.gioGiaoTiet,
        amDan: ban.amDan,
        nguyen: ban.nguyen,
        cuc: ban.cuc + 1,
        truc: ban.truc,
        cungTrucPhu: ban.cungTrucPhu,
        cungGio: ban.cungGio,
        cungTrucSu: ban.cungTrucSu,
        trucPhuTinh: ban.trucPhuTinh,
        trucSuMon: ban.trucSuMon,
        trucSuGui: ban.trucSuGui,
        canGiua: ban.canGiua,
        cung: ban.cung,
      );
    }

    final khung = KyMonGoiY.goiYKhungGio(input, lapBan: lapGia);
    final khungDoi = khung.where(
      (k) => k.lyDo.any((l) => l.contains('giao tiết khí')),
    );
    expect(khungDoi.length, 1);
    expect(khungDoi.first.tu, DateTime(2026, 12, 5, 9));
  });

  test('câu giải thích bắt buộc đúng câu đã chốt', () {
    expect(
      KyMonGoiY.cauGiaiThich,
      'Gợi ý hướng và khung giờ chỉ mang tính tham khảo, '
      'không thay quyết định của bạn.',
    );
  });

  test('docNhanh: chứa tên cửa + tên thần, ≤ 320 ký tự', () async {
    final dg = KyMonDienGiai.fromJson(
      await rootBundle.loadString('assets/data/kymon/dien_giai.json'),
    );
    final ban = banMau();
    for (final c in ban.cung) {
      if (c.soCung == 5) continue;
      final text = KyMonGoiY.docNhanh(c, dg);
      expect(text, isNotEmpty, reason: 'cung ${c.soCung}');
      expect(text.length, lessThanOrEqualTo(320), reason: 'cung ${c.soCung}');
      if (c.monThienBan != null) {
        expect(text, contains(_tenMon(c.monThienBan!)));
      }
      if (c.than != null) {
        expect(text, contains(_tenThan(c.than!)));
      }
    }
    // Cung 2 (B1): 'Cảnh' và 'Trực Phù'.
    final cung2 = KyMonGoiY.docNhanh(ban.cungTheoSo(2)!, dg);
    expect(cung2, contains('Cảnh'));
    expect(cung2, contains('Trực Phù'));
    // Trung cung: không thần/cửa/sao.
    expect(KyMonGoiY.docNhanh(ban.cungTheoSo(5)!, dg), contains('Trung cung'));
  });
}

String _tenMon(BatMon m) => switch (m) {
  BatMon.huu => 'Hưu',
  BatMon.sinh => 'Sinh',
  BatMon.thuong => 'Thương',
  BatMon.doMon => 'Đỗ',
  BatMon.canh => 'Cảnh',
  BatMon.tu => 'Tử',
  BatMon.kinh => 'Kinh',
  BatMon.khai => 'Khai',
};

String _tenThan(BatThan t) => switch (t) {
  BatThan.trucPhu => 'Trực Phù',
  BatThan.dangXa => 'Đằng Xà',
  BatThan.thaiAm => 'Thái Âm',
  BatThan.lucHop => 'Lục Hợp',
  BatThan.bachHo => 'Bạch Hổ',
  BatThan.huyenVu => 'Huyền Vũ',
  BatThan.cuuDia => 'Cửu Địa',
  BatThan.cuuThien => 'Cửu Thiên',
};
