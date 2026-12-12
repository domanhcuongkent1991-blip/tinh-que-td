import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/logic/kymon_truc_su.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/model/kymon_ten.dart';

/// Vector bổ sung làn B (12/12/2026) — 6 bàn.
///
/// Nguồn từng bàn ghi trong `test/fixtures/kymon/ban_bo_sung.json`
/// (trường `nguon`): V6–V10 tính tay độc lập theo spec §12 + đối
/// chiếu oracle qimen-dunjia-engine v1.1.0 (MIT, pháp chaibu) khớp
/// 100%; L1 là ví dụ công bố trên luangiaituvi.net (08/12/2026).
///
/// Lưu ý đối chiếu (ghi trong fixture):
/// - Trang tuvivietnam.vn dùng form JS nên fetch text không trích
///   được bàn — KHÔNG lấy trực tiếp từ trang chuẩn đợt này.
/// - Oracle Node dùng giờ Bắc Kinh (UTC+8) cho tiết khí và đổi trụ
///   tháng từ 00:00 ngày giao tiết (không phải đúng thời điểm giao):
///   V9/V10 đối chiếu bằng cách dịch +1h, trụ tháng V9 theo đúng
///   thời điểm giao tiết thật (spec §10.1).
/// - Dịch Mã theo CHI NGÀY (thiết kế §2); oracle Node và bài L1
///   tính theo chi giờ nên không dùng để đối chiếu dấu dịch mã.
///
/// Các bàn này LẤP 4 ca biên từng mang nhãn cảnh báo (dương Z=5,
/// âm F=5 thứ hai, Giáp ban ngày, ranh giới tiết khí). Chủ nhân
/// đã chốt gỡ nhãn 12/12/2026 dựa trên bằng chứng này — nhãn đã
/// gỡ khỏi UI/code, test này giữ vai trò ghim hành vi 4 ca.

String _tenTru(Tru t) => '${tenCan[t.can.index]} ${tenChi[t.chi]}';

List<Map<String, dynamic>> _docFixtureBoSung() {
  final raw = File('test/fixtures/kymon/ban_bo_sung.json').readAsStringSync();
  final doc = jsonDecode(raw) as Map<String, dynamic>;
  return (doc['bang'] as List).cast<Map<String, dynamic>>();
}

Map<String, dynamic> _tim(String id) =>
    _docFixtureBoSung().firstWhere((b) => b['id'] == id);

KyMonBan _lap(String id) {
  final fx = _tim(id);
  return KyMonEngine.lap(
    KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
  );
}

/// So sánh 100% như test vàng làn A (bát tự, không vong, đầu bàn,
/// 9 cung × 8 lớp + dấu hiệu, 2 nhãn).
void _soSanhBan(KyMonBan ban, Map<String, dynamic> fx) {
  final id = fx['id'] as String;
  final batTuFx = (fx['batTu'] as List).cast<String?>();
  final truThat = [ban.truNam, ban.truThang, ban.truNgay, ban.truGio];
  for (var i = 0; i < 4; i++) {
    if (batTuFx[i] != null) {
      expect(_tenTru(truThat[i]), batTuFx[i], reason: '$id trụ $i');
    }
  }
  final kvFx = (fx['khongVong'] as List)
      .map(
        (cap) => (cap as List).map((c) => tenChi.indexOf(c as String)).toList(),
      )
      .toList();
  expect(ban.khongVong, kvFx, reason: '$id khongVong');
  expect(ban.tiet.name, fx['tiet'], reason: '$id tiet');
  expect(ban.nguyen.name, fx['nguyen'], reason: '$id nguyen');
  expect(ban.amDan, fx['amDan'], reason: '$id amDan');
  expect(ban.cuc, fx['cuc'], reason: '$id cuc');
  expect(ban.canGiua.name, fx['canGiua'], reason: '$id canGiua');
  expect(ban.cungTrucPhu, fx['cungTrucPhu'], reason: '$id cungTrucPhu');
  expect(ban.cungGio, fx['cungGio'], reason: '$id cungGio');
  expect(ban.cungTrucSu, fx['cungTrucSu'], reason: '$id cungTrucSu');
  expect(ban.trucSuGui, fx['trucSuGui'], reason: '$id trucSuGui');
  expect(
    batMonJsonTen(ban.trucSuMon),
    fx['trucSuMon'],
    reason: '$id trucSuMon',
  );
  if (fx['trucPhuTinh'] != null) {
    expect(ban.trucPhuTinh?.name, fx['trucPhuTinh'], reason: '$id trucPhuTinh');
  }
  expect(nhanTrucPhu(ban), fx['nhanTrucPhu'], reason: '$id nhanTrucPhu');
  expect(nhanTrucSu(ban), fx['nhanTrucSu'], reason: '$id nhanTrucSu');
  final cungFx = (fx['cung'] as List).cast<Map<String, dynamic>>();
  expect(ban.cung.length, 9, reason: '$id đủ 9 cung');
  for (final cFx in cungFx) {
    final so = cFx['soCung'] as int;
    final c = ban.cung[so - 1];
    expect(c.soCung, so, reason: '$id cung $so');
    expect(c.than?.name, cFx['than'], reason: '$id cung $so than');
    expect(
      c.monThienBan == null ? null : batMonJsonTen(c.monThienBan!),
      cFx['monThienBan'],
      reason: '$id cung $so monThienBan',
    );
    if (cFx['canThienBan'] != null) {
      expect(
        c.canThienBan?.name,
        cFx['canThienBan'],
        reason: '$id cung $so canThienBan',
      );
    }
    expect(
      c.tinhThienBan?.name,
      cFx['tinhThienBan'],
      reason: '$id cung $so tinhThienBan',
    );
    expect(c.coThienCam, cFx['coThienCam'], reason: '$id cung $so coThienCam');
    expect(
      c.canDiaBan?.name,
      cFx['canDiaBan'],
      reason: '$id cung $so canDiaBan',
    );
    expect(
      c.tinhDiaBan?.name,
      cFx['tinhDiaBan'],
      reason: '$id cung $so tinhDiaBan',
    );
    expect(
      c.monDiaBan == null ? null : batMonJsonTen(c.monDiaBan!),
      cFx['monDiaBan'],
      reason: '$id cung $so monDiaBan',
    );
    expect(
      c.canGiuaGui?.name,
      cFx['canGiuaGui'],
      reason: '$id cung $so canGiuaGui',
    );
    expect(
      c.dauHieu,
      (cFx['dauHieu'] as List).cast<String>(),
      reason: '$id cung $so dauHieu',
    );
  }
  final giua = ban.cung[4];
  expect(giua.canDiaBan, ban.canGiua, reason: '$id trung cung canGiua');
  expect(giua.than, isNull, reason: '$id trung cung than');
  expect(giua.monThienBan, isNull, reason: '$id trung cung monThienBan');
  expect(giua.tinhThienBan, isNull, reason: '$id trung cung tinhThienBan');
  expect(giua.canThienBan, isNull, reason: '$id trung cung canThienBan');
}

void main() {
  group('Vector bổ sung làn B — test vàng 6 bàn', () {
    test('đủ 6 bàn trong fixture (V6–V10 + L1)', () {
      final bang = _docFixtureBoSung();
      expect(bang.length, 6);
      expect(bang.map((b) => b['id']).toList(), [
        'V6',
        'V7',
        'V8',
        'V9',
        'V10',
        'L1',
      ]);
      // Mỗi bàn ghi rõ nguồn, không có bàn nào thiếu nguồn.
      for (final b in bang) {
        expect((b['nguon'] as String).isNotEmpty, isTrue, reason: b['id']);
      }
    });

    test('khớp 100% ở 9 cung × 8 lớp + 2 nhãn (6 bàn)', () {
      for (final fx in _docFixtureBoSung()) {
        final ban = KyMonEngine.lap(
          KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
        );
        _soSanhBan(ban, fx);
      }
    });
  });

  group('V6 — dương cục, trực sử rơi trung cung (Z = 5)', () {
    test('Z nguyên = 5, gửi cung 2, nhãn lấy cung đã gửi', () {
      final ban = _lap('V6');
      expect(ban.amDan, isFalse);
      expect(ban.tiet, TietKhi.tieuHan);
      expect(ban.cuc, 5);
      expect(ban.trucSuGui, isTrue);
      expect(ban.cungTrucSu, 2);
      // Z nguyên tính độc lập qua KyMonTrucSu.
      final zNguyen = KyMonTrucSu.viTri(
        cungGoc: ban.cungTrucPhu,
        buoc: KyMonTrucSu.gioTrongCuc(ban.truGio),
        amDan: ban.amDan,
      );
      expect(zNguyen, 5);
      expect(ban.trucSuMon, BatMon.khai);
      expect(nhanTrucSu(ban), 'Trực sử: Khai Môn Lạc Cung 2');
      expect(nhanTrucPhu(ban), 'Trực phù: Thiên Tâm Lạc Cung 9');
      // Cửa trực sử đứng ở cung đã gửi.
      expect(ban.cung[1].monThienBan, BatMon.khai);
    });
  });

  group('V7 — âm cục, can giờ rơi trung cung (F = 5), vector thứ hai', () {
    test('F nguyên = 5, nhãn trực phù lấy cung NGUYÊN, thần ở cung 2', () {
      final ban = _lap('V7');
      expect(ban.amDan, isTrue);
      expect(ban.tiet, TietKhi.tieuTuyet);
      expect(ban.cuc, 5);
      expect(ban.cungGio, 5);
      expect(ban.trucPhuTinh, CuuTinh.thienPhu);
      expect(nhanTrucPhu(ban), 'Trực phù: Thiên Phụ Lạc Cung 5');
      // Thần Trực Phù đặt ở cung đã gửi (2), không ở cung 5.
      expect(ban.cung.firstWhere((c) => c.than == BatThan.trucPhu).soCung, 2);
      // Khác V3 (âm 8, P = 6): đây là âm 5, P = 4 — vector độc lập.
      expect(ban.cungTrucPhu, 4);
    });
  });

  group('V8 — giờ can Giáp ban ngày (g\' = 0)', () {
    test('Z = P, s1 = s2 = 0, bàn phục ngâm toàn bàn', () {
      final ban = _lap('V8');
      expect(ban.truGio.can, ThienCan.giap);
      expect(ban.input.thoiDiem.hour, 12);
      expect(KyMonTrucSu.gioTrongCuc(ban.truGio), 0);
      expect(ban.cungTrucSu, ban.cungTrucPhu);
      expect(ban.cungGio, ban.cungTrucPhu);
      expect(ban.trucPhuTinh, CuuTinh.thienNhue);
      expect(ban.trucSuMon, BatMon.tu);
      // Phục ngâm toàn bàn: thiên bàn trùng địa bàn ở 8 cung ngoài.
      for (final c in ban.cung) {
        if (c.soCung == 5) continue;
        expect(c.canThienBan, c.canDiaBan, reason: 'cung ${c.soCung} can');
        expect(c.tinhThienBan, c.tinhDiaBan, reason: 'cung ${c.soCung} tinh');
        expect(c.monThienBan, c.monDiaBan, reason: 'cung ${c.soCung} mon');
      }
    });
  });

  group('V9/V10 — cặp ranh giới tiết khí Mang Chủng 05/06/2026 22:48', () {
    test('trước giao 78 phút: Tiểu Mãn thượng nguyên, dương 5', () {
      final ban = _lap('V9');
      expect(ban.tiet, TietKhi.tieuMan);
      expect(ban.nguyen, Nguyen.thuong);
      expect(ban.cuc, 5);
      expect(ban.amDan, isFalse);
      expect(ban.truThang.can, ThienCan.quy);
      expect(ban.truThang.chi, 5); // Tỵ
      // V9 cách giao Mang Chủng 78 phút về TRƯỚC. Kiểm trực tiếp
      // khoảng cách tới giao Mang Chủng qua bàn V10 (sau giao).
      final sau = _lap('V10');
      final cachGiao = sau.gioGiaoTiet.difference(ban.input.thoiDiem).inMinutes;
      expect(cachGiao, inInclusiveRange(70, 85)); // ≈ 78 phút
    });

    test('sau giao 42 phút: Mang Chủng thượng nguyên, dương 6', () {
      final ban = _lap('V10');
      expect(ban.tiet, TietKhi.mangChung);
      expect(ban.nguyen, Nguyen.thuong);
      expect(ban.cuc, 6);
      expect(ban.amDan, isFalse);
      // 23:30 đổi ngày sang 06/06 (Dạ Tý thuộc ngày mới).
      expect(_tenTru(ban.truNgay), 'Tân Hợi');
      expect(_tenTru(ban.truGio), 'Mậu Tý');
      expect(ban.truThang.can, ThienCan.giap);
      expect(ban.truThang.chi, 6); // Ngọ
    });

    test('cặp V9/V10 chứng minh đổi cục đúng khoảnh khắc giao tiết', () {
      final truoc = _lap('V9');
      final sau = _lap('V10');
      // Cùng ngày dương 05/06, cùng phù đầu (Kỷ Dậu → thượng nguyên),
      // chỉ khác tiết → cục đổi 5 → 6.
      expect(truoc.nguyen, sau.nguyen);
      expect(truoc.tiet, isNot(sau.tiet));
      expect(truoc.cuc, isNot(sau.cuc));
      // Giờ giao tiết của engine nằm giữa hai thời điểm xem.
      expect(sau.gioGiaoTiet.isAfter(truoc.input.thoiDiem), isTrue);
      expect(sau.gioGiaoTiet.isBefore(sau.input.thoiDiem), isTrue);
      // Giờ giao Mang Chủng theo giờ VN ≈ 22:48 (±2 phút cho phép).
      final giao = sau.gioGiaoTiet;
      expect(giao.hour, 22);
      expect(giao.minute, inInclusiveRange(46, 50));
    });
  });

  group('L1 — ví dụ công bố luangiaituvi.net 24/03/2026', () {
    test('khớp từng bước trong bài (địa bàn, sao, cửa, thần)', () {
      final ban = _lap('L1');
      expect(_tenTru(ban.truNgay), 'Đinh Dậu');
      expect(_tenTru(ban.truGio), 'Bính Ngọ');
      expect(ban.tiet, TietKhi.xuanPhan);
      expect(ban.cuc, 3);
      expect(ban.amDan, isFalse);
      expect(ban.cungTrucPhu, 7);
      expect(ban.cungGio, 1);
      expect(ban.cungTrucSu, 9);
      // Hai ô bài nêu đích danh làm ví dụ đọc cung.
      final doai7 = ban.cung[6];
      expect(doai7.than, BatThan.cuuDia);
      expect(doai7.tinhThienBan, CuuTinh.thienAnh);
      expect(doai7.monThienBan, BatMon.huu);
      expect(doai7.canThienBan, ThienCan.dinh);
      expect(doai7.canDiaBan, ThienCan.nham);
      final kham1 = ban.cung[0];
      expect(kham1.than, BatThan.trucPhu);
      expect(kham1.tinhThienBan, CuuTinh.thienTru);
      expect(kham1.monThienBan, BatMon.thuong);
      expect(kham1.canThienBan, ThienCan.nham);
      expect(kham1.canDiaBan, ThienCan.binh);
      // Thiên Cầm theo Thiên Nhuế (Nhuế ở 6) mang can giữa Canh.
      final cam = ban.cung.firstWhere((c) => c.coThienCam);
      expect(cam.soCung, 6);
      expect(cam.canGiuaGui, ThienCan.canh);
      // Dịch Mã theo CHI NGÀY (Dậu → Hợi → cung 6), khác bài gốc
      // tính theo chi giờ (Thân → cung 2) — khác quy ước đã chốt.
      expect(ban.cung[5].dauHieu, contains('dichMa'));
      expect(ban.cung[1].dauHieu, isNot(contains('dichMa')));
    });
  });
}
