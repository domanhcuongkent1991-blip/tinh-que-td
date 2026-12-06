import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';

void main() {
  test('bảng tên cơ bản', () {
    expect(tenCan.length, 10);
    expect(tenChi.length, 12);
    expect(tenCung.first, 'Mệnh');
    expect(tenCung.last, 'Phụ Mẫu');
    expect(tenCung.length, 12);
    expect(tenCan.first, 'Giáp');
    expect(tenCan.last, 'Quý');
    expect(tenChi.first, 'Tý');
    expect(tenChi.last, 'Hợi');
  });

  test('viết tắt thiên can', () {
    expect(vietTatCan('Giáp'), 'G');
    expect(vietTatCan('Quý'), 'Q');
    expect(vietTatCan('Bính'), 'B');
    expect(vietTatCan('Canh'), 'C');
    expect(vietTatCan('Tân'), 'T');
  });

  test('chữ viết tắt độ sáng', () {
    expect(chuDoSong(DoSong.mieu), 'M');
    expect(chuDoSong(DoSong.vuong), 'V');
    expect(chuDoSong(DoSong.dac), 'Đ');
    expect(chuDoSong(DoSong.binh), 'B');
    expect(chuDoSong(DoSong.ham), 'H');
  });

  test('tên 5 cục', () {
    expect(tenCuc(2), 'Thủy Nhị Cục');
    expect(tenCuc(3), 'Mộc Tam Cục');
    expect(tenCuc(4), 'Kim Tứ Cục');
    expect(tenCuc(5), 'Thổ Ngũ Cục');
    expect(tenCuc(6), 'Hỏa Lục Cục');
  });

  test('tên tứ hóa', () {
    expect(tenTuHoa.length, 4);
    expect(tenTuHoa.first, 'Hóa Lộc');
    expect(tenTuHoa.last, 'Hóa Kỵ');
  });

  test('bảng tên sao có đủ 14 chính tinh', () {
    const chinhTinh = [
      'ziwei',
      'tianji',
      'taiyang',
      'wuqu',
      'tiantong',
      'lianzhen',
      'tianfu',
      'taiyin',
      'tanlang',
      'jumen',
      'tianxiang',
      'tianliang',
      'qisha',
      'pojun',
    ];
    for (final k in chinhTinh) {
      expect(tenSao.containsKey(k), isTrue, reason: 'thiếu $k');
    }
    expect(tenSao['ziwei'], 'Tử Vi');
    expect(tenSao['pojun'], 'Phá Quân');
  });
}
