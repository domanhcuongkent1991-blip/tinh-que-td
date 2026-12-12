import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

import 'kymon_ban_mau.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Cache loader là static — xóa giữa các test để không rò rỉ.
  setUp(() {
    KyMonDienGiaiRepository.xoaCacheChoTest();
    KyMonCachCucRepository.xoaCacheChoTest();
  });

  test('asset dien_giai.json: đủ 40 mục tự viết, đúng key', () async {
    final raw = await rootBundle.loadString('assets/data/kymon/dien_giai.json');
    final dg = KyMonDienGiai.fromJson(raw);
    expect(dg.nhan, 'tham khảo');
    expect(dg.than.length, 8, reason: '8 thần');
    expect(dg.mon.length, 8, reason: '8 cửa');
    expect(dg.tinh.length, 9, reason: '9 tinh');
    expect(dg.can.length, 10, reason: '10 can kể cả Giáp ẩn');
    expect(dg.thuatToan.length, 5, reason: '5 thuật ngữ');
    expect(dg.tongSoMuc, 40);
    for (final khoa in [
      'trucPhu',
      'dangXa',
      'thaiAm',
      'lucHop',
      'bachHo',
      'huyenVu',
      'cuuDia',
      'cuuThien',
    ]) {
      expect(dg.than[khoa], isNotNull, reason: khoa);
    }
    for (final khoa in [
      'huu',
      'sinh',
      'thuong',
      'do',
      'canh',
      'tu',
      'kinh',
      'khai',
    ]) {
      expect(dg.mon[khoa], isNotNull, reason: khoa);
    }
    for (final khoa in [
      'thienBong',
      'thienNhue',
      'thienXung',
      'thienPhu',
      'thienCam',
      'thienTam',
      'thienTru',
      'thienNham',
      'thienAnh',
    ]) {
      expect(dg.tinh[khoa], isNotNull, reason: khoa);
    }
    for (final khoa in [
      'giap',
      'at',
      'binh',
      'dinh',
      'mau',
      'ky',
      'canh',
      'tan',
      'nham',
      'quy',
    ]) {
      expect(dg.can[khoa], isNotNull, reason: khoa);
    }
    for (final khoa in ['trucPhu', 'trucSu', 'cuc', 'nguyen', 'khongVong']) {
      expect(dg.thuatToan[khoa], isNotNull, reason: khoa);
    }
  });

  test(
    'mỗi mục: nguon tu-viet, tomTat + doan không rỗng, ngôn ngữ điều kiện',
    () async {
      final raw = await rootBundle.loadString(
        'assets/data/kymon/dien_giai.json',
      );
      final dg = KyMonDienGiai.fromJson(raw);
      final tatCa = [
        ...dg.than.values,
        ...dg.mon.values,
        ...dg.tinh.values,
        ...dg.can.values,
        ...dg.thuatToan.values,
      ];
      expect(tatCa.length, 40);
      const cam = [
        'chắc chắn sẽ',
        'sẽ chết',
        'sẽ bị bệnh',
        'sẽ mất tiền',
        'tai họa',
        'ung thư',
      ];
      for (final m in tatCa) {
        expect(m.nguon, 'tu-viet');
        expect(m.tomTat.trim(), isNotEmpty);
        expect(m.doan, isNotEmpty);
        expect(m.doan.every((d) => d.trim().isNotEmpty), isTrue);
        final text = '${m.tomTat} ${m.doan.join(' ')}';
        for (final c in cam) {
          // Ranh giới từ để khỏi khớp nhầm trong từ khác
          // (vd 'ung thư' trong 'Xung thường').
          expect(
            RegExp(r'\b' + RegExp.escape(c) + r'\b').hasMatch(text),
            isFalse,
            reason: c,
          );
        }
      }
      // Giáp ẩn: ghi rõ Giáp không xuất hiện trực tiếp trên bàn.
      expect(dg.can['giap']!.tomTat, contains('ẩn'));
      // Trực Phù / trực sử: phân biệt nhãn cung nguyên / cung đã gửi.
      expect(dg.thuatToan['trucPhu']!.doan.join(' '), contains('NGUYÊN'));
      expect(dg.thuatToan['trucSu']!.doan.join(' '), contains('ĐÃ GỬI'));
    },
  );

  test('tra cứu đúng key, key lạ trả null', () async {
    final raw = await rootBundle.loadString('assets/data/kymon/dien_giai.json');
    final dg = KyMonDienGiai.fromJson(raw);
    expect(dg.dienGiaiThan(BatThan.trucPhu)!.tomTat, contains('Trực Phù'));
    expect(dg.dienGiaiMon(BatMon.khai)!.tomTat, contains('Khai Môn'));
    expect(dg.dienGiaiTinh(CuuTinh.thienTam)!.tomTat, contains('Thiên Tâm'));
    expect(dg.dienGiaiCan(ThienCan.mau)!.tomTat, contains('Mậu'));
    expect(dg.dienGiaiThuatNgu('khongVong'), isNotNull);
    expect(dg.dienGiaiThuatNgu('khongCo'), isNull);
  });

  test('docCho/mucChoCung: thần → cửa → tinh → thiên can → can địa, '
      'kèm nhãn', () async {
    final raw = await rootBundle.loadString('assets/data/kymon/dien_giai.json');
    final dg = KyMonDienGiai.fromJson(raw);
    final ban = banMau();
    // Cung 2: Trực Phù · Cảnh Môn · Thiên Anh · Quý (thiên) · Tân (địa).
    final coNhan = dg.mucChoCung(ban.cungTheoSo(2)!);
    expect(
      [for (final e in coNhan) e.nhan],
      [
        'Bát thần — Trực Phù',
        'Bát môn — Cảnh Môn',
        'Cửu tinh — Thiên Anh',
        'Thiên can — Quý',
        'Can địa bàn — Tân',
      ],
    );
    final muc = dg.docCho(ban.cungTheoSo(2)!);
    expect(muc.length, 5);
    expect(muc[0].tomTat, contains('Trực Phù'));
    expect(muc[1].tomTat, contains('Cảnh Môn'));
    expect(muc[2].tomTat, contains('Thiên Anh'));
    expect(muc[3].tomTat, contains('Quý'));
    expect(muc[4].tomTat, contains('Tân'));
    // Trung cung không có thần/cửa/tinh → chỉ còn can địa.
    final mucTrung = dg.docCho(ban.cungTheoSo(5)!);
    expect(mucTrung.length, 1);
    expect(mucTrung.single.tomTat, contains('Mậu'));
    // Thiên can trùng can địa (Phục Ngâm) → gộp 1 mục 2 vai;
    // Thiên Cầm hiện ở cung nhận gửi; can giữa gửi khác 2 can
    // trên thì có mục riêng.
    final gop = dg.mucChoCung(
      const CungKyMon(
        soCung: 1,
        canThienBan: ThienCan.mau,
        canDiaBan: ThienCan.mau,
        coThienCam: true,
        canGiuaGui: ThienCan.quy,
      ),
    );
    expect(
      [for (final e in gop) e.nhan],
      [
        'Cửu tinh — Thiên Cầm (gửi tới cung này)',
        'Thiên can / can địa bàn — Mậu',
        'Can giữa gửi tới — Cầm Quý',
      ],
    );
  });

  test('40/40 mục diễn giải có đường hiển thị (UI mapping)', () async {
    final raw = await rootBundle.loadString('assets/data/kymon/dien_giai.json');
    final dg = KyMonDienGiai.fromJson(raw);
    // Gom mọi mục tới được qua đúng 2 đường UI của chi tiết cung:
    // mucChoCung (thần/môn/tinh/can của cung) +
    // mucThuatNguVaGiapAn (5 thuật ngữ + Giáp ẩn).
    final hienThi = <MucDienGiai>{};
    for (final t in BatThan.values) {
      hienThi.addAll(dg.docCho(CungKyMon(soCung: 1, than: t)));
    }
    for (final m in BatMon.values) {
      hienThi.addAll(dg.docCho(CungKyMon(soCung: 1, monThienBan: m)));
    }
    for (final t in CuuTinh.values) {
      if (t == CuuTinh.thienCam) {
        // Thiên Cầm không đứng trực tiếp trên bàn — đường hiển thị
        // là cung nhận gửi (coThienCam).
        hienThi.addAll(dg.docCho(const CungKyMon(soCung: 2, coThienCam: true)));
      } else {
        hienThi.addAll(dg.docCho(CungKyMon(soCung: 1, tinhThienBan: t)));
      }
    }
    for (final c in ThienCan.values) {
      if (c == ThienCan.giap) continue; // Giáp ẩn — đường thuật ngữ.
      hienThi.addAll(dg.docCho(CungKyMon(soCung: 1, canDiaBan: c)));
    }
    hienThi.addAll([for (final e in dg.mucThuatNguVaGiapAn()) e.muc]);
    final tatCa = <MucDienGiai>{
      ...dg.than.values,
      ...dg.mon.values,
      ...dg.tinh.values,
      ...dg.can.values,
      ...dg.thuatToan.values,
    };
    expect(tatCa.length, 40);
    expect(hienThi.length, 40);
    expect(
      hienThi.containsAll(tatCa),
      isTrue,
      reason: 'Còn mục diễn giải không có đường hiển thị',
    );
  });

  test('cach_cuc.json: chỉ 2 mục Phục Ngâm / Phản Ngâm', () async {
    final raw = await rootBundle.loadString('assets/data/kymon/cach_cuc.json');
    final bang = await KyMonCachCucRepository.load(docAsset: () async => raw);
    expect(bang.length, 2);
    expect(bang['phucNgan']!.ten, 'Phục Ngâm');
    expect(bang['phanNgan']!.ten, 'Phản Ngâm');
    expect(bang['phucNgan']!.nguon, 'tu-viet');
    expect(bang['phanNgan']!.nguon, 'tu-viet');
    expect(bang['phucNgan']!.loaiPhatHien, 'canThienBangCanDia');
    expect(bang['phanNgan']!.loaiPhatHien, 'saoMonDoiCungGoc');
  });

  test('phatHien: Phục từng cung + Phản toàn bàn kèm mức; can khắc '
      'không phải Phản Ngâm', () async {
    final bang = await KyMonCachCucRepository.load(
      docAsset: () async =>
          '{"cachCuc":{"phucNgan":{"nguon":"tu-viet","ten":"Phục Ngâm",'
          '"dieuKien":"x","loaiPhatHien":"canThienBangCanDia","tomTat":"t","doan":[]},'
          '"phanNgan":{"nguon":"tu-viet","ten":"Phản Ngâm",'
          '"dieuKien":"y","loaiPhatHien":"saoMonDoiCungGoc","tomTat":"t","doan":[]}}}',
    );
    // Bàn mẫu: cung 3 Đinh khắc Canh — theo định nghĩa cũ là
    // "Phản Ngâm", nay KHÔNG còn (can khắc thuộc Thập Can Khắc
    // Ứng); sao/môn bàn mẫu không đối xung cung gốc.
    final kq = KyMonCachCucRepository.phatHien(banMau(), bang);
    expect(kq.where((e) => e.cachCuc.ten == 'Phản Ngâm'), isEmpty);

    // Bàn thật Phản Ngâm chỉ môn: 1 mục toàn bàn, soCung null,
    // muc rõ mức.
    final banPhan = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 1, 1, 2)),
    );
    final kqPhan = KyMonCachCucRepository.phatHien(banPhan, bang);
    final phan = kqPhan.where((e) => e.cachCuc.ten == 'Phản Ngâm').toList();
    expect(phan.length, 1);
    expect(phan.single.soCung, isNull);
    expect(phan.single.muc, 'chỉ môn');

    // Phục Ngâm giữ nguyên: sửa một cung thành can thiên = can địa.
    final ban2 = banMau();
    final cung1 = ban2.cung[0];
    final cung1Phuc = CungKyMon(
      soCung: 1,
      than: cung1.than,
      monThienBan: cung1.monThienBan,
      canThienBan: ThienCan.mau,
      tinhThienBan: cung1.tinhThienBan,
      canDiaBan: ThienCan.mau,
      tinhDiaBan: cung1.tinhDiaBan,
      monDiaBan: cung1.monDiaBan,
    );
    final banPhuc = KyMonBan(
      input: ban2.input,
      truNam: ban2.truNam,
      truThang: ban2.truThang,
      truNgay: ban2.truNgay,
      truGio: ban2.truGio,
      khongVong: ban2.khongVong,
      tiet: ban2.tiet,
      gioGiaoTiet: ban2.gioGiaoTiet,
      amDan: ban2.amDan,
      nguyen: ban2.nguyen,
      cuc: ban2.cuc,
      truc: ban2.truc,
      cungTrucPhu: ban2.cungTrucPhu,
      cungGio: ban2.cungGio,
      cungTrucSu: ban2.cungTrucSu,
      trucPhuTinh: ban2.trucPhuTinh,
      trucSuMon: ban2.trucSuMon,
      trucSuGui: ban2.trucSuGui,
      canGiua: ban2.canGiua,
      cung: [cung1Phuc, ...ban2.cung.sublist(1)],
    );
    final kq2 = KyMonCachCucRepository.phatHien(banPhuc, bang);
    expect(
      kq2.where((e) => e.cachCuc.ten == 'Phục Ngâm').map((e) => e.soCung),
      contains(1),
    );
  });

  group('cache nạp một lần', () {
    test('gọi load() 2 lần chỉ đọc asset 1 lần, cùng một loader', () async {
      var soLanDoc = 0;
      Future<String> doc() async {
        soLanDoc++;
        return '{"nhan":"tham khảo","than":{},"mon":{},"tinh":{},"can":{},"thuatToan":{}}';
      }

      final a = await KyMonDienGiaiRepository.load(docAsset: doc);
      final b = await KyMonDienGiaiRepository.load(docAsset: doc);
      expect(soLanDoc, 1);
      expect(identical(a, b), isTrue);
    });

    test('lỗi nạp được ném ra và lần sau thử lại được', () async {
      var lan = 0;
      Future<String> doc() async {
        lan++;
        if (lan == 1) throw StateError('asset hỏng');
        return '{"nhan":"tham khảo","than":{},"mon":{},"tinh":{},"can":{},"thuatToan":{}}';
      }

      await expectLater(
        KyMonDienGiaiRepository.load(docAsset: doc),
        throwsStateError,
      );
      final loader = await KyMonDienGiaiRepository.load(docAsset: doc);
      expect(loader.tongSoMuc, 0);
      expect(lan, 2);
    });

    test('JSON sai cấu trúc → tra cứu trả null, không crash', () {
      final loader = KyMonDienGiai.fromJson('{"than":1,"mon":"x"}');
      expect(loader.tongSoMuc, 0);
      expect(loader.dienGiaiThan(BatThan.trucPhu), isNull);
    });
  });
}
