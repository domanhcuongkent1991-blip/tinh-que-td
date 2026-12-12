import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';

/// Nạp danh sách bộ bài — [TarotDeckRepository] (singleton + cache) và
/// [TarotCardRepository].
///
/// Dùng `test()` thường (KHÔNG `testWidgets`) vì có I/O thật: đọc asset
/// `rootBundle`, đọc/ghi thư mục tạm trên đĩa.
///
/// BẪY BẮT BUỘC (2 tầng):
/// 1. [TarotDeckRepository] là singleton có `_cache` tĩnh → mỗi test phải
///    `invalidate()` để không dùng nhầm kết quả test trước.
/// 2. `rootBundle.loadString` cache `Future<String>` trong
///    `CachingAssetBundle._stringCache` SUỐT VÌNH ỨNG DỤNG. Future đó tạo
///    trong zone của test đầu tiên; test kết thúc → zone bị hủy → Future
///    orphan → `await` treo vô hạn ở test thứ 2. Fix: `rootBundle.clear()`
///    trong `setUp` (xem `test/helpers/history_test_helper.dart`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory tempRoot;

  /// Ghi manifest + file ảnh giả cho một bộ người dùng thêm.
  ///
  /// - [withImages] = false → lá trong manifest trỏ tới file KHÔNG tồn tại
  ///   (dùng để kiểm tra lá thiếu ảnh bị lọc bỏ).
  void ghiBoNguoiDung(
    String id, {
    String ten = 'Bo nguoi dung',
    List<int>? idCoAnh,
    bool manifestHong = false,
  }) {
    final dir = Directory('${tempRoot.path}/tarot/decks/$id');
    dir.createSync(recursive: true);

    if (manifestHong) {
      File('${dir.path}/manifest.json').writeAsStringSync('{ KHÔNG PHẢI JSON');
      return;
    }

    final ids = idCoAnh ?? const [0, 1];
    final la = <Map<String, Object?>>[];
    for (final i in ids) {
      final rel = 'cards/$i.webp';
      // Tạo file ảnh giả (nội dung rác — chỉ cần file TỒN TẠI).
      final f = File('${dir.path}/$rel');
      f.parent.createSync(recursive: true);
      f.writeAsBytesSync(List<int>.filled(16, 0));
      la.add({'id': i, 'file': rel});
    }

    final manifest = {
      'id': id,
      'ten': ten,
      'tacGia': 'Tac gia test',
      'license': 'Public domain',
      'anhLung': 'back.webp',
      'kichThuoc': {'rong': 480, 'cao': 822},
      'la': la,
    };
    File('${dir.path}/manifest.json')
        .writeAsStringSync(jsonEncode(manifest));
  }

  /// Bộ người dùng thêm có lá trỏ tới file ảnh KHÔNG tồn tại.
  ///
  /// [anhTonTai] = danh sách id có file ảnh thật; các id còn lại trong manifest
  /// trỏ tới file không tồn tại.
  void ghiBoThieuAnh(String id, {List<int> anhTonTai = const []}) {
    final dir = Directory('${tempRoot.path}/tarot/decks/$id');
    dir.createSync(recursive: true);
    final la = <Map<String, Object?>>[];
    for (final i in const [0, 1]) {
      final rel = 'cards/$i.webp';
      if (anhTonTai.contains(i)) {
        final f = File('${dir.path}/$rel');
        f.parent.createSync(recursive: true);
        f.writeAsBytesSync(List<int>.filled(16, 0));
      }
      la.add({'id': i, 'file': rel});
    }
    final manifest = {
      'id': id,
      'ten': 'Bo thieu anh',
      'anhLung': 'back.webp',
      'la': la,
    };
    File('${dir.path}/manifest.json')
        .writeAsStringSync(jsonEncode(manifest));
  }

  setUp(() {
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();

    tempRoot = Directory(
      '${Directory.systemTemp.path}/tinhque_tarot_deck_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    tempRoot.createSync(recursive: true);

    // Trỏ `path_provider` về thư mục tạm → `getApplicationDocumentsDirectory()`
    // trả về `tempRoot` → repo đọc bộ người dùng thêm ở đúng chỗ.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getApplicationDocumentsDirectory':
        case 'getApplicationSupportDirectory':
        case 'getTemporaryDirectory':
          return tempRoot.path;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TarotDeckRepository.instance.invalidate();
    rootBundle.clear();
    if (tempRoot.existsSync()) {
      tempRoot.deleteSync(recursive: true);
    }
  });

  group('Bộ đóng gói sẵn (rws_1910)', () {
    test('nạp đủ 78 lá, id chạy 0..77', () async {
      final decks = await TarotDeckRepository.instance.load();
      expect(decks, isNotEmpty);

      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);
      expect(bundled.cards.length, 78);
      expect(
        bundled.cards.map((c) => c.card.id).toList(),
        List<int>.generate(78, (i) => i),
      );
    });

    test('là bộ đóng gói sẵn, không có thư mục gốc', () async {
      final decks = await TarotDeckRepository.instance.load();
      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);

      expect(bundled.isBundled, isTrue);
      expect(bundled.thuMucGoc, isNull);
    });

    test('metadata đúng: tên, giấy phép, ảnh lưng, kích thước', () async {
      final decks = await TarotDeckRepository.instance.load();
      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);

      expect(bundled.ten, 'Waite–Smith 1910');
      expect(bundled.anhLung, 'back.webp');
      expect(bundled.kichThuocRong, 480);
      expect(bundled.kichThuocCao, 822);
      expect(bundled.license, isNotEmpty);
      expect(bundled.tieuLe, isNotEmpty);
    });

    test('mọi lá có file ảnh khác rỗng', () async {
      final decks = await TarotDeckRepository.instance.load();
      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);

      for (final c in bundled.cards) {
        expect(c.file, isNotEmpty, reason: 'lá ${c.card.id} thiếu file');
      }
    });

    test('mọi id trong manifest tồn tại trong TarotCardRepository', () async {
      final cards = await TarotCardRepository.instance.loadIndexed();
      final decks = await TarotDeckRepository.instance.load();
      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);

      for (final c in bundled.cards) {
        expect(
          cards.containsKey(c.card.id),
          isTrue,
          reason: 'id ${c.card.id} không có trong TarotCardRepository',
        );
      }
      expect(cards.length, 78);
    });

    test('bộ mặc định đứng đầu danh sách', () async {
      final decks = await TarotDeckRepository.instance.load();
      expect(decks.first.id, kDeckMacDinh);
    });
  });

  group('Cache', () {
    test('load() hai lần trả cùng instance', () async {
      final a = await TarotDeckRepository.instance.load();
      final b = await TarotDeckRepository.instance.load();
      expect(identical(a, b), isTrue);
    });

    test('invalidate() → load() lần sau tạo instance mới', () async {
      final a = await TarotDeckRepository.instance.load();
      TarotDeckRepository.instance.invalidate();
      final b = await TarotDeckRepository.instance.load();
      expect(identical(a, b), isFalse);
    });
  });

  group('Bộ người dùng thêm', () {
    test('bộ user xuất hiện SAU các bộ đóng gói sẵn', () async {
      ghiBoNguoiDung('bo_user_a', ten: 'Bo A');
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      // 4 bộ đóng gói (RWS + Sơ Khai + Hàng Trống Thăng Long + Con đường Tơ lụa) + 1 bộ user.
      expect(decks.length, 5);
      expect(decks.first.id, kDeckMacDinh);
      expect(decks.first.isBundled, isTrue);
      expect(decks.last.id, 'bo_user_a');
      expect(decks.last.isBundled, isFalse);
    });

    test('bộ user có thư mục gốc trỏ đúng chỗ trên đĩa', () async {
      ghiBoNguoiDung('bo_user_b');
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      final user = decks.firstWhere((d) => d.id == 'bo_user_b');

      expect(user.thuMucGoc, isNotNull);
      expect(user.thuMucGoc, endsWith('bo_user_b'));
      expect(Directory(user.thuMucGoc!).existsSync(), isTrue);
    });

    test('lá thiếu file ảnh bị lọc bỏ, lá có ảnh vẫn giữ', () async {
      // Bộ này có 2 lá: id 0 CÓ file ảnh, id 1 KHÔNG có.
      ghiBoThieuAnh('bo_thieu_anh', anhTonTai: const [0]);
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      final user = decks.firstWhere((d) => d.id == 'bo_thieu_anh');

      expect(user.cards.length, 1);
      expect(user.cards.single.card.id, 0);
    });

    test('bộ không còn lá nào → cả bộ bị loại khỏi danh sách', () async {
      ghiBoThieuAnh('bo_rong');
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();

      // Bộ mặc định vẫn nạp được.
      expect(decks.first.id, kDeckMacDinh);
      expect(decks.any((d) => d.id == 'bo_rong'), isFalse);
    });

    test('lá có file ảnh vẫn được giữ lại', () async {
      ghiBoNguoiDung('bo_du_anh', idCoAnh: const [0, 1]);
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      final user = decks.firstWhere((d) => d.id == 'bo_du_anh');
      expect(user.cards.length, 2);
    });

    test('manifest JSON hỏng bị bỏ qua, không crash', () async {
      ghiBoNguoiDung('bo_hong', manifestHong: true);
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();

      // Bộ mặc định vẫn nạp được.
      expect(decks.first.id, kDeckMacDinh);
      expect(decks.any((d) => d.id == 'bo_hong'), isFalse);
    });

    test('nhiều bộ user được sắp theo tên', () async {
      ghiBoNguoiDung('bo_z', ten: 'Zeta');
      ghiBoNguoiDung('bo_a', ten: 'Alpha');
      ghiBoNguoiDung('bo_m', ten: 'Mid');
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      final tenUser = decks.where((d) => !d.isBundled).map((d) => d.ten).toList();

      expect(tenUser, ['Alpha', 'Mid', 'Zeta']);
    });

    test('không có bộ user nào → chỉ các bộ đóng gói sẵn', () async {
      final decks = await TarotDeckRepository.instance.load();
      expect(decks.length, 4);
      expect(decks.first.id, kDeckMacDinh);
      expect(decks.every((d) => d.isBundled), isTrue);
    });
  });

  group('Đường dẫn ảnh', () {
    test('bộ đóng gói sẵn → assetPath/assetBack trỏ trong assets', () async {
      final decks = await TarotDeckRepository.instance.load();
      final bundled = decks.firstWhere((d) => d.id == kDeckMacDinh);

      expect(
        bundled.assetPath('cards/00_the_fool.webp'),
        'assets/tarot/decks/rws_1910/cards/00_the_fool.webp',
      );
      expect(bundled.assetBack, 'assets/tarot/decks/rws_1910/back.webp');
    });

    test('bộ user → filePath/fileBack trỏ tuyệt đối trên đĩa', () async {
      ghiBoNguoiDung('bo_user_path');
      TarotDeckRepository.instance.invalidate();

      final decks = await TarotDeckRepository.instance.load();
      final user = decks.firstWhere((d) => d.id == 'bo_user_path');

      expect(
        user.filePath('cards/0.webp'),
        '${user.thuMucGoc}/cards/0.webp',
      );
      expect(user.fileBack, '${user.thuMucGoc}/back.webp');
    });
  });
}
