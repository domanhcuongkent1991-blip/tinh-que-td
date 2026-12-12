import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/kinhdich/data/lap_xuan_loader.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';
import 'package:tinhque/kinhdich/logic/so_ngau_nhien.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';

/// State gieo quẻ + nạp 64 quẻ. Mỗi lần gieo xong TỰ LƯU vào lịch sử.
class KinhdichController extends AsyncNotifier<KetQuaGieo?> {
  List<Que> _all64 = const [];

  /// id bản ghi lịch sử của lần gieo gần nhất — Task 10 dùng để ghi output AI.
  int? _lastHistoryId;

  /// Id bản ghi lịch sử gần nhất (null nếu chưa gieo).
  int? get lastHistoryId => _lastHistoryId;

  Future<List<Que>> _loadQue() async {
    if (_all64.isEmpty) {
      _all64 = await QueDataLoader.loadAll();
    }
    return _all64;
  }

  /// Đọc setting (mốc năm chi + Tý khuya) → quy đổi thời điểm.
  ///
  /// Lỗi đọc setting KHÔNG chặn gieo — fallback về mặc định (Tết, Tý dùng
  /// ngày hiện tại) như design doc.
  Future<LunarInfo> _amLich(DateTime dt) async {
    AppSettings s;
    try {
      s = await (await SettingsRepository.open()).load();
    } catch (_) {
      s = const AppSettings(
        aiApiKey: '',
        aiBaseUrl: '',
        aiModel: '',
        namChiMoc: 'tet',
        tyMoNgayMoi: false,
      );
    }
    final lapXuanMap = s.namChiMoc == 'lapXuan'
        ? await LapXuanLoader.load()
        : null;
    return LunarService.toLunar(
      dt,
      tyMoNgayMoi: s.tyMoNgayMoi,
      namChiMoc: s.namChiMoc,
      lapXuanMap: lapXuanMap,
    );
  }

  @override
  Future<KetQuaGieo?> build() async => null; // chưa gieo lần nào trong phiên

  /// Gieo Mai Hoa theo giờ hiện tại (setting Tý/mốc năm nối Task 10).
  Future<KetQuaGieo> gieoMaiHoa({DateTime? at}) async {
    state = const AsyncLoading<KetQuaGieo?>();
    try {
      return await _gieoMaiHoaThuc(at: at);
    } catch (e, st) {
      state = AsyncError(e, st); // không kẹt Loading (S15)
      rethrow;
    }
  }

  Future<KetQuaGieo> _gieoMaiHoaThuc({DateTime? at}) async {
    await _loadQue();
    final now = at ?? DateTime.now();
    final lunar = await _amLich(now);
    final input = MaiHoaInput(
      yearChiIndex: lunar.yearChiIndex,
      month: lunar.month,
      day: lunar.day,
      hourChiIndex: LunarService.hourChiIndex(now),
    );
    final kq = MaiHoa.calc(input);
    final ketQua = KetQuaGieo(
      queGoc: _all64.firstWhere((q) => q.kingWen == kq.kingWenGoc),
      queBien: _all64.firstWhere((q) => q.kingWen == kq.kingWenBien),
      haoDong: kq.haoDong,
      thoiDiem: now,
      cheDo: 'maiHoa',
    );
    await _luuLichSu(ketQua, {'cheDo': 'maiHoa'});
    state = AsyncData(ketQua);
    return ketQua;
  }

  /// Gieo theo 2 số tùy hứng — hào động (s1+s2+giờ) mod 6.
  Future<KetQuaGieo> gieoSo(int so1, int so2) async {
    state = const AsyncLoading<KetQuaGieo?>();
    try {
      return await _gieoSoThuc(so1, so2);
    } catch (e, st) {
      state = AsyncError(e, st); // không kẹt Loading (S15)
      rethrow;
    }
  }

  Future<KetQuaGieo> _gieoSoThuc(int so1, int so2) async {
    await _loadQue();
    final now = DateTime.now();
    final lunar = await _amLich(now);
    final input = MaiHoaInput(
      yearChiIndex: lunar.yearChiIndex,
      month: lunar.month,
      day: lunar.day,
      hourChiIndex: LunarService.hourChiIndex(now),
    );
    final kq = SoNgauNhien.calc(so1: so1, so2: so2, now: input);
    final ketQua = KetQuaGieo(
      queGoc: _all64.firstWhere((q) => q.kingWen == kq.kingWenGoc),
      queBien: _all64.firstWhere((q) => q.kingWen == kq.kingWenBien),
      haoDong: kq.haoDong,
      thoiDiem: now,
      cheDo: 'soNgauNhien',
    );
    await _luuLichSu(ketQua, {'cheDo': 'soNgauNhien', 'so1': so1, 'so2': so2});
    state = AsyncData(ketQua);
    return ketQua;
  }

  /// Tự lưu lịch sử sau khi gieo (phản biện 3b — không cần nút lưu riêng).
  ///
  /// Lỗi ghi DB KHÔNG được làm hỏng cả lượt gieo — nuốt lỗi, chỉ log.
  Future<void> _luuLichSu(KetQuaGieo ketQua, Map<String, dynamic> input) async {
    try {
      final repo = await ref.read(historyRepositoryProvider.future);
      _lastHistoryId = await repo.add(
        phanLoai: 'kinhdich',
        ngayGio: ketQua.thoiDiem,
        inputJson: input,
        ketQuaJson: ketQua.toJson(),
      );
      // Làm mới danh sách lịch sử + quẻ gần nhất trên home.
      ref.invalidate(historyListProvider);
      ref.invalidate(historyTrangFamily('kinhdich'));
    } catch (e) {
      _lastHistoryId = null;
      debugPrint('Lỗi lưu lịch sử (gieo vẫn thành công): $e');
    }
  }
}

final kinhdichControllerProvider =
    AsyncNotifierProvider<KinhdichController, KetQuaGieo?>(
      () => KinhdichController(),
    );

/// 64 quẻ — nạp 1 lần, dùng chung (controller + màn lịch sử rehydrate).
final queAllProvider = FutureProvider<List<Que>>(
  (ref) => QueDataLoader.loadAll(),
);
