import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_bai_luan.dart';

/// Test bộ sinh xuất file giai đoạn 1 (thiết kế 16/12/2026
/// bản 383672ab): golden dòng nguồn hai loại bài, trạng thái
/// hỗn hợp/offline/rỗng, công tắc nhạy cảm mặc định tắt,
/// làm sạch Markdown/TXT/NFC, tên file một dấu chấm, snapshot
/// BOM/CRLF + mã băm, trần chia sẻ text, canary quét trùng
/// nguyên văn ≥40 ký tự với kho CC BY-NC khóa `m` cả hai vỏ.

KhungXuat khung(
  String nhan,
  NguonDoanXuat nguon, {
  String doan = 'Hai phía cùng hiện, chưa nghiêng hẳn về một phía.',
}) => KhungXuat(
  nhan: nhan,
  gachYChinh: 'Ý chính của $nhan.',
  gachCanCu: const ['Căn cứ mẫu tại cung Tài Bạch'],
  doanNoi: nguon == NguonDoanXuat.rong ? '' : doan,
  nguon: nguon,
);

BaiXuatLuanSau baiHonHop() => BaiXuatLuanSau(
  namXem: 2026,
  lop2: [
    khung('Khung đại hạn', NguonDoanXuat.ai),
    khung('Cung của năm', NguonDoanXuat.offline),
    khung('Dòng Kỵ', NguonDoanXuat.rong),
    const KhungXuat(
      nhan: 'Nguyên tắc',
      gachYChinh: 'Đọc kỹ điều khoản trước khi cam kết.',
      nguon: NguonDoanXuat.khongSlot,
    ),
  ],
  thangNoiBat: [khung('Tháng 3 — sự kiện', NguonDoanXuat.ai)],
);

BaiXuatTuViAi baiTuViAi() => const BaiXuatTuViAi(
  daQuaKiemMa: true,
  muc: [
    (
      nhan: 'Tổng quan',
      noiDung:
          'Cung Mệnh có Thái Dương tọa thủ.\n'
          '(Căn cứ: Cung Mệnh (Giáp Tý))',
    ),
    (nhan: 'Lời khuyên', noiDung: 'Nên giữ thái độ thận trọng.'),
  ],
);

SnapshotXuat chup(
  BaiXuat bai, {
  DinhDangXuat dd = DinhDangXuat.txt,
  LuaChonKemTheo chon = const LuaChonKemTheo(),
  ThongTinKemTheo tt = const ThongTinKemTheo(
    hoTen: 'Nguyễn Văn Mẫu',
    ngayGioSinh: '15/06/1990, 10:30 (dương lịch)',
    cauHoi: 'Năm nay công việc thế nào?',
    tenModel: 'model-mau-xyz',
  ),
}) => SnapshotXuat.dongBang(
  bai: bai,
  dinhDang: dd,
  luaChon: chon,
  thongTin: tt,
  thoiDiemXuat: DateTime(2026, 12, 16, 14, 30, 5),
  phienBanApp: '1.0.0-2018',
  maNgauNhien: 'a1b2',
);

void main() {
  group('SHA-256 thuần Dart', () {
    test('vector chuẩn NIST', () {
      expect(
        sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(
        sha256Hex(const []),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
    });
  });

  group('luận sâu hỗn hợp', () {
    test('đầu/cuối file, trạng thái, nguồn từng đoạn, golden dòng nguồn', () {
      final s = chup(BaiXuatLuanSauWrap(baiHonHop()));
      final t = s.noiDung;
      expect(t, startsWith('TINH QUẺ — LUẬN SÂU TỬ VI NĂM 2026\n'));
      expect(t, contains(kNhanThuNghiemXuat));
      expect(
        t,
        contains(
          'Xuất lúc 14:30 ngày 16/12/2026 · Phiên bản ứng dụng '
          '1.0.0-2018 · Quy ước lối Việt, GMT+7, giờ Tý từ 23h, '
          'tháng nhuận đọc như tháng trước.',
        ),
      );
      // 2 AI / 4 slot (Nguyên tắc không tính mẫu số).
      expect(
        t,
        contains(
          'Trạng thái bài: hỗn hợp AI và offline, một phần chưa '
          'có đoạn nối đạt kiểm. Đoạn nối AI '
          '2/4 slot có đoạn nối (mục Nguyên tắc không có slot '
          'đoạn nối nên không tính vào mẫu số).',
        ),
      );
      expect(t, contains('Đoạn nối (AI (model người dùng cấu hình)):'));
      expect(t, contains('Đoạn nối (offline của ứng dụng):'));
      expect(
        t,
        contains(
          'Đoạn nối (chưa có đoạn nối đạt kiểm): Chưa có đoạn '
          'nối đạt kiểm cho mục này.',
        ),
      );
      expect(
        t,
        contains(
          'Mục Nguyên tắc không có đoạn nối; nội dung trên là '
          'gợi ý đóng băng của ứng dụng.',
        ),
      );
      // Nhãn thử nghiệm đầu + cuối, dòng nguồn luận sâu nguyên văn.
      expect(kNhanThuNghiemXuat.allMatches(t).length, 2);
      expect(t.trimRight(), endsWith(kDongNguonLuanSau));
      expect(t, isNot(contains(kDongNguonTuViAi)));
      expect(t, contains('— Hết bài —'));
    });

    test('mặc định không kèm họ tên/ngày giờ sinh/câu hỏi/model', () {
      final t = chup(BaiXuatLuanSauWrap(baiHonHop())).noiDung;
      expect(t, isNot(contains('Nguyễn Văn Mẫu')));
      expect(t, isNot(contains('15/06/1990')));
      expect(t, isNot(contains('model-mau-xyz')));
      expect(
        t,
        contains(
          'File này không kèm họ tên, ngày giờ sinh, câu hỏi '
          'gốc, tên model ở phần thông tin kèm theo.',
        ),
      );
      expect(t, contains('suy ngược khoảng tuổi/lá số'));
      expect(t, contains('Thân bài luận có thể tự nhắc'));
    });

    test('bật công tắc mới ghi mục tương ứng', () {
      final t = chup(
        BaiXuatLuanSauWrap(baiHonHop()),
        chon: const LuaChonKemTheo(hoTen: true, tenModel: true),
      ).noiDung;
      expect(t, contains('Họ tên: Nguyễn Văn Mẫu'));
      expect(t, contains('Tên model: model-mau-xyz'));
      expect(t, isNot(contains('15/06/1990')));
      expect(t, contains('có kèm họ tên, tên model'));
      expect(t, contains('hãy cân nhắc trước khi gửi cho người khác'));
    });

    test('trạng thái offline toàn bộ và rỗng toàn bộ', () {
      BaiXuatLuanSau bai(NguonDoanXuat n) => BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('Khung', n)],
        thangNoiBat: const [],
      );
      expect(
        chup(BaiXuatLuanSauWrap(bai(NguonDoanXuat.offline))).noiDung,
        contains('offline toàn bộ sau lượt AI. Đoạn nối AI 0/1'),
      );
      expect(
        chup(BaiXuatLuanSauWrap(bai(NguonDoanXuat.rong))).noiDung,
        contains('chưa có đoạn nối đạt kiểm ở mọi mục sau lượt AI'),
      );
      expect(
        chup(BaiXuatLuanSauWrap(bai(NguonDoanXuat.ai))).noiDung,
        contains('AI toàn bộ đoạn nối đạt kiểm'),
      );
    });

    test('Markdown: tiêu đề/gạch, TXT: hoa + bullet', () {
      final md = chup(
        BaiXuatLuanSauWrap(baiHonHop()),
        dd: DinhDangXuat.markdown,
      ).noiDung;
      expect(md, startsWith('# Tinh Quẻ — Luận sâu Tử Vi năm 2026\n'));
      expect(md, contains('## Luận tổng năm'));
      expect(md, contains('### 1. Khung đại hạn'));
      expect(md, contains('- Ý chính:'));
      expect(md, contains('- Căn cứ:'));
      final txt = chup(BaiXuatLuanSauWrap(baiHonHop())).noiDung;
      expect(txt, contains('LUẬN TỔNG NĂM'));
      expect(txt, contains('• Ý chính:'));
    });

    test('gạch ý chính tháng nhiều ý chuẩn hoá danh sách', () {
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('Khung đại hạn', NguonDoanXuat.ai)],
        thangNoiBat: [
          const KhungXuat(
            nhan: 'Tháng 3 — tổng hợp · Yên (Y)',
            gachYChinh: 'Ý một của tháng.\n• Ý hai của tháng.\n• Ý ba.',
            gachCanCu: ['Căn cứ mẫu'],
            doanNoi: 'Đoạn nối mẫu của tháng này trong mạch năm.',
            nguon: NguonDoanXuat.offline,
          ),
        ],
      );
      final md = chup(
        BaiXuatLuanSauWrap(bai),
        dd: DinhDangXuat.markdown,
      ).noiDung;
      expect(md, contains('- Ý chính: Ý một của tháng.'));
      expect(md, contains('- Ý hai của tháng.'));
      expect(md, contains('- Ý ba.'));
      expect(md, isNot(contains('• Ý hai')));
      final txt = chup(BaiXuatLuanSauWrap(bai)).noiDung;
      expect(txt, contains('• Ý chính: Ý một của tháng.'));
      expect(txt, contains('• Ý hai của tháng.'));
    });
  });

  group('Tử Vi AI lịch sử', () {
    test('dòng nguồn riêng, không đoạn nối/Nguyên tắc', () {
      final t = chup(BaiXuatTuViAiWrap(baiTuViAi())).noiDung;
      expect(t, startsWith('TINH QUẺ — LUẬN GIẢI TỬ VI BẰNG AI\n'));
      expect(
        t,
        contains(
          'Trạng thái bài: bài AI đã qua kiểm mã căn cứ, lưu '
          'trong lịch sử. Nguồn bài: AI (model người dùng cấu '
          'hình).',
        ),
      );
      expect(t.trimRight(), endsWith(kDongNguonTuViAi));
      expect(t, isNot(contains(kDongNguonLuanSau)));
      expect(t, isNot(contains('Đoạn nối (')));
      expect(t, contains('(Căn cứ: Cung Mệnh (Giáp Tý))'));
    });

    test('bật kèm câu hỏi + model', () {
      final t = chup(
        BaiXuatTuViAiWrap(baiTuViAi()),
        chon: const LuaChonKemTheo(cauHoi: true, tenModel: true),
      ).noiDung;
      expect(t, contains('Câu hỏi gốc: Năm nay công việc thế nào?'));
      expect(t, contains('Tên model: model-mau-xyz'));
    });
  });

  group('làm sạch', () {
    test('Markdown gỡ HTML/ảnh/link, escape cấu trúc', () {
      final s = lamSachMarkdown(
        '# Tiêu đề giả\n- mục giả\n<b>đậm</b> [chữ](https://x.y) '
        '![alt](a.png) *sao* `code`',
      );
      expect(s, isNot(contains('<b>')));
      expect(s, isNot(contains('https://x.y')));
      expect(s, contains('chữ'));
      expect(s, contains('alt'));
      expect(s, contains(r'\#'));
      expect(s, contains(r'\*sao\*'));
    });

    test('gỡ ký tự điều khiển/bidi cả hai vỏ', () {
      const xau = 'a\u0007b\u202Ec\u200Bd';
      expect(lamSachTxt(xau), 'abcd');
      expect(lamSachMarkdown(xau), 'abcd');
    });

    test('NFC ghép dấu tổ hợp tiếng Việt', () {
      // e + mũ + sắc = ế; o + móc + huyền = ờ; a + trăng + nặng = ặ
      expect(chuanHoaNfc('e\u0302\u0301'), 'ế');
      expect(chuanHoaNfc('o\u031B\u0300'), 'ờ');
      expect(chuanHoaNfc('a\u0306\u0323'), 'ặ');
      expect(chuanHoaNfc('ế'), 'ế');
    });
  });

  group('tên file + snapshot', () {
    test('một dấu chấm, mã ngẫu nhiên, đuôi đúng', () {
      final s = chup(BaiXuatLuanSauWrap(baiHonHop()));
      expect(s.tenFile, 'TinhQue-LuanSau-20261216-143005-a1b2.txt');
      expect('.'.allMatches(s.tenFile).length, 1);
      final md = chup(
        BaiXuatTuViAiWrap(baiTuViAi()),
        dd: DinhDangXuat.markdown,
      );
      expect(md.tenFile, 'TinhQue-TuViAI-20261216-143005-a1b2.md');
      expect(maNgauNhienXuat(Random(7)), matches(r'^[a-z0-9]{4}$'));
    });

    test('TXT BOM + CRLF, Markdown không BOM + LF, mã băm khớp', () {
      final txt = chup(BaiXuatLuanSauWrap(baiHonHop()));
      expect(txt.bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      final giaiMa = utf8.decode(txt.bytes.sublist(3));
      expect(giaiMa, contains('\r\n'));
      expect(giaiMa.replaceAll('\r\n', '\n'), txt.noiDung);
      expect(txt.maBamKhop, isTrue);
      expect(txt.dungLuongByte, txt.bytes.length);

      final md = chup(
        BaiXuatLuanSauWrap(baiHonHop()),
        dd: DinhDangXuat.markdown,
      );
      expect(md.bytes.sublist(0, 3), isNot([0xEF, 0xBB, 0xBF]));
      expect(utf8.decode(md.bytes), md.noiDung);
      expect(md.noiDung, isNot(contains('\r')));
    });

    test('trần chia sẻ text 65.536 byte', () {
      final nho = chup(BaiXuatTuViAiWrap(baiTuViAi()));
      expect(nho.chiaSeTextDuoc, isTrue);
      final dai = BaiXuatTuViAi(
        muc: [(nhan: 'Tổng quan', noiDung: 'x' * 70000)],
      );
      final lon = chup(BaiXuatTuViAiWrap(dai));
      expect(lon.byteChiaSeText, greaterThan(kTranChiaSeTextByte));
      expect(lon.chiaSeTextDuoc, isFalse);
    });

    test('cảnh báo thân bài tự lộ họ tên khi công tắc tắt', () {
      final bai = BaiXuatTuViAi(
        muc: [(nhan: 'Tổng quan', noiDung: 'Nguyễn Văn Mẫu có xu hướng…')],
      );
      final s = chup(BaiXuatTuViAiWrap(bai));
      final canhBao = canhBaoLoThongTin(
        noiDung: s.noiDung,
        luaChon: const LuaChonKemTheo(),
        thongTin: const ThongTinKemTheo(hoTen: 'Nguyễn Văn Mẫu'),
      );
      expect(canhBao, ['họ tên']);
    });
  });

  group('canary CC BY-NC + trường cấm', () {
    test('không trùng nguyên văn ≥40 ký tự kho khóa m, cả hai vỏ', () {
      final kho = jsonDecode(
        File('assets/data/tuvi/dien_giai.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final mucM = (kho['m'] as Map).values.whereType<String>().toList();
      expect(mucM.length, greaterThan(1000));

      for (final dd in DinhDangXuat.values) {
        for (final bai in [
          BaiXuatLuanSauWrap(baiHonHop()),
          BaiXuatTuViAiWrap(baiTuViAi()),
        ]) {
          final noiDung = chup(bai, dd: dd).noiDung;
          // Tập mọi chuỗi con 40 ký tự của đầu ra; mục kho nào
          // có chuỗi con 40 ký tự nằm trong tập là trùng.
          final con = <String>{
            for (var i = 0; i + 40 <= noiDung.length; i++)
              noiDung.substring(i, i + 40),
          };
          var trung = 0;
          for (final muc in mucM) {
            for (var i = 0; i + 40 <= muc.length; i++) {
              if (con.contains(muc.substring(i, i + 40))) {
                trung++;
                break;
              }
            }
          }
          expect(trung, 0, reason: 'vỏ $dd trùng kho CC BY-NC');
          // Trường cấm nội bộ không lọt đầu ra.
          for (final cam in [
            'phienBanPrompt',
            'ND-NAM',
            'endpoint',
            'apiKey',
            'dien_giai.json',
          ]) {
            expect(noiDung, isNot(contains(cam)));
          }
        }
      }
    });
  });

  group('sửa chặn phản biện/audit vòng 1', () {
    test('chưa chạy AI: trạng thái chưa dùng AI, không ghi hỏng', () {
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('Khung', NguonDoanXuat.rong)],
        thangNoiBat: const [],
        daChayAi: false,
      );
      final t = chup(BaiXuatLuanSauWrap(bai)).noiDung;
      expect(t, contains('bản offline trên máy, chưa dùng AI'));
      expect(t, isNot(contains('chưa có đoạn nối đạt kiểm ở mọi mục')));
    });

    test('AI + rỗng không ghi hỗn hợp AI và offline', () {
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('A', NguonDoanXuat.ai), khung('B', NguonDoanXuat.rong)],
        thangNoiBat: const [],
      );
      final t = chup(BaiXuatLuanSauWrap(bai)).noiDung;
      expect(
        t,
        contains('AI một phần, phần còn lại chưa có đoạn nối đạt kiểm'),
      );
      expect(t, isNot(contains('hỗn hợp AI và offline.')));
    });

    test('bài Tử Vi AI cũ không khẳng định qua kiểm mã', () {
      final bai = BaiXuatTuViAi(muc: baiTuViAi().muc, daQuaKiemMa: false);
      final t = chup(BaiXuatTuViAiWrap(bai)).noiDung;
      expect(t, contains('chưa qua kiểm mã căn cứ'));
      expect(t.trimRight(), endsWith(kDongNguonTuViAiCu));
    });

    test('Markdown escape ~/setext/URL/tab không thành cấu trúc', () {
      final t = lamSachMarkdown(
        '~~gạch~~ https://vi-du.example/x www.vi-du.example\n'
        '===\n---\n\tcode thụt',
      );
      expect(t, contains(r'\~\~gạch\~\~'));
      expect(t, contains(r'https:\/\/vi-du.example'));
      expect(t, contains(r'www\.vi-du.example'));
      expect(t, contains(r'\==='));
      expect(t, contains(r'\---'));
      expect(t, isNot(contains('\tcode')));
      final t2 = lamSachMarkdown(
        '(www.vi-du.example) WWW.vi-du.example a@b.example\n'
        '  ---\n \tcode2',
      );
      expect(t2, contains(r'(www\.vi-du.example)'));
      expect(t2, contains(r'WWW\.vi-du.example'));
      expect(t2, contains(r'a\@b.example'));
      expect(t2, contains(r'  \---'));
      final t3 = lamSachMarkdown('đoạn\n\t---\n \t===\n    ---');
      expect(t3, contains(r' \---'));
      expect(t3, contains(r' \==='));
      expect(t3, isNot(contains('\n ---')));
      expect(t3, isNot(contains('\n ===')));
    });

    test('bật hết công tắc: dòng riêng tư không có "không kèm ."', () {
      final t = chup(
        BaiXuatTuViAiWrap(baiTuViAi()),
        chon: const LuaChonKemTheo(
          hoTen: true,
          ngayGioSinh: true,
          cauHoi: true,
          tenModel: true,
        ),
      ).noiDung;
      expect(t, isNot(contains('không kèm .')));
    });

    test('trần chia sẻ đúng biên 65.536/65.537', () {
      // Dựng bài sao cho byteChiaSeText đúng biên bằng đệm.
      SnapshotXuat voiDem(int dem) => chup(
        BaiXuatTuViAiWrap(
          BaiXuatTuViAi(muc: [(nhan: 'Tổng quan', noiDung: 'x' * dem)]),
        ),
      );
      final goc = voiDem(1).byteChiaSeText - 1;
      final dungBien = voiDem(kTranChiaSeTextByte - goc);
      expect(dungBien.byteChiaSeText, kTranChiaSeTextByte);
      expect(dungBien.chiaSeTextDuoc, isTrue);
      final vuot = voiDem(kTranChiaSeTextByte - goc + 1);
      expect(vuot.chiaSeTextDuoc, isFalse);
    });

    test('cảnh báo lộ biến thể ngày + phần tên bỏ dấu', () {
      final canhBao = canhBaoLoThongTin(
        noiDung: 'Sinh 15/6/1990, van mau co xu huong…',
        luaChon: const LuaChonKemTheo(),
        thongTin: const ThongTinKemTheo(
          hoTen: 'Nguyễn Văn Mẫu',
          ngayGioSinh: '15/06/1990, 10:30 (dương lịch)',
        ),
      );
      expect(canhBao, containsAll(['họ tên', 'ngày giờ sinh']));
    });

    test('canary khung engine thật cả hai vỏ', () {
      final chart = TuViEngine.lap(
        TuViInput(
          nam: 1975,
          thang: 3,
          ngay: 12,
          gio: 8,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      final offline = TuViLuanSauOffline.dung(
        chart,
        homNay: DateTime(2026, 12, 15),
      );
      final khungThat = DungKhungKhoa.tuBaiOffline(offline);
      KhungXuat doi(KhungKhoa k) => KhungXuat(
        nhan: k.nhan,
        gachYChinh: k.gachYChinh,
        gachCanCu: k.gachCanCu,
        doanNoi: k.doanNoiOffline,
        nguon: k.coSlotAi ? NguonDoanXuat.offline : NguonDoanXuat.khongSlot,
      );
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [for (final k in khungThat.lop2) doi(k)],
        thangNoiBat: [for (final k in khungThat.thang) doi(k)],
        daChayAi: false,
      );
      final kho = jsonDecode(
        File('assets/data/tuvi/dien_giai.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final mucM = (kho['m'] as Map).values.whereType<String>().toList();
      for (final dd in DinhDangXuat.values) {
        final noiDung = chup(BaiXuatLuanSauWrap(bai), dd: dd).noiDung;
        final con = <String>{
          for (var i = 0; i + 40 <= noiDung.length; i++)
            noiDung.substring(i, i + 40),
        };
        var trung = 0;
        for (final muc in mucM) {
          for (var i = 0; i + 40 <= muc.length; i++) {
            if (con.contains(muc.substring(i, i + 40))) {
              trung++;
              break;
            }
          }
        }
        expect(trung, 0, reason: 'khung thật vỏ $dd trùng kho CC');
      }
    });
  });

  group('sửa phản biện/audit vòng 2 (B1 kèm N2-N5/S5-S6)', () {
    test('tháng đang ẩn: file ghi dòng trạng thái (N3/S5)', () {
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('Khung', NguonDoanXuat.offline)],
        thangNoiBat: const [],
        daChayAi: false,
        thangDangAn: true,
      );
      final t = chup(BaiXuatLuanSauWrap(bai)).noiDung;
      expect(
        t,
        contains(
          'Phần luận tháng nổi bật đang ẩn theo lựa chọn trên '
          'màn hình nên không kèm trong file này.',
        ),
      );
      expect(t, isNot(contains('THÁNG NỔI BẬT')));
    });

    test('slot rỗng chưa chạy AI: nhãn chưa dùng AI (N3)', () {
      final bai = BaiXuatLuanSau(
        namXem: 2026,
        lop2: [khung('Khung', NguonDoanXuat.rong)],
        thangNoiBat: const [],
        daChayAi: false,
      );
      final t = chup(BaiXuatLuanSauWrap(bai)).noiDung;
      expect(
        t,
        contains(
          'Đoạn nối (chưa dùng AI): Chưa có đoạn nối offline '
          'cho mục này; chưa dùng AI.',
        ),
      );
      expect(t, isNot(contains('Đoạn nối (chưa có đoạn nối đạt kiểm)')));
    });

    test('quét lộ tên model + biến thể ngày (N2/S6)', () {
      const tt = ThongTinKemTheo(
        ngayGioSinh: '15/06/1990, 10:30 (dương lịch)',
        tenModel: 'model-mau-xyz',
      );
      for (final than in [
        'Đoạn nối do model-mau-xyz viết, sinh 15-06-1990.',
        'Ngày 15 tháng 6 năm 1990 là ngày sinh.',
        'Sinh 15.6.1990, năm sinh 1990.',
        'Mốc 1990-06-15 trong thân bài.',
      ]) {
        final canhBao = canhBaoLoThongTin(
          noiDung: than,
          luaChon: const LuaChonKemTheo(),
          thongTin: tt,
        );
        expect(canhBao, contains('ngày giờ sinh'), reason: than);
      }
      expect(
        canhBaoLoThongTin(
          noiDung: 'Đoạn nối do model-mau-xyz viết.',
          luaChon: const LuaChonKemTheo(),
          thongTin: tt,
        ),
        contains('tên model'),
      );
      // Công tắc bật thì không cảnh báo mục đó; năm đứng riêng
      // (năm hạn) không gây cảnh báo giả.
      expect(
        canhBaoLoThongTin(
          noiDung: 'model-mau-xyz, hạn năm 1990.',
          luaChon: const LuaChonKemTheo(tenModel: true),
          thongTin: tt,
        ),
        isEmpty,
      );
    });

    test('Markdown ordered list escape đúng dấu, autolink giữ chữ (N4)', () {
      final t = lamSachMarkdown(
        '1. mục giả\n2) mục hai\n<https://a.b> và '
        '<ten@vi-du.example>',
      );
      expect(t, contains(r'1\. mục giả'));
      expect(t, contains(r'2\) mục hai'));
      expect(t, isNot(contains(r'\1.')));
      expect(t, contains('https'));
      expect(t, contains('a.b'));
      expect(t, contains(r'ten\@vi-du.example'));
    });

    test('bài rỗng toàn bộ vẫn xuất khung + dòng trạng thái rỗng (N5)', () {
      final tuVi = chup(const BaiXuatTuViAiWrap(BaiXuatTuViAi(muc: [])))
          .noiDung;
      expect(
        tuVi,
        contains(
          'Bài này chưa có nội dung luận giải để xuất; file '
          'chỉ gồm phần khung thông tin.',
        ),
      );
      expect(tuVi, contains('— Hết bài —'));
      final luanSau = chup(
        const BaiXuatLuanSauWrap(
          BaiXuatLuanSau(namXem: 2026, lop2: [], thangNoiBat: []),
        ),
      ).noiDung;
      expect(luanSau, contains('chưa có nội dung luận giải để xuất'));
    });
  });
}
