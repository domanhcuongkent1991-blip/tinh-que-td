// SCRIPT TẠM — Task 5 Step 2: in dự đoán của TuViEngine.lap cho 3 lá TRƯỚC
// khi mở trang tuvivietnam.vn (phương pháp "dự đoán trước, quan sát sau" —
// nếu mở trang trước rồi "sửa cho khớp" thì mất ý nghĩa kiểm chứng).
//
// Chạy: flutter test tools/dev/tuvi_du_doan_3la.dart
// Ghi ra: C:\tmp\ZCodeScratch\tinhque-tuvi-2026-12-06\du-doan-3la.txt
//
// KHÔNG commit file này.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

const tenDoSongTiengViet = {
  'mieu': 'Miếu',
  'vuong': 'Vượng',
  'dac': 'Đắc',
  'binh': 'Bình',
  'ham': 'Hãm',
};

void main() {
  test('in du doan 3 la (Task 5)', () {
    final cases = <(String, int, int, int, int, int, GioiTinh)>[
      // (nhan, ngay, thang, nam, gio, phut, gioiTinh)
      ('LA-NU-2008-08-08-1030', 8, 8, 2008, 10, 30, GioiTinh.nu),
      ('LA-TY-MUON-2026-12-05-2330', 5, 12, 2026, 23, 30, GioiTinh.nam),
      ('LA-KANH-1990-08-15-1030', 15, 8, 1990, 10, 30, GioiTinh.nam),
    ];

    final sb = StringBuffer();
    sb.writeln('=== DU DOAN TASK 5 — 3 LA (in TRUOC khi mo trang) ===');
    sb.writeln('Nguon: TuViEngine.lap (ziwei_core + quy tac Viet)');
    sb.writeln('');

    for (final (nhan, ngay, thang, nam, gio, phut, gt) in cases) {
      final chart = TuViEngine.lap(TuViInput(
        ngay: ngay,
        thang: thang,
        nam: nam,
        gio: gio,
        phut: phut,
        gioiTinh: gt,
        namXem: 2026,
      ));

      sb.writeln('------------------------------------------------------------');
      sb.writeln('LA: $nhan');
      sb.writeln('  Dương lịch: $ngay/$thang/$nam $gio:$phut — '
          '${gt == GioiTinh.nam ? "NAM" : "NỮ"}');
      sb.writeln('  Âm lịch: ${chart.ngayAm}/${chart.thangAm}/${chart.namAm}'
          '${chart.thangNhuanAm ? " (NHUẬN)" : ""}');
      sb.writeln('  Dương Nam: ${chart.duongNam}');
      sb.writeln('  Cục: ${chart.cuc} (${chart.tenCuc})');
      sb.writeln('  Nạp âm bản Mệnh: ${chart.napAmBanMenh}');
      sb.writeln('  Cung Mệnh: ${tenChi[chart.cungMenh]} — Chủ Mệnh: ${chart.chuMenh}');
      sb.writeln('  Cung Thân: ${tenChi[chart.cungThan]} — Chủ Thân: ${chart.chuThan}');
      sb.writeln('  4 trụ: năm ${_cc(chart.truNam)} | tháng ${_cc(chart.truThang)}'
          ' | ngày ${_cc(chart.truNgay)} | giờ ${_cc(chart.truGio)}');
      sb.writeln('  Tứ hóa lưu năm 2026 (can Bính):');
      chart.tuHoaLuu.forEach((sao, h) => sb.writeln('     $sao → $h'));
      sb.writeln('  Đại vận (12 chặng):');
      for (final d in chart.daiVan) {
        sb.writeln('     ${tenChi[d.chi]}  ${d.tuoiBatDau}–${d.tuoiKetThuc}');
      }
      sb.writeln('  Hiện tại (tuổi ${chart.tuoi}): '
          '${chart.daiVanHienTai == null ? "—" : "${tenChi[chart.daiVanHienTai!.chi]} ${chart.daiVanHienTai!.tuoiBatDau}–${chart.daiVanHienTai!.tuoiKetThuc}"}');
      sb.writeln('  12 cung:');
      for (final c in chart.cung) {
        final tenCungFunc = tenCung[(chart.cungMenh - c.chi) % 12];
        final than = c.laThan ? ' [THÂN]' : '';
        final tuan = c.tuanTrung ? ' [TUẦN]' : '';
        final triet = c.trietLo ? ' [TRIỆT]' : '';
        sb.writeln('  --- cung ${tenChi[c.chi]} (${c.can} $tenCungFunc)'
            '$than$tuan$triet'
            '${c.tuoiBatDauDaiVan != null ? " — ĐV từ ${c.tuoiBatDauDaiVan}" : ""}');
        for (final s in c.sao) {
          final ds = s.doSong == null ? '' : '(${tenDoSongTiengViet[s.doSong!.name]})';
          final th = s.tuHoa.isEmpty
              ? ''
              : ' ' + s.tuHoa.map((h) => h.name).join(',');
          sb.writeln('        ${s.ten}$ds$th');
        }
      }
      sb.writeln('');
    }

    final out = File(
        r'C:\tmp\ZCodeScratch\tinhque-tuvi-2026-12-06\du-doan-3la.txt');
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(sb.toString());
    // ignore: avoid_print
    print('DA GHI ${out.path}');
  });
}

String _cc(CanChi cc) => '${tenCan[cc.can]} ${tenChi[cc.chi]}';
