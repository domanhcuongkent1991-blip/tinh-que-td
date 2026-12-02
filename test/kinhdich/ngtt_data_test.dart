import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';

int _demChars(List<NgttTang> tangs) =>
    tangs.fold(0, (s, t) => s + t.doan.fold(0, (a, d) => a + d.length));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NgttLoader', () {
    test('nạp đủ 64 quẻ, mỗi quẻ có đúng số hào', () async {
      for (var kw = 1; kw <= 64; kw++) {
        final q = await NgttLoader.load(kw);
        expect(q, isNotNull, reason: 'quẻ $kw');
        expect(q!.kingWen, kw);
        final nCo = q.hao.map((h) => h.n).toList()..sort();
        if (kw == 1) {
          expect(nCo, [1, 2, 3, 4, 5, 6, 7]);
        } else if (kw == 2) {
          expect(nCo, [1, 2, 3, 4, 5, 6, 8]);
        } else {
          expect(nCo, [1, 2, 3, 4, 5, 6]);
        }
      }
    });

    test('mọi lời hào khác rỗng và KHÔNG còn tiền tố', () async {
      // Regex bao trọn cả typo "Háo ..." và "Dụng/dụng ..." trong nguồn.
      final coTienTo = RegExp(r'^(Hào|Háo|Dụng|dụng)\s');
      for (var kw = 1; kw <= 64; kw++) {
        final q = (await NgttLoader.load(kw))!;
        for (final h in q.hao) {
          expect(h.dichNghia.trim(), isNotEmpty, reason: 'quẻ $kw hào ${h.n}');
          expect(h.dichNghia, isNot(matches(coTienTo)),
              reason: 'quẻ $kw hào ${h.n} còn tiền tố: "${h.dichNghia}"');
        }
      }
    });

    test('tổng 386 hào; quẻ 1 Dụng cửu (n=7), quẻ 2 Dụng lục (n=8)', () async {
      var tong = 0;
      for (var kw = 1; kw <= 64; kw++) {
        final q = (await NgttLoader.load(kw))!;
        tong += q.hao.length;
        final dung = q.hao.where((h) => h.n > 6).toList();
        if (kw == 1) {
          expect(dung.single.n, 7);
          expect(dung.single.ten, 'Dụng cửu');
        }
        if (kw == 2) {
          expect(dung.single.n, 8);
          expect(dung.single.ten, 'Dụng lục');
        }
        if (kw != 1 && kw != 2) expect(dung, isEmpty);
      }
      expect(tong, 386);
    });

    test('KHÔNG mất prose: tổng ký tự prose == 798.332', () async {
      // Đếm mọi đoạn prose trong mọi tầng của cả 64 quẻ.
      var tong = 0;
      for (var kw = 1; kw <= 64; kw++) {
        final q = (await NgttLoader.load(kw))!;
        tong += _demChars(q.thoanTuProse);
        tong += _demChars(q.giaiNghiaQue);
        tong += _demChars(q.tuongTruyen.prose);
        for (final m in q.thoanTruyen) {
          tong += _demChars(m.prose);
        }
        for (final m in q.vanNgon) {
          tong += _demChars(m.prose);
        }
        for (final h in q.hao) {
          tong += _demChars(h.nghia);
          tong += _demChars(h.tuongHao.prose);
        }
      }
      expect(tong, 798332);
    });

    test('có tầng KHÔNG phải 3 tầng chuẩn (commentator)', () async {
      // Quẻ 1 hào 3 có Họ Vương; quẻ 59 hào 3 có Lời bàn của Chu Hy.
      final q1 = (await NgttLoader.load(1))!;
      final ten1 = q1.hao.firstWhere((h) => h.n == 3).nghia.map((t) => t.ten);
      expect(ten1, contains('Họ Vương'));

      final q59 = (await NgttLoader.load(59))!;
      final ten59 = q59.hao.firstWhere((h) => h.n == 3).nghia.map((t) => t.ten);
      expect(ten59, contains('Chu Hy'));
    });

    test('tên quẻ + thoán từ không rỗng; quẻ 1 = Kiền', () async {
      for (var kw = 1; kw <= 64; kw++) {
        final q = (await NgttLoader.load(kw))!;
        expect(q.ten.trim(), isNotEmpty, reason: 'quẻ $kw');
        expect(q.thoanTu.trim(), isNotEmpty, reason: 'quẻ $kw');
      }
      final q1 = (await NgttLoader.load(1))!;
      expect(q1.ten, 'Kiền');
    });
  });
}
