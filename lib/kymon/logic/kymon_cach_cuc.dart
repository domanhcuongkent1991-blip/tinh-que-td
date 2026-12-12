/// Phát hiện cách cục đợt 1 (Phục Ngâm / Phản Ngâm) — hàm thuần
/// trên bàn đã lập, dùng chung cho UI (`KyMonCachCucRepository`)
/// và prompt AI (`KyMonPrompts`) để hai nơi không lệch định nghĩa.
///
/// Định nghĩa Phản Ngâm đã đổi 12/12/2026 theo tra cứu mạng
/// (`docs/nghien-cuu/phan-ngam-tra-cuu.md`, chủ nhân chốt):
/// sao và/hoặc cửa thiên bàn đến cung ĐỐI DIỆN cung gốc của mình
/// (cặp đối 1↔9, 8↔2, 3↔7, 4↔6), xét 3 mức: chỉ sao, chỉ môn,
/// cả sao lẫn môn. Định nghĩa cũ của app (thiên can khắc can địa
/// cùng cung) không có nguồn nào ủng hộ — quan hệ can khắc thuộc
/// hệ Thập Can Khắc Ứng (81 tổ hợp, mỗi tổ hợp một tên cách
/// riêng; bảng tên đầy đủ là việc nợ đợt sau), nên ở đây chỉ ghi
/// trung tính "thiên can khắc can địa", không gọi là Phản Ngâm.
///
/// Phục Ngâm giữ nguyên như cũ: can thiên bàn bằng can địa bàn
/// cùng cung (chủ nhân chốt giữ).
library;

import '../model/kymon_model.dart';
import '../model/kymon_ten.dart';

abstract final class KyMonCachCucLogic {
  /// Cặp cung đối diện (đối xung 180°) theo số Lạc Thư.
  static const Map<int, int> doiCung = {
    1: 9,
    9: 1,
    8: 2,
    2: 8,
    3: 7,
    7: 3,
    4: 6,
    6: 4,
  };

  /// Các cung Phục Ngâm: can thiên bàn = can địa bàn cùng cung.
  static List<int> cungPhucNgan(KyMonBan ban) => [
    for (final c in ban.cung)
      if (c.soCung != 5 &&
          c.canThienBan != null &&
          c.canThienBan == c.canDiaBan)
        c.soCung,
  ];

  /// Mức Phản Ngâm của bàn: sao thiên bàn có đến cung đối diện
  /// cung gốc của sao không, cửa thiên bàn có đến cung đối diện
  /// cung gốc của cửa không.
  ///
  /// Sao/cửa gốc của một cung là sao/cửa địa bàn (bản vị) của
  /// cung đó, nên tại cung X: sao phản ngâm khi sao thiên bàn
  /// của X đúng là sao bản vị của cung đối diện X (vd Thiên Bồng
  /// gốc Khảm 1 đến Ly 9 — "Bồng gia Ương"); cửa tương tự (vd
  /// Hưu Môn gốc Khảm 1 đến Ly 9 — "Hưu lâm Cảnh"). Sao/cửa xoay
  /// đều trên vòng 8 cung nên mỗi lớp hoặc đối xung toàn bàn
  /// (xoay đúng 4 bước) hoặc không cung nào — đây là hiện tượng
  /// của cả bàn, không phải từng cung.
  static ({bool sao, bool mon}) mucPhanNgan(KyMonBan ban) {
    var sao = false;
    var mon = false;
    for (final c in ban.cung) {
      if (c.soCung == 5) continue;
      final soDoi = doiCung[c.soCung];
      if (soDoi == null) continue; // soCung lạ từ bản ghi hỏng (S8)
      final doi = ban.cungTheoSo(soDoi);
      if (doi == null) continue;
      if (c.tinhThienBan != null && c.tinhThienBan == doi.tinhDiaBan) {
        sao = true;
      }
      if (c.monThienBan != null && c.monThienBan == doi.monDiaBan) {
        mon = true;
      }
    }
    return (sao: sao, mon: mon);
  }

  /// Nhãn mức Phản Ngâm để hiển thị: 'chỉ sao' | 'chỉ môn' |
  /// 'cả sao lẫn môn'; null = bàn không có Phản Ngâm.
  static String? nhanMucPhanNgan(KyMonBan ban) {
    final m = mucPhanNgan(ban);
    if (m.sao && m.mon) return 'cả sao lẫn môn';
    if (m.sao) return 'chỉ sao';
    if (m.mon) return 'chỉ môn';
    return null;
  }

  /// Các cung thiên can khắc can địa (theo ngũ hành của can) —
  /// trình bày trung tính, thuộc hệ Thập Can Khắc Ứng, KHÔNG
  /// phải Phản Ngâm (xem doc đầu file).
  static List<int> cungThienCanKhacCanDia(KyMonBan ban) => [
    for (final c in ban.cung)
      if (c.soCung != 5 &&
          c.canThienBan != null &&
          c.canDiaBan != null &&
          canKhacCan(c.canThienBan!, c.canDiaBan!))
        c.soCung,
  ];
}
