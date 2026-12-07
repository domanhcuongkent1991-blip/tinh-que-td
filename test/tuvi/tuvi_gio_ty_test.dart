import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Giờ Tý — quy ước chốt 2026-12-07: 23:00–23:59 **MỞ NGÀY MỚI**
/// (`RatHourMode.nextDay`), khớp tuvivietnam.vn (ảnh lá 05/12/2026 23:30:
/// ngày âm 28/10, Mệnh Hợi, cục 3, trụ ngày Giáp Dần giữ theo dương lịch
/// sinh). Can-chi ngày/giờ vẫn tính theo dương lịch sinh.
///
/// Kỳ vọng:
/// - `ty-khuya-2330`: 05/12/2026 23:30 → ngày âm 28/10/2026, Mệnh Hợi (11),
///   Tử Vi ở Sửu (1), can năm Bính Ngọ.
/// - `ty-som-0030`: 06/12/2026 00:30 → cùng ngày âm 28/10/2026 (tý khuya
///   đêm 05/12 == ngày 06/12), Tử Vi ở Sửu (1).
void main() {
  TuViChart lap(int ngay, int gio, int phut) => TuViEngine.lap(TuViInput(
        ngay: ngay,
        thang: 12,
        nam: 2026,
        gio: gio,
        phut: phut,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      ));

  int viTriTinh(String ten, TuViChart chart) {
    for (final c in chart.cung) {
      if (c.sao.any((s) => s.ten == ten)) return c.chi;
    }
    return -1;
  }

  test('23:30 ngày 05/12/2026: mở ngày mới — ngày âm 28, tháng 10, Mệnh Hợi', () {
    final chart = lap(5, 23, 30);
    expect(chart.ngayAm, 28); // 27+1: ngày Tý mở ngày mới
    expect(chart.thangAm, 10);
    expect(chart.namAm, 2026);
    expect(chart.cungMenh, 11); // Hợi
    expect(chart.cungThan, 11);
    expect(viTriTinh('Tử Vi', chart), 1); // Sửu (khớp lá tuvivietnam 23:30)
    expect(chart.truNgay.can, 0); // Giáp Dần — trụ ngày giữ theo dương lịch sinh
    expect(chart.truNgay.chi, 2);
    expect(chart.truNam.can, 2); // Bính
    expect(chart.truNam.chi, 6); // Ngọ
  });

  test('00:30 ngày 06/12/2026: ngày âm 28, tháng 10, Mệnh Hợi', () {
    final chart = lap(6, 0, 30);
    expect(chart.ngayAm, 28);
    expect(chart.thangAm, 10);
    expect(chart.namAm, 2026);
    expect(chart.cungMenh, 11); // Hợi
    expect(chart.cungThan, 11);
    expect(viTriTinh('Tử Vi', chart), 1); // Sửu
    expect(chart.truNam.can, 2); // Bính
    expect(chart.truNam.chi, 6); // Ngọ
  });

  test('tý khuya 23:30 đêm 05/12 == ngày 06/12; trước 23:00 vẫn ngày cũ', () {
    final khuya = lap(5, 23, 30);
    final som = lap(6, 0, 30);
    final truoc = lap(5, 22, 30);
    expect(khuya.truGio.chi, 0); // Tý
    expect(som.truGio.chi, 0); // Tý
    expect(khuya.ngayAm, som.ngayAm); // cùng 28/10
    expect(truoc.ngayAm, khuya.ngayAm - 1); // 22:30 vẫn ngày 27/10
  });
}
