import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kymon/model/kymon_model.dart';

import 'kymon_ban_mau.dart';

void main() {
  test('round-trip JSON: 9 cung, 4 trụ, nhãn trực phù/sử', () {
    final ban = banMau();
    final khoiPhuc = KyMonBan.fromJson(ban.toJson());
    expect(khoiPhuc, isNotNull);
    final b = khoiPhuc!;
    expect(b.cuc, 5);
    expect(b.amDan, isTrue);
    expect(b.tiet, TietKhi.tieuTuyet);
    expect(b.nguyen, Nguyen.thuong);
    expect(b.cungTrucPhu, 9);
    expect(b.cungGio, 2);
    expect(b.cungTrucSu, 2);
    expect(b.trucPhuTinh, isNull, reason: 'B1: trang ghi Thiên Ấn');
    expect(b.trucSuMon, BatMon.canh);
    expect(b.canGiua, ThienCan.mau);
    expect(b.truNam.can, ThienCan.binh);
    expect(b.truNam.chi, 6, reason: 'Bính Ngọ');
    expect(b.truThang.can, ThienCan.ky);
    expect(b.truThang.chi, 11, reason: 'Kỷ Hợi');
    expect(b.truNgay.can, ThienCan.quy);
    expect(b.truNgay.chi, 1);
    expect(b.truGio.can, ThienCan.tan);
    expect(b.khongVong, const [
      [2, 3],
      [4, 5],
      [2, 3],
      [0, 1],
    ]);
    expect(b.cung.length, 9);
    final cung2 = b.cungTheoSo(2)!;
    expect(cung2.than, BatThan.trucPhu);
    expect(cung2.monThienBan, BatMon.canh);
    expect(cung2.canThienBan, ThienCan.quy);
    expect(cung2.tinhThienBan, CuuTinh.thienAnh);
    expect(cung2.canDiaBan, ThienCan.tan);
    expect(cung2.tinhDiaBan, CuuTinh.thienNhue);
    expect(cung2.monDiaBan, BatMon.tu);
    expect(b.cungTheoSo(7)!.canGiuaGui, ThienCan.mau);
    expect(b.cungTheoSo(7)!.coThienCam, isTrue);
    expect(b.cungTheoSo(10), isNull);
    expect(b.input.nhomViec, 'Công việc');
    expect(b.input.moTaViec, 'Có nên nhận việc mới không?');
  });

  test('fromJson: JSON hỏng / thiếu trường → null, không ném', () {
    expect(KyMonBan.fromJson(null), isNull);
    expect(KyMonBan.fromJson({}), isNull);
    expect(KyMonBan.fromJson('chuoi'), isNull);
    expect(KyMonBan.fromJson({'cuc': 5}), isNull);
    final thieuCung = banMau().toJson()..remove('cung');
    expect(KyMonBan.fromJson(thieuCung), isNull);
    final saiCung = banMau().toJson()
      ..['cung'] = (banMau().toJson()['cung'] as List).sublist(0, 8);
    expect(KyMonBan.fromJson(saiCung), isNull);
  });

  test('fromJson chịu được trường null kiểu B3/B4 (ảnh không đọc được)', () {
    final json = banMau().toJson();
    (json['cung'] as List)[5]['canThienBan'] = null;
    json['trucPhuTinh'] = null;
    final b = KyMonBan.fromJson(json);
    expect(b, isNotNull);
    expect(b!.cungTheoSo(6)!.canThienBan, isNull);
  });

  test('KyMonInput round-trip, thiếu trường thì mặc định rỗng', () {
    final input = KyMonInput(
      thoiDiem: DateTime(2026, 12, 5, 18, 18),
      nhomViec: 'Tài chính',
      moTaViec: 'Có nên đầu tư không?',
    );
    final khoiPhuc = KyMonInput.fromJson(input.toJson());
    expect(khoiPhuc, isNotNull);
    expect(khoiPhuc!.thoiDiem, input.thoiDiem);
    expect(khoiPhuc.nhomViec, 'Tài chính');
    expect(khoiPhuc.moTaViec, 'Có nên đầu tư không?');
    expect(KyMonInput.fromJson({'thoiDiem': 'không phải ngày'}), isNull);
    final thieu = KyMonInput.fromJson({
      'thoiDiem': '2026-12-05T18:18:00.000',
    });
    expect(thieu!.nhomViec, '');
    expect(thieu.moTaViec, '');
  });
}
