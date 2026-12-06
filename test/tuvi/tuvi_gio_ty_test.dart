import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Giờ Tý — lối Việt: 23:00–23:59 **KHÔNG** đổi sang ngày hôm sau.
///
/// Trang mẫu chưa kiểm giờ Tý muộn — chuẩn theo nhatnguyet (lối Việt):
/// `RatHourMode.currentDay` trong `ziwei_core`.
///
/// Kỳ vọng lấy từ fixture `tuvi_nhatnguyet_12ca.json`:
/// - `ty-khuya-2330`: 05/12/2026 23:30 → ngày âm 27/10/2026, Mệnh Hợi (11),
///   Tử Vi ở Tuất (10), can năm Bính Ngọ.
/// - `ty-som-0030`: 06/12/2026 00:30 → ngày âm 28/10/2026, Mệnh Hợi (11),
///   Tử Vi ở Sửu (1), can năm Bính Ngọ.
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

  test('23:30 ngày 05/12/2026: giữ ngày 27 âm, tháng 10, Mệnh Hợi', () {
    final chart = lap(5, 23, 30);
    expect(chart.ngayAm, 27);
    expect(chart.thangAm, 10);
    expect(chart.namAm, 2026);
    expect(chart.cungMenh, 11); // Hợi
    expect(chart.cungThan, 11);
    expect(viTriTinh('Tử Vi', chart), 10); // Tuất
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

  test('giờ Tý 23:30 và 00:30 là hai ngày khác nhau, cùng giờ chi Tý', () {
    final khuya = lap(5, 23, 30);
    final som = lap(6, 0, 30);
    expect(khuya.truGio.chi, 0); // Tý
    expect(som.truGio.chi, 0); // Tý
    expect(khuya.ngayAm, som.ngayAm - 1);
  });
}
