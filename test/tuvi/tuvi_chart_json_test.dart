import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';

/// Lá chuẩn: 08/08/2008 10:30 NAM, năm xem 2026 — theo spec mục 8.1 và
/// fixture nhatnguyet (`anh-mau-nam`).
TuViChart _laChuan() => TuViChart(
      input: TuViInput(
        ngay: 8,
        thang: 8,
        nam: 2008,
        gio: 10,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      ),
      ngayAm: 8,
      thangAm: 7,
      namAm: 2008,
      thangNhuanAm: false,
      duongNam: true,
      cuc: 2,
      tenCuc: 'Thủy Nhị Cục',
      napAmBanMenh: 'Tích Lịch Hỏa',
      chuMenh: 'Thiên Đồng',
      chuThan: 'Thiên Lương',
      cungMenh: 3,
      cungThan: 1,
      namXem: 2026,
      tuoi: 19,
      truNam: (can: 4, chi: 0),
      truThang: (can: 6, chi: 8),
      truNgay: (can: 6, chi: 4),
      truGio: (can: 7, chi: 5),
      cung: List.generate(12, (chi) {
        return TuViCung(
          chi: chi,
          chiCung: (3 - chi + 12) % 12,
          can: chi % 10,
          laThan: chi == 1,
          tuanTrung: chi == 8 || chi == 9,
          trietLo: chi == 0 || chi == 1,
          tuoiBatDauDaiVan: chi == 4 ? 12 : null,
          sao: chi == 4
              ? const [
                  TuViSao(
                    ten: 'Tử Vi',
                    loai: LoaiSao.chinhTinh,
                    doSong: DoSong.mieu,
                  ),
                  TuViSao(
                    ten: 'Hữu Bật',
                    loai: LoaiSao.phuTinh,
                    tuHoa: {TuHoa.khoa},
                  ),
                  TuViSao(
                    ten: 'Thiên Cơ',
                    loai: LoaiSao.chinhTinh,
                    doSong: DoSong.dac,
                    tuHoa: {TuHoa.ky},
                  ),
                ]
              : const [],
        );
      }),
      daiVan: List.generate(12, (i) {
        return DaiVan(
          chi: (3 + i) % 12,
          tuoiBatDau: 2 + i * 10,
          tuoiKetThuc: 11 + i * 10,
        );
      }),
      daiVanHienTai: DaiVan(chi: 4, tuoiBatDau: 12, tuoiKetThuc: 21),
      tuHoaLuu: const {
        'Thiên Đồng': TuHoa.loc,
        'Thiên Cơ': TuHoa.quyen,
        'Văn Xương': TuHoa.khoa,
        'Liêm Trinh': TuHoa.ky,
      },
    );

void main() {
  group('TuViChart JSON', () {
    test('toJson → fromJson giữ nguyên 12 cung', () {
      final c = _laChuan();
      final j = TuViChart.fromJson(c.toJson());
      expect(j.cung.length, 12);
      for (var i = 0; i < 12; i++) {
        expect(j.cung[i].chi, c.cung[i].chi);
        expect(j.cung[i].chiCung, c.cung[i].chiCung);
        expect(j.cung[i].can, c.cung[i].can);
        expect(j.cung[i].laThan, c.cung[i].laThan);
        expect(j.cung[i].tuanTrung, c.cung[i].tuanTrung);
        expect(j.cung[i].trietLo, c.cung[i].trietLo);
        expect(j.cung[i].tuoiBatDauDaiVan, c.cung[i].tuoiBatDauDaiVan);
        expect(j.cung[i].sao.length, c.cung[i].sao.length);
      }
    });

    test('toJson → fromJson giữ nguyên sao, độ sáng, tứ hóa', () {
      final c = _laChuan();
      final j = TuViChart.fromJson(c.toJson());
      final a = c.cung[4].sao;
      final b = j.cung[4].sao;
      expect(b.map((s) => s.ten), a.map((s) => s.ten));
      expect(b[0].doSong, a[0].doSong);
      expect(b[1].tuHoa, a[1].tuHoa);
      expect(b[2].tuHoa, a[2].tuHoa);
      expect(b[0].loai, LoaiSao.chinhTinh);
    });

    test('toJson → fromJson giữ nguyên 4 trụ và 12 đại vận', () {
      final c = _laChuan();
      final j = TuViChart.fromJson(c.toJson());
      expect(j.truNam.can, c.truNam.can);
      expect(j.truNam.chi, c.truNam.chi);
      expect(j.truThang.can, c.truThang.can);
      expect(j.truThang.chi, c.truThang.chi);
      expect(j.truNgay.can, c.truNgay.can);
      expect(j.truNgay.chi, c.truNgay.chi);
      expect(j.truGio.can, c.truGio.can);
      expect(j.truGio.chi, c.truGio.chi);
      expect(j.daiVan.length, 12);
      for (var i = 0; i < 12; i++) {
        expect(j.daiVan[i].chi, c.daiVan[i].chi);
        expect(j.daiVan[i].tuoiBatDau, c.daiVan[i].tuoiBatDau);
        expect(j.daiVan[i].tuoiKetThuc, c.daiVan[i].tuoiKetThuc);
      }
    });

    test('toJson → fromJson giữ nguyên đại vận hiện tại và tứ hóa lưu', () {
      final c = _laChuan();
      final j = TuViChart.fromJson(c.toJson());
      expect(j.daiVanHienTai, isNotNull);
      expect(j.daiVanHienTai!.chi, c.daiVanHienTai!.chi);
      expect(j.daiVanHienTai!.tuoiBatDau, c.daiVanHienTai!.tuoiBatDau);
      expect(j.daiVanHienTai!.tuoiKetThuc, c.daiVanHienTai!.tuoiKetThuc);
      expect(j.tuHoaLuu.length, 4);
      expect(j.tuHoaLuu['Thiên Đồng'], TuHoa.loc);
      expect(j.tuHoaLuu['Thiên Cơ'], TuHoa.quyen);
      expect(j.tuHoaLuu['Văn Xương'], TuHoa.khoa);
      expect(j.tuHoaLuu['Liêm Trinh'], TuHoa.ky);
    });

    test('toJson → fromJson giữ nguyên thông tin cung Mệnh/Thân và input', () {
      final c = _laChuan();
      final j = TuViChart.fromJson(c.toJson());
      expect(j.cungMenh, c.cungMenh);
      expect(j.cungThan, c.cungThan);
      expect(j.cuc, c.cuc);
      expect(j.tenCuc, c.tenCuc);
      expect(j.napAmBanMenh, c.napAmBanMenh);
      expect(j.chuMenh, c.chuMenh);
      expect(j.chuThan, c.chuThan);
      expect(j.tuoi, c.tuoi);
      expect(j.input.gioiTinh, GioiTinh.nam);
      expect(j.input.namXem, 2026);
    });
  });
}
