import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/data/king_wen_map.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';

void main() {
  group('Bảng quái Tiên Thiên — 8 dòng đủ (phản biện 5b)', () {
    test('số Tiên Thiên → bits bottom→top', () {
      expect(MaiHoa.quaiBits[1], [1, 1, 1]); // Càn
      expect(MaiHoa.quaiBits[2], [1, 1, 0]); // Đoài
      expect(MaiHoa.quaiBits[3], [1, 0, 1]); // Ly
      expect(MaiHoa.quaiBits[4], [1, 0, 0]); // Chấn
      expect(MaiHoa.quaiBits[5], [0, 1, 1]); // Tốn
      expect(MaiHoa.quaiBits[6], [0, 1, 0]); // Khảm
      expect(MaiHoa.quaiBits[7], [0, 0, 1]); // Cấn
      expect(MaiHoa.quaiBits[8], [0, 0, 0]); // Khôn
    });
  });

  group('MaiHoa.calc', () {
    test('Ví dụ chuẩn: (6,8,3,6) → Độn 33 hào 5 → Lữ 56', () {
      final kq = MaiHoa.calc(const MaiHoaInput(
          yearChiIndex: 6, month: 8, day: 3, hourChiIndex: 6));
      expect(kq.quaiThuong, 1); // (6+8+3)%8 = 1 Càn
      expect(kq.quaiHa, 7); // (6+8+3+6)%8 = 7 Cấn
      expect(kq.haoDong, 5); // 23%6 = 5
      expect(kq.kingWenGoc, 33);
      expect(kq.binaryGoc, [0, 0, 1, 1, 1, 1]);
      expect(kq.kingWenBien, 56);
      expect(kq.binaryBien, [0, 0, 1, 1, 0, 1]);
    });

    test('Dư 0 → lấy chính số chia: quái 8 (Khôn), hào 6', () {
      final kq = MaiHoa.calc(const MaiHoaInput(
          yearChiIndex: 8, month: 8, day: 8, hourChiIndex: 8));
      expect(kq.quaiThuong, 8);
      expect(kq.quaiHa, 8);
      final kq2 = MaiHoa.calc(const MaiHoaInput(
          yearChiIndex: 8, month: 8, day: 8, hourChiIndex: 12));
      expect(kq2.haoDong, 6);
    });

    test('kingWenByBinary ghim 3 dòng từ nhatnguyet', () {
      expect(kingWenByBinary['111111'], 1);
      expect(kingWenByBinary['000000'], 2);
      expect(kingWenByBinary['101010'], 63); // Ký Tế = Ly + Khảm (b->t)
    });
  });
}
