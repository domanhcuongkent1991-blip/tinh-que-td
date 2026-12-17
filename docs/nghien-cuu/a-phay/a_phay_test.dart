import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'tuvi_luan_sau_a_phay.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Test lõi A′ (nghiên cứu 17/12/2026 mục 4/6/9–12): dựng 15 mục
/// từ khung khóa/bài offline thật, validator cơ học từng nhóm,
/// service mock chatFn (không gọi provider) lịch 4 request/sửa/
/// retry/sổ token/provider không usage/hủy/fallback từng mục.

KhungKhoa khungGia({
  required String ma,
  String nhom = 'lop2',
  String vai = 'khung',
  String phia = 'trungTinh',
  List<String> gachCanCu = const [
    'Đại hạn 42–51 tuổi tại cung Quan Lộc (Thái Dương, Thiên Lương)',
    'Thái Dương Hóa Lộc gốc tại cung Quan Lộc',
  ],
  int? thang,
}) => KhungKhoa(
  maNoiBo: ma,
  nhom: nhom,
  nhan: 'Nhãn $ma',
  gachYChinh: 'Ý chính engine của $ma: hai phía cùng hiện trong mạch năm.',
  gachCanCu: gachCanCu,
  doanNoiOffline:
      'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng '
      'đoạn, không nghiêng hẳn về một phía nào.',
  coSlotAi: true,
  loai: 'khuynhHuong',
  phia: phia,
  vai: vai,
  yChinhRut: 'Khuynh hướng: hai phía cùng hiện trong mạch này.',
  tranChuNoi: nhom == 'thang' ? 60 : 45,
  thang: thang,
);

BaiKhungKhoa baiGia() {
  const vaiLop2 = [
    'khung',
    'khung',
    'cung-nam',
    'luu-nien',
    'chuyen-mach',
    'dong-loc',
    'dong-quyen-khoa',
    'dong-ky',
    'phuong-dien',
    'nhip-thang',
    'dieu-kien',
  ];
  return BaiKhungKhoa(
    lop2: [
      for (var i = 0; i < 11; i++)
        khungGia(
          ma: 'ND-NAM-${(i + 1).toString().padLeft(2, '0')}',
          vai: vaiLop2[i],
          // Chuyển mạch thiếu căn cứ như khung khóa thật.
          gachCanCu: vaiLop2[i] == 'chuyen-mach'
              ? const []
              : khungGia(ma: 'x').gachCanCu,
        ),
    ],
    thang: [
      for (var i = 0; i < 4; i++)
        khungGia(
          ma: 'ND-T0${i + 1}-TONG',
          nhom: 'thang',
          vai: 'thang-tong-hop',
          thang: i + 1,
          gachCanCu: const [
            'Cung tháng 1 âm lịch là Quan Lộc (chi Tý), nhãn Thuận',
            'Cung tháng trùng cung tiểu hạn của năm',
            'Thiên Lương Lưu Hóa Khoa năm 2026 tại cung Quan Lộc',
          ],
        ),
    ],
  );
}

/// Câu trung tính ~28 chữ qua validator (không thực thể/khuyên/
/// nhân quả/vai trò/số). Biến thể theo chỉ số để không lặp
/// nguyên văn trong mục (validator gắn cờ `cau-lap`).
const cauTrungTinh =
    'Mạch của mục này hiện rõ trong nhịp chung của năm, phía đỡ '
    'và điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ '
    'của chặng đang xét.';

const _duoiCau = [
  'của chặng đang xét.',
  'của đoạn đang xét.',
  'của phần đang xét.',
  'của khoảng đang xét.',
  'của mạch đang xét.',
];

String cauTrungTinhSo(int i) => cauTrungTinh.replaceAll(
  'của chặng đang xét.',
  _duoiCau[i % _duoiCau.length],
);

List<Map<String, String>> cauDatCho(Map<String, dynamic> muc) {
  final canCu = muc['canCu'] as List;
  final max = (muc['doDaiChu'] as List)[1] as int;
  final soCau = max <= 70 ? 2 : (max <= 105 ? 3 : 4);
  return [
    for (var i = 0; i < soCau; i++)
      {
        'maE': (canCu[i % canCu.length] as Map)['maE'] as String,
        'noiDung': cauTrungTinhSo(i),
      },
  ];
}

class YeuCauGhi {
  YeuCauGhi(this.payload, this.maxTokens, this.system);
  final Map<String, dynamic> payload;
  final int maxTokens;
  final String system;
}

/// Mock chatFn: trừ ngân sách request, trả mục đạt theo payload;
/// [bienDoi] đổi nội dung/usage/lỗi từng lượt gọi.
ChatAiLuanSauFn mockChat(
  List<YeuCauGhi> ghi, {
  String? Function(Map<String, dynamic> payload, int lanGoi)? raw,
  (int?, int?)? Function(int lanGoi)? usage,
  bool Function(int lanGoi)? nemLoi,
  void Function(int lanGoi)? sauGoi,
}) {
  var lanGoi = 0;
  return (yeuCau) async {
    lanGoi++;
    yeuCau.tranRequest.tieuThu();
    final payload =
        jsonDecode(yeuCau.messages[1]['content']!) as Map<String, dynamic>;
    ghi.add(
      YeuCauGhi(payload, yeuCau.maxTokens, yeuCau.messages[0]['content']!),
    );
    if (nemLoi?.call(lanGoi) ?? false) {
      throw StateError('provider loi gia lap');
    }
    final rawTra = raw?.call(payload, lanGoi);
    final (vao, ra) = usage?.call(lanGoi) ?? (500, 500);
    sauGoi?.call(lanGoi);
    if (rawTra != null) {
      return PhanHoiAiLuanSau(rawTra, tokenVao: vao, tokenRa: ra);
    }
    return PhanHoiAiLuanSau(
      jsonEncode({
        'muc': [
          for (final m in payload['muc'] as List)
            {'ma': (m as Map)['ma'], 'cau': cauDatCho(m.cast())},
        ],
      }),
      tokenVao: vao,
      tokenRa: ra,
    );
  };
}

void main() {
  group('dựng mục A′', () {
    test('15 mục M01..M15, 11 lớp 2 + 4 tháng, chuyển mạch offline', () {
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      expect(bai.duChuan, isTrue);
      expect(bai.muc.map((m) => m.ma), [
        for (var i = 1; i <= 15; i++) 'M${i.toString().padLeft(2, '0')}',
      ]);
      expect(bai.lop2.length, 11);
      expect(bai.thang.length, 4);
      final chuyenMach = bai.muc.firstWhere((m) => m.vai == 'chuyen-mach');
      expect(chuyenMach.canCu, isEmpty);
      expect(chuyenMach.coTheGui, isFalse);
      expect(chuyenMach.vanOffline, chuyenMach.doanOffline);
      expect(chuyenMach.vanOffline, isNot(contains('Ý chính engine')));
      expect(chuyenMach.gachCanCuHienThi, isEmpty);
      expect(bai.thanhPhanVan.length, 15);
      // Căn cứ E + allowlist trích từ căn cứ/ý chính.
      final m1 = bai.muc.first;
      expect(m1.canCu.map((e) => e.ma), ['M01-E1', 'M01-E2']);
      expect(m1.canCu[1].chieu, 'thuan'); // Hóa Lộc.
      expect(m1.allowlistChuan, contains('thai duong'));
      expect(m1.allowlistChuan, contains('hoa loc'));
      expect(m1.allowlistHien, contains('Thái Dương'));
      // Phân tầng độ dài: lớp 2 giả 2E, tháng giả 3E.
      expect((m1.doDaiMin, m1.doDaiMax), (70, 105));
      expect((bai.thang.first.doDaiMin, bai.thang.first.doDaiMax), (90, 140));
    });

    test('dựng từ bài offline thật đủ chuẩn hoặc báo lỗi dựng rõ', () {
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
      final bai = DungAPhay.tuBaiOffline(offline);
      expect(bai.lop2.length, 11);
      expect(bai.muc.length, 11 + bai.thang.length);
      for (final m in bai.muc) {
        for (final e in m.canCu) {
          expect(e.ma, startsWith('${m.ma}-E'));
          expect(e.noiDung, isNotEmpty);
        }
      }
    });

    test('payload đóng: không tên/ngày sinh/giới/toàn 12 cung', () {
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      final messages = APhayAiService.dungMessages(
        muc: [
          for (final m in bai.lop2)
            if (m.coTheGui) m,
        ],
      );
      final payload = messages[1]['content']!;
      for (final cam in [
        'ngaySinh',
        'gioiTinh',
        'tenNguoi',
        '1975',
        'CC BY-NC',
      ]) {
        expect(payload, isNot(contains(cam)), reason: cam);
      }
      final giaiMa = jsonDecode(payload) as Map<String, dynamic>;
      expect(giaiMa.keys.toSet(), {'phienBan', 'yeuCau', 'muc'});
      final muc0 = (giaiMa['muc'] as List).first as Map;
      expect(muc0.keys.toSet(), {
        'ma',
        'vai',
        'phia',
        'yChinh',
        'canCu',
        'doDaiChu',
      });
      // Prompt hằng số, không few-shot/RAG.
      expect(messages[0]['content'], APhayAiService.systemPrompt);
    });
  });

  group('validator A′', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> cauDat() => [
      for (var i = 0; i < 3; i++)
        CauAPhay(maE: 'M01-E${i % 2 + 1}', noiDung: cauTrungTinhSo(i)),
    ];

    test('mục đạt rỗng lỗi', () {
      expect(ValidatorAPhay.kiem(m1, cauDat()), isEmpty);
    });

    test('mã E lạ / mã mục khác / lộ mã trong văn', () {
      final cau = cauDat();
      cau[0] = const CauAPhay(maE: 'M02-E1', noiDung: cauTrungTinh);
      expect(ValidatorAPhay.kiem(m1, cau), contains('ma-e-la'));
      cau[0] = const CauAPhay(
        maE: 'M01-E1',
        noiDung:
            'Theo M01-E1 mạch này hiện rõ trong nhịp chung của '
            'năm, hai phía cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét.',
      );
      expect(ValidatorAPhay.kiem(m1, cau), contains('lo-ma-trong-van'));
    });

    test('thực thể ngoài allowlist + sao nhạy cảm', () {
      final cau = cauDat();
      cau[0] = const CauAPhay(
        maE: 'M01-E1',
        noiDung:
            'Thái Âm hiện rõ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét.',
      );
      expect(
        ValidatorAPhay.kiem(m1, cau),
        contains('thuc-the-ngoai-allowlist'),
      );
      cau[0] = const CauAPhay(
        maE: 'M01-E1',
        noiDung:
            'Tang Môn hiện rõ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét.',
      );
      expect(ValidatorAPhay.kiem(m1, cau), contains('sao-nhay-cam'));
    });

    test('số mới, khuyên, tuyệt đối, nhân quả, vai trò, chiều phía', () {
      List<String> kiemCauDau(String noiDung, {String maE = 'M01-E1'}) {
        final cau = cauDat();
        cau[0] = CauAPhay(maE: maE, noiDung: noiDung);
        return ValidatorAPhay.kiem(m1, cau);
      }

      expect(
        kiemCauDau(
          'Mạch này kéo dài 7 đoạn trong nhịp chung của năm, phía '
          'đỡ và điểm vướng cùng để lại dấu riêng trong từng phần '
          'nhỏ của chặng đang xét.',
        ),
        contains('so-moi'),
      );
      expect(
        kiemCauDau(
          'Bạn nên giữ nhịp này trong mạch chung của năm, phía đỡ '
          'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
          'nhỏ của chặng đang xét.',
        ),
        contains('khuyen'),
      );
      expect(
        kiemCauDau(
          'Mạch này chắc chắn nghiêng hẳn trong nhịp chung của năm, '
          'phía đỡ và điểm vướng cùng để lại dấu riêng trong từng '
          'đoạn nhỏ của chặng đang xét.',
        ),
        contains('khuyen-phan-tuyet-doi'),
      );
      expect(
        kiemCauDau(
          'Mạch này hiện rõ, vì thế nhịp chung của năm đổi sắc, '
          'phía đỡ và điểm vướng cùng để lại dấu riêng trong từng '
          'đoạn nhỏ của chặng đang xét.',
        ),
        contains('nhan-qua-thoi-gian-ngoai-goi'),
      );
      expect(
        kiemCauDau(
          'Người chồng hiện rõ trong nhịp chung của năm, phía đỡ '
          'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
          'nhỏ của chặng đang xét.',
        ),
        contains('danh-tu-vai-tro-ngoai-allowlist'),
      );
      // E2 Hóa Lộc chiều thuận, câu cực tính vướng → chiều phía.
      expect(
        kiemCauDau(
          'Mạch này bị chặn và đình trệ trong nhịp chung của năm, '
          'điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ '
          'của chặng đang xét.',
          maE: 'M01-E2',
        ),
        contains('chieu-phia'),
      );
    });

    test('độ dài phân tầng + câu gộp + tiếng Việt', () {
      expect(
        ValidatorAPhay.kiem(m1, cauDat().sublist(0, 1)),
        contains('do-dai-ngan'),
      );
      final cau = cauDat();
      cau[0] = const CauAPhay(
        maE: 'M01-E1',
        noiDung:
            'Mạch này hiện rõ trong năm. Phía đỡ và điểm vướng '
            'cùng để lại dấu riêng trong từng đoạn nhỏ của chặng '
            'đang xét thêm nữa.',
      );
      expect(ValidatorAPhay.kiem(m1, cau), contains('cau-gop'));
      cau[0] = const CauAPhay(
        maE: 'M01-E1',
        noiDung:
            'This section shows a clear pattern during the '
            'whole year with both sides leaving separate marks in '
            'every smaller part of the period.',
      );
      expect(ValidatorAPhay.kiem(m1, cau), contains('ngon-ngu-dau'));
    });
  });

  group('service A′ mock, không gọi provider', () {
    test('đạt đủ mục gửi được trong 2 request, không sửa/retry thừa', () async {
      final ghi = <YeuCauGhi>[];
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      final kq = await APhayAiService(chatFn: mockChat(ghi)).chay(bai);
      expect(ghi.length, 2);
      expect(kq.soRequest, 2);
      expect(kq.maAiDat.length, 14); // 15 trừ chuyển mạch offline.
      expect(kq.maLoi, contains('muc-thieu-can-cu'));
      expect(kq.tokenVaoSo, 1000);
      expect(kq.tokenRaSo, 1000);
      // Bound từng request đúng phân bổ mới, công thức cấp ra
      // không vượt phân bổ R1/R2.
      expect(ghi[0].maxTokens, lessThanOrEqualTo(2900));
      expect(ghi[1].maxTokens, lessThanOrEqualTo(1600));
      expect(
        APhayAiService.congThucCapRa([
          for (final m in bai.lop2)
            if (m.coTheGui) m,
        ]),
        lessThanOrEqualTo(APhayAiService.phanBoBound[0].$2),
      );
      expect(
        APhayAiService.congThucCapRa(bai.thang),
        lessThanOrEqualTo(APhayAiService.phanBoBound[1].$2),
      );
      // Kết quả trả câu đạt kèm mã E + attempts.
      expect(kq.cauTheoMuc.length, 14);
      expect(kq.cauTheoMuc['M01']!.first.maE, 'M01-E1');
      expect(
        kq.vanHien['M01'],
        kq.cauTheoMuc['M01']!.map((c) => c.noiDung).join(' '),
      );
      expect(kq.attempts.length, 2);
      expect(kq.attempts.every((a) => a.usageHopLe), isTrue);
      expect(
        APhayAiService.phanBoBound.fold<int>(0, (t, p) => t + p.$1),
        10000,
      );
      expect(APhayAiService.phanBoBound.fold<int>(0, (t, p) => t + p.$2), 6000);
      // Mã lỗi đóng.
      expect(kq.maLoi.toSet().difference(APhayMaLoi.tatCa), isEmpty);
    });

    test('mục gắn cờ được sửa ở request 3, retry request 4 còn hỏng', () async {
      final ghi = <YeuCauGhi>[];
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      String? raw(Map<String, dynamic> payload, int lanGoi) {
        if (lanGoi == 1) {
          // M01 hỏng validator (số mới), còn lại đạt.
          return jsonEncode({
            'muc': [
              for (final m in payload['muc'] as List)
                {
                  'ma': (m as Map)['ma'],
                  'cau': m['ma'] == 'M01'
                      ? [
                          {
                            'maE': 'M01-E1',
                            'noiDung':
                                'Mạch này kéo dài 7 đoạn trong '
                                'nhịp chung của năm, phía đỡ và điểm '
                                'vướng cùng để lại dấu riêng trong '
                                'từng phần nhỏ của chặng đang xét.',
                          },
                        ]
                      : cauDatCho(m.cast()),
                },
            ],
          });
        }
        if (lanGoi == 3) {
          // Request sửa chỉ hỏi đúng M01 kèm mã lỗi gắn cờ, vẫn hỏng.
          expect((payload['muc'] as List).length, 1);
          final muc = (payload['muc'] as List).first as Map;
          expect(muc['ma'], 'M01');
          expect(muc['loiGanCo'], contains('so-moi'));
          return jsonEncode({
            'muc': [
              {
                'ma': 'M01',
                'cau': [
                  {'maE': 'M01-E1', 'noiDung': 'Ngắn.'},
                ],
              },
            ],
          });
        }
        return null; // R2 tháng + R4 retry đạt.
      }

      final kq = await APhayAiService(chatFn: mockChat(ghi, raw: raw))
          .chay(bai);
      expect(ghi.length, 4);
      expect(kq.maAiDat, contains('M01'));
      expect(kq.maAiDat.length, 14);
    });

    test('JSON hỏng + provider lỗi: fallback từng mục offline', () async {
      final ghi = <YeuCauGhi>[];
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      final kq = await APhayAiService(
        chatFn: mockChat(
          ghi,
          raw: (payload, lanGoi) => lanGoi == 1 ? 'không phải json' : null,
          nemLoi: (lanGoi) => lanGoi == 2,
        ),
      ).chay(bai);
      // Bound R3/R4 phân bổ lại sổ còn lại thật (R1 usage
      // thấp, R2 lỗi trước gửi không tốn sổ) nên sửa được toàn
      // bộ mục hỏng ở R3+R4 trong trần 16.000, không nới sổ.
      expect(ghi.length, 4);
      expect(kq.maAiDat.length, 14);
      expect(kq.maLoi, contains('json-hong'));
      // Ném lỗi không attempt = lỗi trước gửi, không bịa HTTP.
      expect(kq.maLoi, contains('loi-truoc-gui'));
      expect(
        kq.attempts.any((a) => a.truocGui && a.httpStatus == null),
        isTrue,
      );
      for (final m in bai.muc) {
        expect(kq.vanHien[m.ma], isNotEmpty);
      }
    });

    test('provider không usage fail-closed: bỏ phản hồi, dừng gọi', () async {
      final ghi = <YeuCauGhi>[];
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      final kq = await APhayAiService(
        chatFn: mockChat(ghi, usage: (_) => (null, null)),
      ).chay(bai);
      expect(ghi.length, 1);
      expect(kq.maAiDat, isEmpty);
      expect(kq.maLoi, contains('provider-khong-usage'));
      for (final m in bai.muc) {
        expect(kq.vanHien[m.ma], m.vanOffline);
      }
    });

    test('hủy sau request 1 giữ mục lớp 2 đã đạt, tháng offline', () async {
      final ghi = <YeuCauGhi>[];
      var huy = false;
      final bai = DungAPhay.tuKhungKhoa(baiGia());
      final kq = await APhayAiService(
        chatFn: mockChat(ghi, sauGoi: (lanGoi) => huy = lanGoi >= 1),
      ).chay(bai, daHuy: () => huy);
      // Phản hồi về sau hủy không gộp (cờ bật trong lúc gọi R1).
      expect(ghi.length, 1);
      expect(kq.daHuy, isTrue);
      expect(kq.maLoi, contains('da-huy'));
      for (final m in bai.muc) {
        expect(kq.vanHien[m.ma], isNotEmpty);
      }
    });

    test('bài không đủ 11+4 fail-closed, không gọi provider', () async {
      final ghi = <YeuCauGhi>[];
      final baiHong = DungAPhay.tuKhungKhoa(
        BaiKhungKhoa(lop2: baiGia().lop2.sublist(0, 5), thang: const []),
      );
      final kq = await APhayAiService(chatFn: mockChat(ghi)).chay(baiHong);
      expect(ghi, isEmpty);
      expect(kq.maLoi, contains('dan-y-hong'));
      expect(kq.maAiDat, isEmpty);
    });

    test('JSON đóng: khóa lạ/trùng mã/phần tử lạ hỏng toàn phản hồi', () {
      expect(
        APhayAiService.phanTichJson('{"muc":[],"thua":1}', {'M01'}),
        isNull,
      );
      final kq = APhayAiService.phanTichJson(
        jsonEncode({
          'muc': [
            {
              'ma': 'M01',
              'cau': [
                {'maE': 'M01-E1', 'noiDung': 'Câu một.'},
              ],
              'thua': 1,
            },
            {
              'ma': 'M02',
              'cau': [
                {'maE': 'M02-E1', 'noiDung': 'Câu hai.'},
              ],
            },
            {
              'ma': 'M02',
              'cau': [
                {'maE': 'M02-E1', 'noiDung': 'Câu trùng.'},
              ],
            },
          ],
        }),
        {'M01', 'M02'},
      );
      expect(kq, isNull);
      // Trùng 3 lần / khóa lạ rồi bản tốt: không sống lại.
      String rawLap(int n) => jsonEncode({
        'muc': [
          for (var i = 0; i < n; i++)
            {
              'ma': 'M01',
              'cau': [
                {'maE': 'M01-E1', 'noiDung': 'Câu $i.'},
              ],
            },
        ],
      });
      expect(APhayAiService.phanTichJson(rawLap(3), {'M01'}), isNull);
      expect(APhayAiService.phanTichJson(rawLap(4), {'M01'}), isNull);
      final khoaLaTruoc = jsonEncode({
        'muc': [
          {
            'ma': 'M01',
            'cau': [
              {'maE': 'M01-E1', 'noiDung': 'Câu.'},
            ],
            'thua': 1,
          },
          {
            'ma': 'M01',
            'cau': [
              {'maE': 'M01-E1', 'noiDung': 'Câu hai.'},
            ],
          },
        ],
      });
      expect(APhayAiService.phanTichJson(khoaLaTruoc, {'M01'}), isNull);
    });
  });

  group('sửa chặn A′ 17/12 (phản biện/audit/soát)', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> dat(String dau, {String maE = 'M01-E1'}) => [
      CauAPhay(maE: maE, noiDung: dau),
      CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
      CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
    ];

    test('câu lặp nguyên văn trong mục gắn cờ cau-lap', () {
      final cau = [
        for (var i = 0; i < 3; i++)
          CauAPhay(maE: 'M01-E${i % 2 + 1}', noiDung: cauTrungTinh),
      ];
      expect(ValidatorAPhay.kiem(m1, cau), contains('cau-lap'));
    });

    test('thực thể trần viết hoa/ngữ cảnh; dương tính giả tránh', () {
      // Kình/Đà/Hỏa/Linh/Mệnh/Giáp/Tý/Lộc/Kỵ ngoài gói E1.
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Kình, Đà, Hỏa, Linh cùng Mệnh và Giáp, Tý hiện rõ '
            'trong nhịp chung của năm, phía đỡ và điểm vướng cùng '
            'để lại dấu riêng từng đoạn nhỏ này.',
          ),
        ),
        contains('thuc-the-ngoai-allowlist'),
      );
      // Dãy trường sinh xuyên dấu câu.
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Suy, Bệnh, Tử, Mộ, Tuyệt, Thai, Dưỡng hiện rõ trong '
            'nhịp chung của năm, phía đỡ và điểm vướng cùng để '
            'lại dấu riêng trong từng đoạn nhỏ này.',
          ),
        ),
        contains('thuc-the-ngoai-allowlist'),
      );
      // thân thường / tử tế / cục diện / cùng mệnh: không bắt.
      final loi = ValidatorAPhay.kiem(
        m1,
        dat(
          'Thân thể thư thả, cách ứng xử tử tế và cục diện chung '
          'cùng mệnh mạch của năm hiện rõ, phía đỡ và điểm vướng '
          'cùng để lại dấu riêng trong từng đoạn nhỏ này.',
        ),
      );
      expect(loi, isNot(contains('thuc-the-ngoai-allowlist')));
    });

    test('thực thể theo E gắn câu, không mượn E khác', () {
      // Thái Dương/Hóa Lộc thuộc E2; gắn E1 (đại hạn Quan Lộc
      // có Thái Dương nhưng không Hóa Lộc) phải bị bắt.
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Thái Dương Hóa Lộc hiện rõ trong nhịp chung của năm, '
            'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
            'từng đoạn nhỏ của chặng đang xét này.',
          ),
        ),
        contains('thuc-the-ngoai-allowlist'),
      );
    });

    test('số-đơn vị cặp + khuyên cần tránh/nên cân nhắc/tránh lệnh', () {
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Mạch này gồm 42 tháng và 51 việc trong nhịp chung '
            'của năm, phía đỡ và điểm vướng cùng để lại dấu '
            'riêng trong từng đoạn nhỏ của chặng này.',
          ),
        ),
        contains('so-thoi-gian-ngoai-goi'),
      );
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Mạch này kéo dài một năm trong nhịp chung của năm, '
            'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
            'từng đoạn nhỏ của chặng đang xét này.',
          ),
        ),
        contains('so-thoi-gian-ngoai-goi'),
      );
      for (final cau in [
        'Tránh quyết định vội và giữ tiền mặt trong nhịp chung '
            'của năm, phía đỡ và điểm vướng cùng để lại dấu riêng '
            'trong từng đoạn nhỏ của chặng này.',
        'Cần tránh quyết định vội trong nhịp chung của năm, '
            'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
            'từng đoạn nhỏ của chặng đang xét này.',
        'Bạn nên cân nhắc kỹ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét thêm này.',
      ]) {
        expect(ValidatorAPhay.kiem(m1, dat(cau)), contains('khuyen'));
      }
    });

    test('sao nhạy cảm: lọc E gửi + allowlist, validator vẫn cấm', () {
      final khung = baiGia();
      final baiNhay = DungAPhay.tuKhungKhoa(
        BaiKhungKhoa(
          lop2: [
            khungGia(
              ma: 'ND-NAM-01',
              gachCanCu: const [
                'Lưu Tang Môn tại cung Quan Lộc, Bạch Hổ lưu và '
                    'Khốc, Hư cùng hiện',
                'Thái Dương Hóa Lộc gốc tại cung Quan Lộc',
              ],
            ),
            ...khung.lop2.skip(1),
          ],
          thang: khung.thang,
        ),
      );
      final muc = baiNhay.muc.first;
      expect(muc.canCu.first.noiDungGui, contains('mặt nhạy cảm'));
      expect(muc.canCu.first.noiDungGui, isNot(contains('Tang Môn')));
      expect(muc.canCu.first.noiDungGui, isNot(contains('Bạch Hổ')));
      expect(muc.allowlistHien, isNot(contains('Tang Môn')));
      final payload = jsonEncode(APhayAiService.dungPayload(muc: [muc]));
      expect(payload, isNot(contains('Tang Môn')));
      expect(APhayAiService.systemPrompt, contains('không nêu tên'));
      expect(APhayAiService.systemPrompt, isNot(contains('nhãn')));
      // Validator cấm cả rút gọn Khốc/Hư và không dấu.
      for (final ten in ['Khốc', 'Hư', 'Tang Mon', 'Thien Hu']) {
        expect(
          ValidatorAPhay.kiem(
            m1,
            dat(
              '$ten hiện rõ trong nhịp chung của năm, phía đỡ và '
              'điểm vướng cùng để lại dấu riêng trong từng đoạn '
              'nhỏ của chặng đang xét thêm này.',
            ),
          ),
          contains('sao-nhay-cam'),
          reason: ten,
        );
      }
    });

    test('quanHe/chieu ranh giới từ + phủ định + hai phía', () {
      final khung = baiGia();
      final baiBien = DungAPhay.tuKhungKhoa(
        BaiKhungKhoa(
          lop2: [
            khungGia(
              ma: 'ND-NAM-01',
              gachCanCu: const [
                'Mạch tập trung, lưu ý không có Hóa Kỵ tại cung '
                    'Quan Lộc',
                'Hóa Lộc và Hóa Kỵ cùng hiện tại cung Quan Lộc',
              ],
            ),
            ...khung.lop2.skip(1),
          ],
          thang: khung.thang,
        ),
      );
      final e = baiBien.muc.first.canCu;
      expect(e[0].quanHe, 'dong-tai-cung'); // tập trung ≠ trùng lớp
      expect(e[0].chieu, 'trungTinh'); // không có Hóa Kỵ
      expect(e[1].chieu, 'trungTinh'); // thuận + vướng cùng hiện
    });

    test('usage 0/âm/thiếu ở thành công và attempt lỗi: dừng gọi', () async {
      for (final usage in [(0, 0), (-5, 500), (500, 0)]) {
        final ghi = <YeuCauGhi>[];
        final kq = await APhayAiService(
          chatFn: mockChat(ghi, usage: (_) => usage),
        ).chay(bai);
        expect(ghi.length, 1, reason: '$usage');
        expect(kq.maAiDat, isEmpty);
        expect(kq.maLoi, contains('provider-khong-usage'));
      }
      // Attempt lỗi 500 không usage: dừng, không gọi request sau.
      var lan = 0;
      final kq = await APhayAiService(
        chatFn: (yeuCau) async {
          lan++;
          yeuCau.tranRequest.tieuThu();
          yeuCau.onAttempt?.call(
            const AiAttemptUsage(
              thuTu: 1,
              httpStatus: 500,
              tuChoiTruocSinh: false,
            ),
          );
          throw StateError('500 khong usage');
        },
      ).chay(bai);
      expect(lan, 1);
      expect(kq.soRequest, 1);
      expect(kq.maLoi, contains('provider-khong-usage'));
      expect(kq.attempts.single.httpStatus, 500);
    });

    test('văn hiện chuẩn hóa NFC/gỡ ký tự ẩn-bidi', () async {
      final ghi = <YeuCauGhi>[];
      String? raw(Map<String, dynamic> payload, int lanGoi) {
        if (lanGoi > 1) return null;
        return jsonEncode({
          'muc': [
            for (final m in payload['muc'] as List)
              {
                'ma': (m as Map)['ma'],
                'cau': [
                  for (var i = 0; i < cauDatCho(m.cast()).length; i++)
                    {
                      'maE': cauDatCho(m.cast())[i]['maE'],
                      'noiDung': i == 0
                          ? 'Ma\u0323ch\u200B của mục này\u202E hiện '
                                'rõ trong nhịp chung của năm, phía đỡ '
                                'và điểm vướng cùng để lại dấu riêng '
                                'trong từng đoạn nhỏ của chặng xét.'
                          : cauDatCho(m.cast())[i]['noiDung'],
                    },
                ],
              },
          ],
        });
      }

      final kq = await APhayAiService(chatFn: mockChat(ghi, raw: raw))
          .chay(bai);
      final van = kq.vanHien['M01']!;
      expect(van, contains('Mạch'));
      expect(van, isNot(contains('\u200B')));
      expect(van, isNot(contains('\u202E')));
      expect(kq.cauTheoMuc['M01']!.first.noiDung, contains('Mạch'));
    });
  });

  group('sửa chặn delta A′ vòng 2', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> dat(String dau, {String maE = 'M01-E1'}) => [
      CauAPhay(maE: maE, noiDung: dau),
      CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
      CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
    ];

    test('sao nhạy cảm mọi biến thể ghép/gạch/toàn hoa/không dấu', () {
      for (final ten in [
        'TangMôn',
        'Tang-Môn',
        'TANG MÔN',
        'tangmon',
        'BạchHổ',
        'Bach-Ho',
        'BACH HO',
        'ThiênKhốc',
        'THIEN-KHOC',
        'Thien_Hu',
        'LưuTangMôn',
        'Tang Môn lưu',
        'Luu Bach Ho',
        'khốc',
        'hư',
        'khoc',
        'hu',
        'KHỐC',
        'HU',
        'Lưu Khốc',
      ]) {
        expect(ThucTheDongAPhay.coSaoNhayCam(ten), isTrue, reason: ten);
        final loc = ThucTheDongAPhay.locSaoNhayCam('Căn cứ $ten tại cung này');
        expect(ThucTheDongAPhay.coSaoNhayCam(loc), isFalse, reason: ten);
        expect(loc, contains('mặt nhạy cảm'), reason: ten);
      }
      expect(ThucTheDongAPhay.coSaoNhayCam('khóc nhẹ'), isFalse);
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Tang-Mon hiện rõ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét thêm này.',
          ),
        ),
        contains('sao-nhay-cam'),
      );
      // Prompt provider không liệt kê tên sao nhạy cảm.
      for (final ten in ['Tang Môn', 'Bạch Hổ', 'Thiên Khốc', 'Thiên Hư']) {
        expect(APhayAiService.systemPrompt, isNot(contains(ten)));
      }
    });

    test(
      'thực thể trần Tý/Tỵ Kỷ/Kỵ, toàn hoa/không dấu/đầu câu, cung Menh',
      () {
        expect(ThucTheDongAPhay.trich('chi Tý'), contains('ty-ty'));
        expect(ThucTheDongAPhay.trich('chi Tỵ'), contains('ty-ty-dot'));
        expect(ThucTheDongAPhay.trich('chi Tý'), isNot(contains('ty-ty-dot')));
        expect(ThucTheDongAPhay.trich('Ty'), contains('ty-mo-ho'));
        expect(ThucTheDongAPhay.trich('can Kỷ'), contains('ky-ky'));
        expect(ThucTheDongAPhay.trich('Hóa Kỵ'), contains('ky-ky-dot'));
        expect(ThucTheDongAPhay.trich('Ky'), contains('ky-mo-ho'));
        expect(ThucTheDongAPhay.trich('KỶ'), contains('ky-ky'));
        expect(ThucTheDongAPhay.trich('KỴ'), contains('ky-ky-dot'));
        for (final (van, khoa) in [
          ('Bệnh hiện rõ', 'benh'),
          ('BENH hiện rõ', 'benh'),
          ('Benh hiện rõ', 'benh'),
          ('Thai hiện rõ', 'thai'),
          ('THAI hiện rõ', 'thai'),
          ('Tử hiện rõ', 'tu'),
          ('TU hiện rõ', 'tu'),
          ('Tu hiện rõ', 'tu'),
          ('Thân hiện rõ', 'than'),
          ('THAN hiện rõ', 'than'),
          ('Than hiện rõ', 'than'),
          ('Hỏa hiện rõ', 'hoa'),
          ('HOA hiện rõ', 'hoa'),
          ('Hoa hiện rõ', 'hoa'),
          ('Mộ hiện rõ', 'mo'),
          ('MO hiện rõ', 'mo'),
          ('Mo hiện rõ', 'mo'),
          ('Suy hiện rõ', 'suy'),
          ('SUY hiện rõ', 'suy'),
          ('Cục hiện rõ', 'cuc'),
          ('CUC hiện rõ', 'cuc'),
          ('Cuc hiện rõ', 'cuc'),
          ('Kình hiện rõ', 'kinh'),
          ('KINH hiện rõ', 'kinh'),
          ('Kinh hiện rõ', 'kinh'),
          ('Đà hiện rõ', 'da'),
          ('DA hiện rõ', 'da'),
          ('Da hiện rõ', 'da'),
          ('Linh hiện rõ', 'linh'),
          ('LINH hiện rõ', 'linh'),
        ]) {
          expect(ThucTheDongAPhay.trich(van), contains(khoa), reason: van);
        }
        expect(ThucTheDongAPhay.trich('cung Menh'), contains('cung menh'));
        expect(ThucTheDongAPhay.trich('CUNG MENH'), contains('cung menh'));
        expect(ThucTheDongAPhay.trich('cung menh'), contains('cung menh'));
        expect(
          ThucTheDongAPhay.trich('cùng Mệnh'),
          isNot(contains('cung menh')),
        );
        // Cụm thường đầu câu không dương tính giả.
        expect(ThucTheDongAPhay.trich('Bệnh tật nhẹ'), isNot(contains('benh')));
        expect(
          ThucTheDongAPhay.trich('Thân thể thư thả'),
          isNot(contains('than')),
        );
        expect(
          ThucTheDongAPhay.trich('Cục diện chung'),
          isNot(contains('cuc')),
        );
        expect(
          ThucTheDongAPhay.trich('Kinh tế chung'),
          isNot(contains('kinh')),
        );
        expect(ThucTheDongAPhay.trich('Đà Lạt xa'), isNot(contains('da')));
        expect(
          ThucTheDongAPhay.trich('Linh hoạt hơn'),
          isNot(contains('linh')),
        );
        expect(
          ValidatorAPhay.kiem(
            m1,
            dat(
              'Benh hiện rõ trong nhịp chung của năm, phía đỡ và '
              'điểm vướng cùng để lại dấu riêng trong từng đoạn '
              'nhỏ của chặng đang xét thêm này.',
            ),
          ),
          contains('thuc-the-ngoai-allowlist'),
        );
        expect(
          ValidatorAPhay.kiem(
            m1,
            dat(
              'Mạch ở cung Menh hiện rõ trong nhịp chung của năm, '
              'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
              'từng đoạn nhỏ của chặng đang xét này.',
            ),
          ),
          contains('thuc-the-ngoai-allowlist'),
        );
      },
    );

    test(
      'khuyên cần/phải+hành vi đóng, việc tránh; nền tảng không giả nhân quả',
      () {
        for (final cau in [
          'Mạch này cần giữ nhịp và cần phải đầu tư thêm trong '
              'nhịp chung của năm, phía đỡ và điểm vướng cùng để '
              'lại dấu riêng trong từng đoạn nhỏ này.',
          'Mạch này phải tránh quyết định vội trong nhịp chung '
              'của năm, phía đỡ và điểm vướng cùng để lại dấu '
              'riêng trong từng đoạn nhỏ của chặng này.',
          'Việc tránh quyết định vội hiện rõ trong nhịp chung '
              'của năm, phía đỡ và điểm vướng cùng để lại dấu '
              'riêng trong từng đoạn nhỏ của chặng này.',
          'Việc cần làm là giữ nhịp trong mạch chung của năm, '
              'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
              'từng đoạn nhỏ của chặng đang xét này.',
          'Điều phải giữ là nhịp chung của năm, phía đỡ và điểm '
              'vướng cùng để lại dấu riêng trong từng đoạn nhỏ '
              'của chặng đang xét thêm nữa này.',
        ]) {
          expect(
            ValidatorAPhay.kiem(m1, dat(cau)),
            contains('khuyen'),
            reason: cau,
          );
        }
        final loiNenTang = ValidatorAPhay.kiem(
          m1,
          dat(
            'Nền tảng của mạch này hiện rõ trong nhịp chung của '
            'năm, phía đỡ và điểm vướng cùng để lại dấu riêng '
            'trong từng đoạn nhỏ của chặng đang xét.',
          ),
        );
        expect(loiNenTang, isNot(contains('nhan-qua-thoi-gian-ngoai-goi')));
      },
    );

    test(
      'bound R3/R4 phân bổ lại sổ còn lại, mục đầu không vừa thử mục tiếp',
      () {
        // Sổ còn lại sau R1/R2 mô phỏng: R3 nhận tỉ lệ, R4 toàn bộ.
        final boundR3 = APhayAiService.phanBoDong(2, 6900, 4200);
        expect(boundR3.$1, greaterThan(APhayAiService.phanBoBound[2].$1));
        expect(APhayAiService.phanBoDong(3, 6900, 4200), (3100, 1800));
        expect(APhayAiService.phanBoDong(2, 10000, 6000), (0, 0));
        // Ứng viên đầu tháng lớn không vừa bound còn lại hẹp, mục
        // lớp 2 tiếp theo nhỏ hơn vẫn được chọn, không bỏ request.
        final thang = bai.thang.first;
        final lop2 = bai.lop2.first;
        final chon = APhayAiService.chonVuaBound(
          ungVien: [thang, lop2],
          chiSoRequest: 3,
          soVao: 10000 - 1400,
          soRa: 6000 - 600,
          loiGanCo: {
            thang.ma: ['thieu-muc'],
            lop2.ma: ['thieu-muc'],
          },
        );
        expect(chon, [lop2]);
      },
    );

    test('parser trùng khóa thô + phần tử lạ hỏng toàn phản hồi', () {
      for (final raw in [
        '{"muc":[],"muc":[]}',
        '{"muc":[{"ma":"M01","ma":"M01","cau":[{"maE":"M01-E1","noiDung":"Câu."}]}]}',
        '{"muc":[{"ma":"M01","cau":[{"maE":"M01-E1","maE":"M01-E1","noiDung":"Câu."}]}]}',
        '{"muc":[{"ma":"M01","\\u006da":"M01","cau":[{"maE":"M01-E1","noiDung":"Câu."}]}]}',
        '{"muc":[42]}',
        '{"muc":[{"ma":"M99","cau":[{"maE":"M99-E1","noiDung":"Câu."}]}]}',
        '{"muc":[{"ma":"M01","cau":[{"maE":"M01-E1","noiDung":"Câu.","thua":1}]}]}',
        '{"muc":[{"ma":"M01"}]}',
      ]) {
        expect(APhayAiService.phanTichJson(raw, {'M01'}), isNull, reason: raw);
      }
      expect(APhayAiService.coTrungKhoaJson('{"muc":[]}'), isFalse);
      // Thiếu mục hẳn không phải phần tử lạ.
      expect(APhayAiService.phanTichJson('{"muc":[]}', {'M01'}), isEmpty);
    });

    test('transport mơ hồ dừng gọi, không loi-truoc-gui tiếp tục', () async {
      var lan = 0;
      final kq = await APhayAiService(
        chatFn: (yeuCau) async {
          lan++;
          yeuCau.tranRequest.tieuThu();
          throw const LoiTransportMoHoAPhay();
        },
      ).chay(bai);
      expect(lan, 1);
      expect(kq.soRequest, 1);
      expect(kq.maLoi, contains('transport-mo-ho'));
      expect(kq.maLoi, isNot(contains('loi-truoc-gui')));
      expect(kq.attempts.single.moHo, isTrue);
      expect(kq.attempts.single.truocGui, isFalse);
    });

    test('gói văn: nhãn/gạch ý/gạch căn cứ/đoạn offline riêng', () {
      expect(m1.nhan, 'Nhãn ND-NAM-01');
      expect(m1.yChinh, contains('Ý chính engine'));
      expect(m1.gachCanCuHienThi, hasLength(2));
      expect(m1.vanOffline, m1.doanOffline);
      expect(m1.vanOffline, isNot(contains('Ý chính engine')));
      expect(m1.chuThanhPhanChung, greaterThan(0));
      expect(bai.thanhPhanVan.where((tp) => tp.loai == 'muc').length, 15);
    });
  });

  group('sửa chặn delta2 A′', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> dat(String dau, {String maE = 'M01-E1'}) => [
      CauAPhay(maE: maE, noiDung: dau),
      CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
      CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
    ];

    test('sao nhạy cảm dấu câu ngăn cách + KhốcLưu lọc trọn', () {
      for (final ten in [
        'Tang,Môn',
        'Tang—Môn',
        'Tang; Môn',
        'Bạch,Hổ',
        'Bạch—Hổ',
        'KhốcLưu',
        'HưLưu',
        'KhocLuu',
        'HuLuu',
        'Khốc-Lưu',
        'Khốc, Lưu',
        'Thiên,Khốc',
      ]) {
        expect(ThucTheDongAPhay.coSaoNhayCam(ten), isTrue, reason: ten);
        final loc = ThucTheDongAPhay.locSaoNhayCam('Căn cứ $ten tại cung này');
        expect(loc, contains('mặt nhạy cảm'), reason: ten);
        expect(ThucTheDongAPhay.coSaoNhayCam(loc), isFalse, reason: ten);
        // Lọc trọn: không sót Lưu/Luu hay âm tiết sao nào.
        for (final sot in ['Lưu', 'Luu', 'Khốc', 'Khoc', 'Tang', 'Bạch']) {
          expect(loc, isNot(contains(sot)), reason: '$ten sót $sot: $loc');
        }
      }
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Tang,Môn hiện rõ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét thêm này.',
          ),
        ),
        contains('sao-nhay-cam'),
      );
    });

    test('thực thể ghép TháiDương/HóaLộc + trần sao/cung, chống khoa học', () {
      expect(ThucTheDongAPhay.trich('TháiDương'), contains('thai duong'));
      expect(ThucTheDongAPhay.trich('HóaLộc'), contains('hoa loc'));
      expect(ThucTheDongAPhay.trich('LưuHóaLộc'), contains('hoa loc'));
      expect(ThucTheDongAPhay.trich('Thái,Dương'), contains('thai duong'));
      // Hóa Lộc thuộc E2, ghép liền gắn E1 vẫn bị bắt.
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'TháiDươngHóaLộc hiện rõ trong nhịp chung của năm, '
            'phía đỡ và điểm vướng cùng để lại dấu riêng trong '
            'từng đoạn nhỏ của chặng đang xét thêm này.',
          ),
        ),
        contains('thuc-the-ngoai-allowlist'),
      );
      for (final (van, khoa) in [
        ('sao Quyền', 'quyen'),
        ('sao Khoa', 'khoa'),
        ('sao Tuần', 'tuan'),
        ('sao Triệt', 'triet'),
        ('sao Kiếp', 'kiep'),
        ('sao Xương', 'xuong'),
        ('sao Khúc', 'khuc'),
        ('cung Tật', 'tat'),
        ('cung Tài', 'tai'),
        ('cung Quan', 'quan'),
        ('sao Không', 'khong'),
        ('sao: Quyền', 'quyen'),
        ('cung,Tài', 'tai'),
        ('sao quyen', 'quyen'),
        ('cung tai', 'tai'),
      ]) {
        expect(ThucTheDongAPhay.trich(van), contains(khoa), reason: van);
      }
      // Dãy liệt kê từ sao lan sang trần kề dấu câu.
      expect(ThucTheDongAPhay.trich('sao Quyền, Khoa'), contains('khoa'));
      // Cụm thường không dương tính giả, kể cả sau cung.
      expect(ThucTheDongAPhay.trich('Khoa học chung'), isNot(contains('khoa')));
      expect(
        ThucTheDongAPhay.trich('cung quan trọng'),
        isNot(contains('quan')),
      );
      expect(ThucTheDongAPhay.trich('Tài sản chung'), isNot(contains('tai')));
      expect(ThucTheDongAPhay.trich('Tuần này chung'), isNot(contains('tuan')));
      expect(
        ThucTheDongAPhay.trich('Không gian chung'),
        isNot(contains('khong')),
      );
      expect(
        ThucTheDongAPhay.trich('Quyền lực chung'),
        isNot(contains('quyen')),
      );
    });

    test(
      'khuyên dấu câu + cần thận trọng/nên xem xét/lưu ý/ưu tiên/trạng từ đôi',
      () {
        for (final cau in [
          'Hãy—giữ nhịp này trong mạch chung của năm, phía đỡ và '
              'điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ này.',
          'Cần: giữ nhịp này trong mạch chung của năm, phía đỡ và '
              'điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ này.',
          'Việc: tránh quyết định vội trong nhịp chung của năm, '
              'phía đỡ và điểm vướng cùng để lại dấu riêng đoạn nhỏ này.',
          'Mạch này cần thận trọng trong nhịp chung của năm, phía '
              'đỡ và điểm vướng cùng để lại dấu riêng trong đoạn nhỏ này.',
          'Mạch này nên xem xét kỹ trong nhịp chung của năm, phía '
              'đỡ và điểm vướng cùng để lại dấu riêng trong đoạn nhỏ này.',
          'Lưu ý nhịp này trong mạch chung của năm, phía đỡ và '
              'điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ này.',
          'Mạch này ưu tiên nghỉ ngơi trong nhịp chung của năm, '
              'phía đỡ và điểm vướng cùng để lại dấu riêng đoạn nhỏ này.',
          'Mạch này cần thật kỹ giữ nhịp trong mạch chung của năm, '
              'phía đỡ và điểm vướng cùng để lại dấu riêng đoạn nhỏ này.',
          'Hãy ngay lập tức xem xét nhịp này trong mạch chung của '
              'năm, phía đỡ và điểm vướng cùng để lại dấu riêng này.',
        ]) {
          expect(
            ValidatorAPhay.kiem(m1, dat(cau)),
            contains('khuyen'),
            reason: cau,
          );
        }
      },
    );

    test('bound R3 giữ sổ tháng: sổ 2850/1100 tháng 1600 lớp2 1350', () {
      MucAPhay mucGia(String ma, String nhom, int uocDich, int doDaiMax) {
        MucAPhay dung(int dem) => MucAPhay(
          ma: ma,
          nhom: nhom,
          vai: 'khung',
          phia: 'trungTinh',
          nhan: 'Nhãn $ma',
          yChinh: 'Ý chính $ma',
          yChinhPayload: 'a' * dem,
          allowlistYChinhChuan: const {},
          canCu: [
            CanCuAPhay(
              ma: '$ma-E1',
              noiDung: 'Căn cứ $ma',
              noiDungGui: 'Căn cứ $ma',
              thucThe: const [],
              allowlistChuan: const {},
              quanHe: 'can-cu-engine',
              chieu: 'trungTinh',
            ),
          ],
          allowlistChuan: const {},
          allowlistHien: const [],
          doDaiMin: 45,
          doDaiMax: doDaiMax,
          vanOffline: 'Văn offline $ma',
          thang: nhom == 'thang' ? 1 : null,
        );
        var dem = 0;
        while (APhayAiService.uocTinhTokenVao(
              APhayAiService.dungMessages(
                muc: [dung(dem)],
                loiGanCo: {
                  ma: ['thieu-muc'],
                },
              ),
            ) <
            uocDich) {
          dem++;
        }
        final muc = dung(dem);
        expect(
          APhayAiService.uocTinhTokenVao(
            APhayAiService.dungMessages(
              muc: [muc],
              loiGanCo: {
                ma: ['thieu-muc'],
              },
            ),
          ),
          uocDich,
          reason: '$ma ước đích',
        );
        return muc;
      }

      // Sổ còn lại 2850 vào/1100 ra; bound R3 tỉ lệ 1480/587
      // (kịch bản dịch theo chi phí cố định prompt vòng 2).
      const soVao = 10000 - 2850;
      const soRa = 6000 - 1100;
      expect(APhayAiService.phanBoDong(2, soVao, soRa), (1480, 587));
      final thang = mucGia('M12', 'thang', 1600, 140);
      final lop2 = mucGia('M01', 'lop2', 1350, 105);
      final loi = {
        'M12': ['thieu-muc'],
        'M01': ['thieu-muc'],
      };
      // Tháng 1600 không vừa R3 nhưng vừa sổ 2850: không chọn
      // lớp 2 1350 ở R3 (1350+1600>2850 làm tháng hết vừa R4).
      expect(
        APhayAiService.chonVuaBound(
          ungVien: [thang, lop2],
          chiSoRequest: 2,
          soVao: soVao,
          soRa: soRa,
          loiGanCo: loi,
        ),
        isEmpty,
      );
      // R4 cùng sổ còn lại chọn được tháng.
      expect(
        APhayAiService.chonVuaBound(
          ungVien: [thang],
          chiSoRequest: 3,
          soVao: soVao,
          soRa: soRa,
          loiGanCo: loi,
        ),
        [thang],
      );
      // Lớp 2 nhỏ hơn, giữ đủ sổ tháng thì vẫn chọn ở R3
      // (1217 = ước tối thiểu với prompt vòng 2, dem=0).
      final lop2Nho = mucGia('M02', 'lop2', 1217, 105);
      expect(
        APhayAiService.chonVuaBound(
          ungVien: [thang, lop2Nho],
          chiSoRequest: 2,
          soVao: soVao,
          soRa: soRa,
          loiGanCo: {
            'M12': ['thieu-muc'],
            'M02': ['thieu-muc'],
          },
        ),
        [lop2Nho],
      );
    });

    test('parser trần độ sâu/độ dài raw = json-hong', () async {
      final sau = '${'[' * 200}${']' * 200}';
      expect(APhayAiService.phanTichJson(sau, {'M01'}), isNull);
      expect(APhayAiService.coTrungKhoaJson(sau), isTrue);
      final dai = '{"muc":[]}${' ' * (APhayAiService.doDaiRawToiDa + 1)}';
      expect(APhayAiService.phanTichJson(dai, {'M01'}), isNull);
      expect(APhayAiService.phanTichJson('{"muc":[]}', {'M01'}), isEmpty);
      final ghi = <YeuCauGhi>[];
      final kq = await APhayAiService(
        chatFn: mockChat(ghi, raw: (_, lanGoi) => lanGoi == 1 ? sau : null),
      ).chay(bai);
      expect(kq.maLoi, contains('json-hong'));
    });

    test('số chữ mười hai tháng parse cụm đầy đủ', () {
      final khung = baiGia();
      final baiSo = DungAPhay.tuKhungKhoa(
        BaiKhungKhoa(
          lop2: [
            khungGia(
              ma: 'ND-NAM-01',
              gachCanCu: const [
                'Mạch mười hai tháng tại cung Quan Lộc',
                'Thái Dương Hóa Lộc gốc tại cung Quan Lộc',
              ],
            ),
            ...khung.lop2.skip(1),
          ],
          thang: khung.thang,
        ),
      );
      final muc = baiSo.muc.first;
      List<CauAPhay> cauSo(String dau) => [
        CauAPhay(maE: 'M01-E1', noiDung: dau),
        CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
        CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
      ];
      final duoi =
          'trong nhịp chung của năm, phía đỡ và điểm vướng cùng '
          'để lại dấu riêng trong từng đoạn nhỏ của chặng này.';
      expect(
        ValidatorAPhay.kiem(muc, cauSo('Mạch này gồm mười hai tháng $duoi')),
        isNot(contains('so-thoi-gian-ngoai-goi')),
      );
      expect(
        ValidatorAPhay.kiem(muc, cauSo('Mạch này gồm 12 tháng $duoi')),
        isNot(contains('so-thoi-gian-ngoai-goi')),
      );
      expect(
        ValidatorAPhay.kiem(muc, cauSo('Mạch này gồm 12 tháng $duoi')),
        isNot(contains('so-moi')),
      );
      // Hai tháng không mượn được gói mười hai tháng.
      expect(
        ValidatorAPhay.kiem(muc, cauSo('Mạch này gồm hai tháng $duoi')),
        contains('so-thoi-gian-ngoai-goi'),
      );
    });

    test('prompt/payload thực thể đúng E gắn câu', () {
      final payload = APhayAiService.dungPayload(muc: [m1]);
      final muc = (payload['muc'] as List).first as Map;
      // Không trường allowlist hợp mục/từng E: thực thể theo
      // noiDung đúng E gắn câu + ý chính (gói gửi = gói kiểm).
      expect(muc.containsKey('allowlist'), isFalse);
      expect(muc.containsKey('allowlistYChinh'), isFalse);
      final canCu = muc['canCu'] as List;
      expect((canCu[0] as Map).containsKey('allowlist'), isFalse);
      expect((canCu[0] as Map)['noiDung'], isNot(contains('Hóa Lộc')));
      expect((canCu[1] as Map)['noiDung'], contains('Hóa Lộc'));
      expect(
        APhayAiService.systemPrompt,
        contains('noiDung của đúng E gắn câu'),
      );
      expect(
        APhayAiService.systemPrompt,
        contains('không mượn thực thể của E khác'),
      );
    });

    test('gói prompt độ dài vòng 2 + repair gửi sàn cụ thể', () {
      // Một biến duy nhất vòng 2: prompt nêu sàn–trần tổng chữ
      // từng mục, số câu tối thiểu theo E, tự đếm trước khi trả.
      for (final cum in [
        'doDaiChu=[sàn,trần]=tổng chữ mọi câu/mục',
        'Câu tối thiểu 1E:2, 2E:3, 3E:4, từ 4E:bằng số E',
        'mỗi E ≥1 câu',
        'Tự đếm tổng chữ/mục',
        'sàn≤tổng≤trần',
        'do-dai-ngan:can-toi-thieu-<sàn>-chu',
      ]) {
        expect(APhayAiService.systemPrompt, contains(cum), reason: cum);
      }
      // Repair không thêm trường payload: vẫn đúng khóa cũ,
      // loiGanCo mang sàn cụ thể của đúng mục thay mã trần.
      final payload = APhayAiService.dungPayload(
        muc: [m1],
        loiGanCo: {
          m1.ma: const ['do-dai-ngan', 'khuyen'],
        },
      );
      final muc = (payload['muc'] as List).first as Map;
      expect(muc.keys.toSet(), {
        'ma',
        'vai',
        'phia',
        'yChinh',
        'canCu',
        'doDaiChu',
        'loiGanCo',
      });
      expect(muc['doDaiChu'], [m1.doDaiMin, m1.doDaiMax]);
      expect(muc['loiGanCo'], [
        'do-dai-ngan:can-toi-thieu-${m1.doDaiMin}-chu',
        'khuyen',
      ]);
    });

    test('transport mơ hồ sổ cộng bảo thủ, không bịa usage báo', () async {
      final kq = await APhayAiService(
        chatFn: (yeuCau) async {
          yeuCau.tranRequest.tieuThu();
          throw const LoiTransportMoHoAPhay();
        },
      ).chay(bai);
      expect(kq.maLoi, contains('transport-mo-ho'));
      expect(kq.tokenVaoSo, greaterThan(0));
      expect(kq.tokenRaSo, greaterThan(0));
      expect(kq.tokenVaoSo, lessThanOrEqualTo(10000));
      expect(kq.tokenRaSo, lessThanOrEqualTo(6000));
      expect(kq.tokenVaoBao, isNull);
      expect(kq.tokenRaBao, isNull);
    });
  });

  group('sửa chặn delta3 A′', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> dat(String dau, {String maE = 'M01-E1'}) => [
      CauAPhay(maE: maE, noiDung: dau),
      CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
      CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
    ];

    test('sao nhạy cảm nén substring mọi dấu ngăn cách/tiền-hậu tố', () {
      for (final ten in [
        'KhốcLưuNăm',
        'LưuKhốcNăm',
        'SaoLưuKhốc',
        "Tang'Môn",
        'Tang~Môn',
        r'Tang\Môn',
        'Tang‑Môn',
        'TangMônKhốc',
        'BạchHổNăm',
        'LưuBạchHổ',
        'HưLưuNăm',
        'LưuHưNăm',
        'SaoLưuHư',
        'BệnhHư',
        'HưBệnh',
        'ThiênKhốcNăm',
        'NămThiênHư',
      ]) {
        expect(ThucTheDongAPhay.coSaoNhayCam(ten), isTrue, reason: ten);
        // Lọc payload trọn biến thể: không sót âm tiết/Lưu/Năm
        // của cụm ghép, đúng một cụm mặt nhạy cảm thay thế.
        final loc = ThucTheDongAPhay.locSaoNhayCam('Căn cứ $ten tại cung này');
        expect(loc, 'Căn cứ mặt nhạy cảm tại cung này', reason: ten);
        expect(ThucTheDongAPhay.coSaoNhayCam(loc), isFalse, reason: ten);
      }
      // khóc dấu sắc vẫn phân biệt, phù/thứ không dương tính giả Hư.
      expect(ThucTheDongAPhay.coSaoNhayCam('khóc nhẹ'), isFalse);
      expect(ThucTheDongAPhay.locSaoNhayCam('khóc nhẹ'), 'khóc nhẹ');
      expect(ThucTheDongAPhay.coSaoNhayCam('phù hợp thứ hai'), isFalse);
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'KhốcLưuNăm hiện rõ trong nhịp chung của năm, phía đỡ '
            'và điểm vướng cùng để lại dấu riêng trong từng đoạn '
            'nhỏ của chặng đang xét thêm này.',
          ),
        ),
        contains('sao-nhay-cam'),
      );
    });

    test('thực thể ghép saoQuyền/cungTài, cụm thường chỉ khi kề thật', () {
      expect(ThucTheDongAPhay.trich('saoQuyền'), contains('quyen'));
      expect(ThucTheDongAPhay.trich('cungTài'), contains('tai'));
      expect(ThucTheDongAPhay.trich('saoquyen'), contains('quyen'));
      expect(ThucTheDongAPhay.trich('cungtai'), contains('tai'));
      expect(ThucTheDongAPhay.trich('SAOQUYEN'), contains('quyen'));
      expect(ThucTheDongAPhay.trich('BệnhNăm'), contains('benh'));
      expect(ThucTheDongAPhay.trich('LưuHóaKỵ'), contains('hoa ky'));
      // Dấu phẩy phá cụm thường: bắt thực thể.
      expect(ThucTheDongAPhay.trich('Sao Khoa, học'), contains('khoa'));
      expect(ThucTheDongAPhay.trich('cung Quan, trọng'), contains('quan'));
      expect(ThucTheDongAPhay.trich('Bệnh, tật'), contains('benh'));
      expect(ThucTheDongAPhay.trich('Sao Quyền, lực'), contains('quyen'));
      // Cụm thường thật kề khoảng trắng: không dương tính giả.
      expect(ThucTheDongAPhay.trich('Sao Khoa học'), isNot(contains('khoa')));
      expect(
        ThucTheDongAPhay.trich('cung quan trọng'),
        isNot(contains('quan')),
      );
      expect(ThucTheDongAPhay.trich('Bệnh tật'), isNot(contains('benh')));
      expect(ThucTheDongAPhay.trich('Khoa học'), isNot(contains('khoa')));
      expect(ThucTheDongAPhay.trich('Tài sản'), isNot(contains('tai')));
      expect(ThucTheDongAPhay.trich('BệnhTật'), isNot(contains('benh')));
      expect(ThucTheDongAPhay.trich('KhoaHọc'), isNot(contains('khoa')));
      expect(ThucTheDongAPhay.trich('ĐàLạt'), isNot(contains('da')));
      expect(ThucTheDongAPhay.trich('ĐàLạt'), isNot(contains('da la')));
      expect(ThucTheDongAPhay.trich('cùngTài'), isNot(contains('tai')));
      expect(ThucTheDongAPhay.trich('sáoQuyền'), isNot(contains('quyen')));
    });

    test('bound planner 700/1300/650 + đa tháng A1200 B1450 sổ 2600', () {
      // Trừu tượng: lớp2 700/tháng 1300/lớp2 650, bound 1350,
      // sổ 2600 — chọn tháng tối ưu trước ở R3, hai lớp 2
      // không ăn sổ làm tháng hoãn vì gộp hết vừa R4.
      expect(
        APhayAiService.chonChiSoBoundToiUu(
          laThang: const [false, true, false],
          chiPhiMuc: const [(700, 0), (1300, 0), (650, 0)],
          chiPhiCoDinh: (0, 0),
          boundVao: 1350,
          boundRa: 100000,
          conVao: 2600,
          conRa: 100000,
          haiLuot: true,
        ),
        [1],
      );
      // Tháng hoãn vì bound: tháng 700, sổ 1300 (bound 675),
      // lớp2 650 không ăn nhu cầu tháng hoãn.
      expect(
        APhayAiService.chonChiSoBoundToiUu(
          laThang: const [true, false],
          chiPhiMuc: const [(700, 0), (650, 0)],
          chiPhiCoDinh: (0, 0),
          boundVao: 675,
          boundRa: 100000,
          conVao: 1300,
          conRa: 100000,
          haiLuot: true,
        ),
        isEmpty,
      );

      MucAPhay mucGia(String ma, String nhom, int uocDich, int doDaiMax) {
        MucAPhay dung(int dem) => MucAPhay(
          ma: ma,
          nhom: nhom,
          vai: 'khung',
          phia: 'trungTinh',
          nhan: 'Nhãn $ma',
          yChinh: 'Ý chính $ma',
          yChinhPayload: 'a' * dem,
          allowlistYChinhChuan: const {},
          canCu: [
            CanCuAPhay(
              ma: '$ma-E1',
              noiDung: 'Căn cứ $ma',
              noiDungGui: 'Căn cứ $ma',
              thucThe: const [],
              allowlistChuan: const {},
              quanHe: 'can-cu-engine',
              chieu: 'trungTinh',
            ),
          ],
          allowlistChuan: const {},
          allowlistHien: const [],
          doDaiMin: 45,
          doDaiMax: doDaiMax,
          vanOffline: 'Văn offline $ma',
          thang: nhom == 'thang' ? 1 : null,
        );
        var dem = 0;
        while (APhayAiService.uocTinhTokenVao(
              APhayAiService.dungMessages(
                muc: [dung(dem)],
                loiGanCo: {
                  ma: ['thieu-muc'],
                },
              ),
            ) <
            uocDich) {
          dem++;
        }
        return dung(dem);
      }

      const soVao = 10000 - 2600;
      const soRa = 6000 - 1100;
      final thangA = mucGia('M12', 'thang', 1200, 140);
      final thangB = mucGia('M13', 'thang', 1450, 140);
      final loiAB = {
        'M12': ['thieu-muc'],
        'M13': ['thieu-muc'],
      };
      // Chọn A ở R3 làm B hết vừa R4 (2600-1200<1450): R3 rỗng
      // giữ sổ, R4 gộp A+B vừa sổ còn lại.
      expect(
        APhayAiService.chonVuaBound(
          ungVien: [thangA, thangB],
          chiSoRequest: 2,
          soVao: soVao,
          soRa: soRa,
          loiGanCo: loiAB,
        ),
        isEmpty,
      );
      expect(
        APhayAiService.chonVuaBound(
          ungVien: [thangA, thangB],
          chiSoRequest: 3,
          soVao: soVao,
          soRa: soRa,
          loiGanCo: loiAB,
        ),
        [thangA, thangB],
      );
    });

    test('thập phân/phân số/phẩy chữ trước đơn vị fail-closed so-moi', () {
      BaiAPhay baiVoiGach(String gach) {
        final khung = baiGia();
        return DungAPhay.tuKhungKhoa(
          BaiKhungKhoa(
            lop2: [
              khungGia(
                ma: 'ND-NAM-01',
                gachCanCu: [gach, 'Thái Dương Hóa Lộc gốc tại cung Quan Lộc'],
              ),
              ...khung.lop2.skip(1),
            ],
            thang: khung.thang,
          ),
        );
      }

      const duoi =
          'trong nhịp chung của năm, phía đỡ và điểm vướng cùng '
          'để lại dấu riêng trong từng đoạn nhỏ của chặng này.';
      // Gói có 5 tháng + 2 tháng + 1 năm rời: không suy ra dạng
      // thập phân/phân số/phẩy chữ nào.
      final mucRoi = baiVoiGach(
        'Mạch 5 tháng và 2 tháng, 1 năm tại cung Quan Lộc',
      ).muc.first;
      for (final cau in [
        'Mạch này gồm 1,5 tháng $duoi',
        'Mạch này gồm 1.5 tháng $duoi',
        'Mạch này gồm 1/2 tháng $duoi',
        'Mạch này gồm một phẩy năm tháng $duoi',
        'Mạch này gồm một phần hai tháng $duoi',
      ]) {
        expect(
          ValidatorAPhay.kiem(mucRoi, dat(cau)),
          contains('so-moi'),
          reason: cau,
        );
      }
      // Gói đúng dạng 1,5 tháng thì câu đúng dạng đó qua mặt số,
      // dạng khác (1/2, một phẩy năm) vẫn so-moi.
      final mucDungDang = baiVoiGach('Mạch 1,5 tháng tại cung Quan Lộc')
          .muc
          .first;
      expect(
        ValidatorAPhay.kiem(mucDungDang, dat('Mạch này gồm 1,5 tháng $duoi')),
        isNot(contains('so-moi')),
      );
      expect(
        ValidatorAPhay.kiem(
          mucDungDang,
          dat('Mạch này gồm một phẩy năm tháng $duoi'),
        ),
        contains('so-moi'),
      );
    });
  });
  group('sửa chặn delta4 A′', () {
    final bai = DungAPhay.tuKhungKhoa(baiGia());
    final m1 = bai.muc.first;
    List<CauAPhay> dat(String dau, {String maE = 'M01-E1'}) => [
      CauAPhay(maE: maE, noiDung: dau),
      CauAPhay(maE: 'M01-E2', noiDung: cauTrungTinhSo(1)),
      CauAPhay(maE: 'M01-E1', noiDung: cauTrungTinhSo(2)),
    ];

    test('nén sao nhạy cảm biên âm tiết: cụm thường không FP, lọc trọn', () {
      // Khớp nén cắt giữa âm tiết thường: không phải sao nhạy
      // cảm, lọc giữ nguyên văn.
      for (final cum in [
        'tháng thứ năm',
        'chủ cung',
        'thủ cung',
        'phù lưu',
        'thứ vận',
        'chủ tháng',
        'bách hợp',
        'khô cạn',
        'chucung',
        'thucung',
        'phuluu',
        'thuvan',
        'chuthang',
        'bachhop',
        'thangthunam',
        'huynh đệ',
        'hương thơm',
        'hung hăng',
        'huy hoàng',
      ]) {
        expect(ThucTheDongAPhay.coSaoNhayCam(cum), isFalse, reason: cum);
        expect(ThucTheDongAPhay.locSaoNhayCam(cum), cum, reason: cum);
      }
      // Ghép liền đúng biên âm tiết kể thường không dấu/camel:
      // bắt + lọc trọn cụm ghép, không sót âm tiết/Lưu/Năm.
      for (final ten in [
        'TangMônKhốc',
        'KhốcLưuNăm',
        'SaoLưuKhốc',
        'HưLưuNăm',
        'bệnhhư',
        'hưbệnh',
        'mệnhhư',
        'hưtử',
        'tangmonkhoc',
        'khocluunam',
        'saoluukhoc',
        'huluunam',
        'benhhu',
        'hubenh',
        'menhhu',
        'hutu',
      ]) {
        expect(ThucTheDongAPhay.coSaoNhayCam(ten), isTrue, reason: ten);
        expect(
          ThucTheDongAPhay.locSaoNhayCam('Căn cứ $ten tại cung này'),
          'Căn cứ mặt nhạy cảm tại cung này',
          reason: ten,
        );
      }
      // Validator: cụm thường không gắn sao-nhay-cam, ghép
      // thường bệnhhư vẫn gắn.
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Tháng thứ năm của mạch này hiện rõ trong nhịp chung '
            'của năm, phía đỡ và điểm vướng cùng để lại dấu riêng '
            'trong từng đoạn nhỏ của chặng đang xét.',
          ),
        ),
        isNot(contains('sao-nhay-cam')),
      );
      expect(
        ValidatorAPhay.kiem(
          m1,
          dat(
            'Bệnhhư hiện rõ trong nhịp chung của năm, phía đỡ và '
            'điểm vướng cùng để lại dấu riêng trong từng đoạn nhỏ '
            'của chặng đang xét thêm này.',
          ),
        ),
        contains('sao-nhay-cam'),
      );
    });

    test('số dạng lạ fail-closed so-moi, gói đúng dạng qua', () {
      BaiAPhay baiVoiGach(String gach) {
        final khung = baiGia();
        return DungAPhay.tuKhungKhoa(
          BaiKhungKhoa(
            lop2: [
              khungGia(
                ma: 'ND-NAM-01',
                gachCanCu: [gach, 'Thái Dương Hóa Lộc gốc tại cung Quan Lộc'],
              ),
              ...khung.lop2.skip(1),
            ],
            thang: khung.thang,
          ),
        );
      }

      const duoi =
          'trong nhịp chung của năm, phía đỡ và điểm vướng cùng '
          'để lại dấu riêng trong từng đoạn nhỏ của chặng này.';
      const dangLa = [
        '½ tháng',
        'một-phẩy-năm tháng',
        '1, 5 tháng',
        '1,5-tháng',
        'mười một phẩy năm tháng',
        'một trăm phẩy năm tháng',
        'một phẩy một hai ba bốn tháng',
        '1-5 tháng',
        'II tháng',
        'một phần 2 tháng',
        '1 phần hai tháng',
        'hai mươi phẩy năm tháng',
        'một phần mười hai tháng',
        'một phẩy hai mươi lăm tháng',
      ];
      // Gói chỉ có số/cặp rời: mọi dạng lạ đều so-moi.
      final mucRoi = baiVoiGach(
        'Mạch 5 tháng và 2 tháng, 1 năm, 11 tháng, 100 tháng, '
        '25 tháng tại cung Quan Lộc',
      ).muc.first;
      for (final dang in dangLa) {
        expect(
          ValidatorAPhay.kiem(mucRoi, dat('Mạch này gồm $dang $duoi')),
          contains('so-moi'),
          reason: dang,
        );
      }
      // Gói đúng dạng trọn: qua mặt số, không cặp đuôi giả.
      for (final dang in dangLa) {
        final mucDungDang = baiVoiGach('Mạch $dang tại cung Quan Lộc')
            .muc
            .first;
        final loi = ValidatorAPhay.kiem(
          mucDungDang,
          dat('Mạch này gồm $dang $duoi'),
        );
        expect(loi, isNot(contains('so-moi')), reason: dang);
        expect(loi, isNot(contains('so-thoi-gian-ngoai-goi')), reason: dang);
      }
      // Không mượn substring gói ngắn hơn.
      for (final (gach, cau) in [
        (
          'Mạch một phẩy năm tháng tại cung Quan Lộc',
          'Mạch này gồm mười một phẩy năm tháng $duoi',
        ),
        (
          'Mạch một phẩy năm tháng tại cung Quan Lộc',
          'Mạch này gồm một trăm phẩy năm tháng $duoi',
        ),
        (
          'Mạch một phần mười tháng tại cung Quan Lộc',
          'Mạch này gồm một phần mười hai tháng $duoi',
        ),
        (
          'Mạch một phẩy hai mươi tháng tại cung Quan Lộc',
          'Mạch này gồm một phẩy hai mươi lăm tháng $duoi',
        ),
        ('Mạch 1,5 tháng tại cung Quan Lộc', 'Mạch này gồm 1, 5 tháng $duoi'),
        ('Mạch 1,5 tháng tại cung Quan Lộc', 'Mạch này gồm 1,5-tháng $duoi'),
      ]) {
        expect(
          ValidatorAPhay.kiem(baiVoiGach(gach).muc.first, dat(cau)),
          contains('so-moi'),
          reason: '$gach || $cau',
        );
      }
    });

    test('cụm thường gạch có khoảng trắng không dương tính giả', () {
      expect(ThucTheDongAPhay.trich('Bệnh - tật'), isNot(contains('benh')));
      expect(ThucTheDongAPhay.trich('Bệnh – tật'), isNot(contains('benh')));
      expect(ThucTheDongAPhay.trich('Sao Khoa - học'), isNot(contains('khoa')));
      expect(ThucTheDongAPhay.trich('Khoa - học'), isNot(contains('khoa')));
      // Dấu phẩy vẫn phá cụm thường như delta3.
      expect(ThucTheDongAPhay.trich('Bệnh, tật'), contains('benh'));
      expect(ThucTheDongAPhay.trich('Sao Khoa, học'), contains('khoa'));
    });
  });
}
