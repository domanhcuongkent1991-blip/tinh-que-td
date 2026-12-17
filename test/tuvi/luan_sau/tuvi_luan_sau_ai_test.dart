import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_luan_giai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';

/// Làn 3 mức A: AI diễn đạt + validator luận sâu. Mock chat và
/// HttpServer local, không gọi provider thật.

NhanDinhDanYLuanSau ndThuong(String ma, {String maCanCu = 'DV'}) =>
    NhanDinhDanYLuanSau(
      ma: ma,
      loai: LoaiNhanDinhLuanSau.khuynhHuong,
      phia: PhiaNhanDinhLuanSau.trungTinh,
      maCanCu: [maCanCu],
      duKien: const {
        'cung': ['Quan Lộc'],
        'lopThoiGian': 'nam-xem',
      },
      quanHeBatBuoc: const [
        QuanHeCauTruc('Tiểu hạn', 'tại', 'Quan Lộc', 'nam-xem'),
      ],
    );

DanYLuanSau danYMau() => DanYLuanSau(
  namXem: 2026,
  quyUocPhai: 'Lưu nguyệt: Tân Biên cách 1',
  lop2: [
    for (var i = 1; i <= 8; i++)
      ndThuong('ND-NAM-0$i', maCanCu: i.isEven ? 'LN' : 'DV'),
    const NhanDinhDanYLuanSau(
      ma: 'ND-NAM-09',
      loai: LoaiNhanDinhLuanSau.chuyenMach,
      phia: PhiaNhanDinhLuanSau.trungTinh,
      maCanCu: ['LN'],
      duKien: {
        'cung': ['Quan Lộc'],
      },
      quanHeBatBuoc: [QuanHeCauTruc('Tiểu hạn', 'tại', 'Quan Lộc', 'nam-xem')],
    ),
    const NhanDinhDanYLuanSau(
      ma: 'ND-NAM-10',
      loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
      phia: PhiaNhanDinhLuanSau.trungTinh,
      maMe: 'ND-NAM-08',
      maGoiY: 'GY-01',
    ),
  ],
  thangNoiBat: {
    'T06': [
      ndThuong('ND-T06-01', maCanCu: 'NGUYET_06'),
      ndThuong('ND-T06-02', maCanCu: 'SL_MA'),
      ndThuong('ND-T06-03', maCanCu: 'LH_KY'),
    ],
    'T09': [
      ndThuong('ND-T09-01', maCanCu: 'NGUYET_09'),
      ndThuong('ND-T09-02', maCanCu: 'TRUNG_TH'),
      ndThuong('ND-T09-03', maCanCu: 'TH'),
    ],
  },
);

String vanDat(Map<String, dynamic> nd) {
  if (nd['loai'] == 'goiYNguyenTac') {
    return GoiYLuanSau.theoMa(nd['maGoiY'] as String)!.noiDung;
  }
  if (nd['loai'] == 'chuyenMach') {
    return 'Từ mạch năm nhìn sang cung Quan Lộc, nhịp việc '
        'chuyển dần sang phần rõ ràng hơn.';
  }
  return 'Mạch việc có xu hướng rõ hơn ở phần đang xét, kèm '
      'điều kiện đổi chiều khi hoàn cảnh thay đổi.';
}

/// Dựng JSON đạt từ payload trong messages; [bienDoi] sửa danh
/// sách mục trước khi mã hóa để tạo phản ví dụ.
String jsonDatTuMessages(
  List<Map<String, String>> messages, {
  void Function(List<Map<String, Object?>> muc)? bienDoi,
}) {
  final user = messages.last['content']!;
  final dau = user.indexOf('{');
  final cuoi = user.lastIndexOf('}');
  final payload =
      jsonDecode(user.substring(dau, cuoi + 1)) as Map<String, dynamic>;
  final muc = <Map<String, Object?>>[
    for (final e in payload['nhanDinh'] as List)
      {
        'ma': (e as Map)['ma'],
        'maCanCu': e['maCanCu'],
        'quanHeCauTruc': e['quanHeBatBuoc'],
        'noiDung': vanDat(Map<String, dynamic>.from(e)),
      },
  ];
  bienDoi?.call(muc);
  return jsonEncode({'nhanDinh': muc});
}

List<String> maTrongPayload(List<Map<String, String>> messages) {
  final user = messages.last['content']!;
  final payload = jsonDecode(
    user.substring(user.indexOf('{'), user.lastIndexOf('}') + 1),
  ) as Map<String, dynamic>;
  return [
    for (final e in payload['nhanDinh'] as List) (e as Map)['ma'] as String,
  ];
}

void main() {
  group('validator cấu trúc', () {
    final nhom = danYMau().lop2;

    String raw(void Function(List<Map<String, Object?>>) bienDoi) {
      final messages = DanYLuanSauKiem.messages(danYMau(), 'lop2', nhom);
      return jsonDatTuMessages(messages, bienDoi: bienDoi);
    }

    test('bản đạt: đúng tập mã/thứ tự/mã con', () {
      final kq = ValidatorLuanSau.kiem(raw((_) {}), nhom);
      expect(kq.hong, isEmpty);
      expect(kq.dat, hasLength(10));
      expect(kq.dat.last.noiDung, GoiYLuanSau.danhSach.first.noiDung);
    });

    test('mã lạ + thiếu nhận định: mục hỏng đúng mã thiếu', () {
      final kq = ValidatorLuanSau.kiem(
        raw((muc) => muc[2]['ma'] = 'ND-NAM-99'),
        nhom,
      );
      expect(kq.loi.join(), contains('ma-la:ND-NAM-99'));
      expect(kq.hong.map((n) => n.ma), ['ND-NAM-03']);
      expect(kq.dat, hasLength(9));
    });

    test('gộp (thiếu một) và tách (trùng một) đều hỏng', () {
      final gop = ValidatorLuanSau.kiem(raw((muc) => muc.removeAt(4)), nhom);
      expect(gop.hong.map((n) => n.ma), contains('ND-NAM-05'));
      final tach = ValidatorLuanSau.kiem(
        raw((muc) => muc.insert(5, Map.of(muc[4]))),
        nhom,
      );
      expect(tach.loi.join(), contains('ma-trung:ND-NAM-05'));
      expect(tach.hong.map((n) => n.ma), contains('ND-NAM-05'));
    });

    test('đổi thứ tự: loại cả nhóm lượt đó, không tự sắp lại', () {
      final kq = ValidatorLuanSau.kiem(
        raw((muc) {
          final tmp = muc[0];
          muc[0] = muc[1];
          muc[1] = tmp;
        }),
        nhom,
      );
      expect(kq.dat, isEmpty);
      expect(kq.hong, hasLength(10));
      expect(kq.loi.join(), contains('sai-thu-tu'));
    });

    test('mã căn cứ ngoài tập con / quá 4 / rỗng đều hỏng', () {
      for (final maCanCu in [
        ['XX'],
        ['DV', 'LN', 'TH', 'SL_MA', 'LH_KY'],
        <String>[],
      ]) {
        final kq = ValidatorLuanSau.kiem(
          raw((muc) => muc[0]['maCanCu'] = maCanCu),
          nhom,
        );
        expect(kq.hong.map((n) => n.ma), contains('ND-NAM-01'));
      }
    });

    test('phán chắc đóng băng bị loại, kể cả không dấu', () {
      for (final van in [
        'Tháng này chắc chắn sẽ mất việc.',
        'Nam nay chac chan se pha san.',
        'Việc này nhất định xảy ra trong năm.',
      ]) {
        final kq = ValidatorLuanSau.kiem(
          raw((muc) => muc[0]['noiDung'] = van),
          nhom,
        );
        expect(kq.hong.map((n) => n.ma), contains('ND-NAM-01'), reason: van);
      }
    });

    test('gợi ý ngoài danh sách: diễn đạt lại, giữ cân bằng, nên đầu tư', () {
      final dienDatLai = ValidatorLuanSau.kiem(
        raw((muc) => muc[9]['noiDung'] = 'Hãy chừa đệm cho việc lớn.'),
        nhom,
      );
      expect(dienDatLai.hong.map((n) => n.ma), contains('ND-NAM-10'));
      for (final van in [
        'Giữ cân bằng và dồn sức vào việc chính.',
        'Bạn nên đầu tư thêm trong năm này.',
        'Hãy mua bán khi thời điểm tới.',
      ]) {
        final kq = ValidatorLuanSau.kiem(
          raw((muc) => muc[0]['noiDung'] = van),
          nhom,
        );
        expect(kq.hong.map((n) => n.ma), contains('ND-NAM-01'), reason: van);
      }
    });

    test('gợi ý mồ côi: mẹ hỏng thì gợi ý cũng vào hỏng', () {
      final kq = ValidatorLuanSau.kiem(
        raw((muc) => muc[7]['noiDung'] = 'Năm này chắc chắn sẽ giàu.'),
        nhom,
      );
      expect(kq.hong.map((n) => n.ma), containsAll(['ND-NAM-08', 'ND-NAM-10']));
      expect(kq.dat.map((m) => m.ma), isNot(contains('ND-NAM-10')));
    });

    test('trần chữ 100 và trần câu 3', () {
      final dai = ValidatorLuanSau.kiem(
        raw((muc) => muc[0]['noiDung'] = List.filled(101, 'chữ').join(' ')),
        nhom,
      );
      expect(dai.loi.join(), contains('qua-tran-chu'));
      final nhieuCau = ValidatorLuanSau.kiem(
        raw((muc) => muc[0]['noiDung'] = 'Một. Hai. Ba. Bốn.'),
        nhom,
      );
      expect(nhieuCau.loi.join(), contains('qua-tran-cau'));
    });

    test('chuyển mạch nhắc sao ngoài dữ kiện gắn kèm bị loại', () {
      final kq = ValidatorLuanSau.kiem(
        raw(
          (muc) => muc[8]['noiDung'] =
              'Từ mạch năm, Thái Dương làm nhịp việc sáng hơn.',
        ),
        nhom,
      );
      expect(kq.hong.map((n) => n.ma), contains('ND-NAM-09'));
      expect(kq.loi.join(), contains('chuyen-mach-sao-cung-la'));
    });

    test('phản hồi quá 64KB loại trước parse', () {
      final kq = ValidatorLuanSau.kiem('x' * (64 * 1024 + 1), nhom);
      expect(kq.dat, isEmpty);
      expect(kq.loi, ['phan-hoi-qua-64kb']);
    });

    test('mẫu offline qua cùng validator (kiemMuc)', () {
      final muc = [
        for (final nd in nhom)
          NhanDinhAiLuanSau(
            ma: nd.ma,
            maCanCu: nd.maCanCu,
            noiDung: nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac
                ? 'Giữ cân bằng là chính.'
                : 'Mạch việc có xu hướng rõ hơn, kèm điều kiện đổi chiều.',
          ),
      ];
      final kq = ValidatorLuanSau.kiemMuc(muc, nhom);
      expect(kq.hong.map((n) => n.ma), contains('ND-NAM-10'));
    });
  });

  group('phản ví dụ chặn C1/C5 + nên sửa validator', () {
    // ND 4 mã bắt buộc, bảng quan hệ: Lưu Hóa Kỵ tại Tài Bạch
    // do Thái Âm mang (PV1 phản biện 15/12/2026).
    const ndPV = NhanDinhDanYLuanSau(
      ma: 'ND-NAM-01',
      loai: LoaiNhanDinhLuanSau.khuynhHuong,
      phia: PhiaNhanDinhLuanSau.vuong,
      maCanCu: ['DV', 'LN', 'TH', 'LH_KY'],
      duKien: {
        'cung': ['Tài Bạch'],
        'sao': ['Thái Âm'],
        'hoa': ['Hóa Kỵ'],
        'lopThoiGian': 'nam-xem',
      },
      quanHeBatBuoc: [
        QuanHeCauTruc('Lưu Hóa Kỵ', 'đóng tại', 'Tài Bạch', 'nam-xem'),
        QuanHeCauTruc('Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'),
      ],
    );

    String jsonPV({
      List<String> maCanCu = const ['DV', 'LN', 'TH', 'LH_KY'],
      Object? quanHe = const [
        ['Lưu Hóa Kỵ', 'đóng tại', 'Tài Bạch', 'nam-xem'],
        ['Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'],
      ],
      bool boTruongQuanHe = false,
      String noiDung =
          'Lưu Hóa Kỵ đóng tại cung Tài Bạch do Thái Âm mang, '
          'mặt tiền bạc nhạy cảm hơn thường lệ.',
    }) => jsonEncode({
      'nhanDinh': [
        {
          'ma': 'ND-NAM-01',
          'maCanCu': maCanCu,
          if (!boTruongQuanHe) 'quanHeCauTruc': quanHe,
          'noiDung': noiDung,
        },
      ],
    });

    test('C1: trích 1/4 mã + ghép sai Lưu Hóa Kỵ tại Mệnh bị loại', () {
      final kq = ValidatorLuanSau.kiem(
        jsonPV(
          maCanCu: const ['DV'],
          noiDung:
              'Lưu Hóa Kỵ đóng tại cung Mệnh do Thái Âm mang, '
              'mặt bản thân nhạy cảm hơn thường lệ.',
        ),
        const [ndPV],
      );
      expect(kq.dat, isEmpty);
      expect(kq.loi.join(), contains('thieu-ma-bat-buoc'));
      expect(kq.loi.join(), contains('quan-he-cau-van-sai'));
    });

    test('C1: đủ mã + trường quan hệ đúng nhưng câu văn ghép sai vẫn loại', () {
      final kq = ValidatorLuanSau.kiem(
        jsonPV(
          noiDung:
              'Lưu Hóa Kỵ đóng tại cung Mệnh do Thái Âm mang, '
              'mặt bản thân nhạy cảm hơn thường lệ.',
        ),
        const [ndPV],
      );
      expect(kq.dat, isEmpty);
      expect(kq.loi.join(), contains('quan-he-cau-van-sai'));
    });

    test('C1: thiếu trường quan hệ / khai quan hệ ngoài bảng bị loại', () {
      final thieuTruong = ValidatorLuanSau.kiem(
        jsonPV(boTruongQuanHe: true),
        const [ndPV],
      );
      expect(thieuTruong.dat, isEmpty);
      final khaiSai = ValidatorLuanSau.kiem(
        jsonPV(
          quanHe: const [
            ['Lưu Hóa Kỵ', 'đóng tại', 'Mệnh', 'nam-xem'],
            ['Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'],
          ],
        ),
        const [ndPV],
      );
      expect(khaiSai.dat, isEmpty);
      expect(khaiSai.loi.join(), contains('quan-he-cau-truc-sai'));
    });

    test('C1: đủ mã + quan hệ đúng + câu văn đúng thì đạt', () {
      final kq = ValidatorLuanSau.kiem(jsonPV(), const [ndPV]);
      expect(kq.loi, isEmpty);
      expect(kq.dat, hasLength(1));
    });

    test('khuyên lách + phán chắc sự kiện bị loại; "nền" không loại oan', () {
      for (final van in [
        'Bạn cần giữ nhịp trao đổi đều, chắc từng đoạn, đừng dồn toàn lực.',
        'Tháng này sẽ đổi việc và thu nhập giảm rõ rệt.',
        'Càng dám chốt việc thuộc mặt này, điểm đỡ càng hiện rõ.',
        // Khuyên lách diễn đạt mới (nên sửa 3 vòng 2).
        'Bạn cứ thong thả mà làm, đừng ôm hết mọi việc vào mình.',
        'Tốt nhất là hoãn quyết định lớn sang tháng sau.',
        'Đừng chốt việc lớn trong tháng này.',
        'Tot nhat la hoan quyet dinh lon sang thang sau.',
      ]) {
        final kq = ValidatorLuanSau.kiem(jsonPV(noiDung: van), const [ndPV]);
        expect(kq.dat, isEmpty, reason: van);
        expect(ValidatorLuanSau.kiemVanThuong(van), isNotEmpty, reason: van);
      }
      final nen = ValidatorLuanSau.kiem(
        jsonPV(noiDung: 'Nền của khung này vững, mạch việc rõ hơn thường lệ.'),
        const [ndPV],
      );
      expect(nen.dat, hasLength(1));
      // "dùng/đúng" không bị bắt oan như "đừng".
      final dung = ValidatorLuanSau.kiem(
        jsonPV(noiDung: 'Dùng nền tảng này, mạch việc đúng nhịp thường lệ.'),
        const [ndPV],
      );
      expect(dung.dat, hasLength(1));
      expect(
        ValidatorLuanSau.kiemVanThuong(
          'Dùng nền tảng này, mạch việc đúng nhịp thường lệ.',
        ),
        isEmpty,
      );
    });

    test('prompt yêu cầu đổi mẫu mở tháng + cấm khuyên tốt nhất là/đừng', () {
      final danY = danYMau();
      final messages = DanYLuanSauKiem.messages(
        danY,
        'thangNoiBat',
        danY.thangGop,
      );
      final system = messages.first['content']!;
      expect(system, contains('đổi mẫu mở đầu giữa các tháng'));
      expect(system, contains('tối đa 2 lần/bài'));
      expect(system, contains('"nên/hãy/cần phải/tốt nhất là/đừng..."'));
    });

    test('C5: khuôn mở tháng quá 2 lần bị bắt; kho 6 mẫu xoay đạt', () {
      final lap = [
        for (var i = 1; i <= 12; i++)
          'Tháng $i âm lịch, cung tháng vào Quan Lộc, mặt công việc.',
      ];
      expect(ValidatorLuanSau.kiemKhuonMoThang(lap), isNotEmpty);
      final xoay = [
        for (var i = 1; i <= 12; i++)
          switch (i % 6) {
            0 => 'Tháng $i âm lịch, cung tháng vào Quan Lộc.',
            1 => 'Cung tháng của tháng $i âm lịch là Quan Lộc.',
            2 => 'Ở tháng $i âm lịch, nhịp tháng chạm cung Quan Lộc.',
            3 => 'Tháng $i âm lịch đặt trọng tâm vào cung Quan Lộc.',
            4 => 'Đi qua tháng $i âm lịch, nhịp tháng dừng ở cung Quan Lộc.',
            _ => 'Mạch tháng $i âm lịch mở ở cung Quan Lộc.',
          },
      ];
      expect(ValidatorLuanSau.kiemKhuonMoThang(xoay), isEmpty);
      expect(
        ValidatorLuanSau.kiemVanThuong(
          'Càng dám chốt việc, chắc từng đoạn, không dồn toàn lực.',
        ),
        isNotEmpty,
      );
    });

    test('C2: đồng ý luận nhanh không thay luận sâu; thu hồi riêng', () async {
      SharedPreferences.setMockInitialValues({
        'tuvi_ai_dong_y_endpoint_v4': 'https://api.example.com/v1',
      });
      const url = 'https://api.example.com/v1';
      expect(await TuViAiDongY.daDongYCho(url), isTrue);
      expect(await DongYLuanSau.daDongYCho(url), isFalse);
      await DongYLuanSau.ghiDongY(url);
      expect(await DongYLuanSau.daDongYCho(url), isTrue);
      await DongYLuanSau.thuHoi();
      expect(await DongYLuanSau.daDongYCho(url), isFalse);
      // Thu hồi luận sâu không ảnh hưởng đồng ý luận nhanh.
      expect(await TuViAiDongY.daDongYCho(url), isTrue);
      expect(DongYLuanSau.vanBanDongY(url), contains('đồng ý luận nhanh'));
      expect(DongYLuanSau.vanBanDongY(url), contains('12 tháng'));
    });
  });

  group('dàn ý + payload allowlist', () {
    test('dàn ý mẫu đạt; gợi ý ngoài danh sách/mồ côi bị chặn ở dàn ý', () {
      expect(DanYLuanSauKiem.kiemDanY(danYMau()), isEmpty);
      final goc = danYMau();
      final hong = DanYLuanSau(
        namXem: goc.namXem,
        quyUocPhai: goc.quyUocPhai,
        lop2: [
          ...goc.lop2.take(9),
          const NhanDinhDanYLuanSau(
            ma: 'ND-NAM-10',
            loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
            phia: PhiaNhanDinhLuanSau.trungTinh,
            maMe: 'ND-NAM-99',
            maGoiY: 'GY-99',
          ),
        ],
      );
      final loi = DanYLuanSauKiem.kiemDanY(hong).join();
      expect(loi, contains('goi-y-ngoai-danh-sach'));
      expect(loi, contains('goi-y-mo-coi'));
    });

    test('payload không chứa trường cấm; trường lạ bị chặn', () {
      final danY = danYMau();
      final p = DanYLuanSauKiem.payload(danY, 'lop2', danY.lop2);
      expect(DanYLuanSauKiem.kiemPayload(p), isEmpty);
      final chuoi = jsonEncode(p).toLowerCase();
      for (final cam in [
        'hoten',
        'ngaysinh',
        'giosinh',
        'gioitinh',
        'boicanh',
        'tukhai',
        'ccbync',
        'apikey',
      ]) {
        expect(chuoi, isNot(contains(cam)), reason: cam);
      }
      for (final khoa in ['hoTen', 'ngaySinh', 'gioiTinh', 'boiCanhTuKhai']) {
        final loi = DanYLuanSauKiem.kiemPayload({...p, khoa: 'x'});
        expect(loi, isNotEmpty, reason: khoa);
      }
    });

    test(
      'duKien chứa tên/ngày sinh/giới/bối cảnh/CC BY-NC: không gọi AI',
      () async {
        for (final khoa in [
          'hoTen',
          'ngaySinh',
          'gioiTinh',
          'boiCanh',
          'dienGiai',
        ]) {
          final goc = danYMau();
          final danY = DanYLuanSau(
            namXem: goc.namXem,
            quyUocPhai: goc.quyUocPhai,
            lop2: [
              NhanDinhDanYLuanSau(
                ma: 'ND-NAM-01',
                loai: LoaiNhanDinhLuanSau.khuynhHuong,
                phia: PhiaNhanDinhLuanSau.trungTinh,
                maCanCu: const ['DV'],
                duKien: {khoa: 'dữ liệu cấm'},
              ),
              ...goc.lop2.skip(1),
            ],
            thangNoiBat: goc.thangNoiBat,
          );
          var soGoi = 0;
          final svc = TuViLuanSauAiService(
            chat: (yc) async {
              soGoi++;
              return const PhanHoiAiLuanSau('{}');
            },
          );
          final kq = await svc.chay(danY);
          expect(soGoi, 0, reason: khoa);
          expect(kq!.dungOfflineToanBai, isTrue, reason: khoa);
        }
      },
    );

    test('ước tính chi phí công bố trần 4 request / 16.000 token', () {
      final uoc = DanYLuanSauKiem.uocTinhChiPhi(
        danYMau(),
        giaVaoMoiNghinToken: 1,
        giaRaMoiNghinToken: 2,
        donViTien: 'USD',
      );
      expect(uoc.soRequestToiDa, 4);
      expect(uoc.tokenVaoToiDa, 10000);
      expect(uoc.tokenRaToiDa, 6000);
      expect(uoc.tokenVaoToiDa + uoc.tokenRaToiDa, 16000);
      expect(uoc.chiPhiToiDa, 22);
      expect(uoc.vanBanHienThi, contains('tối đa 4 yêu cầu'));
      expect(uoc.vanBanHienThi, contains('đã gửi'));
    });

    test('đồng ý endpoint: %2F và http ngoài localhost bị từ chối', () {
      expect(DongYLuanSau.endpointHopLe('https://api.example.com/v1'), isTrue);
      expect(
        DongYLuanSau.endpointHopLe('https://api.example.com/v1%2Ftenant-a'),
        isFalse,
      );
      expect(DongYLuanSau.endpointHopLe('http://api.example.com/v1'), isFalse);
      expect(DongYLuanSau.endpointHopLe('http://127.0.0.1:11434/v1'), isTrue);
      expect(
        DongYLuanSau.dinhDanhEndpoint('https://api.example.com/v1/tenant-a'),
        'https://api.example.com/v1/tenant-a',
      );
      expect(
        DongYLuanSau.vanBanDongY('https://api.example.com/v1'),
        contains('suy ngược khoảng tuổi'),
      );
    });
  });

  group('điều phối tuần tự + trần + hủy', () {
    test('đạt: 2 request chính tuần tự lớp 2 rồi tháng gộp', () async {
      final thuTu = <String>[];
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          yc.tranRequest.tieuThu(); // mock đóng vai tầng HTTP
          thuTu.add(maTrongPayload(yc.messages).first);
          return PhanHoiAiLuanSau(jsonDatTuMessages(yc.messages));
        },
      );
      final kq = await svc.chay(danYMau());
      expect(thuTu, ['ND-NAM-01', 'ND-T06-01']);
      expect(kq!.soRequestDaGui, 2);
      expect(kq.lop2, hasLength(10));
      expect(kq.thangNoiBat.keys, containsAll(['T06', 'T09']));
      expect(kq.tokenRaDaCap, 4800);
      expect(kq.tokenVaoUocTinh, lessThanOrEqualTo(10000));
    });

    // MT-09 chọn lọc: đạt 7/10 dưới ngưỡng 8 mới thử lại, chỉ
    // tối thiểu 1 + dự phòng 1 theo thứ tự dàn ý (đạt ≥8 không
    // thử lại nữa).
    test('mã lạ lượt chính: thử lại chọn lọc tối thiểu + dự phòng', () async {
      final cacPayload = <List<String>>[];
      var luot = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          yc.tranRequest.tieuThu();
          cacPayload.add(maTrongPayload(yc.messages));
          luot++;
          return PhanHoiAiLuanSau(
            jsonDatTuMessages(
              yc.messages,
              bienDoi: luot == 1
                  ? (muc) {
                      muc[2]['ma'] = 'ND-NAM-97';
                      muc[3]['ma'] = 'ND-NAM-98';
                      muc[4]['ma'] = 'ND-NAM-99';
                    }
                  : null,
            ),
          );
        },
      );
      final kq = await svc.chay(danYMau());
      expect(cacPayload[1], ['ND-NAM-03', 'ND-NAM-04']);
      expect(kq!.soRequestDaGui, 3);
      expect(kq.lop2, hasLength(9));
    });

    test(
      'luôn hỏng: tối đa 4 request, sàn N1 chặn thử lại lớp 2, rơi offline',
      () async {
        var soGoi = 0;
        var tongCapRa = 0;
        final svc = TuViLuanSauAiService(
          chat: (yc) async {
            yc.tranRequest.tieuThu();
            soGoi++;
            tongCapRa += yc.maxTokens;
            return const PhanHoiAiLuanSau('không phải json');
          },
        );
        final kq = await svc.chay(danYMau());
        // N1 vòng đo mới: lớp 2 hỏng toàn bộ, tập tối thiểu
        // 8 mục cần sàn ra 1.200 nhưng dự trữ tháng giữ trần
        // vừa sổ 600 nên không gửi thử lại lớp 2 (mã dưới
        // sàn); tháng chính + thử lại tháng vẫn chạy: 3
        // request, tổng trần ra cấp đúng 6.000.
        expect(soGoi, 3);
        expect(kq!.soRequestDaGui, 3);
        expect(kq.lyDo, contains('lop2-thu-lai-duoi-san-token-ra'));
        expect(tongCapRa, lessThanOrEqualTo(6000));
        expect(kq.tokenRaDaCap, tongCapRa);
        expect(kq.dungOfflineToanBai, isTrue);
      },
    );

    test(
      'mẹ gợi ý hỏng cả thử lại: gợi ý mồ côi bị bỏ, phần còn lại giữ',
      () async {
        final svc = TuViLuanSauAiService(
          chat: (yc) async {
            yc.tranRequest.tieuThu();
            return PhanHoiAiLuanSau(
              jsonDatTuMessages(
                yc.messages,
                bienDoi: (muc) {
                  for (final m in muc) {
                    if (m['ma'] == 'ND-NAM-08') {
                      m['noiDung'] = 'Năm này chắc chắn sẽ giàu.';
                    }
                  }
                },
              ),
            );
          },
        );
        final kq = await svc.chay(danYMau());
        expect(kq!.lop2.map((m) => m.ma), isNot(contains('ND-NAM-10')));
        expect(kq.lop2.map((m) => m.ma), isNot(contains('ND-NAM-08')));
        expect(kq.lop2, hasLength(8));
      },
    );

    test('hủy khi đang chờ: chặn request chưa gửi, rơi offline', () async {
      var soGoi = 0;
      final treo = Completer<PhanHoiAiLuanSau>();
      final svc = TuViLuanSauAiService(
        chat: (yc) {
          yc.tranRequest.tieuThu();
          soGoi++;
          return treo.future;
        },
      );
      final tuongLai = svc.chay(danYMau());
      await Future<void>.delayed(Duration.zero);
      svc.huy();
      final kq = await tuongLai;
      expect(soGoi, 1);
      expect(kq!.daHuy, isTrue);
      expect(kq.dungOfflineToanBai, isTrue);
      // Kết thúc request nền để guard chung toàn app mở lại
      // cho các test sau.
      treo.complete(const PhanHoiAiLuanSau('{}'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(svc.dangChay, isFalse);
    });

    test('nên sửa 2: service mới sau dispose vẫn chặn song song '
        '(guard tĩnh toàn app)', () async {
      final treo = Completer<PhanHoiAiLuanSau>();
      var soGoi = 0;
      Future<PhanHoiAiLuanSau> chatTreo(YeuCauAiLuanSau yc) {
        yc.tranRequest.tieuThu();
        soGoi++;
        return treo.future;
      }

      final svc1 = TuViLuanSauAiService(chat: chatTreo);
      final tuongLai1 = svc1.chay(danYMau());
      await Future<void>.delayed(Duration.zero);
      svc1.huy();
      final kq1 = await tuongLai1;
      expect(kq1!.daHuy, isTrue);
      // Section/service dựng lại (rời trang rồi mở lại
      // nhanh): service mới thấy guard chung còn giữ, chạy
      // ngay bị chặn, tổng gọi nền vẫn 1.
      final svc2 = TuViLuanSauAiService(
        chat: (yc) async {
          soGoi++;
          return PhanHoiAiLuanSau(jsonDatTuMessages(yc.messages));
        },
      );
      expect(svc2.dangChay, isTrue);
      expect(await svc2.chay(danYMau()), isNull);
      expect(soGoi, 1);
      // Nền kết thúc thật thì service mới chạy được.
      treo.complete(const PhanHoiAiLuanSau('{}'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(svc2.dangChay, isFalse);
      final kq2 = await svc2.chay(danYMau());
      expect(kq2!.lop2, hasLength(10));
      expect(soGoi, 3);
    });

    test(
      'C3: hủy rồi chạy lại ngay không song song; nền xong mới chạy',
      () async {
        final treo = Completer<PhanHoiAiLuanSau>();
        var soGoi = 0;
        final daHuyCacLuot = <bool Function()>[];
        final svc = TuViLuanSauAiService(
          chat: (yc) {
            yc.tranRequest.tieuThu();
            soGoi++;
            daHuyCacLuot.add(yc.daHuy);
            if (soGoi == 1) return treo.future;
            return Future.value(
              PhanHoiAiLuanSau(jsonDatTuMessages(yc.messages)),
            );
          },
        );
        final tuongLai1 = svc.chay(danYMau());
        await Future<void>.delayed(Duration.zero);
        // Bấm đúp khi đang chạy: chặn.
        expect(await svc.chay(danYMau()), isNull);
        svc.huy();
        final kq1 = await tuongLai1;
        expect(kq1!.daHuy, isTrue);
        // Chạy lại ngay khi request nền chưa kết thúc: chặn,
        // không song song, không phát sinh request mới.
        expect(svc.dangChay, isTrue);
        expect(await svc.chay(danYMau()), isNull);
        expect(soGoi, 1);
        expect(daHuyCacLuot.first(), isTrue);
        // Nền kết thúc thật thì guard mới mở; cờ hủy lượt cũ
        // vẫn true (không bị lượt mới đặt lại).
        treo.complete(const PhanHoiAiLuanSau('{}'));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(svc.dangChay, isFalse);
        final kq2 = await svc.chay(danYMau());
        expect(kq2!.lop2, hasLength(10));
        expect(soGoi, 3); // 1 lượt hủy + 2 request chính lượt mới
        expect(kq2.soRequestDaGui, lessThanOrEqualTo(4));
        expect(daHuyCacLuot.first(), isTrue);
      },
    );

    test(
      'B0: usage thật hai chính tổng 7.369 không bị bỏ rơi offline',
      () async {
        var luot = 0;
        final svc = TuViLuanSauAiService(
          chat: (yc) async {
            yc.tranRequest.tieuThu();
            luot++;
            return PhanHoiAiLuanSau(
              jsonDatTuMessages(yc.messages),
              // Tổng hai chính đúng usage thật tối đa đo B0.
              tokenVao: luot == 1 ? 3400 : 3969,
              tokenRa: 900,
            );
          },
        );
        final kq = await svc.chay(danYMau());
        expect(kq!.tokenVaoThat, 7369);
        expect(kq.dungOfflineToanBai, isFalse);
        expect(kq.lyDo, isNot(contains('usage-that-vuot-tran')));
      },
    );

    test('ước tính ký tự/1,9 không thấp hơn usage thật B0', () {
      // Prompt hai chính 14.590–15.623 ký tự (12 lá vàng) cho
      // usage thật 6.645–7.369: ước tính phải ≥ usage tối đa
      // khi ghép với prompt ngắn nhất, tức không hứa rẻ hơn thật.
      final messages = [
        {'role': 'user', 'content': 'a' * 14590},
      ];
      expect(
        DanYLuanSauKiem.uocTinhTokenVao(messages),
        greaterThanOrEqualTo(7369),
      );
    });

    test('usage thật vượt trần: bỏ AI, không gọi tiếp', () async {
      var soGoi = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          yc.tranRequest.tieuThu();
          soGoi++;
          return PhanHoiAiLuanSau(
            jsonDatTuMessages(yc.messages),
            tokenVao: 10001,
            tokenRa: 10,
          );
        },
      );
      final kq = await svc.chay(danYMau());
      expect(soGoi, 1);
      expect(kq!.dungOfflineToanBai, isTrue);
      expect(kq.lyDo, contains('usage-that-vuot-tran'));
    });

    test(
      'lỗi provider một nhóm: nhóm kia vẫn chạy, phần hỏng offline',
      () async {
        var luot = 0;
        final svc = TuViLuanSauAiService(
          chat: (yc) async {
            yc.tranRequest.tieuThu();
            luot++;
            if (luot == 1) throw const AiException('lỗi giả');
            return PhanHoiAiLuanSau(jsonDatTuMessages(yc.messages));
          },
        );
        final kq = await svc.chay(danYMau());
        expect(kq!.lop2, isEmpty);
        expect(kq.thangNoiBat, isNotEmpty);
      },
    );
  });

  group('adapter AiService: ngân sách + 64KB + instant', () {
    late HttpServer server;
    late String baseUrl;
    late List<Map<String, dynamic>> bodies;
    var cheDo = 'dat';

    setUp(() async {
      bodies = [];
      cheDo = 'dat';
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://127.0.0.1:${server.port}/v1';
      server.listen((req) async {
        final raw = await utf8.decoder.bind(req).join();
        bodies.add(jsonDecode(raw) as Map<String, dynamic>);
        req.response.headers.contentType = ContentType.json;
        final b = bodies.last;
        if (cheDo == 'tu-choi-reasoning' && b.containsKey('reasoning_effort')) {
          req.response.statusCode = 400;
          req.response.write(
            '{"error":{"message":"unsupported parameter: '
            'reasoning_effort"}}',
          );
        } else if (cheDo == 'body-lon') {
          req.response.write(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'x' * (70 * 1024)},
                },
              ],
            }),
          );
        } else {
          // Trả JSON đạt theo payload trong messages + usage.
          final messages = [
            for (final m in b['messages'] as List)
              {
                'role': (m as Map)['role'] as String,
                'content': m['content'] as String,
              },
          ];
          req.response.write(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': jsonDatTuMessages(messages)},
                  'finish_reason': 'stop',
                },
              ],
              'usage': {'prompt_tokens': 100, 'completion_tokens': 50},
            }),
          );
        }
        await req.response.close();
      });
    });

    tearDown(() async => server.close(force: true));

    AiService svcAi() => AiService(
      baseUrl: baseUrl,
      apiKey: 'khoa-gia-test',
      model: 'mercury-3',
      retryDelay: Duration.zero,
    );

    test('đường lui instant trừ ngân sách; hết suất không gửi thêm', () async {
      cheDo = 'tu-choi-reasoning';
      final tran = AiTranRequest(1);
      final chat = TuViLuanSauAiService.chatTuAiService(svcAi());
      await expectLater(
        chat(
          YeuCauAiLuanSau(
            messages: const [
              {'role': 'user', 'content': 'xin chào'},
            ],
            maxTokens: 100,
            tranRequest: tran,
            daHuy: () => false,
          ),
        ),
        throwsA(isA<AiException>()),
      );
      expect(bodies, hasLength(1));
      expect(bodies.single['reasoning_effort'], 'instant');
      expect(tran.daDung, 1);
    });

    test('body phản hồi quá 64KB bị chặn ở adapter', () async {
      cheDo = 'body-lon';
      final svc = TuViLuanSauAiService(
        chat: TuViLuanSauAiService.chatTuAiService(svcAi()),
      );
      final kq = await svc.chay(danYMau());
      // Lớp 2 chính + tháng chính đều lỗi body; không thử lại
      // tầng luận sâu cho lỗi gọi, rơi offline toàn bài.
      expect(bodies.length, lessThanOrEqualTo(4));
      expect(kq!.dungOfflineToanBai, isTrue);
    });

    test('luồng thật qua AiService local: usage cộng, 2 request', () async {
      final svc = TuViLuanSauAiService(
        chat: TuViLuanSauAiService.chatTuAiService(svcAi()),
      );
      final kq = await svc.chay(danYMau());
      expect(bodies, hasLength(2));
      expect(bodies.first['reasoning_effort'], 'instant');
      expect(bodies.first['max_tokens'], 2400);
      expect(kq!.lop2, hasLength(10));
      expect(kq.tokenVaoThat, 200);
      expect(kq.tokenRaThat, 100);
      expect(kq.soRequestDaGui, 2);
    });
  });
}
