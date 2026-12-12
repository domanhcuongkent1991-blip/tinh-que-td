/// Bản ghi lịch sử một lượt rút Tarot — lưu vào khung lịch sử chung
/// (`phanLoai = 'tarot'`, xem `lib/core/history/`).
///
/// Định dạng JSON đóng băng theo `spreadId + viTriIndex + deckId + cardId`
/// (xem `tarot_spread.dart`): đổi tên/thứ tự vị trí của trải đã phát hành
/// sẽ làm sai bản ghi cũ — muốn đổi thì tạo id trải mới. Tên lá/bộ được
/// lưu kèm để bản ghi vẫn đọc được khi bộ bài gốc không còn trong app.
library;

import '../tarot_controller.dart' show LaDaRut;
import 'tarot_spread.dart';

/// Một lá trong bản ghi lịch sử.
class LaTrongLichSu {
  const LaTrongLichSu({
    required this.cardId,
    required this.ten,
    required this.file,
    required this.nguocLa,
    this.viTriIndex,
  });

  final int cardId;
  final String ten;
  final String file;
  final bool nguocLa;
  final int? viTriIndex;

  Map<String, dynamic> toJson() => {
    'cardId': cardId,
    'ten': ten,
    'file': file,
    'nguocLa': nguocLa,
    'viTriIndex': viTriIndex,
  };

  factory LaTrongLichSu.fromJson(Map<String, dynamic> j) {
    // Kiểm khoảng giá trị bản ghi cũ/hỏng (S8).
    final cardId = j['cardId'];
    if (cardId is! int || cardId < 0 || cardId > 77) {
      throw FormatException('cardId ngoài 0–77: $cardId');
    }
    final viTri = j['viTriIndex'];
    if (viTri != null && (viTri is! int || viTri < 0)) {
      throw FormatException('viTriIndex âm/lạ: $viTri');
    }
    if (j['nguocLa'] != null && j['nguocLa'] is! bool) {
      throw const FormatException('nguocLa không phải bool');
    }
    return LaTrongLichSu(
      cardId: cardId,
      ten: j['ten'] as String? ?? '',
      file: j['file'] as String? ?? '',
      nguocLa: j['nguocLa'] as bool? ?? false,
      viTriIndex: viTri as int?,
    );
  }
}

/// Một lượt rút Tarot đã lưu.
class LuotRutTarot {
  const LuotRutTarot({
    required this.deckId,
    required this.deckTen,
    required this.thoiDiem,
    required this.las,
    this.spreadId,
    this.cauHoi,
    this.luanGiaiAI,
  });

  final String deckId;
  final String deckTen;
  final DateTime thoiDiem;
  final List<LaTrongLichSu> las;

  /// Trải bài của lượt rút; null = rút tự do.
  final String? spreadId;
  final String? cauHoi;
  final String? luanGiaiAI;

  TraiBai? get traiBai => traiBaiTheoId(spreadId);

  String get tenTrai => traiBai?.ten ?? 'Rút tự do';

  factory LuotRutTarot.tuLaDaRut({
    required String deckTen,
    required DateTime thoiDiem,
    required List<LaDaRut> las,
    String? cauHoi,
  }) {
    assert(las.isNotEmpty);
    return LuotRutTarot(
      deckId: las.first.deckId,
      deckTen: deckTen,
      thoiDiem: thoiDiem,
      spreadId: las.first.spreadId,
      cauHoi: (cauHoi == null || cauHoi.trim().isEmpty) ? null : cauHoi.trim(),
      las: [
        for (final l in las)
          LaTrongLichSu(
            cardId: l.card.id,
            ten: l.card.ten,
            file: l.file,
            nguocLa: l.nguocLa,
            viTriIndex: l.viTriIndex,
          ),
      ],
    );
  }

  /// Phần "đầu vào" lưu ở `input_json`.
  Map<String, dynamic> inputJson() => {
    'deckId': deckId,
    'spreadId': spreadId,
    'cauHoi': cauHoi,
  };

  /// Phần "kết quả" lưu ở `ket_qua_json`.
  Map<String, dynamic> ketQuaJson() => {
    'deckId': deckId,
    'deckTen': deckTen,
    'spreadId': spreadId,
    'cauHoi': cauHoi,
    'luanGiaiAI': luanGiaiAI,
    'las': [for (final l in las) l.toJson()],
  };

  /// Đọc lại từ một bản ghi lịch sử — ném lỗi nếu JSON lạ/hỏng
  /// (trang lịch sử bắt lỗi và hiện thẻ không đọc được).
  factory LuotRutTarot.fromHistory({
    required DateTime ngayGio,
    required Map<String, dynamic> inputJson,
    required Map<String, dynamic> ketQuaJson,
  }) {
    final lasRaw = ketQuaJson['las'];
    if (lasRaw is! List || lasRaw.isEmpty || lasRaw.length > 10) {
      throw const FormatException('Bản ghi Tarot thiếu/thừa danh sách lá.');
    }
    final las = [
      for (final l in lasRaw)
        LaTrongLichSu.fromJson(Map<String, dynamic>.from(l as Map)),
    ];
    if (las.map((l) => l.cardId).toSet().length != las.length) {
      throw const FormatException('Bản ghi Tarot trùng lá.');
    }
    final spreadIdRaw =
        ketQuaJson['spreadId'] as String? ?? inputJson['spreadId'] as String?;
    final trai = traiBaiTheoId(spreadIdRaw);
    if (spreadIdRaw != null && trai == null) {
      throw FormatException('spreadId lạ: $spreadIdRaw');
    }
    if (trai != null) {
      for (final l in las) {
        final v = l.viTriIndex;
        if (v == null || v >= trai.viTri.length) {
          throw FormatException('viTriIndex ngoài trải: $v');
        }
      }
    }
    return LuotRutTarot(
      deckId:
          ketQuaJson['deckId'] as String? ??
          inputJson['deckId'] as String? ??
          '',
      deckTen: ketQuaJson['deckTen'] as String? ?? '',
      thoiDiem: ngayGio,
      spreadId:
          ketQuaJson['spreadId'] as String? ?? inputJson['spreadId'] as String?,
      cauHoi: ketQuaJson['cauHoi'] as String? ?? inputJson['cauHoi'] as String?,
      luanGiaiAI: ketQuaJson['luanGiaiAI'] as String?,
      las: las,
    );
  }

  LuotRutTarot copyWith({String? cauHoi, String? luanGiaiAI}) => LuotRutTarot(
    deckId: deckId,
    deckTen: deckTen,
    thoiDiem: thoiDiem,
    las: las,
    spreadId: spreadId,
    cauHoi: cauHoi ?? this.cauHoi,
    luanGiaiAI: luanGiaiAI ?? this.luanGiaiAI,
  );
}
