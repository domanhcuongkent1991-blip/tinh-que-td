import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/quy_tac_viet.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Bảng độ sáng tứ hóa đầy đủ 48 ô (4 hóa × 12 chi) quan sát trực tiếp
/// trên tuvivietnam.vn 12/12/2026: 8 ô từ lá 12/12/2026 + lá mẫu
/// 10/9/1991, 40 ô từ 12 lá đối chiếu (lá 7–12 lập lại chụp ảnh đối
/// chiếu chi góc ô). Tổng 56 quan sát, không mâu thuẫn.
/// Căn cứ: docs/nghien-cuu/doi-chieu-do-sang-tu-hoa-ket-qua-web.md,
/// docs/nghien-cuu/doi-chieu-do-sang-tu-hoa-phan-tich.md,
/// docs/nghien-cuu/bang-do-sang-tu-hoa.md.
void main() {
  // Bảng ghim theo Tý…Hợi; chữ: H Hãm, Đ Đắc, V Vượng, B Bình.
  const bangGhim = <TuHoa, List<DoSong>>{
    TuHoa.loc: [
      DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.binh,
      DoSong.vuong, DoSong.dac, DoSong.ham, DoSong.binh,
      DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.ham,
    ],
    TuHoa.quyen: [
      DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.vuong,
      DoSong.binh, DoSong.binh, DoSong.binh, DoSong.vuong,
      DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.binh,
    ],
    TuHoa.khoa: [
      DoSong.binh, DoSong.dac, DoSong.vuong, DoSong.vuong,
      DoSong.vuong, DoSong.dac, DoSong.dac, DoSong.vuong,
      DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.binh,
    ],
    TuHoa.ky: [
      DoSong.ham, DoSong.dac, DoSong.ham, DoSong.ham,
      DoSong.dac, DoSong.ham, DoSong.ham, DoSong.dac,
      DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham,
    ],
  };

  test('ghim đủ 48 ô độ sáng tứ hóa', () {
    var soO = 0;
    for (final hoa in TuHoa.values) {
      for (var chi = 0; chi < 12; chi++) {
        expect(
          QuyTacViet.doSongTuHoa(hoa, chi),
          bangGhim[hoa]![chi],
          reason: '$hoa tại chi $chi',
        );
        soO++;
      }
    }
    expect(soO, 48);
  });

  test('chi ngoài 0–11 thì lỗi rõ, không tự quấn', () {
    expect(() => QuyTacViet.doSongTuHoa(TuHoa.loc, -1), throwsRangeError);
    expect(() => QuyTacViet.doSongTuHoa(TuHoa.loc, 12), throwsRangeError);
  });

  test('JSON roundtrip giữ độ sáng tứ hóa gồm mức Bình', () {
    const sao = TuViSao(
      ten: 'Tham Lang',
      loai: LoaiSao.chinhTinh,
      tuHoa: {TuHoa.loc},
      doSongTuHoa: {TuHoa.loc: DoSong.binh},
    );
    final lai = TuViSao.fromJson(sao.toJson());
    expect(lai.doSongTuHoa[TuHoa.loc], DoSong.binh);
  });

  test('ký hiệu (B) Bình hiển thị đúng như web', () {
    expect(chuDoSong(QuyTacViet.doSongTuHoa(TuHoa.loc, 3)), 'B'); // Lộc Mão
    expect(chuDoSong(QuyTacViet.doSongTuHoa(TuHoa.quyen, 6)), 'B'); // Quyền Ngọ
    expect(chuDoSong(QuyTacViet.doSongTuHoa(TuHoa.khoa, 0)), 'B'); // Khoa Tý
  });

  // 12 lá đối chiếu web (Nam, năm xem 2026): đầu vào + chữ độ sáng
  // Lộc/Quyền/Khoa/Kỵ web ghi. Lá 7–12 dùng kết quả lập lại.
  final laDoiChieu = <(int, int, int, int, List<DoSong>)>[
    // (ngày, tháng, năm, giờ, [Lộc, Quyền, Khoa, Kỵ])
    (4, 1, 1984, 10, [DoSong.dac, DoSong.binh, DoSong.vuong, DoSong.ham]), // L1
    (14, 1, 1984, 10, [DoSong.ham, DoSong.vuong, DoSong.binh, DoSong.dac]), // L2
    (4, 2, 1984, 2, [DoSong.ham, DoSong.ham, DoSong.vuong, DoSong.ham]), // L3
    (4, 2, 1984, 10, [DoSong.dac, DoSong.dac, DoSong.ham, DoSong.dac]), // L4
    (14, 3, 1984, 2, [DoSong.binh, DoSong.binh, DoSong.binh, DoSong.ham]), // L5
    (14, 2, 1987, 18, [DoSong.vuong, DoSong.vuong, DoSong.vuong, DoSong.dac]), // L6
    (24, 4, 1998, 18, [DoSong.vuong, DoSong.ham, DoSong.dac, DoSong.dac]), // L7
    (14, 4, 1986, 18, [DoSong.ham, DoSong.binh, DoSong.dac, DoSong.ham]), // L8
    (24, 9, 1988, 10, [DoSong.binh, DoSong.vuong, DoSong.vuong, DoSong.ham]), // L9
    (14, 5, 1992, 10, [DoSong.vuong, DoSong.binh, DoSong.vuong, DoSong.dac]), // L10
    (24, 1, 1985, 18, [DoSong.dac, DoSong.vuong, DoSong.vuong, DoSong.ham]), // L11
    (24, 5, 1984, 2, [DoSong.dac, DoSong.binh, DoSong.dac, DoSong.ham]), // L12
  ];

  DoSong? doSongTuHoaCua(TuViChart chart, TuHoa hoa) {
    for (final c in chart.cung) {
      for (final s in c.sao) {
        if (s.tuHoa.contains(hoa)) return s.doSongTuHoa[hoa];
      }
    }
    return null;
  }

  test('engine khớp chữ độ sáng tứ hóa web ở cả 12 lá đối chiếu', () {
    for (var i = 0; i < laDoiChieu.length; i++) {
      final (ngay, thang, nam, gio, chuWeb) = laDoiChieu[i];
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: ngay,
          thang: thang,
          nam: nam,
          gio: gio,
          phut: 0,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      for (var h = 0; h < 4; h++) {
        expect(
          doSongTuHoaCua(chart, TuHoa.values[h]),
          chuWeb[h],
          reason: 'lá ${i + 1} ${TuHoa.values[h]}',
        );
      }
    }
  });

  test('lá mẫu 12/12/2026 và 10/9/1991 vẫn khớp web', () {
    final chart2026 = TuViEngine.lap(
      TuViInput(
        ngay: 12, thang: 12, nam: 2026, gio: 7, phut: 15,
        gioiTinh: GioiTinh.nam, namXem: 2026,
      ),
    );
    expect(doSongTuHoaCua(chart2026, TuHoa.loc), DoSong.ham); // Lộc Hợi (H)
    expect(doSongTuHoaCua(chart2026, TuHoa.quyen), DoSong.vuong); // Quyền Mão (V)
    expect(doSongTuHoaCua(chart2026, TuHoa.khoa), DoSong.dac); // Khoa Ngọ (Đ)
    expect(doSongTuHoaCua(chart2026, TuHoa.ky), DoSong.ham); // Kỵ Thân (H)

    final chart1991 = TuViEngine.lap(
      TuViInput(
        ngay: 10, thang: 9, nam: 1991, gio: 2, phut: 0,
        gioiTinh: GioiTinh.nam, namXem: 2026,
      ),
    );
    expect(doSongTuHoaCua(chart1991, TuHoa.loc), DoSong.dac); // Lộc Thân (Đ)
    expect(doSongTuHoaCua(chart1991, TuHoa.quyen), DoSong.dac); // Quyền Thân (Đ)
    expect(doSongTuHoaCua(chart1991, TuHoa.khoa), DoSong.dac); // Khoa Tỵ (Đ)
    expect(doSongTuHoaCua(chart1991, TuHoa.ky), DoSong.ham); // Kỵ Dậu (H)
  });

  test('mọi sao mang tứ hóa đều có độ sáng tứ hóa (kể cả phụ tinh)', () {
    // L7: Hóa Khoa Hữu Bật (phụ tinh, không độ sáng gốc) vẫn có (Đ).
    final chart = TuViEngine.lap(
      TuViInput(
        ngay: 24, thang: 4, nam: 1998, gio: 18, phut: 0,
        gioiTinh: GioiTinh.nam, namXem: 2026,
      ),
    );
    var soSaoMangHoa = 0;
    for (final c in chart.cung) {
      for (final s in c.sao) {
        for (final h in s.tuHoa) {
          soSaoMangHoa++;
          expect(s.doSongTuHoa[h], isNotNull, reason: '${s.ten} $h');
        }
      }
    }
    expect(soSaoMangHoa, 4);
  });
}
