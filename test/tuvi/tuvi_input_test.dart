import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  group('TuViInput', () {
    test('dương lịch → thoiDiemDuong đúng', () {
      final i = TuViInput(
        ngay: 8,
        thang: 8,
        nam: 2008,
        gio: 10,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        namXem: 2026,
      );
      expect(i.thoiDiemDuong, DateTime(2008, 8, 8, 10, 30));
    });

    test('âm lịch 8/7/2008 → dương lịch 08/08/2008', () {
      final i = TuViInput(
        ngay: 8,
        thang: 7,
        nam: 2008,
        gio: 10,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        laAmLich: true,
      );
      expect(i.thoiDiemDuong, DateTime(2008, 8, 8, 10, 30));
    });

    test('âm lịch tháng nhận → năm xem mặc định là năm hiện tại', () {
      final i = TuViInput(
        ngay: 8,
        thang: 7,
        nam: 2008,
        gio: 10,
        phut: 30,
        gioiTinh: GioiTinh.nam,
        laAmLich: true,
      );
      expect(i.namXem, DateTime.now().year);
    });

    test('ngày âm lịch không có: 30/2/2026 → ArgumentError', () {
      expect(
        () => TuViInput(
          ngay: 30,
          thang: 2,
          nam: 2026,
          gio: 10,
          phut: 0,
          gioiTinh: GioiTinh.nam,
          laAmLich: true,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('Ngày âm lịch không hợp lệ'),
          ),
        ),
      );
    });

    test('ngoài dải 1900–2199 → ArgumentError', () {
      for (final nam in [1899, 2200]) {
        expect(
          () => TuViInput(
            ngay: 1,
            thang: 1,
            nam: nam,
            gio: 10,
            phut: 0,
            gioiTinh: GioiTinh.nam,
          ),
          throwsA(isA<ArgumentError>()),
          reason: 'năm $nam',
        );
      }
    });

    test('năm xem nhỏ hơn năm sinh → ArgumentError', () {
      expect(
        () => TuViInput(
          ngay: 8,
          thang: 8,
          nam: 2008,
          gio: 10,
          phut: 0,
          gioiTinh: GioiTinh.nam,
          namXem: 2007,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('Năm xem phải từ năm sinh trở đi'),
          ),
        ),
      );
    });

    test('giờ 23:30 giữ nguyên ngày dương đã nhập', () {
      final i = TuViInput(
        ngay: 5,
        thang: 12,
        nam: 2026,
        gio: 23,
        phut: 30,
        gioiTinh: GioiTinh.nam,
      );
      expect(i.thoiDiemDuong.hour, 23);
      expect(i.thoiDiemDuong.day, 5);
    });

    test('giờ/phút không hợp lệ → ArgumentError', () {
      expect(
        () => TuViInput(
          ngay: 1,
          thang: 1,
          nam: 2000,
          gio: 25,
          phut: 0,
          gioiTinh: GioiTinh.nam,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => TuViInput(
          ngay: 1,
          thang: 1,
          nam: 2000,
          gio: 10,
          phut: 60,
          gioiTinh: GioiTinh.nam,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('toJson/fromJson vòng tròn', () {
      final i = TuViInput(
        ngay: 8,
        thang: 8,
        nam: 2008,
        gio: 10,
        phut: 30,
        gioiTinh: GioiTinh.nu,
        namXem: 2026,
        hoTen: 'Nguyễn Văn A',
      );
      final j = TuViInput.fromJson(i.toJson());
      expect(j.ngay, i.ngay);
      expect(j.thang, i.thang);
      expect(j.nam, i.nam);
      expect(j.gio, i.gio);
      expect(j.phut, i.phut);
      expect(j.gioiTinh, i.gioiTinh);
      expect(j.laAmLich, i.laAmLich);
      expect(j.thangNhuan, i.thangNhuan);
      expect(j.hoTen, i.hoTen);
      expect(j.namXem, 2026);
    });
  });
}
