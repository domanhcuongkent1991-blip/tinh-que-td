// MT-06: lưu ảnh lá số vào thư viện ảnh Pictures/TinhQue.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/luu_anh/luu_anh_thu_vien.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('logic thuần quyền/đường dẫn theo API', () {
    test('API 24–28 cần quyền ghi, API 29+ MediaStore không cần', () {
      expect(canQuyenGhiAnh(24), isTrue);
      expect(canQuyenGhiAnh(28), isTrue);
      expect(canQuyenGhiAnh(29), isFalse);
      expect(canQuyenGhiAnh(36), isFalse);
    });

    test('đường dẫn hiển thị Pictures/TinhQue', () {
      expect(duongDanThuVienAnh('la-so-1.png'), 'Pictures/TinhQue/la-so-1.png');
    });

    test('tên file làm sạch, đuôi .png cố định', () {
      expect(tenFileAnhAnToan('la-so-123.png'), 'la-so-123.png');
      expect(tenFileAnhAnToan('lá số ../x'), 'l-s-x.png');
      expect(tenFileAnhAnToan(''), 'anh-tinh-que.png');
      expect(tenFileAnhAnToan('a/b\\c.jpg'), 'a-b-c-jpg.png');
    });
  });

  group('kênh native + dự phòng', () {
    const channel = MethodChannel(LuuAnhThuVien.tenKenh);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final bytes = Uint8List.fromList([137, 80, 78, 71]);

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    LuuAnhThuVien dichVu({bool duPhongOk = true}) => LuuAnhThuVien(
      channel,
      (b, ten) async => duPhongOk ? '/tmp/$ten' : null,
    );

    test(
      'native da_luu: báo thư mục Pictures/TinhQue, gửi đúng tham số',
      () async {
        MethodCall? daGoi;
        messenger.setMockMethodCallHandler(channel, (call) async {
          daGoi = call;
          return {'trangThai': 'da_luu'};
        });
        final kq = await dichVu().luuAnhPng(bytes, 'la-so-9.png');
        expect(kq.trangThai, TrangThaiLuuAnh.daVaoThuVien);
        expect(kq.thongBao, contains('Pictures/TinhQue/la-so-9.png'));
        expect(daGoi?.method, 'luuAnhPng');
        final args = daGoi!.arguments as Map;
        expect(args['tenFile'], 'la-so-9.png');
        expect(args['thuMuc'], 'TinhQue');
        expect(args['bytes'], bytes);
      },
    );

    test('native can_quyen (API cũ từ chối): dự phòng + báo rõ', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => {'trangThai': 'can_quyen'},
      );
      final kq = await dichVu().luuAnhPng(bytes, 'la-so-9.png');
      expect(kq.trangThai, TrangThaiLuuAnh.daLuuDuPhong);
      expect(kq.thongBao, contains('Chưa lưu được vào thư viện ảnh'));
    });

    test('native lỗi PlatformException: dự phòng', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => throw PlatformException(code: 'loi'),
      );
      final kq = await dichVu().luuAnhPng(bytes, 'la-so-9.png');
      expect(kq.trangThai, TrangThaiLuuAnh.daLuuDuPhong);
    });

    test('không có kênh native (MissingPlugin): dự phòng', () async {
      final kq = await dichVu().luuAnhPng(bytes, 'la-so-9.png');
      expect(kq.trangThai, TrangThaiLuuAnh.daLuuDuPhong);
    });

    test('dự phòng cũng hỏng: báo chưa lưu được', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => {'trangThai': 'loi'},
      );
      final kq = await dichVu(duPhongOk: false).luuAnhPng(bytes, 'la-so-9.png');
      expect(kq.trangThai, TrangThaiLuuAnh.loi);
      expect(kq.thongBao, 'Chưa lưu được ảnh vào máy.');
    });
  });
}
