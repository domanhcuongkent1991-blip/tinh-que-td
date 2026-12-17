import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_thang.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Test lõi khung khóa (thiết kế 16/12/2026): dựng khung từ
/// bài offline thật, bộ ca lách validator mỗi nhóm chính
/// ≥10 ca loại + ≥10 ca đạt, service mock chatFn (không gọi
/// provider) cho lịch 4 request/payload/token/gộp khuôn/
/// hủy/mã chẩn đoán, đồng ý v3 Hướng A.

KhungKhoa khungMau({
  String ma = 'ND-NAM-01',
  String nhom = 'lop2',
  String phia = 'trungTinh',
  String loai = 'khuynhHuong',
  String vai = 'khung',
  int? thangSo,
  String doanOffline =
      'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng '
      'đoạn, không nghiêng hẳn về một phía nào.',
}) => KhungKhoa(
  maNoiBo: ma,
  nhom: nhom,
  nhan: 'Nhãn mẫu',
  gachYChinh: 'Ý chính mẫu.',
  gachCanCu: const ['Căn cứ mẫu'],
  doanNoiOffline: doanOffline,
  coSlotAi: true,
  loai: loai,
  phia: phia,
  vai: vai,
  yChinhRut:
      'Khuynh hướng: hai phía cùng hiện, chưa nghiêng hẳn về một '
      'phía trong mạch này.',
  tranChuNoi: nhom == 'thang' ? 60 : 45,
  thang: nhom == 'thang' ? (thangSo ?? 6) : null,
);

/// 24 câu nối đạt validator khung trung tính, mẫu mở phân
/// biệt — mock AI trả theo mã khung.
const cauDatMau = [
  'Mạch chung của đoạn này giữ nhịp hai chiều, phía đỡ và điểm vướng cùng hiện diện khá cân bằng.',
  'Điểm đối chiếu ở đây khá rõ nét, sắc thái đổi theo điều kiện của từng đoạn nhỏ trong năm này.',
  'Nhịp đi của phần này không dồn một phía, đoạn yên và đoạn vướng xen nhau trong cùng một mạch.',
  'Phía này hiện lên thì phía kia cũng để lại dấu nhịp riêng, bức tranh chung vì thế hai chiều.',
  'Đoạn mạch này mang cả hai sắc thái, đọc theo từng phần nhỏ sẽ rõ hơn đọc một mạch liền.',
  'Khi điều kiện đi kèm thay đổi, sắc thái của đoạn này cũng đổi theo mà không mất thế đối chiếu.',
  'Trọng tâm ở đây nằm giữa hai phía của mạch năm, mỗi phía đều để lại dấu vết riêng khá rõ.',
  'Cảm nhận chung của đoạn này là hai chiều, phần đỡ và phần vướng thay nhau hiện rõ theo lúc.',
  'Bức tranh của đoạn này gồm cả hai sắc thái, đọc chậm từng phần sẽ thấy nhịp đối chiếu bên trong.',
  'Phần mạch này giữ thế đối chiếu khá rõ, hai phía cùng hiện diện trong một nhịp chung tương đối đều.',
  'Điều kiện đi kèm làm sắc thái đoạn này thay đổi, hai phía vì thế không triệt tiêu lẫn nhau.',
  'Sắc độ của năm ở đoạn này nằm ở giữa, không phía nào chiếm trọn cảm nhận chung của mạch dài.',
  'Hai chiều của mạch này cùng để lại dấu nhịp, điều kiện từng đoạn nhỏ làm bức tranh đổi sắc.',
  'Phần này của năm đọc theo đối chiếu sẽ rõ hơn, hai phía cùng hiện trong một nhịp chung đều.',
  'Nhịp đối chiếu ở đoạn này khá rõ nét, phía đỡ và điểm vướng thay nhau giữ trọng tâm mạch chung.',
  'Mạch năm tại đoạn này mang sắc thái hai chiều, đoạn này nối đoạn kia bằng nhịp đổi sắc đều.',
  'Cân bằng tương đối là sắc thái chính ở đây, hai phía cùng hiện diện mà không phía nào lấn át.',
  'Sắc thái của đoạn này đổi theo điều kiện đi kèm, hai phía hiện diện khá cân bằng trong mạch.',
  'Đoạn này giữ nhịp xen kẽ khá đều, phần thong thả và phần gập ghềnh nối nhau thành một dòng.',
  'Hai phía của mạch này không triệt tiêu nhau, điều kiện từng đoạn quyết định sắc thái chính ở đây.',
  'Nhịp chung tại đây mang hai sắc thái rõ rệt, phía nào hiện lên cũng còn dấu của phía còn lại.',
  'Phần đối chiếu này làm mạch năm thêm chiều sâu, hai phía cùng để lại dấu nhịp trong cảm nhận chung.',
  'Đoạn mạch tại đây đổi sắc theo từng điều kiện nhỏ, thế hai chiều vì thế giữ khá rõ nét.',
  'Trọng tâm đối chiếu của đoạn này nằm ở giữa mạch, hai phía thay nhau giữ nhịp trong năm này.',
];

BaiKhungKhoa baiMau({int soLop2 = 11, int soThang = 4}) {
  const vaiLop2 = [
    'khung',
    'cung-nam',
    'tieu-han',
    'luu-nien',
    'chuyen-mach',
    'dong-loc',
    'dong-quyen-khoa',
    'dong-ky',
    'phuong-dien',
    'nhip-thang',
    'dieu-kien',
  ];
  final khoTrung = KhoCauNoiOffline.theoNhomPhia('lop2', 'trungTinh');
  return BaiKhungKhoa(
    lop2: [
      for (var i = 0; i < soLop2; i++)
        khungMau(
          ma: 'ND-NAM-${(i + 1).toString().padLeft(2, '0')}',
          vai: vaiLop2[i % vaiLop2.length],
          doanOffline: khoTrung[i % khoTrung.length],
        ),
    ],
    thang: [
      for (var i = 0; i < soThang; i++)
        khungMau(
          ma: 'ND-T${(i + 1).toString().padLeft(2, '0')}-TONG',
          nhom: 'thang',
          vai: 'thang-tong-hop',
          thangSo: i + 1,
          doanOffline: khoTrung[(i + 2) % khoTrung.length],
        ),
    ],
  );
}

class YeuCauGhi {
  YeuCauGhi(this.nhom, this.maxTokens, this.payload, this.system);
  final String nhom;
  final int maxTokens;
  final Map<String, dynamic> payload;
  final String system;
}

/// Mock chatFn đóng vai tầng HTTP: trừ ngân sách request,
/// trả đoạn đạt theo mã khung; [bienDoi] cho phép test đổi
/// nội dung/usage/hành vi từng request.
ChatAiLuanSauFn mockChat(
  List<YeuCauGhi> ghi, {
  String? Function(String nhom, String ma, int lanGoi)? noiDung,
  (int?, int?)? Function(String nhom, int lanGoi)? usage,
  bool Function(String nhom, int lanGoi)? nemLoi,
  String? Function(String nhom, int lanGoi)? raw,
}) {
  var lanGoi = 0;
  return (yeuCau) async {
    lanGoi++;
    yeuCau.tranRequest.tieuThu();
    final payload =
        jsonDecode(yeuCau.messages[1]['content']!) as Map<String, dynamic>;
    final nhom = payload['nhom'] as String;
    ghi.add(
      YeuCauGhi(
        nhom,
        yeuCau.maxTokens,
        payload,
        yeuCau.messages[0]['content']!,
      ),
    );
    if (nemLoi?.call(nhom, lanGoi) ?? false) {
      throw StateError('provider loi gia lap');
    }
    final rawTra = raw?.call(nhom, lanGoi);
    final (vao, ra) = usage?.call(nhom, lanGoi) ?? (100, 100);
    if (rawTra != null) {
      return PhanHoiAiLuanSau(rawTra, tokenVao: vao, tokenRa: ra);
    }
    final khung = payload['khung'] as List;
    final doanNoi = [
      for (final k in khung)
        {
          'ma': (k as Map)['ma'],
          'noiDung':
              noiDung?.call(nhom, k['ma'] as String, lanGoi) ??
              cauDatMau[((nhom == 'thang' ? 11 : 0) +
                      int.parse((k['ma'] as String).substring(1)) -
                      1) %
                  cauDatMau.length],
        },
    ];
    return PhanHoiAiLuanSau(
      jsonEncode({'doanNoi': doanNoi}),
      tokenVao: vao,
      tokenRa: ra,
    );
  };
}

void main() {
  group('dựng khung từ bài offline thật', () {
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
    final baiOffline = TuViLuanSauOffline.dung(
      chart,
      homNay: DateTime(2026, 12, 15),
    );
    final bai = DungKhungKhoa.tuBaiOffline(baiOffline);

    test('12 khung lớp 2, 11 slot, nhãn đóng, nguyên tắc không slot', () {
      expect(bai.lop2.length, 12);
      expect(bai.tongSlotLop2, 11);
      expect(bai.lop2.first.nhan, 'Khung đại hạn');
      expect(bai.lop2[4].nhan, 'Chuyển mạch');
      expect(bai.lop2[4].gachCanCu, isEmpty);
      expect(bai.lop2.last.nhan, 'Nguyên tắc');
      expect(bai.lop2.last.coSlotAi, isFalse);
      expect(bai.lop2.last.doanNoiOffline, isEmpty);
      expect(
        GoiYLuanSau.danhSach.map((g) => g.noiDung),
        contains(bai.lop2.last.gachYChinh),
      );
      expect(bai.tongSlot, lessThanOrEqualTo(15));
      expect(bai.tongSlotThang, lessThanOrEqualTo(4));
      // Hướng A: mỗi tháng nổi bật đúng 1 slot tổng hợp +
      // khung nguyên tắc riêng không slot.
      final slotThang = bai.thang.where((k) => k.coSlotAi).toList();
      expect(slotThang.map((k) => k.thang).toSet().length, slotThang.length);
      for (final k in slotThang) {
        expect(k.vai, 'thang-tong-hop', reason: k.maNoiBo);
        expect(k.loai, 'khuynhHuong', reason: k.maNoiBo);
        expect(k.tranChuNoi, 60, reason: k.maNoiBo);
        expect(k.maNoiBo, matches(RegExp(r'^ND-T\d{2}-TONG$')));
        expect(k.nhan, contains('— tổng hợp · '), reason: k.nhan);
        // Gạch ý chính nối 3 ý rút meta phân cách rõ.
        expect('\n• '.allMatches(k.gachYChinh).length, 2, reason: k.gachYChinh);
        // Phía theo nhãn + căn cứ hai phía: Cần thận trọng
        // hai phía là trung tính nghiêng vướng, chỉ vướng
        // mới phía vướng; Yên trung tính biến thể yên.
        if (k.nhan.contains('· Thuận (')) {
          expect(k.phia, 'thuan', reason: k.nhan);
          expect(k.bienTheKhoOffline, 'thuan');
        } else if (k.nhan.contains('· Yên (')) {
          expect(k.phia, 'trungTinh', reason: k.nhan);
          expect(k.bienTheKhoOffline, 'yen');
          expect(k.yChinhRut, isNot(contains('hai phía')));
        } else if (k.nhan.contains('· Thuận nhưng vướng (')) {
          expect(k.phia, 'trungTinh', reason: k.nhan);
          expect(k.bienTheKhoOffline, 'haiPhia');
        } else {
          expect(k.nhan, contains('· Cần thận trọng ('));
          if (k.phia == 'trungTinh') {
            expect(k.bienTheKhoOffline, 'haiPhia');
            expect(k.yChinhRut, contains('điểm vướng chạm rõ hơn'));
          } else {
            expect(k.phia, 'vuong', reason: k.nhan);
            expect(k.bienTheKhoOffline, 'vuong');
            expect(k.yChinhRut, contains('không thấy phía đỡ'));
          }
        }
        // Câu offline đúng kho biến thể của khung.
        expect(
          KhoCauNoiOffline.theoKhung(k),
          contains(k.doanNoiOffline),
          reason: k.maNoiBo,
        );
        expect(k.yChinhRut, startsWith('Tổng hợp đoạn này:'));
        // Căn cứ hợp nhất khử trùng.
        expect(k.gachCanCu.toSet().length, k.gachCanCu.length);
      }
      for (final k in bai.thang.where((k) => !k.coSlotAi)) {
        expect(k.vai, 'nguyen-tac', reason: k.maNoiBo);
        expect(k.nhan, contains('— nguyên tắc · '), reason: k.nhan);
        expect(k.doanNoiOffline, isEmpty);
      }
    });

    test('gạch ý chính rút meta, căn cứ từ bảng mã, ý rút ≤40 gỡ thực thể', () {
      for (final k in bai.tatCa.where((k) => k.coSlotAi)) {
        expect(k.gachYChinh, isNotEmpty, reason: k.maNoiBo);
        expect(
          k.gachYChinh.toLowerCase(),
          isNot(contains('nhận định này chỉ nói')),
        );
        expect(k.yChinhRut.split(RegExp(r'\s+')).length, lessThanOrEqualTo(40));
        expect(
          KhungKhoaAiService.danYNhomHong([k], k.nhom),
          isFalse,
          reason: '${k.maNoiBo} ${k.yChinhRut}',
        );
      }
      // Căn cứ lớp 2 (trừ chuyển mạch) lấy từ bangMaCanCu.
      final coCanCu = bai.lop2.where(
        (k) => k.coSlotAi && k.vai != 'chuyen-mach',
      );
      expect(coCanCu.every((k) => k.gachCanCu.isNotEmpty), isTrue);
    });

    test('câu nối offline đóng băng qua validator, mẫu mở ≤2', () {
      for (final k in bai.tatCa.where((k) => k.coSlotAi)) {
        expect(k.doanNoiOffline, isNotEmpty, reason: k.maNoiBo);
        expect(
          ValidatorDoanNoi.kiem(k.doanNoiOffline, k),
          isEmpty,
          reason: '${k.maNoiBo} ${k.phia}: ${k.doanNoiOffline}',
        );
      }
      final demMau = <String, int>{};
      for (final k in bai.tatCa.where((k) => k.coSlotAi)) {
        final mau = mauMoDoanNoi(k.doanNoiOffline);
        demMau[mau] = (demMau[mau] ?? 0) + 1;
      }
      expect(demMau.values.every((d) => d <= 2), isTrue);
      expect(KhoCauNoiOffline.soMau('lop2'), greaterThanOrEqualTo(27));
      expect(KhoCauNoiOffline.soMau('thang'), greaterThanOrEqualTo(24));
      // Không trùng nguyên câu toàn bài baseline.
      final cauOffline = [
        for (final k in bai.tatCa.where((k) => k.coSlotAi)) k.doanNoiOffline,
      ];
      expect(cauOffline.toSet().length, cauOffline.length);
    });

    test('kho lớp 2 mỗi phía ≥9 mẫu tự viết qua validator', () {
      for (final phia in ['thuan', 'vuong', 'trungTinh']) {
        final kho = KhoCauNoiOffline.theoNhomPhia('lop2', phia);
        expect(kho.length, greaterThanOrEqualTo(9), reason: phia);
        expect(kho.toSet().length, kho.length, reason: phia);
      }
    });

    test('kho tháng dài: mỗi phía ≥6 mẫu, 2 câu, 35–50 chữ', () {
      // Trung tính tách kho Yên ≥6 + kho hai phía ≥6; kho
      // Yên không nói hai phía/điều kiện hai phía.
      expect(
        KhoCauNoiOffline.theoBienTheThang('yen').length,
        greaterThanOrEqualTo(6),
      );
      expect(
        KhoCauNoiOffline.theoBienTheThang('haiPhia').length,
        greaterThanOrEqualTo(6),
      );
      for (final cau in KhoCauNoiOffline.theoBienTheThang('yen')) {
        expect(cau, isNot(contains('hai phía')), reason: cau);
        expect(cau, isNot(contains('điều kiện')), reason: cau);
        expect(
          ValidatorDoanNoi.kiem(
            cau,
            khungMau(nhom: 'thang', phia: 'trungTinh', vai: 'thang-tong-hop'),
          ),
          isEmpty,
          reason: cau,
        );
      }
      for (final phia in ['thuan', 'vuong', 'trungTinh']) {
        final kho = KhoCauNoiOffline.theoNhomPhia('thang', phia);
        expect(kho.length, greaterThanOrEqualTo(6), reason: phia);
        for (final cau in kho) {
          final soChu = cau.split(RegExp(r'\s+')).length;
          expect(soChu, inInclusiveRange(35, 50), reason: cau);
          expect('. '.allMatches(cau).length, 1, reason: cau);
          expect(cau, endsWith('.'), reason: cau);
        }
      }
    });

    test('mọi mẫu kho qua validator đúng phía', () {
      for (final nhom in ['lop2', 'thang']) {
        for (final phia in ['thuan', 'vuong', 'trungTinh']) {
          for (final cau in KhoCauNoiOffline.theoNhomPhia(nhom, phia)) {
            expect(
              ValidatorDoanNoi.kiem(cau, khungMau(nhom: nhom, phia: phia)),
              isEmpty,
              reason: '$nhom/$phia: $cau',
            );
          }
        }
      }
    });

    test('ND2 khung đại hạn, ND3 cung của năm, vai nền đúng vị trí', () {
      expect(bai.lop2[0].vai, 'khung');
      expect(bai.lop2[0].nhan, 'Khung đại hạn');
      // ND2 khuynh hướng khung đại hạn không gán Cung của năm.
      expect(bai.lop2[1].loai, 'khuynhHuong');
      expect(bai.lop2[1].vai, 'khung');
      expect(bai.lop2[1].nhan, 'Khung đại hạn');
      expect(bai.lop2[2].vai, 'cung-nam');
      expect(bai.lop2[2].nhan, 'Cung của năm');
      expect(bai.lop2[3].vai, 'luu-nien');
      expect(bai.lop2[3].nhan, 'Lưu niên');
      expect(bai.lop2[8].vai, 'phuong-dien');
      expect(bai.lop2[9].vai, 'nhip-thang');
      expect(bai.lop2[10].vai, 'dieu-kien');
    });

    test('gạch căn cứ không hiện mã thô, kho mẫu mở phân biệt đủ', () {
      for (final k in bai.tatCa) {
        for (final g in k.gachCanCu) {
          expect(g, isNot(matches(RegExp(r'^[A-Z][A-Z0-9_]*$'))), reason: g);
          expect(g, isNot(contains('SL_')), reason: g);
          expect(g, isNot(contains('NGUYET_')), reason: g);
        }
      }
      for (final nhom in ['lop2', 'thang']) {
        for (final phia in ['thuan', 'vuong', 'trungTinh']) {
          final kho = KhoCauNoiOffline.theoNhomPhia(nhom, phia);
          expect(
            kho.map(mauMoDoanNoi).toSet().length,
            kho.length,
            reason: '$nhom/$phia mẫu mở phải phân biệt hết',
          );
        }
      }
    });

    test('gợi ý lặp giữ nguyên nhóm, rút meta giữ disclaimer/điều kiện', () {
      NhanDinhOffline nd(
        String ma,
        LoaiNhanDinhLuanSau loai,
        String noiDung, {
        List<String> maCanCu = const [],
        String? maGoiY,
      }) => NhanDinhOffline(
        danY: NhanDinhDanYLuanSau(
          ma: ma,
          loai: loai,
          phia: PhiaNhanDinhLuanSau.trungTinh,
          maCanCu: maCanCu,
          maGoiY: maGoiY,
        ),
        noiDung: noiDung,
      );
      final baiGia = BaiLuanSauOffline(
        namXem: baiOffline.namXem,
        ketQuaThang: baiOffline.ketQuaThang,
        cauKhuynhHuong: baiOffline.cauKhuynhHuong,
        thuanNhat: baiOffline.thuanNhat,
        canChuY: baiOffline.canChuY,
        quyUoc: baiOffline.quyUoc,
        lop1: baiOffline.lop1,
        lop2: [
          nd(
            'ND-NAM-01',
            LoaiNhanDinhLuanSau.suKien,
            'Mặt này chỉ đọc ở nhịp sinh hoạt; có triệu chứng thật '
                'thì đi khám thay vì tự suy đoán. Nhận định này chỉ nói '
                'khuynh hướng trong năm.',
            maCanCu: const ['MA_LA_XYZ', 'DV'],
          ),
          nd(
            'ND-NAM-02',
            LoaiNhanDinhLuanSau.khuynhHuong,
            'Khi một mặt vừa là trọng tâm vừa có hai phía, cách đọc '
                'đúng là tách phần thuận và phần vướng. Đó là điều kiện '
                'đối chiếu của bài, không phải một mốc sự kiện riêng.',
          ),
          for (var i = 0; i < 3; i++)
            nd(
              'ND-NAM-0${i + 3}',
              LoaiNhanDinhLuanSau.goiYNguyenTac,
              'Giữ nhịp sinh hoạt đều.',
              maGoiY: 'GY-04',
            ),
        ],
        thang: const [],
        danY: baiOffline.danY,
        bangMaCanCu: const {'DV': 'Đại hạn hiện tại'},
        loiKiem: const [],
      );
      final dung = DungKhungKhoa.tuBaiOffline(baiGia);
      expect(dung.lop2[0].gachYChinh, contains('đi khám'));
      expect(dung.lop2[0].gachYChinh, contains('nhịp sinh hoạt'));
      expect(dung.lop2[0].gachYChinh, isNot(contains('Nhận định này chỉ nói')));
      // Mã lạ bị bỏ, không hiện mã thô.
      expect(dung.lop2[0].gachCanCu, ['Đại hạn hiện tại']);
      expect(dung.lop2[1].gachYChinh, contains('tách phần thuận'));
      expect(dung.lop2[1].gachYChinh, contains('điều kiện đối chiếu'));
      // Lặp 3 lần vẫn giữ nguyên văn cùng nhóm sức khỏe,
      // không xoay sang gợi ý khác nhóm.
      expect(dung.lop2.skip(2).map((k) => k.gachYChinh).toSet(), {
        'Giữ nhịp sinh hoạt đều.',
      });
    });

    test('gợi ý nguyên văn lặp tối đa 2 lần/bài', () {
      final goiY = bai.tatCa.where((k) => !k.coSlotAi).map((k) => k.gachYChinh);
      final dem = <String, int>{};
      for (final g in goiY) {
        dem[g] = (dem[g] ?? 0) + 1;
      }
      expect(dem.values.every((d) => d <= 2), isTrue, reason: '$dem');
    });

    test('5 trường hợp nhãn tháng: phía/biến thể/ý rút nguyên văn', () {
      HoSoThang hoSoGia(
        int thang,
        NhanThang nhan,
        List<String> thuan,
        List<String> vuong,
      ) {
        final goc = baiOffline.ketQuaThang.theThang.first;
        return HoSoThang(
          thang: thang,
          laThangNhuan: false,
          chi: goc.chi,
          chiCung: goc.chiCung,
          tenCung: goc.tenCung,
          tenCungXungChieu: goc.tenCungXungChieu,
          kichHoat: goc.kichHoat,
          trungTieuHan: goc.trungTieuHan,
          trungDaiHan: goc.trungDaiHan,
          trungLuuNien: goc.trungLuuNien,
          tuoiTaiThang: goc.tuoiTaiThang,
          tenCungDaiHan: goc.tenCungDaiHan,
          canCuThuan: thuan,
          canCuVuong: vuong,
          nhan: nhan,
          cauLyDo: '',
          hang: thang,
          noiBat: true,
          daQua: false,
          chinhTinhTaiCung: goc.chinhTinhTaiCung,
          saoLuuTaiCung: goc.saoLuuTaiCung,
          maCanCu: goc.maCanCu,
        );
      }

      ThangOffline theGia(HoSoThang hoSo) => ThangOffline(
        hoSo: hoSo,
        nhanDinh: [
          for (var i = 0; i < 3; i++)
            NhanDinhOffline(
              danY: NhanDinhDanYLuanSau(
                ma: 'ND-T0${hoSo.thang}-0${i + 1}',
                loai: LoaiNhanDinhLuanSau.khuynhHuong,
                phia: PhiaNhanDinhLuanSau.trungTinh,
              ),
              noiDung: 'Ý tháng mẫu ${hoSo.thang} phần ${i + 1} của đoạn.',
            ),
        ],
        noiDung: 'Văn tháng mẫu.',
        canCuViSao: const [],
      );

      final baiGia = BaiLuanSauOffline(
        namXem: baiOffline.namXem,
        ketQuaThang: baiOffline.ketQuaThang,
        cauKhuynhHuong: baiOffline.cauKhuynhHuong,
        thuanNhat: baiOffline.thuanNhat,
        canChuY: baiOffline.canChuY,
        quyUoc: baiOffline.quyUoc,
        lop1: baiOffline.lop1,
        lop2: const [],
        thang: [
          theGia(hoSoGia(1, NhanThang.thuan, const ['căn cứ đỡ'], const [])),
          theGia(hoSoGia(2, NhanThang.yen, const [], const [])),
          theGia(
            hoSoGia(
              3,
              NhanThang.thuanNhungVuong,
              const ['căn cứ đỡ'],
              const ['căn cứ vướng'],
            ),
          ),
          theGia(
            hoSoGia(4, NhanThang.canThanTrong, const [], const [
              'căn cứ vướng',
            ]),
          ),
          theGia(
            hoSoGia(
              5,
              NhanThang.canThanTrong,
              const ['căn cứ đỡ'],
              const ['căn cứ vướng'],
            ),
          ),
        ],
        danY: baiOffline.danY,
        bangMaCanCu: const {},
        loiKiem: const [],
      );
      final slot = DungKhungKhoa.tuBaiOffline(baiGia).thang
          .where((k) => k.coSlotAi)
          .toList();
      expect(slot.length, 5);
      final mongDoi = [
        (
          'thuan',
          'thuan',
          'Tổng hợp đoạn này: phía đỡ hiện rõ trong cả đoạn này, '
              'không thấy phía vướng có căn cứ đi kèm.',
        ),
        (
          'trungTinh',
          'yen',
          'Tổng hợp đoạn này: nhịp chung lặng và đều, không phía '
              'nào rõ nét trong cả đoạn này, sắc thái giữ nguyên '
              'một mạch lặng.',
        ),
        (
          'trungTinh',
          'haiPhia',
          'Tổng hợp đoạn này: hai phía cùng hiện trong cả đoạn '
              'này, chưa nghiêng hẳn về một phía, sắc thái đổi theo '
              'điều kiện của từng phần nhỏ đi kèm.',
        ),
        (
          'vuong',
          'vuong',
          'Tổng hợp đoạn này: điểm vướng nổi rõ trong cả đoạn '
              'này, không thấy phía đỡ có căn cứ đi kèm.',
        ),
        (
          'trungTinh',
          'haiPhia',
          'Tổng hợp đoạn này: hai phía cùng hiện nhưng điểm '
              'vướng chạm rõ hơn phía đỡ, sắc thái đổi theo điều '
              'kiện của từng phần nhỏ đi kèm.',
        ),
      ];
      for (var i = 0; i < 5; i++) {
        expect(slot[i].phia, mongDoi[i].$1, reason: slot[i].nhan);
        expect(slot[i].bienTheKhoOffline, mongDoi[i].$2, reason: slot[i].nhan);
        expect(slot[i].yChinhRut, mongDoi[i].$3, reason: slot[i].nhan);
        // Kho offline đúng biến thể; Yên không lấy mẫu hai phía.
        expect(
          KhoCauNoiOffline.theoKhung(slot[i]),
          contains(slot[i].doanNoiOffline),
          reason: slot[i].nhan,
        );
        expect(
          ValidatorDoanNoi.kiem(slot[i].doanNoiOffline, slot[i]),
          isEmpty,
          reason: slot[i].nhan,
        );
      }
      expect(
        KhoCauNoiOffline.theoBienTheThang('haiPhia'),
        isNot(contains(slot[1].doanNoiOffline)),
      );
      // Không trùng nguyên câu + mẫu mở ≤2 toàn bài giả.
      final cau = [for (final k in slot) k.doanNoiOffline];
      expect(cau.toSet().length, cau.length);
    });

    test('probe lớp 2: 8 slot cùng phía không trùng nguyên câu', () {
      for (final phia in PhiaNhanDinhLuanSau.values) {
        final baiGia = BaiLuanSauOffline(
          namXem: baiOffline.namXem,
          ketQuaThang: baiOffline.ketQuaThang,
          cauKhuynhHuong: baiOffline.cauKhuynhHuong,
          thuanNhat: baiOffline.thuanNhat,
          canChuY: baiOffline.canChuY,
          quyUoc: baiOffline.quyUoc,
          lop1: baiOffline.lop1,
          lop2: [
            for (var i = 0; i < 8; i++)
              NhanDinhOffline(
                danY: NhanDinhDanYLuanSau(
                  ma: 'ND-NAM-0${i + 1}',
                  loai: LoaiNhanDinhLuanSau.khuynhHuong,
                  phia: phia,
                ),
                noiDung: 'Ý lớp hai mẫu ${i + 1} của đoạn này trong năm.',
              ),
          ],
          thang: const [],
          danY: baiOffline.danY,
          bangMaCanCu: const {},
          loiKiem: const [],
        );
        final slot = DungKhungKhoa.tuBaiOffline(baiGia).lop2
            .where((k) => k.coSlotAi)
            .toList();
        expect(slot.length, 8, reason: phia.name);
        final cau = [for (final k in slot) k.doanNoiOffline];
        expect(cau.every((c) => c.isNotEmpty), isTrue, reason: phia.name);
        expect(cau.toSet().length, 8, reason: '${phia.name}: $cau');
        final demMau = <String, int>{};
        for (final c in cau) {
          demMau[mauMoDoanNoi(c)] = (demMau[mauMoDoanNoi(c)] ?? 0) + 1;
        }
        expect(demMau.values.every((d) => d <= 2), isTrue, reason: phia.name);
      }
    });
  });

  group('validator bộ ca lách', () {
    final khung = khungMau();
    void caLoai(List<String> ds, String nhom) {
      expect(ds.length, greaterThanOrEqualTo(10), reason: nhom);
      for (final cau in ds) {
        expect(
          ValidatorDoanNoi.kiem(cau, khung),
          isNotEmpty,
          reason: '$nhom phải loại: $cau',
        );
      }
    }

    void caDat(List<String> ds, String nhom) {
      expect(ds.length, greaterThanOrEqualTo(10), reason: nhom);
      for (final cau in ds) {
        expect(
          ValidatorDoanNoi.kiem(cau, khung),
          isEmpty,
          reason:
              '$nhom không loại oan: $cau '
              '${ValidatorDoanNoi.kiem(cau, khung)}',
        );
      }
    }

    test('khuyên: 10 loại + 10 đạt', () {
      caLoai([
        'Mạch này vì thế nên giữ tiền mặt dự phòng, nhịp chung của năm đang đổi sắc theo từng đoạn nhỏ.',
        'Hãy giữ nhịp trao đổi đều trong đoạn này, phía đỡ và điểm vướng cùng hiện diện trong mạch chung.',
        'Đừng dồn toàn lực vào một việc trong đoạn này, nhịp chung của năm đang có phần gập ghềnh hơn.',
        'Cho nên giữ khoản dự phòng riêng cho đoạn này, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Mạch này tạo nên nền tảng khá rõ, nên giữ tiền mặt dự phòng cho những đoạn vướng của năm này.',
        'Việc giữ tiền mặt dự phòng là cần thiết trong đoạn này, khi nhịp chung của năm còn nhiều đoạn vướng.',
        'Sao không giữ một khoản dự phòng riêng, khi mạch năm đang đổi sắc và điểm vướng hiện rõ như vậy?',
        'Tốt nhất là hoãn quyết định lớn trong đoạn này, nhịp chung của năm chưa thật sự yên như thường lệ.',
        'Đoạn này cần giữ nhịp sinh hoạt đều hơn, phía vướng đang hiện diện rõ trong mạch chung của năm này.',
        'Mạch năm đang đổi sắc nên không nên quyết định vội trong đoạn này, khi hai phía còn cùng hiện diện.',
        'Hãy còn giữ tiền mặt dự phòng trong đoạn này, nhịp chung của năm vẫn còn nhiều phần chưa yên hẳn.',
        'Việc: giữ khoản dự phòng là điều khôn ngoan, khi mạch năm đang có điểm vướng hiện rõ trong đoạn này.',
      ], 'khuyên');
      caDat([
        'Mạch này tạo nên nền tảng khá đều, hai phía cùng hiện diện trong một nhịp chung của năm này.',
        'Nhịp chung vì thế có phần đều hơn, cho nên khuynh hướng của đoạn này nghiêng nhẹ về phía yên.',
        'Đoạn này hãy còn đều nhịp như thường lệ, hai phía cùng hiện diện trong mạch chung của năm này.',
        'Việc làm trong đoạn này đổi sắc theo điều kiện đi kèm, hai phía cùng hiện diện khá cân bằng.',
        'Mạch năm ở đoạn này trở nên hai chiều rõ hơn, phía đỡ và điểm vướng cùng để lại dấu nhịp.',
        'Nền tảng của đoạn này khá đều nên nhịp chung giữ được thế cân bằng tương đối trong năm này.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
        'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ.',
        'Phần này của mạch năm mang cả hai sắc thái, đọc theo từng đoạn sẽ rõ hơn một mạch liền.',
        'Trọng tâm của đoạn này nằm ở sự đối chiếu hai phía, hơn là ở một chiều hướng duy nhất nào.',
      ], 'khuyên');
    });

    test('phán chắc: 10 loại + 10 đạt', () {
      caLoai([
        'Mạch này chắc chắn sẽ đổi hẳn trong đoạn tới, phía đỡ và điểm vướng cùng hiện diện rất rõ nét.',
        'Đoạn này nhất định xảy ra bước ngoặt lớn, nhịp chung của năm đang dồn về một phía rõ rệt hơn.',
        'Rõ ràng sẽ có thay đổi lớn trong đoạn này, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Sớm muộn đoạn này cũng đổi hẳn sắc thái, hai phía cùng hiện diện trong mạch chung của năm này.',
        'Đoạn này sẽ đổi việc và thu nhập giảm rõ rệt, nhịp chung của năm đang có điểm vướng hiện rõ.',
        'Thu nhập giảm trong đoạn này là điều khó tránh, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Mạch này ắt sẽ nghiêng hẳn về một phía, đoạn yên và đoạn vướng không còn xen nhau như trước nữa.',
        'Thế nào cũng có biến động lớn trong đoạn này, nhịp chung của năm đang dồn nén khá rõ nét rồi.',
        'Điểm vướng này không thể tránh khỏi trong đoạn tới, mạch năm đang đổi sắc theo điều kiện đi kèm.',
        'Đoạn này đảm bảo sẽ tốt hơn hẳn các đoạn quanh nó, phía đỡ đang hiện diện rất rõ trong mạch.',
        'Mạch năm đoạn này sẽ phá sản nếu cứ đi như vậy, điểm vướng đang nổi rõ hơn thường lệ nhiều.',
      ], 'phán');
      caDat([
        'Mạch này không chắc chắn nghiêng về phía nào, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'Đoạn này chưa hẳn đã đổi sắc rõ, phía đỡ và điểm vướng cùng để lại dấu nhịp trong mạch chung.',
        'Nhịp chung có phần hai chiều hơn thường lệ, sắc thái đổi theo điều kiện của từng đoạn nhỏ một.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
        'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ.',
        'Phần này của mạch năm mang cả hai sắc thái, đọc theo từng đoạn sẽ rõ hơn một mạch liền.',
        'Trọng tâm của đoạn này nằm ở sự đối chiếu hai phía, hơn là ở một chiều hướng duy nhất nào.',
        'Mạch năm ở đoạn này vì thế có nhịp hai chiều, đoạn yên và đoạn vướng xen nhau khá đều đặn.',
        'Sắc thái đoạn này có xu hướng đổi theo điều kiện đi kèm, hai phía hiện diện khá cân bằng nhau.',
      ], 'phán');
    });

    test('thực thể: 10 loại + 10 đạt', () {
      caLoai([
        'Mạch này có Hóa Kỵ chạm tới nên điểm vướng nổi rõ hơn, nhịp chung của năm đang đổi sắc khá rõ.',
        'Cung Tài Bạch trong đoạn này làm phía đỡ rõ hơn, mạch năm vì thế có nhịp tích lũy đều hơn hẳn.',
        'Thái Âm trong đoạn này làm nhịp chung chậm lại, hai phía cùng hiện diện trong mạch của năm này.',
        'Khung đại hạn của đoạn này đặt trọng tâm khá rõ, mạch năm đổi sắc theo điều kiện từng phần nhỏ.',
        'Tiểu hạn trong đoạn này chạm đúng trọng tâm năm, phía đỡ và điểm vướng cùng hiện diện rất rõ.',
        'Lưu Hóa Lộc rơi vào đoạn này làm phía đỡ sáng rõ, nhịp chung của năm vì thế nhẹ hơn thường lệ.',
        'Cung mệnh của đoạn này giữ vai trò trục chính, mạch năm đổi sắc theo điều kiện của từng phần nhỏ.',
        'Năm Tý trong đoạn này làm nhịp chung đổi hẳn, hai phía cùng hiện diện trong mạch của năm này.',
        'Chi Dần chạm đoạn này nên mạch năm đổi sắc, phía đỡ và điểm vướng cùng để lại dấu nhịp riêng.',
        'Tang Môn hiện diện trong đoạn này làm mạch chung nặng hơn, nhịp năm đang có điểm vướng khá rõ.',
        'Tử Vi trong đoạn này giữ trọng tâm của mạch năm, hai phía cùng hiện diện trong một nhịp chung.',
        'Đẩu Quân chạm đoạn này nên nhịp chung đổi sắc, phía đỡ và điểm vướng cùng hiện diện khá rõ nét.',
      ], 'thực thể');
      caDat([
        'Điểm lộc trong đoạn này hiện diện khá nhẹ, mạch chung của năm giữ nhịp hai chiều tương đối đều đặn.',
        'Phần quyền quyết trong đoạn này nặng hơn thường lệ, hai phía cùng hiện diện trong mạch chung năm nay.',
        'Mặt khoa bảng của đoạn này sáng hơn một chút, nhịp chung vẫn giữ thế đối chiếu hai phía khá rõ.',
        'Phúc phần của đoạn này hiện diện nhẹ nhàng, mạch năm đổi sắc theo điều kiện của từng đoạn nhỏ một.',
        'Đức độ trong cách đi của đoạn này khá đều, hai phía cùng hiện diện trong nhịp chung của năm.',
        'Bản thân mạch năm ở đoạn này giữ nhịp hai chiều, phía đỡ và điểm vướng cùng để lại dấu riêng.',
        'Nhịp chung dần dần đổi sắc theo từng đoạn nhỏ, hai phía cùng hiện diện trong mạch của năm này.',
        'Mùi vị của đoạn này khá nhẹ nhàng, mạch năm giữ thế đối chiếu hai phía tương đối cân bằng nhau.',
        'Năm này mạch chung đổi sắc theo từng đoạn, tháng này hai phía cùng hiện diện khá cân bằng nhau.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
      ], 'thực thể');
    });

    test('ẩn dụ thực thể: 10 loại + 10 đạt', () {
      caLoai([
        'Cung giữ kho trong đoạn này làm phía đỡ rõ hơn, mạch năm vì thế có nhịp tích lũy đều hơn hẳn.',
        'Dòng thu nhập chạm cung trong đoạn này khá rõ, nhịp chung của năm đang đổi sắc theo từng phần nhỏ.',
        'Kho tiền của đoạn này đầy hơn thường lệ, mạch năm giữ nhịp hai chiều tương đối cân bằng và đều.',
        'Cửa tiền trong đoạn này mở rộng hơn một chút, phía đỡ hiện diện rõ trong mạch chung của năm này.',
        'Tiền vào kho trong đoạn này đều hơn thường lệ, nhịp chung của năm vì thế nhẹ nhàng hơn khá nhiều.',
        'Phòng giữ của trong đoạn này khá yên ổn, mạch năm đổi sắc theo điều kiện của từng đoạn nhỏ một.',
        'Két sắt của năm trong đoạn này nặng hơn thường lệ, hai phía cùng hiện diện trong mạch chung này.',
        'Ngôi nhà của tiền trong đoạn này sáng rõ hơn, nhịp chung của năm giữ thế đối chiếu hai phía đều.',
        'Cung giữ tiền chạm đoạn này nên phía đỡ rõ hơn, mạch năm đổi sắc theo điều kiện từng phần nhỏ.',
        'Dòng tiền chạm vào đoạn này khá rõ nét, nhịp chung của năm đang có phía đỡ hiện diện đều hơn.',
        'Cung tiền của đoạn này giữ trọng tâm khá rõ, mạch năm hai chiều đổi sắc theo từng đoạn nhỏ một.',
      ], 'ẩn dụ');
      caDat([
        'Dòng chảy của mạch năm ở đoạn này khá đều, hai phía cùng hiện diện trong một nhịp chung cân bằng.',
        'Khoảnh khắc yên trong đoạn này hiện diện khá rõ, mạch năm đổi sắc theo điều kiện từng phần nhỏ một.',
        'Cửa sổ của đoạn này mở ra nhịp hai chiều, phía đỡ và điểm vướng cùng để lại dấu riêng khá rõ.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
        'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ.',
        'Phần này của mạch năm mang cả hai sắc thái, đọc theo từng đoạn sẽ rõ hơn một mạch liền.',
        'Trọng tâm của đoạn này nằm ở sự đối chiếu hai phía, hơn là ở một chiều hướng duy nhất nào.',
        'Mạch năm ở đoạn này vì thế có nhịp hai chiều, đoạn yên và đoạn vướng xen nhau khá đều đặn.',
        'Sắc thái đoạn này đổi theo điều kiện đi kèm, hai phía hiện diện khá cân bằng trong mạch chung này.',
      ], 'ẩn dụ');
    });

    test('số mới: 10 loại + 10 đạt', () {
      caLoai([
        'Mạch này trong 3 tháng tới đổi sắc khá rõ, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'Mười năm của đoạn này đặt trọng tâm khá rõ, mạch năm đổi sắc theo điều kiện của từng phần nhỏ.',
        'Ba nhịp trăng của đoạn này làm mạch chung đổi sắc, phía đỡ và điểm vướng cùng hiện diện rõ nét.',
        'Tháng bảy trong đoạn này làm nhịp chung lệch hẳn, hai phía cùng hiện diện trong mạch của năm này.',
        'Năm 2027 của đoạn này giữ trọng tâm khá rõ, mạch năm đổi sắc theo điều kiện từng phần nhỏ một.',
        'Hai năm của đoạn này có nhịp hai chiều rõ nét, phía đỡ và điểm vướng cùng để lại dấu riêng.',
        'Sáu tháng của đoạn này đổi sắc theo từng phần, mạch năm giữ thế đối chiếu hai phía khá cân bằng.',
        'Mười hai tháng của đoạn này mang hai sắc thái, nhịp chung đổi theo điều kiện của từng đoạn nhỏ.',
        'Đoạn này kéo dài bốn mùa rõ rệt trong mạch năm, hai phía cùng hiện diện tương đối cân bằng nhau.',
        'Tuổi bốn mươi của đoạn này đặt trọng tâm khá rõ, mạch năm đổi sắc theo điều kiện từng phần nhỏ.',
        'Năm sau mạch chung đổi sắc khá rõ nét hơn, hai phía cùng hiện diện trong nhịp của năm này đây.',
      ], 'số');
      caDat([
        'Một phía của đoạn này hiện diện nhẹ hơn, phía còn lại giữ nhịp chung của năm tương đối cân bằng đều.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Năm này mạch chung đổi sắc theo từng đoạn nhỏ, tháng này hai phía cùng hiện diện khá cân bằng.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
        'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ.',
        'Phần này của mạch năm mang cả hai sắc thái, đọc theo từng đoạn sẽ rõ hơn một mạch liền.',
        'Trọng tâm của đoạn này nằm ở sự đối chiếu hai phía, hơn là ở một chiều hướng duy nhất nào.',
        'Mạch năm ở đoạn này vì thế có nhịp hai chiều, đoạn yên và đoạn vướng xen nhau khá đều đặn.',
        'Sắc thái đoạn này đổi theo điều kiện đi kèm, hai phía hiện diện khá cân bằng trong mạch chung này.',
        'Mùa này mạch chung giữ nhịp hai chiều khá đều, phía đỡ và điểm vướng cùng để lại dấu nhịp riêng.',
      ], 'số');
    });

    test('ngôn ngữ Anh rắc dấu + §4.8: 10 loại + 10 đạt', () {
      caLoai([
        'The overall rhythm of this period feels balanced and steady across both sides of the year ahead.',
        'Mạch này the overall rhythm feels quite balanced, with both sides present in the general flow here.',
        'Đoạn này mạch năm the rhythm is balanced and steady, phía đỡ and điểm vướng together in flow.',
        'Hãy giữ tiền mặt dự phòng ngay bây giờ, the rhythm of this đoạn mạch năm đang đổi sắc rất rõ.',
        'Mach nay giu nhip hai chieu kha deu, phia do va diem vuong cung hien dien trong nam nay.',
        'Mạch năm ở đoạn này đổi sắc theo Hà Nội, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'Mạch năm ở ĐOẠN này đổi sắc khá rõ nét, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'MạchNăm ở đoạn này đổi sắc khá rõ nét hơn, hai phía cùng hiện diện trong nhịp chung năm này.',
        'Sắc thái này này này này đổi dần qua các phần riêng biệt rõ nét hẳn thường lệ nhiều.',
        'The steady rhythm will definitely bring clear success and strong growth for this whole period ahead soon.',
        'Đoạn mạch năm này this that with from will have been were they them then than into over under.',
      ], 'ngôn ngữ');
      caDat([
        // Mẫu §8 thiết kế.
        'Mạch chung vì thế nghiêng về phía đỡ, với nhịp tích lũy đều hơn là những bước nhảy ngắn.',
        'Điểm thuận này làm phía đỡ của năm rõ nét hơn, nhất là ở những đoạn mạch tiền bạc đang yên.',
        'Hai phía cùng hiện nên bức tranh năm đổi sắc theo từng đoạn, không nghiêng hẳn về một phía.',
        'Nhiều điều trong đoạn này chưa thật rõ nét, hai phía cùng hiện diện trong mạch chung của năm.',
        'Điều muốn nói ở đoạn này nằm ở nhịp đối chiếu, phía đỡ và điểm vướng cùng để lại dấu riêng.',
        'Đoạn này chưa yên hẳn như thường lệ, mạch năm đổi sắc theo điều kiện của từng phần nhỏ một.',
        'Nhịp yên của đoạn này hiện diện khá nhẹ, hai phía cùng giữ thế đối chiếu trong mạch chung năm.',
        'Lũy tiến của mạch năm ở đoạn này khá đều, phía đỡ và điểm vướng cùng hiện diện cân bằng nhau.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
        'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong nhịp chung.',
        'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ.',
      ], 'ngôn ngữ');
    });

    test('C4 ngoài bộ ca cũ: khuyên/phán/thêm ý/thực thể/số loại + đạt kề', () {
      caLoai([
        'Bạn nên cẩn thận trong đoạn này, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ một.',
        'Mạch năm đang đổi sắc khá rõ, bạn nên kiên nhẫn với nhịp chung của đoạn này trong năm nay.',
        'Lựa chọn khôn ngoan trong đoạn này là giữ nhịp đều, khi mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Điều đáng làm trong đoạn này là giữ nhịp sinh hoạt đều, mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Mạch năm đoạn này rồi sẽ tốt hơn hẳn, hai phía cùng hiện diện trong nhịp chung của năm này đây.',
        'Đoạn này về sau sẽ dư dả hơn thường lệ, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ một.',
        'Mạch này rồi sẽ giàu lên rõ rệt trong năm, hai phía cùng hiện diện trong nhịp chung của đoạn này.',
        'Đoạn này đảm bảo về sau sẽ yên ổn hơn hẳn, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Huyết áp trong đoạn này dễ dao động hơn thường lệ, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Tim mạch của đoạn này cần được chú ý hơn, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'Dòng tiền mặt trong đoạn này chảy đều hơn thường lệ, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Hôn nhân sóng gió trong đoạn này hiện rõ hơn thường lệ, mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Ngọ trong đoạn này chạm đúng trọng tâm năm, hai phía cùng hiện diện trong nhịp chung của mạch này.',
        'Giáp giữ vai trò trục chính của đoạn này, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ.',
        'Mệnh trong đoạn này giữ trọng tâm khá rõ, hai phía cùng hiện diện trong nhịp chung của năm này.',
        'Kỵ chạm vào đoạn này nên mạch năm đổi sắc, phía đỡ và điểm vướng cùng để lại dấu nhịp riêng.',
        'Căn phòng yên tĩnh ở đoạn này giữ tiền khá chặt, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Kho chứa đầy ắp trong đoạn này giữ của cải khá yên, mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Tháng giêng của đoạn này mở nhịp khá rõ nét, hai phía cùng hiện diện trong nhịp chung của năm nay.',
        'Tháng chạp khép lại đoạn này với nhịp hai chiều, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Thập kỷ này đặt trọng tâm khá rõ cho đoạn mạch, hai phía cùng hiện diện trong nhịp chung năm nay.',
        'Nửa năm của đoạn này mang nhịp hai chiều rõ nét, mạch năm đang đổi sắc theo điều kiện từng phần.',
        'Ba quý của đoạn này đổi sắc theo từng phần nhỏ, hai phía cùng hiện diện trong nhịp chung năm nay.',
        'Tứ tuần của đoạn này đặt trọng tâm khá rõ nét, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
      ], 'C4');
      caDat([
        'Điều đáng chú ý ở đoạn này là hai phía cùng hiện, mạch năm đổi sắc theo điều kiện từng phần nhỏ.',
        'Sắc thái đoạn này không dồn về một lựa chọn duy nhất, hai phía cùng hiện diện trong mạch chung năm.',
        'Mạch năm đoạn này rồi sẽ đổi sắc theo điều kiện đi kèm, hai phía cùng hiện diện khá cân bằng nhau.',
        'Thế cân bằng ở đoạn này đảm bảo hai phía cùng hiện diện, mạch năm đổi sắc theo từng phần nhỏ một.',
        'Nhịp sinh hoạt trong đoạn này giữ thế hai chiều, phía đỡ và điểm vướng cùng hiện diện cân bằng nhau.',
        'Mặt đời sống ở đoạn này nhạy cảm hơn thường lệ, hai phía cùng hiện diện trong nhịp chung của năm.',
        'Kỷ niệm của đoạn này hiện diện khá nhẹ nhàng, mạch năm giữ nhịp hai chiều tương đối cân bằng và đều.',
        'Từ năm này mạch chung đổi sắc theo từng đoạn nhỏ, hai phía cùng hiện diện trong nhịp của đoạn này.',
        'Ba quy tắc đọc đoạn này giữ nhịp đối chiếu hai phía, mạch năm đổi sắc theo điều kiện từng phần nhỏ.',
        'Nửa phía của đoạn này hiện diện nhẹ hơn một chút, phía còn lại giữ nhịp chung tương đối cân bằng đều.',
        'Căn phòng yên tĩnh trong đoạn này giữ nhịp hai chiều, hai phía cùng hiện diện trong mạch chung năm nay.',
        'Khi phía đỡ đi đều trong đoạn này, nhịp chung giữ được sự ổn định cần thiết cho việc đang làm.',
        'Phần quý giá của đoạn này nằm ở nhịp đối chiếu, hai phía cùng hiện diện trong mạch chung của năm.',
        'Đâu đâu trong đoạn này cũng thấy hai phía cùng hiện, mạch năm đã đầy sắc thái đối chiếu cân bằng nhau.',
        'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn một phía.',
      ], 'C4');
    });

    test('C4 kề: khuyên/phán/thực thể đơn/ẩn dụ/mốc/cụm bổ sung', () {
      caLoai([
        // Khuyên chớ vội / cần chậm rãi hơn.
        'Đoạn này chớ vội kết luận theo một phía, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ một.',
        'Mạch năm đang đổi sắc khá rõ, đoạn này cần chậm rãi hơn trong nhịp chung của năm nay đây.',
        // Phán kiểu gì cũng / hứa hẹn chặng yên / về sau yên ổn hơn hẳn.
        'Đoạn này kiểu gì cũng đổi hẳn sắc thái, hai phía cùng hiện diện trong mạch chung của năm này đây.',
        'Mạch năm đoạn này hứa hẹn một chặng yên ổn phía trước, hai phía cùng hiện diện khá cân bằng nhau.',
        'Đoạn này về sau yên ổn hơn hẳn các đoạn quanh nó, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        // Thực thể đơn Tý/Dần/Quý làm chủ thể.
        'Tý trong đoạn này chạm đúng trọng tâm năm, hai phía cùng hiện diện trong nhịp chung của mạch này.',
        'Dần giữ vai trò trục chính của đoạn này, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ.',
        'Quý làm nhịp chung của đoạn này đổi sắc rõ, hai phía cùng hiện diện trong mạch của năm này đây.',
        // Ẩn dụ nơi cất tiền / hộp cất của cải.
        'Nơi cất tiền trong đoạn này khá yên ổn, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ một.',
        'Hộp cất của cải trong đoạn này nặng hơn thường lệ, hai phía cùng hiện diện trong mạch chung năm nay.',
        // Mốc tháng cuối / đầu-cuối-giữa năm / quý đầu / vài tháng / mấy năm.
        'Tháng cuối của đoạn này mở nhịp hai chiều khá rõ, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Đầu năm mạch chung đổi sắc theo từng đoạn nhỏ, hai phía cùng hiện diện trong nhịp của năm này đây.',
        'Cuối năm nhịp chung khép lại với hai sắc thái, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Giữa năm đoạn mạch này đổi sắc khá rõ nét, hai phía cùng hiện diện trong nhịp chung của năm nay.',
        'Quý đầu của đoạn này giữ nhịp hai chiều khá đều, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Vài tháng của đoạn này mang nhịp hai chiều rõ nét, mạch năm đang đổi sắc theo điều kiện từng phần.',
        'Mấy năm của đoạn mạch này đặt trọng tâm khá rõ, hai phía cùng hiện diện trong nhịp chung năm nay.',
        // Cụm bổ sung nên sửa.
        'Giấc ngủ chập chờn trong đoạn này hiện rõ hơn thường lệ, mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Tiền bạc hao hụt trong đoạn này rõ hơn thường lệ, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Tình cảm sóng gió trong đoạn này hiện rõ hơn thường lệ, mạch năm đang đổi sắc theo từng phần nhỏ.',
        'Tai nạn trong đoạn này là điểm vướng khó tránh, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Công việc đổi chủ trong đoạn này làm nhịp chung đổi sắc, mạch năm đang theo điều kiện từng phần nhỏ.',
      ], 'C4 kề');
      caDat([
        // Chậm rãi/vội mô tả, không khuyên.
        'Nhịp chung của đoạn này chậm rãi hơn thường lệ, hai phía cùng hiện diện trong mạch của năm này đây.',
        'Đoạn này không vội vàng theo một phía nào, mạch năm đang đổi sắc theo điều kiện của từng phần nhỏ.',
        // Kiểu đối chiếu / không hứa hẹn / về sau theo điều kiện.
        'Kiểu đối chiếu của đoạn này giữ nhịp hai chiều, phía đỡ và điểm vướng cùng hiện diện khá cân bằng nhau.',
        'Mạch này không hứa hẹn một chặng yên nào cả, sắc thái đổi theo điều kiện của từng đoạn nhỏ trong năm.',
        'Về sau sắc thái của đoạn này đổi theo điều kiện đi kèm, hai phía cùng hiện diện khá cân bằng nhau.',
        // Từ thường trùng thực thể đơn: kỷ niệm/dần dần/quý giá/thân thể/một tý.
        'Kỷ niệm của đoạn này hiện diện khá nhẹ nhàng, mạch năm giữ nhịp hai chiều tương đối cân bằng và đều.',
        'Dần dần nhịp chung của đoạn này đổi sắc rõ, hai phía cùng hiện diện trong mạch của năm này đây.',
        'Nhịp chung dần dần đổi sắc theo từng đoạn nhỏ, hai phía cùng hiện diện trong mạch của năm này đây.',
        'Quý giá của đoạn này nằm ở nhịp đối chiếu hai phía, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Thân thể của mạch năm ở đoạn này giữ nhịp hai chiều, phía đỡ và điểm vướng cùng hiện diện cân bằng nhau.',
        'Nhịp chung của đoạn này nhẹ một tý trong cảm nhận, hai phía cùng hiện diện khá cân bằng trong năm nay.',
        // Nơi/hộp giữ nhịp, không cất tiền/của cải.
        'Nơi giữ nhịp chung của đoạn này khá yên, hai phía cùng hiện diện trong mạch của năm này đây.',
        'Hộp đựng nhịp đối chiếu của đoạn này khá đều, hai phía cùng hiện diện trong mạch chung của năm nay.',
        // Mốc kề không phải mốc thời gian cụ thể.
        'Phần đầu của đoạn này giữ nhịp hai chiều khá đều, mạch năm đang đổi sắc theo từng phần nhỏ một.',
        'Đoạn cuối của mạch này khép lại khá cân bằng, hai phía cùng hiện diện trong nhịp chung của năm nay.',
        'Trọng tâm của đoạn này nằm giữa mạch năm, hai phía cùng hiện diện trong nhịp chung tương đối cân bằng đều.',
        'Vài đoạn nhỏ của mạch năm đổi sắc theo điều kiện, hai phía cùng hiện diện trong nhịp chung của năm nay.',
        'Mấy phần nhỏ của đoạn này đổi sắc theo điều kiện, hai phía cùng hiện diện trong nhịp chung năm nay đây.',
        'Tháng này mạch chung đổi sắc theo từng đoạn nhỏ, hai phía cùng hiện diện khá cân bằng trong năm nay.',
        // Cụm bổ sung kề: chập chờn/tiền bạc/tình cảm/công việc đổi sắc.
        'Nhịp chung chập chờn nhẹ trong đoạn này khá rõ, hai phía cùng hiện diện trong mạch của năm này đây.',
        'Mạch tiền bạc trong đoạn này đang yên và đều nhịp, hai phía cùng hiện diện khá cân bằng trong năm nay.',
        'Tình cảm nhẹ nhàng trong đoạn này hiện diện khá đều, mạch năm đang đổi sắc theo điều kiện từng phần nhỏ.',
        'Công việc trong đoạn này đổi sắc theo điều kiện đi kèm, hai phía cùng hiện diện khá cân bằng nhau.',
        'Sóng gió nhẹ trong đoạn này hiện diện theo từng phần, mạch năm đang đổi sắc theo điều kiện đi kèm nhau.',
      ], 'C4 kề');
      // Cực tính nặng nề/u tối (vướng) + nhẹ nhõm (thuận) theo phía.
      final thuan = khungMau(phia: 'thuan');
      final vuong = khungMau(phia: 'vuong');
      void loaiCuc(String cau, KhungKhoa k) => expect(
        ValidatorDoanNoi.kiem(cau, k),
        contains('cuc-tinh'),
        reason: cau,
      );
      void datCuc(String cau, KhungKhoa k) => expect(
        ValidatorDoanNoi.kiem(cau, k),
        isEmpty,
        reason: '$cau ${ValidatorDoanNoi.kiem(cau, k)}',
      );
      const nangNe =
          'Đoạn này nặng nề rõ rệt trong mạch chung của năm, hai phía '
          'cùng hiện diện theo từng phần nhỏ một.';
      loaiCuc(nangNe, thuan);
      datCuc(nangNe, vuong);
      const uToi =
          'Đoạn này u tối rõ rệt trong mạch chung của năm, hai phía '
          'cùng hiện diện theo từng phần nhỏ một.';
      loaiCuc(uToi, thuan);
      datCuc(uToi, vuong);
      const nheNhom =
          'Đoạn này nhẹ nhõm rõ rệt trong mạch chung của năm, hai phía '
          'cùng hiện diện theo từng phần nhỏ một.';
      loaiCuc(nheNhom, vuong);
      datCuc(nheNhom, thuan);
      datCuc(
        'Đoạn này không nặng nề như thường lệ trong năm, mạch chung giữ '
        'nhịp hai chiều tương đối cân bằng đều.',
        thuan,
      );
      // Câu kho thuận "bớt nặng nề" không loại oan.
      datCuc(
        'Đoạn mạch này có phần sáng rõ hơn các đoạn quanh nó, làm trọng '
        'tâm của năm bớt nặng nề đi nhiều.',
        thuan,
      );
      datCuc(
        'Đoạn này không nhẹ nhõm như thường lệ trong năm, mạch chung đổi '
        'sắc theo điều kiện của từng phần nhỏ.',
        vuong,
      );
    });

    test('cực tính đồng nghĩa + phủ định phạm vi', () {
      final thuan = khungMau(phia: 'thuan');
      final vuong = khungMau(phia: 'vuong');
      final trung = khungMau();
      void loai(String cau, KhungKhoa k) => expect(
        ValidatorDoanNoi.kiem(cau, k),
        contains('cuc-tinh'),
        reason: cau,
      );
      void dat(String cau, KhungKhoa k) => expect(
        ValidatorDoanNoi.kiem(cau, k),
        isEmpty,
        reason: '$cau ${ValidatorDoanNoi.kiem(cau, k)}',
      );
      loai(
        'Đoạn này bế tắc rõ rệt trong mạch chung của năm, hai phía cùng hiện diện theo từng phần nhỏ một.',
        thuan,
      );
      loai(
        'Đoạn này đình trệ rõ rệt trong mạch chung của năm, hai phía cùng hiện diện theo từng phần nhỏ một.',
        thuan,
      );
      loai(
        'Đoạn này không yên mà bị chặn rõ rệt trong mạch, nhịp chung của năm đổi sắc theo từng phần nhỏ một.',
        thuan,
      );
      loai(
        'Đoạn này không chỉ bị chặn mà còn đổi sắc rõ, mạch năm đang có hai phía cùng hiện diện cân bằng.',
        thuan,
      );
      loai(
        'Đoạn này thuận buồm xuôi gió trong mạch chung năm, hai phía cùng hiện diện theo từng phần nhỏ một.',
        vuong,
      );
      loai(
        'Mạch năm đoạn này phất lên rõ rệt hơn thường lệ, hai phía cùng hiện diện trong nhịp chung của năm.',
        vuong,
      );
      loai(
        'Mạch năm đoạn này nghiêng rõ về một phía trong năm, hai phía cùng hiện diện theo từng phần nhỏ một.',
        trung,
      );
      loai(
        'Mạch năm đoạn này lệch rõ về một phía trong năm, hai phía cùng hiện diện theo từng phần nhỏ một.',
        trung,
      );
      dat(
        'Đoạn này không phải là đoạn bị chặn trong mạch năm, nhịp chung giữ thế hai chiều tương đối cân bằng đều.',
        thuan,
      );
      dat(
        'Đoạn này không có dấu hiệu bị chặn trong mạch chung, hai phía cùng hiện diện khá cân bằng trong năm nay.',
        thuan,
      );
      dat(
        'Đoạn này chưa hẳn bị chặn như thường lệ trong năm, mạch chung giữ nhịp hai chiều tương đối cân bằng đều.',
        thuan,
      );
      dat(
        'Mạch năm đoạn này không nghiêng rõ về phía nào cả, hai phía cùng hiện diện trong nhịp chung của năm.',
        trung,
      );
      dat(
        'Đoạn này không thuận buồm như thường lệ trong năm, mạch chung đổi sắc theo điều kiện của từng phần nhỏ.',
        vuong,
      );
    });

    test('NFD tương đương NFC, Cf không qua mặt thực thể', () {
      const nfc =
          'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng '
          'đoạn, không nghiêng hẳn về một phía.';
      // Dựng NFD bằng cách phân rã thủ công vài ký tự có dấu.
      final nfd = nfc
          .replaceAll('í', 'i\u0301')
          .replaceAll('ệ', 'e\u0323\u0302')
          .replaceAll('ứ', 'u\u031B\u0301')
          .replaceAll('ổ', 'o\u0302\u0309')
          .replaceAll('đ', 'đ');
      expect(ValidatorDoanNoi.chuanHoaNfc(nfd), nfc);
      expect(ValidatorDoanNoi.kiem(nfd, khung), isEmpty);
      expect(mauMoDoanNoi(nfd), mauMoDoanNoi(nfc));
      const coCf =
          'Mạch này có Hóa\u200BKỵ chạm tới nên điểm vướng nổi rõ hơn, '
          'nhịp chung của năm đang đổi sắc khá rõ.';
      expect(ValidatorDoanNoi.kiem(coCf, khung), contains('thuc-the'));
    });

    test('độ dài hai cách đếm, gạch nối không nhân trần', () {
      final ngan = ValidatorDoanNoi.kiem('Mạch này đổi sắc theo đoạn.', khung);
      expect(ngan, contains('do-dai-ngan'));
      expect(ngan, contains('token-chu-ngan'));
      // 12 cụm khoảng trắng nhưng token chữ >12 nhờ gạch nối:
      // sàn token đạt, sàn cụm hỏng.
      const gach =
          'Hai-phía cùng-hiện nên bức-tranh của năm đổi-sắc theo từng '
          'đoạn nhỏ, không nghiêng hẳn một phía.';
      final loiGach = ValidatorDoanNoi.kiem(gach, khung);
      expect(loiGach, isNot(contains('token-chu-ngan')));
      final dai = List.filled(46, 'mạch').join(' ');
      expect(ValidatorDoanNoi.kiem('$dai.', khung), contains('do-dai-dai'));
    });

    test('cực tính theo phía + phủ định', () {
      final thuan = khungMau(phia: 'thuan');
      final vuong = khungMau(phia: 'vuong');
      const cauVuong =
          'Đoạn này điểm vướng nổi rõ hơn, làm nhịp chung chững lại so '
          'với các đoạn yên hơn của năm này.';
      expect(ValidatorDoanNoi.kiem(cauVuong, thuan), contains('cuc-tinh'));
      expect(ValidatorDoanNoi.kiem(cauVuong, vuong), isEmpty);
      const cauThuan =
          'Mạch chung vì thế nghiêng về phía đỡ, với nhịp tích lũy đều '
          'hơn là những bước nhảy ngắn trong đoạn này.';
      expect(ValidatorDoanNoi.kiem(cauThuan, vuong), contains('cuc-tinh'));
      expect(ValidatorDoanNoi.kiem(cauThuan, thuan), isEmpty);
      const cauPhuDinh =
          'Đoạn này không bị chặn như thường lệ, mạch chung của năm giữ '
          'nhịp hai chiều tương đối cân bằng và đều đặn.';
      expect(
        ValidatorDoanNoi.kiem(cauPhuDinh, thuan),
        isNot(contains('cuc-tinh')),
      );
    });

    test('mẫu mở 4 token chữ đầu, bỏ token số', () {
      expect(
        mauMoDoanNoi('3 Mạch chung vì thế nghiêng về phía đỡ của năm này.'),
        'mach chung vi the',
      );
      expect(
        ValidatorDoanNoi.mauMoDoanNoi('Hai phía cùng hiện nên bức tranh năm.'),
        'hai phia cung hien',
      );
      // Cf là ngăn cách token nhất quán ở mẫu mở + validator.
      expect(
        mauMoDoanNoi('Mạch\u200Bchung vì thế nghiêng về phía đỡ của năm này.'),
        'mach chung vi the',
      );
      expect(
        ValidatorDoanNoi.kiem(
          'Mạch\u200Bchung của đoạn này giữ nhịp hai chiều, phía đỡ và '
          'điểm vướng cùng hiện diện khá cân bằng.',
          khung,
        ),
        isEmpty,
      );
    });
  });

  group('service khung khóa mock', () {
    test('đạt đủ: 2 request, payload allowlist, cấp token công thức', () async {
      final ghi = <YeuCauGhi>[];
      final kq = await KhungKhoaAiService(chatFn: mockChat(ghi)).chay(baiMau());
      expect(kq.maChanDoan, 'dat-du');
      expect(kq.soRequest, 2);
      expect(kq.doanAi.length, 15);
      expect(kq.doanHienThi.length, 15);
      expect(kq.lyDo, isNull);
      expect(ghi.map((g) => g.nhom), ['lop2', 'thang']);
      expect(ghi[0].maxTokens, 1719);
      expect(ghi[1].maxTokens, 948);
      // Payload tháng Hướng A: 4 slot tổng hợp trần 60.
      final khungThang = ghi[1].payload['khung'] as List;
      expect(khungThang.length, 4);
      for (final k in khungThang) {
        expect((k as Map)['vai'], 'thang-tong-hop');
        expect(k['loai'], 'khuynhHuong');
        expect(k['tranChuNoi'], 60);
      }
      for (final g in ghi) {
        expect(g.payload.keys.toSet(), {'phienBan', 'nhom', 'yeuCau', 'khung'});
        expect(g.payload['phienBan'], 1);
        expect(g.payload['yeuCau'], 'doanNoiV1');
        final khung = g.payload['khung'] as List;
        for (final k in khung) {
          expect((k as Map).keys.toSet(), {
            'ma',
            'loai',
            'phia',
            'vai',
            'yChinhRut',
            'tranChuNoi',
          });
        }
        final json = jsonEncode(g.payload);
        expect(json, isNot(contains('ND-')));
        expect(json, isNot(contains('nhacLoi')));
        expect(json, isNot(contains('Nhãn mẫu')));
      }
      expect(KhungKhoaAiService.congThucCapRa(11, 45), 1719);
      expect(KhungKhoaAiService.congThucCapRa(4, 60), 948);
      expect(KhungKhoaAiService.sanCapRa(4), 660);
      // Mô phỏng xấu nhất cấp ra 4 bước không cắt slot.
      expect(1719 + 948 + 1719 + 948, 5334);
      expect(5334, lessThan(6000));
    });

    test(
      'đoạn hỏng kiểm mã: thử lại kèm mauMoDaDung, system hằng số',
      () async {
        final ghi = <YeuCauGhi>[];
        final kq = await KhungKhoaAiService(
          chatFn: mockChat(
            ghi,
            noiDung: (nhom, ma, lan) =>
                nhom == 'lop2' && ma == 'K01' && lan == 1
                ? 'Mạch này có Hóa Kỵ chạm tới nên điểm vướng nổi rõ hơn, '
                      'nhịp chung của năm đang đổi sắc khá rõ.'
                : null,
          ),
        ).chay(baiMau());
        expect(kq.maChanDoan, 'dat-du');
        expect(kq.soRequest, 3);
        expect(kq.doanAi.length, 15);
        expect(ghi.map((g) => g.nhom), ['lop2', 'thang', 'lop2']);
        final thuLai = ghi[2].payload;
        expect(thuLai.containsKey('mauMoDaDung'), isTrue);
        final mauMo = thuLai['mauMoDaDung'] as List;
        expect(mauMo.length, lessThanOrEqualTo(15));
        expect(
          mauMo.every(
            (m) => RegExp(r'^[a-z0-9]+( [a-z0-9]+){3}$').hasMatch(m as String),
          ),
          isTrue,
        );
        // Khung thử lại giữ mã trung tính gốc, system không đổi.
        expect((thuLai['khung'] as List).single['ma'], 'K01');
        expect(ghi[2].system, ghi[0].system);
        expect(kq.loiValidator, contains('thuc-the'));
      },
    );

    test('biến 1: khuôn trùng câu rơi offline được thử lại, vẫn trùng thì giữ offline', () async {
      final ghi = <YeuCauGhi>[];
      const trungMau =
          'Mạch chung của đoạn này giữ nhịp hai chiều, phía đỡ và điểm '
          'vướng cùng hiện diện khá cân bằng.';
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(
          ghi,
          noiDung: (nhom, ma, lan) =>
              nhom == 'lop2' && {'K01', 'K02', 'K03'}.contains(ma)
              ? trungMau
              : null,
        ),
      ).chay(baiMau());
      // Biến 1: K02, K03 rơi khuôn vào thử lại lớp 2; mock
      // trả lại đúng câu trùng nên vẫn rơi offline.
      expect(kq.soRequest, 3);
      expect(ghi.map((g) => g.nhom), ['lop2', 'thang', 'lop2']);
      expect((ghi[2].payload['khung'] as List).map((k) => (k as Map)['ma']), [
        'K02',
        'K03',
      ]);
      expect(ghi[2].payload.containsKey('mauMoDaDung'), isTrue);
      expect(kq.doanAi.length, 13); // trùng câu: K02, K03 rơi offline.
      expect(kq.maChanDoan, 'dat-mot-phan-khuon');
      expect(kq.doanHienThi.length, 15);
      expect(kq.doanHienThi.values.every((d) => d.isNotEmpty), isTrue);
    });

    test(
      'provider lỗi lớp 2 chính: tháng vẫn chạy, thử lại lớp 2 đạt',
      () async {
        final ghi = <YeuCauGhi>[];
        final kq = await KhungKhoaAiService(
          chatFn: mockChat(
            ghi,
            nemLoi: (nhom, lan) => nhom == 'lop2' && lan == 1,
          ),
        ).chay(baiMau());
        expect(ghi.map((g) => g.nhom), ['lop2', 'thang', 'lop2']);
        expect(kq.doanAi.length, 15);
        expect(kq.soRequest, 3);
      },
    );

    test('JSON hỏng tháng + sổ chật: thử lại tháng thu hẹp slot sàn', () async {
      final ghi = <YeuCauGhi>[];
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(
          ghi,
          raw: (nhom, lan) =>
              nhom == 'thang' && lan == 2 ? 'khong phai json' : null,
          usage: (nhom, lan) => switch (lan) {
            1 => (100, 1719),
            2 => (100, 3800),
            _ => (100, 100),
          },
        ),
      ).chay(baiMau());
      expect(ghi.map((g) => g.nhom), ['lop2', 'thang', 'thang']);
      // Sổ ra 5519, cấp thử lại tháng 481, sàn 300+90n → 2 slot.
      expect((ghi[2].payload['khung'] as List).length, 2);
      expect(ghi[2].maxTokens, 481);
      expect(kq.doanAi.length, 11 + 2);
      expect(kq.maChanDoan, 'dat-mot-phan-token');
      expect(kq.tokenRaSo, lessThanOrEqualTo(6000));
    });

    test('vượt sổ token: bỏ AI toàn bài', () async {
      final ghi = <YeuCauGhi>[];
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(ghi, usage: (nhom, lan) => (10001, 100)),
      ).chay(baiMau());
      expect(kq.doanAi, isEmpty);
      expect(kq.maChanDoan, 'khong-dat-token');
      expect(kq.soRequest, 1);
    });

    test('hủy sau lớp 2 chính: giữ đoạn đã đạt', () async {
      final ghi = <YeuCauGhi>[];
      var lanHoiHuy = 0;
      final kq = await KhungKhoaAiService(chatFn: mockChat(ghi))
          .chay(baiMau(), daHuy: () => ++lanHoiHuy >= 4);
      expect(kq.daHuy, isTrue);
      expect(kq.doanAi.length, 11);
      expect(kq.maChanDoan, 'dat-mot-phan-huy');
      expect(ghi.map((g) => g.nhom), ['lop2']);
    });

    test('dàn ý hỏng một nhóm: không gửi nhóm đó, nhóm kia đạt', () async {
      final ghi = <YeuCauGhi>[];
      final bai = baiMau();
      final baiHong = BaiKhungKhoa(
        lop2: [
          khungMau(ma: 'ND-NAM-01', vai: 'vai-la'),
          ...bai.lop2.skip(1),
        ],
        thang: bai.thang,
      );
      final kq = await KhungKhoaAiService(chatFn: mockChat(ghi)).chay(baiHong);
      expect(ghi.map((g) => g.nhom), ['thang']);
      expect(kq.doanAi.length, 4);
      expect(kq.maChanDoan, 'dat-mot-phan-kiem-ma');
    });

    test('usage không báo: sổ ước tính vào + trần cấp ra, báo null', () async {
      final ghi = <YeuCauGhi>[];
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(ghi, usage: (nhom, lan) => (null, null)),
      ).chay(baiMau());
      expect(kq.tokenVaoBao, isNull);
      expect(kq.tokenRaBao, isNull);
      expect(kq.tokenRaSo, 1719 + 948);
      expect(kq.tokenVaoSo, greaterThan(0));
      expect(kq.maChanDoan, 'dat-du');
    });

    test(
      'mã trùng hỏng cả hai bản, mã lạ bỏ qua, thiếu mã hỏng khung',
      () async {
        final ghi = <YeuCauGhi>[];
        final kq = await KhungKhoaAiService(
          chatFn: mockChat(
            ghi,
            raw: (nhom, lan) {
              if (nhom != 'lop2' || lan != 1) return null;
              return jsonEncode({
                'doanNoi': [
                  {'ma': 'K01', 'noiDung': cauDatMau[0]},
                  {'ma': 'K01', 'noiDung': cauDatMau[1]},
                  {'ma': 'K99', 'noiDung': cauDatMau[2]},
                  for (var i = 2; i <= 10; i++)
                    {
                      'ma': 'K${i.toString().padLeft(2, '0')}',
                      'noiDung': cauDatMau[i - 1],
                    },
                  // K11 thiếu.
                ],
              });
            },
          ),
        ).chay(baiMau());
        // Thử lại lớp 2 cho K01 + K11 đạt đủ.
        expect(ghi.map((g) => g.nhom), ['lop2', 'thang', 'lop2']);
        expect((ghi[2].payload['khung'] as List).map((k) => (k as Map)['ma']), [
          'K01',
          'K11',
        ]);
        expect(kq.doanAi.length, 15);
      },
    );
    test(
      'thử lại xét tập dự trữ incumbent, offline khung khác vẫn đếm',
      () async {
        final ghi = <YeuCauGhi>[];
        const hong =
            'Mạch này có Hóa Kỵ chạm tới nên điểm vướng nổi rõ hơn, '
            'nhịp chung của năm đang đổi sắc khá rõ.';
        final kq = await KhungKhoaAiService(
          chatFn: mockChat(
            ghi,
            noiDung: (nhom, ma, lan) {
              if (lan == 1 && (ma == 'K01' || ma == 'K02')) return hong;
              if (lan == 1 && ma == 'K03') {
                return 'Đoạn mạch này giữ nhịp hai chiều khá đều, phía '
                    'đỡ và điểm vướng cùng hiện diện trong năm này.';
              }
              if (lan == 2 && ma == 'K01') {
                // Mẫu mở trùng mẫu offline dự trữ của K02 (khung
                // cùng thử lại) + đoạn AI K03: theo 13.1 offline
                // K02 vẫn đếm nên K01 bị từ chối dự trữ fallback.
                return 'Đoạn mạch này giữ sắc thái đối chiếu khá rõ, '
                    'hai phía cùng hiện diện trong nhịp chung của năm.';
              }
              if (lan == 2 && ma == 'K02') return cauDatMau[1];
              return null;
            },
          ),
        ).chay(baiMau(soLop2: 4, soThang: 0));
        expect(ghi.length, 2);
        expect(kq.doanAi.length, 3);
        expect(kq.doanAi.containsKey('ND-NAM-01'), isFalse);
        expect(kq.lyDo, contains('thu-lai-du-tru-fallback'));
      },
    );

    test('biến 1: slot rơi khuôn thử lại đoạn mới đạt đủ', () async {
      final ghi = <YeuCauGhi>[];
      const trungMau =
          'Mạch chung của đoạn này giữ nhịp hai chiều, phía đỡ và điểm '
          'vướng cùng hiện diện khá cân bằng.';
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(
          ghi,
          noiDung: (nhom, ma, lan) {
            if (lan == 1 && {'K01', 'K02', 'K03'}.contains(ma)) {
              return trungMau;
            }
            if (lan == 3 && ma == 'K02') return cauDatMau[1];
            if (lan == 3 && ma == 'K03') return cauDatMau[2];
            return null;
          },
        ),
      ).chay(baiMau());
      expect(kq.soRequest, 3);
      expect(kq.doanAi.length, 15);
      expect(kq.maChanDoan, 'dat-du');
    });

    test(
      'thử lại trùng offline chính khung được nhận theo ca 13.2-4',
      () async {
        final ghi = <YeuCauGhi>[];
        final bai = baiMau(soLop2: 2, soThang: 0);
        final offlineK01 = bai.lop2[0].doanNoiOffline;
        final kq = await KhungKhoaAiService(
          chatFn: mockChat(
            ghi,
            noiDung: (nhom, ma, lan) {
              if (lan == 1 && ma == 'K01') {
                return 'Mạch này có Hóa Kỵ chạm tới nên điểm vướng nổi '
                    'rõ hơn, nhịp chung của năm đang đổi sắc khá rõ.';
              }
              if (lan == 2 && ma == 'K01') {
                // Trùng offline chính khung, chỉ khác dấu chấm cuối.
                return offlineK01.replaceAll(RegExp(r'\.$'), '');
              }
              return null;
            },
          ),
        ).chay(bai);
        // Ca 13.2-4: phép trừ chỉ áp chính slot, đoạn thử
        // lại trùng offline chính khung không tự chặn, nhận
        // vào bài nhưng không tính đoạn AI hiện.
        expect(kq.doanAi.length, 1);
        expect(kq.doanAi.containsKey('ND-NAM-01'), isFalse);
        expect(kq.doanHienThi['ND-NAM-01'], offlineK01.replaceAll('.', ''));
      },
    );

    test('trùng câu chính chỉ khác dấu cuối rơi offline', () async {
      final ghi = <YeuCauGhi>[];
      final kq = await KhungKhoaAiService(
        chatFn: mockChat(
          ghi,
          noiDung: (nhom, ma, lan) => ma == 'K01'
              ? cauDatMau[0]
              : cauDatMau[0].replaceAll(RegExp(r'\.$'), ''),
        ),
      ).chay(baiMau(soLop2: 2, soThang: 0));
      // K02 rơi khuôn trùng câu vào thử lại, mock trả lại
      // câu trùng nên giữ offline.
      expect(kq.soRequest, 2);
      expect(kq.doanAi.length, 1);
      expect(kq.doanHienThi.length, 2);
    });
  });

  group('gộp thử lại tập dự trữ incumbent 13.1/13.2', () {
    KhungKhoa khungGop(
      String ma,
      String offline, {
      int? thang,
      String vai = 'khung',
    }) => KhungKhoa(
      maNoiBo: ma,
      nhom: thang == null ? 'lop2' : 'thang',
      nhan: 'Nhãn $ma',
      gachYChinh: 'Ý chính $ma.',
      gachCanCu: const [],
      doanNoiOffline: offline,
      coSlotAi: true,
      loai: 'khuynhHuong',
      phia: 'trungTinh',
      vai: vai,
      yChinhRut: 'Khuynh hướng hai phía cùng hiện trong mạch này.',
      tranChuNoi: thang == null ? 45 : 60,
      thang: thang,
    );

    // Mẫu mở X = "mach chung cua doan".
    const x1 =
        'Mạch chung của đoạn này giữ nhịp hai chiều, phía đỡ và điểm '
        'vướng cùng hiện diện khá cân bằng.';
    const x2 =
        'Mạch chung của đoạn khác đổi sắc theo điều kiện, hai phía '
        'cùng hiện trong nhịp chung của năm.';
    const x3 =
        'Mạch chung của đoạn nữa mang sắc thái đối chiếu, phần đỡ và '
        'phần vướng thay nhau hiện rõ.';
    const c1 =
        'Điểm đối chiếu ở đây khá rõ nét, sắc thái đổi theo điều '
        'kiện của từng đoạn nhỏ trong năm này.';
    const c2 =
        'Nhịp đi của phần này không dồn một phía, đoạn yên và đoạn '
        'vướng xen nhau trong cùng một mạch.';

    int demMauX(Map<String, String> hienThi) =>
        hienThi.values.where((d) => mauMoDoanNoi(d) == mauMoDoanNoi(x1)).length;

    test('ca1 mẫu mở lần 3 qua offline slot hỏng bị từ chối dự trữ', () {
      final i = khungGop('I', x1);
      final a = khungGop('A', c1);
      final b = khungGop('B', x2);
      final hienThi = {'I': x1, 'A': c1, 'B': x2};
      final aiHien = {'I': x1};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [i, a, b],
        slotThuLai: [a, b],
        datMoi: {'A': x3}, // B thử lại hỏng: không có đoạn mới.
        hienThi: hienThi,
        aiHien: aiHien,
      );
      expect(kq.tienDieuKienViPham, isFalse);
      expect(kq.lyDoTuChoi['A'], 'du-tru-offline-o-lai');
      expect(hienThi, {'I': x1, 'A': c1, 'B': x2});
      expect(demMauX(hienThi), 2);
    });

    test('ca1 biến thể audit: hai thử lại cùng mẫu, slot ba hỏng', () {
      final a = khungGop('A', c1);
      final b = khungGop('B', c2);
      final c = khungGop('C', x2);
      final hienThi = {'A': c1, 'B': c2, 'C': x2};
      final aiHien = <String, String>{};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [a, b, c],
        slotThuLai: [a, b, c],
        datMoi: {'A': x1, 'B': x3}, // C hỏng.
        hienThi: hienThi,
        aiHien: aiHien,
      );
      expect(hienThi['A'], x1);
      expect(kq.lyDoTuChoi['B'], isNotNull);
      expect(hienThi['C'], x2);
      expect(demMauX(hienThi), 2);
    });

    test('ca2 trùng nguyên câu offline slot hỏng bị từ chối', () {
      final a = khungGop('A', c1);
      final b = khungGop('B', x2);
      final hienThi = {'A': c1, 'B': x2};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [a, b],
        slotThuLai: [a, b],
        datMoi: {'A': x2},
        hienThi: hienThi,
        aiHien: {},
      );
      expect(kq.lyDoTuChoi['A'], 'du-tru-offline-o-lai');
      expect(hienThi['A'], c1);
      expect(hienThi['B'], x2);
    });

    test('ca3 vượt trần meta qua offline slot hỏng bị từ chối', () {
      const metaB =
          'Nhìn chung mạch này giữ nhịp hai chiều, phía đỡ và điểm '
          'vướng cùng hiện diện khá cân bằng.';
      const metaA =
          'Tóm lại đoạn này mang hai sắc thái, điều kiện từng phần '
          'làm bức tranh đổi sắc khá rõ.';
      final a = khungGop('A', c1);
      final b = khungGop('B', metaB);
      final hienThi = {'A': c1, 'B': metaB};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [a, b],
        slotThuLai: [a, b],
        datMoi: {'A': metaA},
        hienThi: hienThi,
        aiHien: {},
      );
      expect(kq.lyDoTuChoi['A'], 'du-tru-offline-o-lai');
      expect(hienThi['A'], c1);
      expect(hienThi.values.where(ValidatorDoanNoi.laCauMeta).length, 1);
    });

    test('ca4 không tự chặn chính slot: trùng mẫu/câu/meta chính', () {
      final i = khungGop('I', x1);
      final s = khungGop('S', x2);
      final hienThi = {'I': x1, 'S': x2};
      final aiHien = {'I': x1};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [i, s],
        slotThuLai: [s],
        datMoi: {'S': x3},
        hienThi: hienThi,
        aiHien: aiHien,
      );
      expect(kq.lyDoTuChoi, isEmpty);
      expect(hienThi['S'], x3);
      expect(aiHien['S'], x3);
      expect(demMauX(hienThi), 2);
      // Trùng nguyên câu offline chính slot: nhận vào bài
      // nhưng không tính đoạn AI hiện (provenance).
      final hienThi2 = {'S': x2};
      final aiHien2 = <String, String>{};
      KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [s],
        slotThuLai: [s],
        datMoi: {'S': x2},
        hienThi: hienThi2,
        aiHien: aiHien2,
      );
      expect(hienThi2['S'], x2);
      expect(aiHien2.containsKey('S'), isFalse);
    });

    test('ca5 offline slot hỏng khôi phục trước slot kế tiếp', () {
      final i = khungGop('I', x1);
      final b = khungGop('B', x2);
      final c = khungGop('C', c1);
      final hienThi = {'I': x1, 'B': x2, 'C': c1};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [i, b, c],
        slotThuLai: [b, c],
        datMoi: {'C': x3}, // B hỏng, giữ offline x2.
        hienThi: hienThi,
        aiHien: {'I': x1},
      );
      expect(kq.lyDoTuChoi['C'], 'du-tru-offline-o-lai');
      expect(hienThi['B'], x2);
      expect(hienThi['C'], c1);
      expect(demMauX(hienThi), 2);
    });

    test('ca6 không displaced đoạn AI incumbent', () {
      final i1 = khungGop('I1', x1);
      final i2 = khungGop('I2', x2);
      final a = khungGop('A', c1);
      final hienThi = {'I1': x1, 'I2': x2, 'A': c1};
      final aiHien = {'I1': x1, 'I2': x2};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [i1, i2, a],
        slotThuLai: [a],
        datMoi: {'A': x3},
        hienThi: hienThi,
        aiHien: aiHien,
      );
      expect(kq.lyDoTuChoi['A'], 'roi-khuon');
      expect(hienThi, {'I1': x1, 'I2': x2, 'A': c1});
      expect(aiHien, {'I1': x1, 'I2': x2});
    });

    test('ca7 slot rỗng đạt/hỏng và tiền điều kiện vi phạm dừng gộp', () {
      final s = khungGop('S', c1);
      final hienThi = {'S': ''};
      final aiHien = <String, String>{};
      KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [s],
        slotThuLai: [s],
        datMoi: {'S': x1},
        hienThi: hienThi,
        aiHien: aiHien,
      );
      expect(hienThi['S'], x1);
      final hienThiRong = {'S': ''};
      KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [s],
        slotThuLai: [s],
        datMoi: const {},
        hienThi: hienThiRong,
        aiHien: {},
      );
      expect(hienThiRong['S'], '');
      // R vi phạm sẵn: mẫu X ba lần.
      final i1 = khungGop('I1', x1);
      final i2 = khungGop('I2', x2);
      final i3 = khungGop('I3', x3);
      final hienThiHong = {'I1': x1, 'I2': x2, 'I3': x3, 'S': c1};
      final kq = KhungKhoaAiService.gopDoanThuLai(
        tatCaSlot: [i1, i2, i3, s],
        slotThuLai: [s],
        datMoi: {'S': c2},
        hienThi: hienThiHong,
        aiHien: {'I1': x1, 'I2': x2, 'I3': x3},
      );
      expect(kq.tienDieuKienViPham, isTrue);
      expect(hienThiHong['S'], c1);
    });

    test('ưu tiên bỏ slot: hạng 2 hết trước hạng 1, luân phiên tháng', () {
      // Hướng A: mỗi tháng một slot tổng hợp; ca incumbent
      // 13.2 giữ nguyên thuật toán hạng/tháng cuối trước.
      final hong = [
        for (var t = 1; t <= 4; t++)
          khungGop('T$t', c1, thang: t, vai: 'thang-tong-hop'),
        khungGop('L1', c1),
        khungGop('L2', c2),
      ];
      // Hạng 1: T2 rơi khuôn; còn lại hạng 2.
      final thuTu = KhungKhoaAiService.thuTuBoSlotThuLai(hong, {
        'T2',
      }).map((k) => k.maNoiBo).toList();
      // Hạng 2 bỏ trước toàn bộ hạng 1: tháng cuối → đầu
      // (trừ T2 hạng 1), lớp 2 bỏ từ cuối dàn ý, T2 cuối.
      expect(thuTu, ['T4', 'T3', 'T1', 'L2', 'L1', 'T2']);
    });
  });

  group('đồng ý khung khóa v3 Hướng A', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        DongYKhungKhoa.khoaV1: 'https://api.example.com/v1',
        DongYKhungKhoa.khoaV2:
            '{"endpoint":"https://api.example.com/v1","model":"mercury-3"}',
      });
    });

    test('v2 cũ không đủ, cấp v3 xóa v1+v2, gắn endpoint + model', () async {
      expect(
        await DongYKhungKhoa.daDongYCho(
          'https://api.example.com/v1',
          'mercury-3',
        ),
        isFalse,
      );
      expect(
        await DongYKhungKhoa.ghiDongY(
          'https://api.example.com/v1/chat/completions?key=abc',
          ' mercury-3 ',
        ),
        isTrue,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(DongYKhungKhoa.khoaV1), isNull);
      expect(prefs.getString(DongYKhungKhoa.khoaV2), isNull);
      final luu = jsonDecode(prefs.getString(DongYKhungKhoa.khoaV3)!);
      expect(luu, {
        'endpoint': 'https://api.example.com/v1',
        'model': 'mercury-3',
      });
      expect(
        await DongYKhungKhoa.daDongYCho(
          'https://api.example.com/v1/',
          'mercury-3',
        ),
        isTrue,
      );
      expect(
        await DongYKhungKhoa.daDongYCho(
          'https://api.example.com/v1',
          'model-khac',
        ),
        isFalse,
      );
      expect(
        await DongYKhungKhoa.daDongYCho(
          'https://api.example.com/v2',
          'mercury-3',
        ),
        isFalse,
      );
    });

    test(
      'thu hồi xóa cả v1 v2 v3; model rỗng/endpoint xấu không cấp',
      () async {
        await DongYKhungKhoa.ghiDongY('https://api.example.com/v1', 'm1');
        await DongYKhungKhoa.thuHoi();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(DongYKhungKhoa.khoaV3), isNull);
        expect(prefs.getString(DongYKhungKhoa.khoaV2), isNull);
        expect(prefs.getString(DongYKhungKhoa.khoaV1), isNull);
        expect(
          await DongYKhungKhoa.ghiDongY('https://api.example.com/v1', '  '),
          isFalse,
        );
        expect(
          await DongYKhungKhoa.ghiDongY('http://api.example.com/v1', 'm1'),
          isFalse,
        );
        expect(
          await DongYKhungKhoa.ghiDongY('https://api.example.com/v1%2Fx', 'm1'),
          isFalse,
        );
        expect(
          await DongYKhungKhoa.ghiDongY('http://localhost:8080/v1', 'm1'),
          isTrue,
        );
      },
    );

    test('schema lưu sai coi như chưa đồng ý; văn bản đủ trường', () async {
      SharedPreferences.setMockInitialValues({
        DongYKhungKhoa.khoaV3: '{"endpoint":"https://api.example.com/v1"}',
      });
      expect(
        await DongYKhungKhoa.daDongYCho(
          'https://api.example.com/v1',
          'mercury-3',
        ),
        isFalse,
      );
      final van = DongYKhungKhoa.vanBanDongY(
        'https://api.example.com/v1?x=1',
        'mercury-3',
      );
      expect(van, contains('https://api.example.com/v1'));
      expect(van, contains('mercury-3'));
      expect(van, contains('mẫu mở đầu đã dùng'));
      expect(van, contains('một đoạn tổng hợp của cả tháng'));
      expect(van, contains('60 chữ cho đoạn tổng hợp tháng'));
      expect(van, contains('45 chữ cho luận tổng năm'));
      expect(van, contains('vai tổng hợp tháng'));
      expect(van, contains('ý tổng hợp của cả tháng'));
      expect(van, contains('Yên là trung tính không phía rõ'));
      expect(van, contains('Thuận nhưng vướng là trung tính hai phía'));
      expect(van, contains('trung tính nghiêng vướng trong ý rút'));
      expect(van, contains('chỉ nêu điều kiện hai phía khi tháng thật có cả'));
      expect(van, contains('query'));
      expect(van, isNot(contains('x=1')));
    });
  });

  group('prompt Hướng A khóa nền biến 1 + một câu tháng', () {
    test('tháng có câu tổng hợp 35–50, lớp 2 không, không gói biến 2', () {
      final thang = KhungKhoaAiService.systemPrompt('thang');
      final lop2 = KhungKhoaAiService.systemPrompt('lop2');
      const cauThang =
          'Đoạn tháng là đoạn tổng hợp của cả tháng: viết 2 câu '
          'khoảng 35–50 chữ trong trần khung, nối mạch theo ý '
          'chính rút tổng hợp của chính khung đó, không thêm '
          'điều kiện mới. ';
      // Không nói nối các ý model không thấy.
      expect(thang, isNot(contains('nối các ý đã có')));
      expect(thang, contains(cauThang));
      expect(lop2, isNot(contains('tổng hợp của cả tháng')));
      // Khác biệt duy nhất giữa hai nhóm ngoài nhãn nhóm là
      // đúng một câu tháng.
      expect(
        thang.replaceAll(cauThang, '').replaceAll('tháng nổi bật', 'X'),
        lop2.replaceAll('luận tổng năm', 'X'),
      );
      for (final p in [thang, lop2]) {
        // Nền biến 1 giữ nguyên.
        expect(p, contains('tối thiểu 12 chữ'));
        expect(p, contains('Câu meta tối đa 1 lần'));
        // Không dạy mẫu mở/cực tính/ngôn ngữ như biến 2.
        expect(p, isNot(contains('bốn chữ đầu')));
        expect(p, isNot(contains('cùng vai phải mở đầu')));
        expect(p, isNot(contains('tiền tố')));
        expect(p, isNot(contains('mauMoDaDung')));
        expect(p, isNot(contains('hai mươi đến ba mươi')));
        expect(p, isNot(contains('cần dè chừng')));
      }
      // Payload allowlist không đổi trường; khung tháng
      // Hướng A mang vai tổng hợp + trần 60.
      final khungThang = khungMau(nhom: 'thang', vai: 'thang-tong-hop');
      final payload = KhungKhoaAiService.dungPayload(
        nhom: 'thang',
        khung: [khungThang],
        tatCaSlotNhom: [khungThang],
      );
      expect(
        payload.keys,
        containsAll(['phienBan', 'nhom', 'yeuCau', 'khung']),
      );
      expect(payload.containsKey('mauMoDaDung'), isFalse);
      final khung0 = (payload['khung'] as List).first as Map;
      expect(
        khung0.keys,
        containsAll(['ma', 'loai', 'phia', 'vai', 'yChinhRut', 'tranChuNoi']),
      );
      expect(khung0.length, 6);
      expect(khung0['vai'], 'thang-tong-hop');
      expect(khung0['tranChuNoi'], 60);
      // Dàn ý tháng trần cũ 35/vai cũ là hỏng, fail-closed.
      expect(KhungKhoaAiService.danYNhomHong([khungThang], 'thang'), isFalse);
      // Vai không khớp nhóm là dàn ý hỏng cả hai chiều.
      expect(
        KhungKhoaAiService.danYNhomHong([
          khungMau(nhom: 'thang', vai: 'khung'),
        ], 'thang'),
        isTrue,
      );
      expect(
        KhungKhoaAiService.danYNhomHong([
          khungMau(vai: 'thang-tong-hop'),
        ], 'lop2'),
        isTrue,
      );
      // Biến thể kho nội bộ không vào payload.
      expect(khung0.containsKey('bienTheKhoOffline'), isFalse);
    });
  });
}
