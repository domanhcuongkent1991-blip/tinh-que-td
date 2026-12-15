import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_thang.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Tích hợp mức A: dàn ý offline thật từ engine + thuật toán
/// tháng trên 12 lá mẫu vàng 2026 — nhãn khớp thuật toán, độ
/// dài lớp 1/2/tháng, mã căn cứ truy được, mã lạ 0, phán chắc
/// 0 (qua đúng validator của bản AI), dàn ý gửi AI hợp lệ.
TuViInput _inp(
  int nam,
  int thang,
  int ngay,
  int gio,
  GioiTinh gt, {
  bool amLich = false,
  bool nhuan = false,
  int namXem = 2026,
}) => TuViInput(
  nam: nam,
  thang: thang,
  ngay: ngay,
  gio: gio,
  phut: 30,
  gioiTinh: gt,
  laAmLich: amLich,
  thangNhuan: nhuan,
  namXem: namXem,
);

final boMauVang = <(String, TuViInput)>[
  ('CH1', _inp(1975, 3, 12, 8, GioiTinh.nam)),
  ('CH2', _inp(1975, 3, 12, 2, GioiTinh.nam)),
  ('CH3', _inp(1975, 5, 12, 2, GioiTinh.nam)),
  ('CH4', _inp(1978, 11, 12, 2, GioiTinh.nu)),
  ('CH5', _inp(1975, 9, 12, 20, GioiTinh.nam)),
  ('CH6', _inp(1981, 3, 12, 8, GioiTinh.nam)),
  ('K1', _inp(1975, 7, 12, 2, GioiTinh.nam)),
  ('K2', _inp(1983, 6, 15, 9, GioiTinh.nam)),
  ('K3', _inp(1990, 5, 12, 23, GioiTinh.nam)),
  ('K4', _inp(1995, 8, 15, 8, GioiTinh.nu, amLich: true, nhuan: true)),
  ('K5', _inp(1990, 5, 12, 8, GioiTinh.nam)),
  ('K6', _inp(1989, 11, 3, 4, GioiTinh.nu)),
];

final moc2026 = DateTime(2026, 12, 15);

int demCau(String van) =>
    van.split(RegExp(r'[.!?…]+')).where((c) => c.trim().isNotEmpty).length;

void main() {
  group('tích hợp offline 12 lá mẫu vàng 2026', () {
    for (final (maLa, input) in boMauVang) {
      test('$maLa: dàn ý/văn/nhãn/mã đạt ngân sách', () {
        final chart = TuViEngine.lap(input);
        final bai = TuViLuanSauOffline.dung(chart, homNay: moc2026);
        final thang = TuViLuanSauThang.tinh(chart, homNay: moc2026);

        // Validator + dàn ý + mã lạ: 0 lỗi.
        expect(bai.loiKiem, isEmpty, reason: '$maLa ${bai.loiKiem}');
        expect(DanYLuanSauKiem.kiemDanY(bai.danY), isEmpty);

        // Lớp 1: 3 nhận định, 85–145 chữ, trần chuỗi luôn thấy.
        expect(bai.lop1.length, 3);
        final chuLop1 = bai.lop1.fold(0, (t, n) => t + n.soChu);
        expect(
          chuLop1,
          inInclusiveRange(85, 145),
          reason: '$maLa lớp1 $chuLop1',
        );
        expect(bai.cauKhuynhHuong.length, lessThanOrEqualTo(90));
        expect(
          '${bai.nhanThuanNhat}: ${bai.thuanNhat}'.length,
          lessThanOrEqualTo(55),
        );
        expect('Cần chú ý: ${bai.canChuY}'.length, lessThanOrEqualTo(55));

        // Lớp 2: 10–14 nhận định, 650–950 chữ, 5 đoạn.
        expect(bai.lop2.length, inInclusiveRange(10, 14));
        expect(
          bai.soChuLop2,
          inInclusiveRange(650, 950),
          reason:
              '$maLa lớp2 ${bai.soChuLop2} chữ, '
              '${bai.lop2.map((n) => n.soChu).toList()}',
        );
        expect(bai.doanLuanNam.length, 5);
        // Vì sao lớp 2 theo đúng thứ tự nhận định.
        expect(bai.canCuLop2.length, bai.lop2.length);
        // Khuôn mở tháng ≤2 lần/bài (C5).
        expect(
          ValidatorLuanSau.kiemKhuonMoThang([
            for (final t in bai.thang)
              if (!t.hoSo.laThangNhuan) t.noiDung,
          ]),
          isEmpty,
          reason: '$maLa khuôn mở tháng',
        );
        expect(bai.danY.lop2.length, bai.lop2.length);

        // Tháng: nhãn/nổi bật khớp thuật toán từng thẻ.
        expect(bai.thang.length, thang.theThang.length);
        for (var i = 0; i < bai.thang.length; i++) {
          final t = bai.thang[i];
          final h = thang.theThang[i];
          expect(t.hoSo.thang, h.thang);
          expect(t.hoSo.nhan, h.nhan, reason: '$maLa tháng ${h.thang}');
          expect(t.hoSo.noiBat, h.noiBat);
          expect(t.hoSo.cauLyDo, isNotEmpty);
          expect(t.canCuViSao, isNotEmpty);
          if (!h.laThangNhuan && h.noiBat) {
            expect(
              t.nhanDinh.length,
              inInclusiveRange(3, 4),
              reason: '$maLa tháng nổi bật ${h.thang}',
            );
            final chu = demChuLuanSau(t.noiDung);
            expect(
              chu,
              inInclusiveRange(80, 140),
              reason:
                  '$maLa tháng ${h.thang} $chu chữ '
                  '${t.nhanDinh.map((n) => n.soChu).toList()}',
            );
          } else if (!h.laThangNhuan) {
            expect(t.nhanDinh, isEmpty);
            expect(
              demCau(t.noiDung),
              inInclusiveRange(1, 2),
              reason: '$maLa tháng thường ${h.thang}: ${t.noiDung}',
            );
          }
        }
        expect(bai.danY.thangNoiBat.length, thang.thangNoiBat.length);
        expect(bai.danY.thangNoiBat.length, lessThanOrEqualTo(4));

        // Mã căn cứ: đúng họ DV/LN/TH/SL/LH/NGUYET/TRUNG và
        // truy được trong bảng mã.
        final maDung = <String>{
          for (final n in [...bai.lop1, ...bai.lop2]) ...n.danY.maCanCu,
          for (final t in bai.thang)
            for (final n in t.nhanDinh) ...n.danY.maCanCu,
        };
        for (final ma in maDung) {
          expect(
            bai.bangMaCanCu.containsKey(ma),
            isTrue,
            reason: '$maLa mã lạ $ma',
          );
          expect(
            RegExp(r'^(DV|LN|TH|SL|LH|NGUYET|TRUNG)(_|$)').hasMatch(ma),
            isTrue,
            reason: '$maLa mã ngoài họ $ma',
          );
        }

        // Văn chính không nêu tên sao nhạy cảm, không phán chắc.
        final vanChinh = [
          bai.doanNhinNhanh,
          ...bai.doanLuanNam,
          for (final t in bai.thang) t.noiDung,
        ].join(' ');
        for (final tenCam in [
          'Tang Môn',
          'Bạch Hổ',
          'Thiên Khốc',
          'Thiên Hư',
        ]) {
          expect(
            vanChinh.contains('$tenCam lưu'),
            isFalse,
            reason: '$maLa nêu tên $tenCam lưu trong văn chính',
          );
        }
        // Khuyên ngoài danh sách đóng băng không còn trong
        // văn offline (C5).
        for (final cum in [
          'Càng dám chốt',
          'chắc từng đoạn',
          'dồn toàn lực',
          'giữ nhịp trao đổi',
          'sắp xếp đều',
        ]) {
          expect(vanChinh.contains(cum), isFalse, reason: '$maLa $cum');
        }
        expect(vanChinh.contains('chắc chắn'), isFalse);
        expect(vanChinh.contains('nhất định'), isFalse);

        // Ước tính token vào 2 request chính (ký tự/1,9, hiệu chuẩn
        // B0) trong trần vào 10.000 và không thấp hơn usage thật
        // tối đa đo B0 cho hai chính (7.369) quá biên: ước tính
        // phải ≥ 7.369 × 0,95 để không hứa rẻ hơn thật.
        final uoc = DanYLuanSauKiem.uocTinhChiPhi(bai.danY);
        expect(
          uoc.tokenVaoUocTinhHaiRequestChinh,
          lessThanOrEqualTo(TranLuanSau.tokenVaoToiDa),
          reason: '$maLa ước tính ${uoc.tokenVaoUocTinhHaiRequestChinh}',
        );
        expect(
          uoc.tokenVaoUocTinhHaiRequestChinh,
          greaterThanOrEqualTo((7369 * 0.95).ceil()),
          reason: '$maLa ước tính thấp hơn usage thật B0 quá biên 5%',
        );
      });
    }
  });

  test('CH1 không tháng Thuận: nhãn Đỡ nhất, không gọi là Thuận', () {
    final chart = TuViEngine.lap(boMauVang.first.$2);
    final bai = TuViLuanSauOffline.dung(chart, homNay: moc2026);
    expect(bai.ketQuaThang.phanBoNhan[NhanThang.thuan], 0);
    expect(bai.nhanThuanNhat, 'Đỡ nhất');
    expect(bai.thuanNhat, contains('Thuận nhưng vướng'));
  });

  test('năm nhuận 2025: 13 thẻ, nhuận chung cung, dàn ý vẫn đạt', () {
    final chart = TuViEngine.lap(
      _inp(1991, 9, 10, 2, GioiTinh.nam, namXem: 2025),
    );
    final bai = TuViLuanSauOffline.dung(chart, homNay: DateTime(2025, 12, 15));
    expect(bai.loiKiem, isEmpty, reason: '${bai.loiKiem}');
    expect(bai.thang.length, 13);
    final nhuan = bai.thang.where((t) => t.hoSo.laThangNhuan).single;
    expect(nhuan.hoSo.thang, 6);
    final chinh = bai.thang.firstWhere(
      (t) => t.hoSo.thang == 6 && !t.hoSo.laThangNhuan,
    );
    expect(nhuan.hoSo.tenCung, chinh.hoSo.tenCung);
    expect(nhuan.hoSo.nhan, chinh.hoSo.nhan);
    expect(bai.soChuLop2, inInclusiveRange(650, 950));
  });

  test('năm xem trùng năm sinh: không lưu hóa vẫn đủ bài', () {
    final chart = TuViEngine.lap(
      _inp(1990, 5, 12, 8, GioiTinh.nam, namXem: 1990),
    );
    final bai = TuViLuanSauOffline.dung(chart, homNay: moc2026);
    expect(bai.loiKiem, isEmpty, reason: '${bai.loiKiem}');
    expect(bai.lop2.length, inInclusiveRange(10, 14));
    expect(
      bai.soChuLop2,
      inInclusiveRange(650, 950),
      reason: '${bai.soChuLop2}',
    );
    expect(bai.doanLuanNam.join(' '), contains('trùng năm sinh'));
  });

  test('gộp văn AI: đạt thay, thiếu giữ offline, lớp 1 không đổi', () {
    final chart = TuViEngine.lap(boMauVang.first.$2);
    final bai = TuViLuanSauOffline.dung(chart, homNay: moc2026);
    final khoaThang = bai.danY.thangNoiBat.keys.first;
    final ai = KetQuaAiLuanSau(
      lop2: [
        NhanDinhAiLuanSau(
          ma: bai.lop2.first.ma,
          maCanCu: bai.lop2.first.danY.maCanCu,
          noiDung: 'Bản AI diễn đạt lại nhận định đầu tiên của năm.',
        ),
      ],
      thangNoiBat: {
        khoaThang: [
          NhanDinhAiLuanSau(
            ma: bai.danY.thangNoiBat[khoaThang]!.first.ma,
            maCanCu: bai.danY.thangNoiBat[khoaThang]!.first.maCanCu,
            noiDung: 'Bản AI diễn đạt lại mở đầu tháng nổi bật.',
          ),
        ],
      },
      soRequestDaGui: 2,
      tokenVaoUocTinh: 1000,
      tokenRaDaCap: 4800,
    );
    final gop = bai.voiVanAi(ai);
    expect(gop.lop2.first.noiDung, contains('Bản AI'));
    expect(gop.lop2[1].noiDung, bai.lop2[1].noiDung);
    expect(gop.doanNhinNhanh, bai.doanNhinNhanh);
    final thangGop = gop.thang.firstWhere(
      (t) =>
          t.nhanDinh.isNotEmpty && t.nhanDinh.first.noiDung.contains('Bản AI'),
    );
    expect(thangGop.noiDung, contains('Bản AI'));
    expect(gop.thangAiRoiKhuon, isEmpty);
  });

  // Phản ví dụ chặn C5 vòng 2 (15/12/2026): 4 tháng nổi bật
  // AI mở cùng một mẫu từng đạt validator từng nhóm 4/4, bài
  // hiển thị vượt cấm cứng mẫu mở quá 2 lần/bài. Sau gộp phải
  // kiểm khuôn trên 12 thẻ hiển thị và rơi offline tháng AI
  // gây vượt.
  test('C5: 4 tháng AI cùng mẫu mở — gộp xong khuôn ≤2, tháng gây '
      'vượt rơi offline', () {
    BaiLuanSauOffline? bai4;
    for (final (_, input) in boMauVang) {
      final bai = TuViLuanSauOffline.dung(
        TuViEngine.lap(input),
        homNay: moc2026,
      );
      if (bai.danY.thangNoiBat.length == 4) {
        bai4 = bai;
        break;
      }
    }
    expect(bai4, isNotNull, reason: 'cần lá mẫu có 4 tháng nổi bật');
    final bai = bai4!;
    expect(bai.loiKiem, isEmpty, reason: '${bai.loiKiem}');

    KetQuaAiLuanSau aiCungMau(BaiLuanSauOffline b) => KetQuaAiLuanSau(
      lop2: const [],
      thangNoiBat: {
        for (final e in b.danY.thangNoiBat.entries)
          e.key: [
            for (var i = 0; i < e.value.length; i++)
              NhanDinhAiLuanSau(
                ma: e.value[i].ma,
                maCanCu: e.value[i].maCanCu,
                noiDung: i == 0
                    ? 'Tháng ${int.parse(e.key.substring(1))} âm lịch, '
                          'cung tháng vào Quan Lộc, mặt công việc có '
                          'xu hướng rõ hơn thường lệ.'
                    : 'Phần diễn đạt lại giữ đúng căn cứ của nhận '
                          'định này trong tháng.',
              ),
          ],
      },
      soRequestDaGui: 2,
      tokenVaoUocTinh: 1000,
      tokenRaDaCap: 2400,
    );

    // Trước gộp, chính 4 câu mở AI đã vượt khuôn.
    expect(
      ValidatorLuanSau.kiemKhuonMoThang([
        for (final muc in aiCungMau(bai).thangNoiBat.values) muc.first.noiDung,
      ]),
      isNotEmpty,
    );

    final gop = bai.voiVanAi(aiCungMau(bai));
    // Bài hiển thị 12 thẻ đạt khuôn; ít nhất 2 trong 4 tháng
    // AI cùng mẫu phải rơi offline (giữ tối đa 2 lần mẫu).
    expect(
      ValidatorLuanSau.kiemKhuonMoThang([
        for (final t in gop.thang)
          if (!t.hoSo.laThangNhuan) t.noiDung,
      ]),
      isEmpty,
    );
    expect(gop.thangAiRoiKhuon.length, greaterThanOrEqualTo(2));
    for (var i = 0; i < bai.thang.length; i++) {
      final goc = bai.thang[i];
      if (gop.thangAiRoiKhuon.contains(goc.hoSo.thang) &&
          goc.nhanDinh.isNotEmpty) {
        // Tháng rơi khuôn hiện nguyên văn offline.
        expect(gop.thang[i].noiDung, goc.noiDung);
      }
      if (goc.nhanDinh.isEmpty) {
        // Tháng thường không đổi.
        expect(gop.thang[i].noiDung, goc.noiDung);
      }
    }
    // Tháng AI còn giữ vẫn là văn AI, không rơi toàn bộ.
    final thangAiConGiu = gop.thang.where(
      (t) => t.noiDung.contains('cung tháng vào Quan Lộc'),
    );
    expect(thangAiConGiu.length, inInclusiveRange(1, 2));

    // Năm nhuận: thẻ nhuận không tính khuôn, không đổi văn.
    final baiNhuan = TuViLuanSauOffline.dung(
      TuViEngine.lap(_inp(1991, 9, 10, 2, GioiTinh.nam, namXem: 2025)),
      homNay: DateTime(2025, 12, 15),
    );
    expect(baiNhuan.thang.length, 13);
    final gopNhuan = baiNhuan.voiVanAi(aiCungMau(baiNhuan));
    expect(
      ValidatorLuanSau.kiemKhuonMoThang([
        for (final t in gopNhuan.thang)
          if (!t.hoSo.laThangNhuan) t.noiDung,
      ]),
      isEmpty,
    );
    final nhuanGoc = baiNhuan.thang.firstWhere((t) => t.hoSo.laThangNhuan);
    final nhuanGop = gopNhuan.thang.firstWhere((t) => t.hoSo.laThangNhuan);
    expect(nhuanGop.noiDung, nhuanGoc.noiDung);
  });
}
