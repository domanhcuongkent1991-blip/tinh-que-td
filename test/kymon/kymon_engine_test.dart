import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/logic/kymon_truc_su.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/model/kymon_ten.dart';

String _tenTru(Tru t) => '${tenCan[t.can.index]} ${tenChi[t.chi]}';

List<Map<String, dynamic>> _docFixture() {
  final raw = File('test/fixtures/kymon/ban_trang_12.json').readAsStringSync();
  final doc = jsonDecode(raw) as Map<String, dynamic>;
  return (doc['bang'] as List).cast<Map<String, dynamic>>();
}

void _soSanhBan(KyMonBan ban, Map<String, dynamic> fx) {
  final id = fx['id'] as String;
  // Bát tự (bỏ qua trường null — B3 bị quảng cáo che).
  final batTuFx = (fx['batTu'] as List).cast<String?>();
  final truThat = [ban.truNam, ban.truThang, ban.truNgay, ban.truGio];
  for (var i = 0; i < 4; i++) {
    if (batTuFx[i] != null) {
      expect(_tenTru(truThat[i]), batTuFx[i], reason: '$id trụ $i');
    }
  }
  // Không vong 4 trụ.
  final kvFx = (fx['khongVong'] as List)
      .map(
        (cap) => (cap as List).map((c) => tenChi.indexOf(c as String)).toList(),
      )
      .toList();
  expect(ban.khongVong, kvFx, reason: '$id khongVong');
  // Đầu bàn.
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
  // 9 cung × 8 lớp + dấu hiệu.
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
    // canThienBan null trong fixture = ảnh không in (B4 cung 6) → bỏ qua.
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
  // Trung cung chỉ có can địa bàn, không sao/cửa/thần thiên bàn.
  final giua = ban.cung[4];
  expect(giua.canDiaBan, ban.canGiua, reason: '$id trung cung canGiua');
  expect(giua.than, isNull, reason: '$id trung cung than');
  expect(giua.monThienBan, isNull, reason: '$id trung cung monThienBan');
  expect(giua.tinhThienBan, isNull, reason: '$id trung cung tinhThienBan');
  expect(giua.canThienBan, isNull, reason: '$id trung cung canThienBan');
}

void main() {
  group('KyMonEngine — test vàng 12 vector + B7', () {
    test('khớp 100% ở 9 cung × 8 lớp + 2 nhãn (13 bàn)', () {
      for (final fx in _docFixture()) {
        final ban = KyMonEngine.lap(
          KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
        );
        _soSanhBan(ban, fx);
      }
    });

    test('đủ 13 bàn trong fixture (12 vector spec §8 + B7)', () {
      final bang = _docFixture();
      expect(bang.length, 13);
      expect(bang.map((b) => b['id']).toList(), [
        'B1',
        'B2',
        'B3',
        'B4',
        'B5',
        'B6',
        'V1',
        'V2',
        'V3',
        'K1',
        'K3',
        'V5',
        'B7',
      ]);
    });

    test('model JSON round-trip (B1)', () {
      final ban = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime(2026, 12, 5, 18, 18, 9)),
      );
      final khoiPhuc = KyMonBan.fromJson(ban.toJson());
      expect(khoiPhuc, isNotNull);
      expect(khoiPhuc!.toJson(), ban.toJson());
    });
  });

  group('KyMonEngine — bất biến §3', () {
    void kiemBatBien(KyMonBan ban, String lyDo) {
      // Địa bàn 9 can mỗi can đúng 1 cung.
      final dia = [for (final c in ban.cung) c.canDiaBan!];
      expect(dia.toSet().length, 9, reason: '$lyDo dia ban');
      // Thiên bàn 9 can mỗi can đúng 1 cung (trung cung không có).
      final thienCan = [
        for (final c in ban.cung)
          if (c.soCung != 5) c.canThienBan!,
      ];
      expect(thienCan.toSet().length, 8, reason: '$lyDo thien can');
      // 8 thần / 8 cửa thiên / 8 sao thiên đôi một khác nhau.
      expect(
        {
          for (final c in ban.cung)
            if (c.soCung != 5) c.than!,
        }.length,
        8,
        reason: '$lyDo than',
      );
      expect(
        {
          for (final c in ban.cung)
            if (c.soCung != 5) c.monThienBan!,
        }.length,
        8,
        reason: '$lyDo mon thien',
      );
      expect(
        {
          for (final c in ban.cung)
            if (c.soCung != 5) c.tinhThienBan!,
        }.length,
        8,
        reason: '$lyDo tinh thien',
      );
      // Trực phù đúng cung can giờ (cung đã gửi Fky): thần Trực Phù
      // đứng ở đó, sao thiên ở đó là sao bản vị Pky (hoặc Nhuế khi
      // P = 5 — Thiên Cầm theo Thiên Nhuế).
      final cungTrucPhu = [
        for (final c in ban.cung)
          if (c.than == BatThan.trucPhu) c,
      ];
      expect(cungTrucPhu.length, 1, reason: '$lyDo 1 truc phu');
      final fky = cungTrucPhu.first.soCung;
      expect(fky, KyMonTrucSu.gui(ban.cungGio), reason: '$lyDo truc phu o Fky');
      // Trực sử đúng cung đã gửi: cửa thiên ở đó = trucSuMon.
      expect(
        ban.cung[ban.cungTrucSu - 1].monThienBan,
        ban.trucSuMon,
        reason: '$lyDo truc su o Zky',
      );
      // Thiên Cầm: đúng 1 cung, trùng cung sao Nhuế, kèm can giữa.
      final cam = [
        for (final c in ban.cung)
          if (c.coThienCam) c,
      ];
      expect(cam.length, 1, reason: '$lyDo 1 thien cam');
      expect(
        cam.first.tinhThienBan,
        CuuTinh.thienNhue,
        reason: '$lyDo cam theo nhue',
      );
      expect(cam.first.canGiuaGui, ban.canGiua, reason: '$lyDo cam can giua');
      expect(ban.cung[4].canDiaBan, ban.canGiua, reason: '$lyDo giua');
    }

    test('bất biến trên 13 bàn vector', () {
      for (final fx in _docFixture()) {
        final ban = KyMonEngine.lap(
          KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
        );
        kiemBatBien(ban, fx['id'] as String);
      }
    });

    test('bất biến trên 200 thời điểm cố định', () {
      var dt = DateTime(2026, 1, 1);
      for (var i = 0; i < 200; i++) {
        final ban = KyMonEngine.lap(KyMonInput(thoiDiem: dt));
        kiemBatBien(ban, dt.toIso8601String());
        dt = dt.add(const Duration(hours: 7));
      }
    });
  });

  group('KyMonEngine — quy tắc cung 5 + nhãn', () {
    test('trực sử rơi cung 5 thì gửi cung 2 (V2, V5 — âm cục)', () {
      for (final id in ['V2', 'V5']) {
        final fx = _docFixture().firstWhere((b) => b['id'] == id);
        final ban = KyMonEngine.lap(
          KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
        );
        expect(ban.trucSuGui, isTrue, reason: id);
        expect(ban.cungTrucSu, 2, reason: id);
        expect(ban.amDan, isTrue, reason: id);
        // Z nguyên = 5 (tính độc lập qua KyMonTrucSu).
        final zNguyen = KyMonTrucSu.viTri(
          cungGoc: ban.cungTrucPhu,
          buoc: KyMonTrucSu.gioTrongCuc(ban.truGio),
          amDan: ban.amDan,
        );
        expect(zNguyen, 5, reason: id);
      }
    });

    test('nhãn trực phù lấy cung NGUYÊN, nhãn trực sử lấy cung ĐÃ GỬI', () {
      // V3: F nguyên = 5 (can giờ rơi trung cung), nhãn ghi 5,
      // nhưng thần Trực Phù đứng ở cung 2 (đã gửi).
      final v3 = _docFixture().firstWhere((b) => b['id'] == 'V3');
      final banV3 = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime.parse(v3['thoiDiem'] as String)),
      );
      expect(banV3.cungGio, 5);
      expect(nhanTrucPhu(banV3), 'Trực phù: Thiên Tâm Lạc Cung 5');
      expect(banV3.cung.firstWhere((c) => c.than == BatThan.trucPhu).soCung, 2);
      // V2: Z nguyên = 5, nhãn ghi cung ĐÃ GỬI (2).
      final v2 = _docFixture().firstWhere((b) => b['id'] == 'V2');
      final banV2 = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime.parse(v2['thoiDiem'] as String)),
      );
      expect(banV2.trucSuGui, isTrue);
      expect(nhanTrucSu(banV2), 'Trực sử: Tử Môn Lạc Cung 2');
      // V1/V5: P = 5 → trực sử gọi "Trung Môn".
      for (final id in ['V1', 'V5']) {
        final fx = _docFixture().firstWhere((b) => b['id'] == id);
        final ban = KyMonEngine.lap(
          KyMonInput(thoiDiem: DateTime.parse(fx['thoiDiem'] as String)),
        );
        expect(ban.cungTrucPhu, 5, reason: id);
        expect(nhanTrucSu(ban), contains('Trung Môn'), reason: id);
      }
    });

    test('Dịch Mã theo chi ngày + Không vong theo tuần giờ (B7)', () {
      final ban = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime(2026, 12, 11, 16, 51, 11)),
      );
      // Giờ Nhâm Thân, tuần Giáp Tý → vong Tuất Hợi → cung 6.
      expect(ban.cung[5].dauHieu, contains('khongVong'));
      // Ngày Kỷ Mùi → Mã Tỵ → cung 4.
      expect(ban.cung[3].dauHieu, contains('dichMa'));
      // Trực phù ở 6, trực sử ở 2.
      expect(ban.cung[5].dauHieu, contains('trucPhu'));
      expect(ban.cung[1].dauHieu, contains('trucSu'));
    });
  });

  group('KyMonEngine — giờ, ranh giới, dải năm', () {
    test('giờ ≥ 23:00 đổi trụ ngày sang hôm sau (K1)', () {
      final ban = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime(2026, 12, 5, 23, 30)),
      );
      expect(_tenTru(ban.truNgay), 'Giáp Dần');
      expect(_tenTru(ban.truGio), 'Giáp Tý');
      expect(ban.cuc, 8);
      expect(ban.nguyen, Nguyen.trung);
    });

    test('ranh giới tiết cho hai cục khác nhau (22/11/2026)', () {
      // Phù đầu Kỷ Hợi → trung nguyên. 1 phút trước giờ giao Tiểu
      // Tuyết: Lập Đông trung cục 9 (âm); 1 phút sau: Tiểu Tuyết
      // trung cục 8 (âm). (Plan Task 5 ghi "cục 9 dương" là sai:
      // Lập Đông thuộc nửa âm — Hạ chí → Đông chí.)
      final giao = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime(2026, 11, 26, 10)),
      ).gioGiaoTiet;
      final truoc = KyMonEngine.lap(
        KyMonInput(thoiDiem: giao.subtract(const Duration(minutes: 1))),
      );
      expect(truoc.tiet, TietKhi.lapDong);
      expect(truoc.nguyen, Nguyen.trung);
      expect(truoc.cuc, 9);
      expect(truoc.amDan, isTrue);
      final sau = KyMonEngine.lap(
        KyMonInput(thoiDiem: giao.add(const Duration(minutes: 1))),
      );
      expect(sau.tiet, TietKhi.tieuTuyet);
      expect(sau.nguyen, Nguyen.trung);
      expect(sau.cuc, 8);
      expect(sau.amDan, isTrue);
    });

    test('ngoài dải 1900–2199 → ArgumentError', () {
      expect(
        () => KyMonEngine.lap(KyMonInput(thoiDiem: DateTime(1899, 12, 31, 12))),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => KyMonEngine.lap(KyMonInput(thoiDiem: DateTime(2200, 1, 1, 12))),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        KyMonEngine.lap(KyMonInput(thoiDiem: DateTime(1900, 1, 1, 12))),
        isA<KyMonBan>(),
      );
      expect(
        KyMonEngine.lap(KyMonInput(thoiDiem: DateTime(2199, 12, 31, 12))),
        isA<KyMonBan>(),
      );
    });
  });
}
