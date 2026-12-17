import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/ai/ai_chan_doan_log.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';

/// MT-09 nhóm F/G (đăng ký đo 16/12/2026 mục 7): sổ token
/// từng HTTP attempt + cổng gửi, thử lại chọn lọc, nhật ký
/// chung allowlist đóng + phân vùng, thông báo tập đóng,
/// prompt bổ sung/system thử lại đếm thật. Mock, không provider.

NhanDinhDanYLuanSau _nd(
  String ma, {
  LoaiNhanDinhLuanSau loai = LoaiNhanDinhLuanSau.khuynhHuong,
  String? maMe,
  String? maGoiY,
}) => NhanDinhDanYLuanSau(
  ma: ma,
  loai: loai,
  phia: PhiaNhanDinhLuanSau.trungTinh,
  maCanCu: loai == LoaiNhanDinhLuanSau.goiYNguyenTac ? const [] : const ['DV'],
  maMe: maMe,
  maGoiY: maGoiY,
  quanHeBatBuoc: loai == LoaiNhanDinhLuanSau.goiYNguyenTac
      ? const []
      : const [QuanHeCauTruc('Tiểu hạn', 'tại', 'Quan Lộc', 'nam-xem')],
);

DanYLuanSau _danY({int lop2 = 12, bool thang = true}) => DanYLuanSau(
  namXem: 2026,
  quyUocPhai: 'Lưu nguyệt: Tân Biên cách 1',
  lop2: [
    for (var i = 1; i <= lop2; i++)
      _nd('ND-NAM-${i.toString().padLeft(2, '0')}'),
  ],
  thangNoiBat: thang
      ? {
          'T06': [
            _nd('ND-T06-01'),
            _nd('ND-T06-02'),
            _nd('ND-T06-03'),
            _nd('ND-T06-04'),
          ],
          'T09': [
            _nd('ND-T09-01'),
            _nd('ND-T09-02'),
            _nd('ND-T09-03'),
            _nd('ND-T09-04'),
          ],
        }
      : const {},
);

/// JSON đạt cho mọi mục trong payload; [hongMa] mục bị phán chắc.
String _jsonDat(
  List<Map<String, String>> messages, {
  Set<String> hongMa = const {},
}) {
  final user = messages.last['content']!;
  final payload = jsonDecode(
    user.substring(user.indexOf('{'), user.lastIndexOf('}') + 1),
  ) as Map<String, dynamic>;
  return jsonEncode({
    'nhanDinh': [
      for (final e in payload['nhanDinh'] as List)
        {
          'ma': (e as Map)['ma'],
          'maCanCu': e['maCanCu'],
          'quanHeCauTruc': e['quanHeBatBuoc'],
          'noiDung': hongMa.contains(e['ma'])
              ? 'Năm nay sẽ phá sản.'
              : 'Mạch việc có xu hướng rõ hơn, kèm điều kiện đổi chiều.',
        },
    ],
  });
}

List<String> _maPayload(List<Map<String, String>> messages) {
  final user = messages.last['content']!;
  final payload = jsonDecode(
    user.substring(user.indexOf('{'), user.lastIndexOf('}') + 1),
  ) as Map<String, dynamic>;
  return [
    for (final e in payload['nhanDinh'] as List) (e as Map)['ma'] as String,
  ];
}

void main() {
  group('MT09 prompt dem that', () {
    test('phan them 134 ky tu, system thu lai <=900 moi to hop loi', () {
      expect(DanYLuanSauKiem.phanThemPromptMt09.length, 134);
      expect(DanYLuanSauKiem.systemThuLaiNen.length, 642);
      const moiLoai = [
        'quan-he-cau-van-sai:ND-NAM-01',
        'goi-y-ngoai-danh-sach:ND-NAM-02',
        'phan-chac:ND-NAM-03',
        'ma-la:ND-NAM-99',
        'qua-tran-chu:ND-NAM-04',
        'neu-ten-sao-nhay-cam:ND-NAM-05',
        'chuyen-mach-sao-cung-la:ND-NAM-06',
        'goi-y-mo-coi:ND-NAM-07',
        'khuon-mo-thang-qua-2',
      ];
      final system = DanYLuanSauKiem.systemThuLai(moiLoai);
      expect(system.length, lessThanOrEqualTo(900));
      expect(system, startsWith(DanYLuanSauKiem.systemThuLaiNen));
      // Một loại lỗi: nhấn đúng luật loại đó.
      expect(
        DanYLuanSauKiem.systemThuLai(const ['quan-he-cau-van-sai:X']),
        contains('Sửa quan hệ'),
      );
    });

    test('payload thu lai chi giu goiY duoc chon', () {
      final danY = _danY();
      final khongGoiY = DanYLuanSauKiem.payload(
        danY,
        'lop2',
        danY.lop2.take(2).toList(),
        laThuLai: true,
      );
      expect(khongGoiY.containsKey('goiYDongBang'), isFalse);
      final coGoiY = DanYLuanSauKiem.payload(danY, 'lop2', [
        _nd(
          'ND-NAM-12',
          loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
          maMe: 'ND-NAM-11',
          maGoiY: 'GY-03',
        ),
      ], laThuLai: true);
      expect((coGoiY['goiYDongBang'] as List).length, 1);
      expect(((coGoiY['goiYDongBang'] as List).first as Map)['ma'], 'GY-03');
      // Payload chính giữ đủ 5 gợi ý đóng băng.
      expect(
        (DanYLuanSauKiem.payload(danY, 'lop2', danY.lop2)['goiYDongBang']
                as List)
            .length,
        5,
      );
    });
  });

  group('MT09 F chon loc thu lai', () {
    test('dat 7 can 1 du phong 1 theo thu tu dan y', () {
      final danY = _danY();
      final hong = danY.lop2.sublist(7); // 5 mục hỏng, đạt 7
      final chon = ThuLaiChonLocLuanSau.chonDonVi(
        tatCa: danY.lop2,
        maDat: {for (final nd in danY.lop2.take(7)) nd.ma},
        hong: hong,
        nguong: 8,
      );
      expect(chon.map((n) => n.ma), ['ND-NAM-08', 'ND-NAM-09']);
    });

    test('dat qua nguong khong thu lai; khong kha thi khong thu lai', () {
      final danY = _danY();
      expect(
        ThuLaiChonLocLuanSau.chonDonVi(
          tatCa: danY.lop2,
          maDat: {for (final nd in danY.lop2.take(9)) nd.ma},
          hong: danY.lop2.sublist(9),
          nguong: 8,
        ),
        isEmpty,
      );
      expect(
        ThuLaiChonLocLuanSau.chonDonVi(
          tatCa: danY.lop2,
          maDat: {for (final nd in danY.lop2.take(4)) nd.ma},
          hong: danY.lop2.sublist(10),
          nguong: 8,
        ),
        isEmpty,
      );
    });

    test('goi y la muc duy nhat can +1, me da dat: khong kha thi', () {
      final tatCa = [
        for (var i = 1; i <= 11; i++)
          _nd('ND-NAM-${i.toString().padLeft(2, '0')}'),
        _nd(
          'ND-NAM-12',
          loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
          maMe: 'ND-NAM-11',
          maGoiY: 'GY-01',
        ),
      ];
      // Đạt 7 gồm mẹ ND-NAM-11, hỏng chỉ gợi ý + 4 mục thường
      // ngoài tập hỏng xét riêng: ở đây hong chỉ gợi ý.
      final chon = ThuLaiChonLocLuanSau.chonDonVi(
        tatCa: tatCa,
        maDat: {
          for (var i = 1; i <= 6; i++) 'ND-NAM-${i.toString().padLeft(2, '0')}',
          'ND-NAM-11',
        },
        hong: [tatCa.last],
        nguong: 8,
      );
      expect(chon, isEmpty);
    });

    test('khong chon cap me goi y lam du phong duy nhat', () {
      final tatCa = [
        for (var i = 1; i <= 10; i++)
          _nd('ND-NAM-${i.toString().padLeft(2, '0')}'),
        _nd('ND-NAM-11'),
        _nd(
          'ND-NAM-12',
          loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
          maMe: 'ND-NAM-11',
          maGoiY: 'GY-01',
        ),
      ];
      // Đạt 7, hỏng: mẹ 11, gợi ý 12, thường 08/09/10.
      final hong = [tatCa[7], tatCa[8], tatCa[9], tatCa[10], tatCa[11]];
      final chon = ThuLaiChonLocLuanSau.chonDonVi(
        tatCa: tatCa,
        maDat: {for (var i = 1; i <= 7; i++) 'ND-NAM-0$i'},
        hong: hong,
        nguong: 8,
      );
      // Tối thiểu 08 + dự phòng 09, không đụng cặp mẹ+gợi ý.
      expect(chon.map((n) => n.ma), ['ND-NAM-08', 'ND-NAM-09']);
    });

    test('can ca me va goi y moi qua nguong thi chon ca hai', () {
      final tatCa = [
        for (var i = 1; i <= 11; i++)
          _nd('ND-NAM-${i.toString().padLeft(2, '0')}'),
        _nd(
          'ND-NAM-12',
          loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
          maMe: 'ND-NAM-11',
          maGoiY: 'GY-01',
        ),
      ];
      final chon = ThuLaiChonLocLuanSau.chonDonVi(
        tatCa: tatCa,
        maDat: {for (var i = 1; i <= 6; i++) 'ND-NAM-0$i'},
        hong: [tatCa[10], tatCa[11]],
        nguong: 8,
      );
      expect(chon.map((n) => n.ma), ['ND-NAM-11', 'ND-NAM-12']);
    });

    test('thang gan nguong nhat truoc', () {
      final danY = _danY();
      // T06 đạt 1 (cần 1+1), T09 đạt 0 (cần 2+1): T06 trước.
      final chon = ThuLaiChonLocLuanSau.chonThang(
        thang: danY.thangNoiBat,
        maDat: {'ND-T06-01'},
        hong: [
          ...danY.thangNoiBat['T06']!.sublist(1),
          ...danY.thangNoiBat['T09']!,
        ],
      );
      expect(chon.keys.toList(), ['T06', 'T09']);
      expect(chon['T06']!.map((n) => n.ma), ['ND-T06-02', 'ND-T06-03']);
      expect(chon['T09']!.length, 3);
    });
  });

  group('MT09 F so attempt va cong gui', () {
    test('400 duong lui thanh cong: so cong ca hai attempt', () async {
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          if (lan == 1) {
            // Attempt 400 tham số không usage, rồi đường lui
            // thành công có usage (mô phỏng AiService).
            yc.tranRequest.tieuThu();
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 1,
                httpStatus: 400,
                tuChoiTruocSinh: true,
              ),
            );
            yc.tranRequest.tieuThu();
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 2,
                httpStatus: 200,
                tuChoiTruocSinh: false,
                tokenVao: 3000,
                tokenRa: 1500,
              ),
            );
            return PhanHoiAiLuanSau(
              _jsonDat(yc.messages),
              tokenVao: 3000,
              tokenRa: 1500,
            );
          }
          yc.tranRequest.tieuThu();
          yc.onAttempt?.call(
            const AiAttemptUsage(
              thuTu: 1,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: 2500,
              tokenRa: 1200,
            ),
          );
          return PhanHoiAiLuanSau(
            _jsonDat(yc.messages),
            tokenVao: 2500,
            tokenRa: 1200,
          );
        },
        guard: null,
      );
      final kq = await svc.chay(_danY());
      expect(kq!.soAttempt, 3);
      expect(kq.attempts.first.httpStatus, 400);
      // Attempt 400: 100% ước tính vào, 0 ra.
      expect(kq.attempts.first.tokenRaSo, 0);
      expect(kq.attempts.first.tokenVaoSo, kq.attempts.first.uocTinhVao);
      expect(kq.soTokenRa, 2700);
      expect(kq.tokenVaoThat, 5500);
      expect(kq.lop2.length, 12);
    });

    test('429 roi 5xx roi thanh cong: so cong moi attempt', () async {
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          if (lan == 1) {
            yc.tranRequest.tieuThu();
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 1,
                httpStatus: 429,
                tuChoiTruocSinh: true,
              ),
            );
            yc.tranRequest.tieuThu();
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 2,
                httpStatus: 503,
                tuChoiTruocSinh: false,
              ),
            );
            throw const AiException('API loi');
          }
          yc.tranRequest.tieuThu();
          yc.onAttempt?.call(
            const AiAttemptUsage(
              thuTu: 1,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: 2000,
              tokenRa: 1000,
            ),
          );
          return PhanHoiAiLuanSau(_jsonDat(yc.messages));
        },
      );
      final kq = await svc.chay(_danY());
      expect(kq!.soAttempt, 3);
      // 429: ước tính vào + 0 ra; 503 không usage: ước tính
      // vào + trần cấp ra.
      expect(kq.attempts[0].tokenRaSo, 0);
      expect(kq.attempts[1].tokenRaSo, kq.attempts[1].tranRaCap);
      expect(kq.lop2, isEmpty);
      expect(kq.thangNoiBat, isNotEmpty);
      expect(kq.lyDo, contains('lop2-loi-goi-ai'));
    });

    test('timeout khong usage: 100% uoc tinh + tran cap', () async {
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          yc.tranRequest.tieuThu();
          if (lan == 1) {
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 1,
                httpStatus: null,
                tuChoiTruocSinh: false,
                timeout: true,
              ),
            );
            throw const AiException('timeout');
          }
          yc.onAttempt?.call(
            const AiAttemptUsage(
              thuTu: 1,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: 2000,
              tokenRa: 1000,
            ),
          );
          return PhanHoiAiLuanSau(_jsonDat(yc.messages));
        },
      );
      final kq = await svc.chay(_danY());
      expect(kq!.attempts.first.httpStatus, isNull);
      expect(kq.attempts.first.tokenVaoSo, kq.attempts.first.uocTinhVao);
      expect(kq.attempts.first.tokenRaSo, 2400);
    });

    test('usage am coi nhu khong bao: so khong bi keo xuong (N4)', () async {
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          yc.tranRequest.tieuThu();
          if (lan == 1) {
            // Attempt báo usage âm cả hai chiều (provider lỗi/
            // độc hại): sổ phải tính ước tính + trần cấp.
            yc.onAttempt?.call(
              const AiAttemptUsage(
                thuTu: 1,
                httpStatus: 200,
                tuChoiTruocSinh: false,
                tokenVao: -99999,
                tokenRa: -99999,
              ),
            );
            return PhanHoiAiLuanSau(
              _jsonDat(yc.messages),
              tokenVao: -99999,
              tokenRa: -99999,
            );
          }
          // Đường không báo attempt, usage phản hồi âm một
          // chiều: chiều âm tính trần cấp, chiều dương giữ thật.
          return PhanHoiAiLuanSau(
            _jsonDat(yc.messages),
            tokenVao: 2000,
            tokenRa: -5,
          );
        },
      );
      final kq = await svc.chay(_danY());
      expect(kq!.attempts, hasLength(2));
      expect(kq.attempts.first.tokenVaoBao, isNull);
      expect(kq.attempts.first.tokenRaBao, isNull);
      expect(kq.attempts.first.tokenVaoSo, kq.attempts.first.uocTinhVao);
      expect(kq.attempts.first.tokenRaSo, kq.attempts.first.tranRaCap);
      expect(kq.attempts[1].tokenVaoBao, 2000);
      expect(kq.attempts[1].tokenRaBao, isNull);
      expect(kq.attempts[1].tokenRaSo, kq.attempts[1].tranRaCap);
      expect(kq.soTokenVao, greaterThan(0));
      expect(kq.soTokenRa, greaterThan(0));
      expect(kq.tokenVaoThat, 2000);
      expect(kq.tokenRaThat, isNull);
      expect(kq.lop2.length, 12);
    });

    test('cong quyet theo so: usage that cao chan thu lai', () async {
      // Lớp 2 đạt 7, usage thật chính 6.800 vào: sổ + ước thử
      // lại + dự trữ tháng chính/thử lại vượt 10.000 nên thử
      // lại bị chặn, tháng vẫn chạy.
      final cacPayload = <List<String>>[];
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          yc.tranRequest.tieuThu();
          cacPayload.add(_maPayload(yc.messages));
          final vao = lan == 1 ? 6800 : 2000;
          yc.onAttempt?.call(
            AiAttemptUsage(
              thuTu: 1,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: vao,
              tokenRa: 1000,
            ),
          );
          return PhanHoiAiLuanSau(
            _jsonDat(
              yc.messages,
              hongMa: lan == 1
                  ? {
                      'ND-NAM-08',
                      'ND-NAM-09',
                      'ND-NAM-10',
                      'ND-NAM-11',
                      'ND-NAM-12',
                    }
                  : const {},
            ),
            tokenVao: vao,
            tokenRa: 1000,
          );
        },
      );
      final kq = await svc.chay(_danY());
      // Không payload thử lại lớp 2 (payload 2 là tháng chính).
      expect(cacPayload.length, 2);
      expect(cacPayload[1].first, startsWith('ND-T'));
      expect(kq!.lyDo, contains('lop2-thu-lai-chan-token'));
      expect(kq.lop2, isEmpty); // 7 < 8 rơi offline lớp 2
      expect(kq.thangNoiBat, isNotEmpty);
    });

    test('thu lai chon loc chay khi so vua, dat qua nguong', () async {
      final cacPayload = <List<String>>[];
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yc) async {
          lan++;
          yc.tranRequest.tieuThu();
          cacPayload.add(_maPayload(yc.messages));
          yc.onAttempt?.call(
            const AiAttemptUsage(
              thuTu: 1,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: 3000,
              tokenRa: 1500,
            ),
          );
          return PhanHoiAiLuanSau(
            _jsonDat(
              yc.messages,
              hongMa: lan == 1
                  ? {
                      'ND-NAM-08',
                      'ND-NAM-09',
                      'ND-NAM-10',
                      'ND-NAM-11',
                      'ND-NAM-12',
                    }
                  : const {},
            ),
            tokenVao: 3000,
            tokenRa: 1500,
          );
        },
      );
      final kq = await svc.chay(_danY());
      expect(cacPayload[1], ['ND-NAM-08', 'ND-NAM-09']);
      expect(kq!.lop2.length, 9);
      expect(kq.soAttempt, 3);
    });
  });

  group('MT09 G nhat ky chung', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    AiChanDoanBanGhi mt03(DateTime t, String ma) => AiChanDoanBanGhi(
      thoiDiem: t,
      maChanDoan: ma,
      httpStatus: 500,
      finishReason: 'stop',
      coRefusal: false,
      kieuContent: 'rong',
      doDaiContent: 0,
      tokenVao: 10,
      tokenRa: 5,
      tenModel: 'model-x',
      loaiEndpoint: 'tuy-chinh',
      bamHost: 'abcd1234',
      soRequest: 1,
    );

    test('ban ghi luan sau allowlist dong, khong truong la', () {
      // Schema đóng khung khóa mục 6 (thay soDat/soHong cũ).
      final b = AiChanDoanBanGhi.luanSau(
        thoiDiem: DateTime(2026, 12, 16, 9),
        maChanDoan: 'dat-mot-phan-kiem-ma',
        doanAiLop2: 9,
        doanAiThang: 8,
        tongSlotLop2: 11,
        tongSlotThang: 12,
        soRequest: 3,
        tokenVao: 7000,
        tokenRa: 3000,
      );
      final json = b.toJson();
      expect(json.keys.toSet(), {
        'thoiDiem',
        'maChanDoan',
        'doanAiLop2',
        'doanAiThang',
        'tongSlotLop2',
        'tongSlotThang',
        'soRequest',
        'tokenVao',
        'tokenRa',
      });
      expect(json.containsKey('tenModel'), isFalse);
      expect(json.containsKey('finishReason'), isFalse);
      // Mã ngoài enum đóng bị chặn ngay ở factory.
      expect(
        () => AiChanDoanBanGhi.luanSau(
          thoiDiem: DateTime(2026),
          maChanDoan: 'ND-NAM-01-loi-tho',
          doanAiLop2: 0,
          doanAiThang: 0,
          tongSlotLop2: 11,
          tongSlotThang: 12,
          soRequest: 0,
        ),
        throwsArgumentError,
      );
    });

    test('log MT03 cu khong vo, phan vung giu 5 MT03, xoa ca hai', () async {
      final now = DateTime(2026, 12, 16, 10);
      for (var i = 0; i < 8; i++) {
        await AiChanDoanLog.ghi(mt03(now, 'MT03-$i'), bayGio: () => now);
      }
      for (var i = 0; i < 18; i++) {
        await AiChanDoanLog.ghi(
          AiChanDoanBanGhi.luanSau(
            thoiDiem: now,
            maChanDoan: 'dat-du',
            doanAiLop2: 11,
            doanAiThang: 12,
            tongSlotLop2: 11,
            tongSlotThang: 12,
            soRequest: 2,
          ),
          bayGio: () => now,
        );
      }
      final ds = await AiChanDoanLog.docTatCa(bayGio: () => now);
      expect(ds.length, 20);
      expect(ds.where((b) => !b.laLuanSau).length, 5);
      expect(ds.where((b) => b.laLuanSau).length, 15);
      // MT03 giữ là 5 bản mới nhất.
      expect(ds.where((b) => !b.laLuanSau).map((b) => b.maChanDoan).toSet(), {
        'MT03-3',
        'MT03-4',
        'MT03-5',
        'MT03-6',
        'MT03-7',
      });
      await AiChanDoanLog.xoaToanBo();
      expect(await AiChanDoanLog.docTatCa(bayGio: () => now), isEmpty);
    });
  });

  group('MT09 G thong bao tap dong', () {
    String? cau({
      int x = 0,
      int y = 12,
      int a = 0,
      int b = 4,
      int hien = 0,
      int tong = 16,
      String? lyDo,
      bool daHuy = false,
      bool danYHong = false,
      bool luotTruoc = false,
    }) => ThongBaoLuanSau.cau(
      x: x,
      y: y,
      a: a,
      b: b,
      mucThangHien: hien,
      mucThangTong: tong,
      lyDo: lyDo,
      daHuy: daHuy,
      danYHong: danYHong,
      luotTruocDangKetThuc: luotTruoc,
    );

    test('dat toan bo khong thong bao; mot phan so dang hien', () {
      expect(cau(x: 12, a: 4, hien: 16), isNull);
      expect(
        cau(x: 9, a: 3, hien: 11, lyDo: 'lop2-con-nhan-dinh-hong'),
        'Một phần AI chưa đạt kiểm mã căn cứ (lớp luận năm đang '
        'hiện 9/12 nhận định AI, tháng nổi bật giữ được phần AI '
        '3/4 tháng), phần chưa đạt đang hiện bản offline; phần '
        'còn lại là bản AI diễn đạt (bản thử nghiệm). Thử lại '
        'tính phí theo nhà cung cấp của bạn.',
      );
      // a = b mà mục tháng thiếu: kèm số mục tháng đang hiện.
      expect(
        cau(x: 12, a: 4, hien: 14, lyDo: 'thangNoiBat-con-nhan-dinh-hong'),
        contains('mục tháng AI đang hiện 14/16 mục'),
      );
    });

    test('dan y 10 nhan dinh 3 thang, lop roi thang giu', () {
      final c = cau(
        x: 0,
        y: 10,
        a: 3,
        b: 3,
        hien: 9,
        tong: 9,
        lyDo: 'lop2-thieu-toi-thieu',
      );
      expect(c, contains('đang hiện 0/10 nhận định AI'));
      expect(c, contains('giữ được phần AI 3/3 tháng'));
      expect(c, isNot(contains('toàn bài')));
    });

    test('lop giu thang loi, thang giu lop loi, chan tran con phan giu', () {
      expect(
        cau(x: 10, a: 0, lyDo: 'thangNoiBat-loi-goi-ai'),
        contains('nhà cung cấp lỗi'),
      );
      expect(
        cau(x: 0, a: 2, hien: 6, lyDo: 'lop2-loi-goi-ai'),
        contains('nhà cung cấp lỗi'),
      );
      expect(
        cau(x: 9, a: 4, hien: 16, lyDo: 'lop2-thu-lai-chan-token'),
        contains('vượt giới hạn token'),
      );
    });

    test('roi toan bai theo nguyen nhan, huy, dan y hong, luot truoc', () {
      expect(
        cau(lyDo: 'lop2-con-nhan-dinh-hong'),
        startsWith('AI không trả được bài đạt kiểm mã căn cứ'),
      );
      expect(
        cau(lyDo: 'usage-that-vuot-tran'),
        startsWith('Lượt AI vượt giới hạn token đã công bố'),
      );
      expect(
        cau(lyDo: 'lop2-loi-goi-ai'),
        startsWith('Nhà cung cấp AI không trả được bài'),
      );
      expect(cau(daHuy: true), startsWith('Đã hủy lượt AI'));
      expect(cau(danYHong: true), startsWith('Dàn ý luận sâu chưa đạt'));
      expect(cau(luotTruoc: true), startsWith('Lượt AI trước đang kết thúc'));
    });

    test('ma chan doan map uu tien token provider kiem huy', () {
      String ma({
        int x = 0,
        int a = 0,
        String? lyDo,
        List<String> loi = const [],
        bool daHuy = false,
      }) => ThongBaoLuanSau.maChanDoan(
        x: x,
        y: 12,
        a: a,
        b: 4,
        mucThangHien: a * 4,
        mucThangTong: 16,
        lyDo: lyDo,
        loiValidator: loi,
        daHuy: daHuy,
      );
      expect(ma(x: 12, a: 4), 'dat');
      expect(ma(x: 9, lyDo: 'lop2-thu-lai-chan-token'), 'dat-mot-phan-token');
      expect(ma(lyDo: 'usage-that-vuot-tran', daHuy: true), 'token');
      expect(ma(lyDo: 'lop2-loi-goi-ai'), 'provider');
      expect(ma(loi: ['quan-he-cau-van-sai']), 'quan-he');
      expect(ma(loi: ['json-hong']), 'json');
      expect(ma(loi: ['thieu-ma-bat-buoc']), 'ma');
      expect(ma(loi: ['qua-tran-chu']), 'tran');
      expect(ma(loi: ['phan-chac']), 'phan-chac');
      expect(ma(loi: ['goi-y-ngoai-danh-sach']), 'khuyen');
      expect(ma(daHuy: true), 'huy');
    });
  });

  group('MT09 N1 N2 N3 vong do moi', () {
    test('N1 cap ra thu lai 300/muc khong kep 900', () async {
      final capRa = <int>[];
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yeuCau) async {
          lan++;
          capRa.add(yeuCau.maxTokens);
          yeuCau.tranRequest.tieuThu();
          if (lan == 2) {
            // Tháng chính JSON hỏng toàn nhóm: chọn lọc
            // 3 mục/tháng x 2 tháng = 6 mục thử lại.
            return const PhanHoiAiLuanSau(
              'khong phai json',
              tokenVao: 3000,
              tokenRa: 500,
            );
          }
          return PhanHoiAiLuanSau(
            _jsonDat(yeuCau.messages),
            tokenVao: 3000,
            tokenRa: 500,
          );
        },
      );
      final kq = await svc.chay(_danY());
      expect(capRa, [2400, 2400, 1800]);
      expect(kq!.thangNoiBat.length, 2);
    });

    test('N1 duoi san 150/muc khong gui thu lai', () async {
      var lan = 0;
      final svc = TuViLuanSauAiService(
        chat: (yeuCau) async {
          lan++;
          yeuCau.tranRequest.tieuThu();
          // Sổ ra chạm 6.000 sau hai request chính; tháng
          // hỏng cần thử lại nhưng trần vừa sổ dưới sàn.
          return PhanHoiAiLuanSau(
            _jsonDat(
              yeuCau.messages,
              hongMa: const {
                'ND-T06-02',
                'ND-T06-03',
                'ND-T06-04',
                'ND-T09-02',
                'ND-T09-03',
                'ND-T09-04',
              },
            ),
            tokenVao: 3000,
            tokenRa: 3000,
          );
        },
      );
      final kq = await svc.chay(_danY());
      expect(lan, 2);
      expect(kq!.lyDo, contains('thu-lai-duoi-san-token-ra'));
    });

    test('N2 thang roi khuon duoc thu lai muc mo dau', () async {
      DanYLuanSau danY4() => DanYLuanSau(
        namXem: 2026,
        quyUocPhai: 'Lưu nguyệt: Tân Biên cách 1',
        lop2: _danY().lop2,
        thangNoiBat: {
          for (final t in ['T01', 'T02', 'T03', 'T04'])
            t: [for (var i = 1; i <= 4; i++) _nd('ND-$t-0$i')],
        },
      );
      var lan = 0;
      final payloadThuLai = <List<String>>[];
      final svc = TuViLuanSauAiService(
        chat: (yeuCau) async {
          lan++;
          yeuCau.tranRequest.tieuThu();
          if (lan == 3) {
            payloadThuLai.add(_maPayload(yeuCau.messages));
            final user = yeuCau.messages.last['content']!;
            final payload = jsonDecode(
              user.substring(user.indexOf('{'), user.lastIndexOf('}') + 1),
            ) as Map<String, dynamic>;
            return PhanHoiAiLuanSau(
              jsonEncode({
                'nhanDinh': [
                  for (final e in payload['nhanDinh'] as List)
                    {
                      'ma': (e as Map)['ma'],
                      'maCanCu': e['maCanCu'],
                      'quanHeCauTruc': e['quanHeBatBuoc'],
                      'noiDung':
                          'Nhịp tháng chuyển khác, mạch việc có '
                          'xu hướng rõ hơn.',
                    },
                ],
              }),
              tokenVao: 800,
              tokenRa: 200,
            );
          }
          return PhanHoiAiLuanSau(
            _jsonDat(yeuCau.messages),
            tokenVao: 3000,
            tokenRa: 500,
          );
        },
      );
      final kq = await svc.chay(danY4());
      // 4 tháng cùng mẫu mở: rơi 2 tháng cuối, thử lại đúng
      // mục mở đầu của hai tháng đó trong trần 4 request.
      expect(payloadThuLai, [
        ['ND-T03-01', 'ND-T04-01'],
      ]);
      expect(kq!.thangRoiKhuonTruocThuLai, 2);
      expect(kq.thangRoiKhuonSauThuLai, 0);
      expect(kq.thangNoiBat.length, 4);
      expect(kq.soRequestDaGui, 3);
    });

    test('N3 thong bao va ma rieng roi khuon thuan', () {
      final c = ThongBaoLuanSau.cau(
        x: 12,
        y: 12,
        a: 3,
        b: 4,
        mucThangHien: 12,
        mucThangTong: 16,
        lyDo: 'thang-roi-khuon',
        soThangRoiKhuon: 1,
      );
      expect(c, contains('bị ẩn vì trùng mẫu mở đầu'));
      expect(c, isNot(contains('chưa đạt kiểm mã')));
      expect(
        ThongBaoLuanSau.maChanDoan(
          x: 12,
          y: 12,
          a: 3,
          b: 4,
          mucThangHien: 12,
          mucThangTong: 16,
          lyDo: 'thang-roi-khuon',
          loiValidator: const ['khuon-mo-thang-qua-2'],
          soThangRoiKhuon: 1,
        ),
        'dat-mot-phan-khuon',
      );
      // Một phần do chặn trần/provider mang mã nguyên nhân.
      expect(
        ThongBaoLuanSau.maChanDoan(
          x: 9,
          y: 12,
          a: 4,
          b: 4,
          mucThangHien: 16,
          mucThangTong: 16,
          lyDo: 'lop2-loi-goi-ai',
        ),
        'dat-mot-phan-provider',
      );
      expect(
        ThongBaoLuanSau.maChanDoan(
          x: 9,
          y: 12,
          a: 4,
          b: 4,
          mucThangHien: 16,
          mucThangTong: 16,
          lyDo: 'lop2-con-nhan-dinh-hong',
          loiValidator: const ['goi-y-ngoai-danh-sach'],
        ),
        'dat-mot-phan-kiem-ma',
      );
      // Mã mới nằm trong tập đóng nhật ký.
      for (final ma in [
        'dat-mot-phan-token',
        'dat-mot-phan-provider',
        'dat-mot-phan-khuon',
        'dat-mot-phan-kiem-ma',
      ]) {
        expect(maChanDoanLuanSauDong, contains(ma));
      }
    });
  });
}
