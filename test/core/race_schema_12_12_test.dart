/// Test chuyến sửa bug 12/12/2026: mẫu chống race AI (S12/S13),
/// Tarot lưu trùng/trộn lại (S10/S11), schema lịch sử (S8),
/// tương phản huy hiệu (S7), biên năm xem (S9), prompt Thập Can
/// Khắc Ứng, xóa từng bản ghi + phân trang (S16/S17).
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/ai/ai_race_guard.dart';
import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kymon/logic/kymon_prompts.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/widgets/o_cung_kymon.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/model/tarot_history.dart';
import 'package:tinhque/tarot/tarot_controller.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

import '../helpers/history_test_helper.dart';
import '../kymon/kymon_ban_mau.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiRaceGuard (S12/S13)', () {
    test('bấm đúp: lượt hai bị chặn đồng bộ', () {
      final g = AiRaceGuard();
      final t1 = g.batDau();
      expect(t1, isNotNull);
      expect(g.batDau(), isNull);
      expect(g.dangChay, isTrue);
      g.ketThuc(t1!);
      expect(g.batDau(), isNotNull);
    });

    test('vô hiệu hóa: kết quả cũ hết hiệu lực, cờ vẫn giữ tới kết thúc', () {
      final g = AiRaceGuard();
      final t1 = g.batDau()!;
      g.voHieuHoa();
      expect(g.conHieuLuc(t1), isFalse);
      expect(g.batDau(), isNull, reason: 'không gọi model song song');
      g.ketThuc(t1);
      final t2 = g.batDau()!;
      expect(g.conHieuLuc(t2), isTrue);
    });
  });

  group('schema lịch sử (S8)', () {
    Que que(int kw) => Que(
      kingWen: kw,
      ten: 'Quẻ $kw',
      tenHan: 'x',
      binary: '111111',
      quaiThuong: 1,
      quaiHa: 1,
      giaiThuong: 'x',
      giaiImage: 'x',
      luanGiai: 'y',
      hao: const [],
    );

    test('Kinh Dịch haoDong ngoài 1–6 bị chặn', () {
      final j = {
        'cheDo': 'maiHoa',
        'haoDong': 7,
        'thoiDiem': '2026-12-12T10:00:00.000',
        'kingWenGoc': 1,
        'kingWenBien': 2,
      };
      expect(
        () => KetQuaGieo.fromJson(j, [que(1), que(2)]),
        throwsFormatException,
      );
      j['haoDong'] = 0;
      expect(
        () => KetQuaGieo.fromJson(j, [que(1), que(2)]),
        throwsFormatException,
      );
    });

    test('Tarot viTriIndex âm / cardId ngoài 0–77 bị chặn', () {
      Map<String, dynamic> banGhi(Object? viTri, Object? cardId) => {
        'las': [
          {
            'cardId': cardId,
            'ten': 'Lá',
            'file': 'f',
            'nguocLa': false,
            'viTriIndex': viTri,
          },
        ],
      };
      expect(
        () => LuotRutTarot.fromHistory(
          ngayGio: DateTime(2026),
          inputJson: const {},
          ketQuaJson: banGhi(-1, 0),
        ),
        throwsFormatException,
      );
      expect(
        () => LuotRutTarot.fromHistory(
          ngayGio: DateTime(2026),
          inputJson: const {},
          ketQuaJson: banGhi(null, 99),
        ),
        throwsFormatException,
      );
    });

    test('Kỳ Môn soCung trùng/ngoài 1–9, chi ngoài 0–11 → null', () {
      final ban = banMau();
      final j = ban.toJson();
      expect(KyMonBan.fromJson(j), isNotNull);
      final cung = (j['cung'] as List).cast<Map<String, dynamic>>();
      cung[1]['soCung'] = cung[0]['soCung']; // trùng
      expect(KyMonBan.fromJson(j), isNull);

      final j2 = ban.toJson();
      (j2['truNam'] as Map<String, dynamic>)['chi'] = 12;
      expect(KyMonBan.fromJson(j2), isNull);

      final j3 = ban.toJson();
      j3['cuc'] = 99;
      expect(KyMonBan.fromJson(j3), isNull);
    });
  });

  group('biên năm xem Tử Vi (S9)', () {
    test('sinh dương 15/01/2027 (năm âm 2026) xem năm 2026 được', () {
      final input = TuViInput(
        ngay: 15,
        thang: 1,
        nam: 2027,
        gio: 10,
        phut: 0,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      );
      expect(input.namXem, 2026);
    });

    test('năm xem 9999 / năm âm ngoài dải bị chặn', () {
      expect(
        () => TuViInput(
          ngay: 1,
          thang: 1,
          nam: 1990,
          gio: 10,
          phut: 0,
          gioiTinh: GioiTinh.nu,
          namXem: 9999,
        ),
        throwsArgumentError,
      );
      expect(
        () => TuViInput(
          ngay: 1,
          thang: 1,
          nam: 1800,
          gio: 10,
          phut: 0,
          gioiTinh: GioiTinh.nu,
          laAmLich: true,
          namXem: 2026,
        ),
        throwsArgumentError,
      );
    });
  });

  test('tương phản huy hiệu ≥ 4.5:1 trên mọi nền ô (S7)', () {
    double doSang(Color c) {
      double kenh(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
      return 0.2126 * kenh(c.r) + 0.7152 * kenh(c.g) + 0.0722 * kenh(c.b);
    }

    double tuongPhan(Color a, Color b) {
      final la = doSang(a);
      final lb = doSang(b);
      return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
    }

    for (final nen in KyMonMauOCung.nenTheoHanh.values) {
      for (final mau in [
        KyMonMauOCung.huyHieuTrucPhu,
        KyMonMauOCung.huyHieuTrucSu,
        KyMonMauOCung.huyHieuKhongVong,
        KyMonMauOCung.dia,
      ]) {
        expect(tuongPhan(mau, nen), greaterThanOrEqualTo(4.5));
      }
    }
    // Màu không đổi theo theme sáng/tối.
    expect(
      KyMonDauHieuHienThi.mau('trucPhu', const ColorScheme.light()),
      KyMonDauHieuHienThi.mau('trucPhu', const ColorScheme.dark()),
    );
  });

  test('prompt Kỳ Môn có Thập Can Khắc Ứng (tên cách + tính)', () {
    final user = KyMonPrompts.build(banMau(), 'Việc này sao?');
    expect(user, contains('Thập Can Khắc Ứng'));
    // Ít nhất một tên cách thật của bàn mẫu phải xuất hiện kèm
    // phân loại Cát/Bình/Hung.
    expect(
      RegExp(r'— [^"]+\((Cát|Bình|Hung)\)').hasMatch(user),
      isTrue,
      reason: user,
    );
    expect(KyMonPrompts.system, contains('Thập Can Khắc Ứng'));
  });

  group('Tarot lưu lịch sử (S10/S11) + phân trang/xóa (S16/S17)', () {
    TarotDeck boMau() => TarotDeck(
      id: 'bo_mau',
      ten: 'Bộ mẫu',
      tacGia: 'x',
      nguon: 'x',
      license: 'x',
      tieuLe: 'x',
      anhLung: 'back.webp',
      kichThuocRong: 1,
      kichThuocCao: 1,
      isBundled: true,
      cards: [
        for (var i = 0; i < 78; i++)
          TarotCardInDeck(
            card: TarotCard(
              id: i,
              ten: 'Lá $i',
              nhom: 'Trọng',
              so: i,
              tuKhoa: const [],
              thuan: 't',
              nguoc: 'n',
              yDien: 'y',
            ),
            file: 'cards/$i.webp',
          ),
      ],
    );

    test('lật rồi gọi lưu 2 lần song song → đúng 1 bản ghi', () async {
      final db = await moLichSuInMemory();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          lichSuOverride(db),
          tarotDecksProvider.overrideWith((ref) async => [boMau()]),
          tarotDeckProvider.overrideWith(() => _DeckCoDinh(boMau())),
        ],
      );
      addTearDown(container.dispose);
      final ctrl = container.read(tarotDrawProvider.notifier);
      await ctrl.draw(3);
      final ids = await Future.wait([ctrl.luuLichSu(), ctrl.luuLichSu()]);
      expect(ids[0], isNotNull);
      expect(ids[0], ids[1]);
      expect(await db.dem(phanLoai: 'tarot'), 1);

      // Trộn lại sau lật + lưu: bản ghi mới đúng thứ tự hiện tại.
      ctrl.shuffle();
      final id2 = await ctrl.luuLichSu();
      expect(id2, isNot(ids[0]));
      expect(await db.dem(phanLoai: 'tarot'), 2);
      final e2 = await db.getById(id2!);
      final lasLuu = (e2!.ketQuaJson['las'] as List)
          .map((l) => (l as Map)['cardId'])
          .toList();
      expect(
        lasLuu,
        container.read(tarotDrawProvider).map((l) => l.card.id).toList(),
      );

      // Lưu AI vào bản ghi đã xóa → ném lỗi rõ (S14).
      await db.delete(id2);
      await expectLater(ctrl.luuLuanGiaiAITheoId(id2, 'x'), throwsStateError);
    });

    test('phân trang 50/trang + xóa từng bản ghi', () async {
      final db = await moLichSuInMemory();
      addTearDown(db.close);
      for (var i = 0; i < 55; i++) {
        await db.add(
          phanLoai: 'tarot',
          ngayGio: DateTime(2026, 1, 1).add(Duration(minutes: i)),
          inputJson: const {},
          ketQuaJson: const {},
        );
      }
      final container = ProviderContainer(overrides: [lichSuOverride(db)]);
      addTearDown(container.dispose);
      var trang = await container.read(historyTrangFamily('tarot').future);
      expect(trang.entries.length, kLichSuMoiTrang);
      expect(trang.tongSo, 55);
      expect(trang.conNua, isTrue);
      await container.read(historyTrangFamily('tarot').notifier).taiThem();
      trang = container.read(historyTrangFamily('tarot')).value!;
      expect(trang.entries.length, 55);
      expect(trang.conNua, isFalse);
      final idXoa = trang.entries.first.id;
      await container.read(historyTrangFamily('tarot').notifier).xoaMot(idXoa);
      trang = container.read(historyTrangFamily('tarot')).value!;
      expect(trang.entries.length, 54);
      expect(trang.entries.any((e) => e.id == idXoa), isFalse);
      expect(await db.dem(phanLoai: 'tarot'), 54);
    });
  });
}

class _DeckCoDinh extends TarotDeckController {
  _DeckCoDinh(this._deck);
  final TarotDeck _deck;

  @override
  Future<TarotDeck?> build() async => _deck;
}
