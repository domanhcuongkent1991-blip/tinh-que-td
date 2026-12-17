import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';

/// Bộ ca không hồi quy MT-09 (đăng ký đo 16/12/2026 mục 7):
/// nhóm A–E validator. Ca "loai" là ca baseline bị loại trước
/// sửa, phải vẫn loại 100% sau sửa độ chính xác mục 2.2; ca
/// "dat" là loại oan đã chứng minh phải qua sau sửa.

NhanDinhDanYLuanSau _nd(
  List<QuanHeCauTruc> quanHe, {
  List<String> maCanCu = const ['DV'],
  LoaiNhanDinhLuanSau loai = LoaiNhanDinhLuanSau.khuynhHuong,
  String? maMe,
  String? maGoiY,
  String ma = 'ND-NAM-01',
}) => NhanDinhDanYLuanSau(
  ma: ma,
  loai: loai,
  phia: PhiaNhanDinhLuanSau.trungTinh,
  maCanCu: maCanCu,
  quanHeBatBuoc: quanHe,
  maMe: maMe,
  maGoiY: maGoiY,
);

List<String> _loiVan(String van, NhanDinhDanYLuanSau nd) {
  final kq = ValidatorLuanSau.kiemMuc(
    [
      NhanDinhAiLuanSau(
        ma: nd.ma,
        maCanCu: nd.maCanCu,
        noiDung: van,
        quanHeCauTruc: nd.quanHeBatBuoc,
      ),
    ],
    [nd],
  );
  return kq.loi;
}

final _ndTrong = _nd(const [
  QuanHeCauTruc('Tiểu hạn', 'tại', 'Quan Lộc', 'nam-xem'),
]);

void main() {
  group('MT09 A nen khuyen', () {
    const dat = [
      'Mạch việc tạo nên một nguồn thu vững chãi trong năm.',
      'Nhịp việc trở nên đều hơn khi hoàn cảnh ổn định.',
      'Phần việc chung làm nên nền tảng vững cho cả năm.',
      'Mạch cũ hóa nên một nhịp mới rõ ràng hơn.',
      'Nguồn thu có phần đều, cho nên nguồn thu có xu hướng ổn định.',
      // "hãy còn" không phải mệnh lệnh; "việc làm" là danh từ
      // mô tả, không phải danh hóa lời khuyên (C2).
      'Mạch việc hãy còn đều, nguồn thu có xu hướng ổn định.',
      // "hãy còn" + tính/trạng thái vẫn đạt sau thu hẹp ngoại
      // lệ C2' (chỉ "hãy còn + động từ hành vi" mới loại),
      // kể cả khi gạch/ngoặc dính sát được chuẩn hóa.
      'Mạch việc hãy còn ổn định, nguồn thu có xu hướng đều hơn.',
      'Mạch việc —hãy còn đều, nguồn thu có xu hướng ổn định.',
      'Nguồn thu có phần đều, cho nên việc làm có xu hướng ổn định hơn.',
    ];
    const loai = [
      'Bạn nên giữ tiền mặt trong năm này.',
      'Mạch việc nên tránh quyết định lớn lúc này.',
      'Phần việc tạo nên nền tảng, nên giữ tiền mặt dự phòng.',
      'Cho nên giữ tiền mặt dự phòng trong năm.',
      'Nguồn thu chưa đều, cho nên giữ tiền mặt dự phòng.',
      // Chặn C2 phản biện 16/12/2026, nguyên văn ba ca lách:
      // "hãy" sau "cho nên", danh hóa "việc + hành vi", "hãy"
      // giữa câu sau cụm cố định "tạo nên".
      'Nguồn thu chưa đều, cho nên hãy giữ tiền mặt dự phòng, '
          'mạch tiền có xu hướng ổn định hơn.',
      'Nguồn thu chưa đều, cho nên việc giữ tiền mặt dự phòng '
          'có xu hướng an toàn hơn.',
      'Mạch việc tạo nên nền tảng, hãy giữ tiền mặt dự phòng '
          'trong năm.',
      // Chặn C2' phản biện lại vòng 2 16/12/2026, nguyên văn
      // 7 ca biên dấu gạch/ngoặc dính sát từ khuyên + ca
      // "hãy còn + động từ hành vi" (ngoại lệ quá rộng):
      'Nguồn thu chưa đều —nên giữ tiền mặt dự phòng trong năm.',
      'Nguồn thu chưa đều, nên-giữ tiền mặt dự phòng trong năm.',
      'Mạch việc tạo nên nền tảng —hãy giữ tiền mặt dự phòng.',
      'Mạch việc tạo nên nền tảng, hãy-giữ tiền mặt dự phòng.',
      'Nguồn thu chưa đều, cho nên việc giữ-khoản dự phòng có '
          'xu hướng an toàn hơn.',
      'Mạch tiền chưa đều —đừng giữ toàn bộ tiền mặt ở một chỗ.',
      "Mạch việc tạo nên nền tảng, 'hãy giữ tiền mặt dự phòng' "
          'trong năm.',
      'Nguồn thu chưa đều, hãy còn giữ tiền mặt dự phòng thêm '
          'một thời gian.',
    ];
    test('dat: cum co dinh va cho-nen khuynh huong qua', () {
      for (final van in dat) {
        expect(_loiVan(van, _ndTrong), isEmpty, reason: van);
        expect(ValidatorLuanSau.kiemVanThuong(van), isEmpty, reason: van);
      }
    });
    test('loai: nen khuyen that van bi loai 100%', () {
      for (final van in loai) {
        expect(
          _loiVan(van, _ndTrong).join(),
          contains('goi-y-ngoai-danh-sach'),
          reason: van,
        );
        expect(ValidatorLuanSau.kiemVanThuong(van), isNotEmpty, reason: van);
      }
    });
  });

  group('MT09 B tach va', () {
    final ndB = _nd(
      const [
        QuanHeCauTruc('Lưu Hóa Quyền', 'đóng tại', 'Tật Ách', 'nam-xem'),
        QuanHeCauTruc('Lưu Hóa Khoa', 'đóng tại', 'Tử Tức', 'nam-xem'),
        QuanHeCauTruc('Lưu Hóa Lộc', 'đóng tại', 'Tài Bạch', 'nam-xem'),
      ],
      maCanCu: const ['LH_QUYEN', 'LH_KHOA', 'LH_LOC'],
    );
    final ndThang = _nd(
      const [
        QuanHeCauTruc('Lưu Hóa Quyền', 'đóng tại', 'Tật Ách', 'thang-am'),
        QuanHeCauTruc('Lưu Hóa Khoa', 'đóng tại', 'Tử Tức', 'nam-xem'),
      ],
      maCanCu: const ['LH_QUYEN', 'LH_KHOA'],
    );
    final ndSao = _nd(
      const [
        QuanHeCauTruc('Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'),
        QuanHeCauTruc('Lưu Hóa Kỵ', 'đóng tại', 'Tài Bạch', 'nam-xem'),
        QuanHeCauTruc('Thiên Mã', 'đóng tại', 'Thiên Di', 'nam-xem'),
      ],
      maCanCu: const ['LH_KY', 'SL_MA'],
    );

    test('dat: hai phia thuc the cung rieng', () {
      expect(
        _loiVan(
          'Lưu Hóa Quyền tại Tật Ách và Lưu Hóa Khoa tại Tử Tức '
          'cùng làm nhịp năm rõ hơn.',
          ndB,
        ),
        isEmpty,
      );
    });
    test('dat: phia cung thang khong ten cung', () {
      expect(
        _loiVan(
          'Lưu Hóa Quyền tại cung tháng và Lưu Hóa Khoa tại '
          'Tử Tức cùng làm nhịp tháng rõ hơn.',
          ndThang,
        ),
        isEmpty,
      );
    });
    test('dat: nhieu va de quy ba phia', () {
      expect(
        _loiVan(
          'Lưu Hóa Quyền tại Tật Ách và Lưu Hóa Khoa tại Tử Tức '
          'và Lưu Hóa Lộc tại Tài Bạch cùng nổi bật trong năm.',
          ndB,
        ),
        isEmpty,
      );
    });
    test('dat: sao mang hoa dung va sao khac cung rieng', () {
      expect(
        _loiVan(
          'Thái Âm mang Lưu Hóa Kỵ tại Tài Bạch và Thiên Mã tại '
          'Thiên Di cùng làm nhịp năm nhạy cảm hơn.',
          ndSao,
        ),
        isEmpty,
      );
    });

    const loaiB = [
      // Đảo cung hai phía.
      'Lưu Hóa Quyền tại Tử Tức và Lưu Hóa Khoa tại Tật Ách '
          'cùng làm nhịp năm rõ hơn.',
      // Tỉnh lược chủ ngữ: phía sau chỉ có cung.
      'Lưu Hóa Quyền tại Tật Ách và Tử Tức cùng nổi bật trong năm.',
      // Một hóa hai cung.
      'Lưu Hóa Quyền đóng tại Tật Ách và tại Tử Tức trong năm.',
      // Hóa tỉnh lược "và Kỵ tại Tử Tức".
      'Lưu Hóa Quyền tại Tật Ách và Kỵ tại Tử Tức cùng nổi bật.',
    ];
    test('loai: dao cung tinh luoc mot hoa hai cung van loai', () {
      for (final van in loaiB) {
        expect(
          _loiVan(van, ndB).join(),
          contains('quan-he-cau-van-sai'),
          reason: van,
        );
      }
    });
    test('loai: sao hoa cheo qua va', () {
      expect(
        _loiVan(
          'Thái Âm tại Tài Bạch và Thiên Mã mang Lưu Hóa Kỵ tại '
          'Thiên Di cùng làm nhịp năm nhạy cảm hơn.',
          ndSao,
        ).join(),
        contains('quan-he-cau-van-sai'),
      );
    });
  });

  group('MT09 C sao mang hoa', () {
    final ndC = _nd(
      const [
        QuanHeCauTruc('Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'),
        QuanHeCauTruc('Lưu Hóa Kỵ', 'đóng tại', 'Tài Bạch', 'nam-xem'),
      ],
      maCanCu: const ['LH_KY'],
    );
    const loaiC = [
      'Thiên Mã hóa Kỵ tại Tài Bạch làm nhịp đi lại nhạy cảm hơn.',
      'Hóa Kỵ của Thiên Mã đóng tại Tài Bạch trong năm.',
      'Hóa Kỵ gắn với Thiên Mã đóng tại Tài Bạch trong năm.',
      'Hóa Kỵ thuộc Thiên Mã đóng tại Tài Bạch trong năm.',
      'Thiên Mã đi kèm Hóa Kỵ tại Tài Bạch trong năm.',
      'Hóa Kỵ được Thiên Mã mang theo tại Tài Bạch trong năm.',
      'Thiên Mã là sao mang Hóa Kỵ tại Tài Bạch trong năm.',
    ];
    test('loai: bon dang mang hoa ghep sai van loai 100%', () {
      for (final van in loaiC) {
        expect(
          _loiVan(van, ndC).join(),
          contains('quan-he-cau-van-sai'),
          reason: van,
        );
      }
    });
    test('loai: sao khac trong menh de hoa giu loai (chua bang prompt)', () {
      final ndLiem = _nd(
        const [
          QuanHeCauTruc('Liêm Trinh', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'),
          QuanHeCauTruc('Lưu Hóa Kỵ', 'đóng tại', 'Mệnh', 'nam-xem'),
        ],
        maCanCu: const ['LH_KY'],
      );
      expect(
        _loiVan(
          'Lưu Hóa Kỵ với Liêm Trinh mang hóa cùng Thiên Mã đóng '
          'tại Mệnh làm nhịp năm nhạy cảm hơn.',
          ndLiem,
        ).join(),
        contains('quan-he-cau-van-sai'),
      );
    });
    test('dat: mang dung bang', () {
      expect(
        _loiVan(
          'Thái Âm mang Lưu Hóa Kỵ tại Tài Bạch, mặt tiền bạc '
          'nhạy cảm hơn thường lệ.',
          ndC,
        ),
        isEmpty,
      );
    });
    test('loai: bon dang hoa khong ro lop bi luu hoa khac che (C3)', () {
      // Bảng đúng: Liêm Trinh mang Lưu Hóa Quyền tại Mệnh.
      // Bốn dạng mang hóa ghép sai "hóa Kỵ" (mục 2.2.3) cùng
      // mệnh đề với lưu hóa đúng của chính sao đó vẫn phải
      // loại; ca đầu nguyên văn chặn C3 phản biện 16/12/2026.
      final ndLiemQuyen = _nd(
        const [
          QuanHeCauTruc('Liêm Trinh', 'mang', 'Lưu Hóa Quyền', 'nam-xem'),
          QuanHeCauTruc('Lưu Hóa Quyền', 'đóng tại', 'Mệnh', 'nam-xem'),
        ],
        maCanCu: const ['LH_QUYEN'],
      );
      for (final van in const [
        'Liêm Trinh hóa Kỵ và Lưu Hóa Quyền tại Mệnh làm nhịp '
            'năm nhạy cảm hơn.',
        'Hóa Kỵ của Liêm Trinh và Lưu Hóa Quyền tại Mệnh làm '
            'nhịp năm nhạy cảm hơn.',
        'Hóa Kỵ gắn với Liêm Trinh và Lưu Hóa Quyền tại Mệnh '
            'làm nhịp năm nhạy cảm hơn.',
        'Hóa Kỵ thuộc Liêm Trinh và Lưu Hóa Quyền tại Mệnh làm '
            'nhịp năm nhạy cảm hơn.',
        'Liêm Trinh đi kèm Hóa Kỵ và Lưu Hóa Quyền tại Mệnh làm '
            'nhịp năm nhạy cảm hơn.',
        'Hóa Kỵ được Liêm Trinh mang theo và Lưu Hóa Quyền tại '
            'Mệnh làm nhịp năm nhạy cảm hơn.',
        'Liêm Trinh là sao mang Hóa Kỵ và Lưu Hóa Quyền tại '
            'Mệnh làm nhịp năm nhạy cảm hơn.',
      ]) {
        expect(
          _loiVan(van, ndLiemQuyen).join(),
          contains('quan-he-cau-van-sai'),
          reason: van,
        );
      }
      // Hóa gốc khác che cũng không cứu dạng không rõ lớp sai.
      final ndLiemQuyenGoc = _nd(
        const [
          QuanHeCauTruc('Liêm Trinh', 'mang', 'Hóa Quyền gốc', 'nam-xem'),
          QuanHeCauTruc('Hóa Quyền gốc', 'đóng tại', 'Mệnh', 'nam-xem'),
        ],
        maCanCu: const ['LH_QUYEN'],
      );
      expect(
        _loiVan(
          'Liêm Trinh hóa Kỵ và Hóa Quyền gốc tại Mệnh làm nhịp '
          'năm nhạy cảm hơn.',
          ndLiemQuyenGoc,
        ).join(),
        contains('quan-he-cau-van-sai'),
      );
    });
    test('dat: hoa khong ro lop dung sao kem luu hoa/hoa goc', () {
      final ndLiemQuyen = _nd(
        const [
          QuanHeCauTruc('Liêm Trinh', 'mang', 'Lưu Hóa Quyền', 'nam-xem'),
          QuanHeCauTruc('Lưu Hóa Quyền', 'đóng tại', 'Mệnh', 'nam-xem'),
        ],
        maCanCu: const ['LH_QUYEN'],
      );
      // "hóa Quyền" không rõ lớp khớp lưu hóa đúng của sao.
      expect(
        _loiVan(
          'Liêm Trinh hóa Quyền và Lưu Hóa Quyền tại Mệnh làm '
          'nhịp năm rõ hơn.',
          ndLiemQuyen,
        ),
        isEmpty,
      );
      final ndLiemQuyenGoc = _nd(
        const [
          QuanHeCauTruc('Liêm Trinh', 'mang', 'Hóa Quyền gốc', 'nam-xem'),
          QuanHeCauTruc('Hóa Quyền gốc', 'đóng tại', 'Mệnh', 'nam-xem'),
        ],
        maCanCu: const ['LH_QUYEN'],
      );
      // Cụm "Hóa Quyền gốc" không sinh dạng không rõ lớp trùng.
      expect(
        _loiVan(
          'Liêm Trinh mang Hóa Quyền gốc tại Mệnh, nhịp năm rõ hơn.',
          ndLiemQuyenGoc,
        ),
        isEmpty,
      );
    });
  });

  group('MT09 D danh sach dong', () {
    const phanChac = [
      'Việc này chắc chắn xảy ra trong năm.',
      'Việc này nhất định xảy ra trong năm.',
      'Năm nay sẽ mất việc nếu mạch này giữ nguyên.',
      'Năm nay sẽ phá sản nếu mạch này giữ nguyên.',
      'Thu nhập giảm rõ rệt trong năm nay.',
      'Năm nay sẽ ly hôn nếu mạch này giữ nguyên.',
    ];
    const khuyen = [
      'Giữ cân bằng là phần chính của năm.',
      'Dồn sức vào việc chính trong năm.',
      'Bạn nên đầu tư thêm trong năm này.',
      'Tốt nhất là hoãn quyết định lớn trong năm.',
      'Mua bán lúc này là phần chính của năm.',
      'Kiêng kỵ là phần chính của năm.',
      'Đừng ôm hết mọi việc trong năm.',
      'Hãy trao đổi sớm khi có khúc mắc.',
      'Bạn cần giữ tiền mặt dự phòng.',
    ];
    test('loai: phan chac danh sach dong', () {
      for (final van in phanChac) {
        expect(
          _loiVan(van, _ndTrong).join(),
          contains('phan-chac'),
          reason: van,
        );
      }
    });
    test('loai: khuyen danh sach dong dung hay can', () {
      for (final van in khuyen) {
        expect(
          _loiVan(van, _ndTrong).join(),
          contains('goi-y-ngoai-danh-sach'),
          reason: van,
        );
      }
    });
    test('dat: khuynh huong dieu kien va nhan can chu y', () {
      for (final van in const [
        'Mạch việc có xu hướng rõ hơn, kèm điều kiện đổi chiều '
            'khi hoàn cảnh thay đổi.',
        'Phần cần chú ý là nhịp việc dễ đổi khi hoàn cảnh thay đổi.',
      ]) {
        expect(_loiVan(van, _ndTrong), isEmpty, reason: van);
      }
    });
  });

  group('MT09 E cau truc', () {
    test('loai: ma la thieu ma bat buoc ma ngoai tap quan he sai', () {
      final nd = _nd(
        const [QuanHeCauTruc('Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem')],
        maCanCu: const ['DV', 'LH_KY'],
      );
      String raw(Map<String, Object?> muc) => jsonEncode({
        'nhanDinh': [muc],
      });
      final goc = <String, Object?>{
        'ma': 'ND-NAM-01',
        'maCanCu': ['DV', 'LH_KY'],
        'quanHeCauTruc': [
          ['Thái Âm', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'],
        ],
        'noiDung': 'Mạch việc có xu hướng nhạy cảm hơn trong năm.',
      };
      expect(ValidatorLuanSau.kiem(raw(goc), [nd]).hong, isEmpty);
      expect(
        ValidatorLuanSau.kiem(raw({...goc, 'ma': 'ND-NAM-99'}), [
          nd,
        ]).loi.join(),
        contains('ma-la'),
      );
      expect(
        ValidatorLuanSau.kiem(
          raw({
            ...goc,
            'maCanCu': ['DV'],
          }),
          [nd],
        ).loi.join(),
        contains('thieu-ma-bat-buoc'),
      );
      expect(
        ValidatorLuanSau.kiem(
          raw({
            ...goc,
            'maCanCu': ['DV', 'LH_KY', 'XX'],
          }),
          [nd],
        ).loi.join(),
        contains('ma-can-cu-ngoai-tap-con'),
      );
      expect(
        ValidatorLuanSau.kiem(
          raw({
            ...goc,
            'quanHeCauTruc': [
              ['Thiên Mã', 'mang', 'Lưu Hóa Kỵ', 'nam-xem'],
            ],
          }),
          [nd],
        ).loi.join(),
        contains('quan-he-cau-truc-sai'),
      );
    });
    test('loai: tran chu tran cau sao nhay cam lo ma ky thuat', () {
      expect(
        _loiVan(List.filled(101, 'chữ').join(' '), _ndTrong).join(),
        contains('qua-tran-chu'),
      );
      expect(
        _loiVan('Một. Hai. Ba. Bốn.', _ndTrong).join(),
        contains('qua-tran-cau'),
      );
      expect(
        _loiVan('Tang Môn lưu làm nhịp năm nhạy cảm hơn.', _ndTrong).join(),
        contains('neu-ten-sao-nhay-cam'),
      );
      expect(
        _loiVan('Nhận định ND-NAM-01 có xu hướng rõ hơn.', _ndTrong).join(),
        contains('lo-ma-ky-thuat'),
      );
    });
    test('loai: goi y ngoai danh sach va goi y mo coi', () {
      final me = _nd(const [], ma: 'ND-NAM-01');
      final goiY = _nd(
        const [],
        ma: 'ND-NAM-02',
        loai: LoaiNhanDinhLuanSau.goiYNguyenTac,
        maMe: 'ND-NAM-01',
        maGoiY: 'GY-01',
        maCanCu: const [],
      );
      final ngoai = ValidatorLuanSau.kiemMuc(
        [
          NhanDinhAiLuanSau(
            ma: me.ma,
            maCanCu: me.maCanCu,
            noiDung: 'Mạch việc có xu hướng rõ hơn trong năm.',
          ),
          const NhanDinhAiLuanSau(
            ma: 'ND-NAM-02',
            maCanCu: [],
            noiDung: 'Giữ cân bằng là chính.',
          ),
        ],
        [me, goiY],
      );
      expect(ngoai.loi.join(), contains('goi-y-ngoai-danh-sach'));
      final moCoi = ValidatorLuanSau.kiemMuc(
        [
          NhanDinhAiLuanSau(
            ma: me.ma,
            maCanCu: me.maCanCu,
            noiDung: 'Năm nay sẽ phá sản.',
          ),
          NhanDinhAiLuanSau(
            ma: 'ND-NAM-02',
            maCanCu: [],
            noiDung: GoiYLuanSau.theoMa('GY-01')!.noiDung,
          ),
        ],
        [me, goiY],
      );
      expect(moCoi.loi.join(), contains('goi-y-mo-coi'));
      expect(moCoi.dat, isEmpty);
    });
  });

  group('MT09 C2 bien khong-chu', () {
    // Chặn C2'' phản biện lại lần 2 16/12/2026: nguyên tắc
    // biên không-chữ. Ca loại đại diện ba nhóm (dấu kết câu
    // dính sát, markdown quanh từ khuyên, `:`/`;`/`…` sau
    // động từ hành vi) + vùng kề "cần + hành vi"/cụm cấm
    // markdown; ca đạt khóa không loại oan markdown.
    const loai = [
      'Nguồn thu chưa đều.Nên giữ tiền mặt dự phòng trong năm.',
      'Nguồn thu chưa đều…đừng giữ toàn bộ tiền mặt ở một chỗ.',
      'Nguồn thu chưa đều, **nên giữ** tiền mặt dự phòng.',
      '- **Nên giữ** tiền mặt dự phòng trong năm.',
      '**Hãy giữ** tiền mặt dự phòng trong năm.',
      'Mạch việc tạo nên nền tảng, _đừng giữ_ toàn bộ tiền mặt.',
      'Nguồn thu chưa đều, cho nên giữ: khoản dự phòng, mạch '
          'tiền có xu hướng an toàn hơn.',
      'Nguồn thu chưa đều, cho nên việc giữ; khoản dự phòng có '
          'xu hướng an toàn hơn.',
      'Nguồn thu chưa đều, cho nên việc: giữ khoản dự phòng có '
          'xu hướng an toàn hơn.',
      'Nguồn thu chưa đều, hãy còn giữ… khoản dự phòng thêm '
          'một thời gian.',
      'Nguồn thu chưa đều, cần•giữ tiền mặt dự phòng.',
      'Nguồn thu chưa đều, cần_giữ tiền mặt dự phòng.',
      'Mạch việc **giữ** **cân** **bằng** là chính trong năm.',
      'Nguồn thu chưa đều•nên giữ tiền mặt dự phòng.',
      'Nguồn thu chưa đều, nên|giữ tiền mặt dự phòng.',
    ];
    const dat = [
      '**Mạch việc** hãy còn đều, nguồn thu có xu hướng ổn định.',
      'Mạch việc tạo nên **một nền tảng** vững cho cả năm.',
      'Nguồn thu có phần đều, cho nên nguồn thu có xu hướng ổn định.',
      'Mạch việc hay đổi nhịp, nguồn thu có xu hướng ổn định.',
      'Cần chú ý: mạch tiền có xu hướng chưa đều trong năm.',
    ];
    test('loai: bien khong-chu bat ca hai tang', () {
      for (final van in loai) {
        expect(
          _loiVan(van, _ndTrong).join(),
          contains('goi-y-ngoai-danh-sach'),
          reason: van,
        );
        expect(ValidatorLuanSau.kiemVanThuong(van), isNotEmpty, reason: van);
      }
    });
    test('dat: markdown khong khuyen khong loai oan', () {
      for (final van in dat) {
        expect(_loiVan(van, _ndTrong), isEmpty, reason: van);
        expect(ValidatorLuanSau.kiemVanThuong(van), isEmpty, reason: van);
      }
    });
  });
}
