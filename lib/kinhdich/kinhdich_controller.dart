import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';
import 'package:tinhque/kinhdich/logic/so_ngau_nhien.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';

/// State gieo quẻ + nạp 64 quẻ. Lưu lịch sử nằm ở Task 9 (sau khi repository có).
class KinhdichController extends AsyncNotifier<KetQuaGieo?> {
  List<Que> _all64 = const [];

  Future<List<Que>> _loadQue() async {
    if (_all64.isEmpty) {
      _all64 = await QueDataLoader.loadAll();
    }
    return _all64;
  }

  @override
  Future<KetQuaGieo?> build() async => null; // chưa gieo lần nào trong phiên

  /// Gieo Mai Hoa theo giờ hiện tại (setting Tý/mốc năm nối Task 10).
  Future<KetQuaGieo> gieoMaiHoa({DateTime? at}) async {
    await _loadQue();
    state = const AsyncLoading<KetQuaGieo?>();
    final now = at ?? DateTime.now();
    final lunar = LunarService.toLunar(now);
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
    state = AsyncData(ketQua);
    return ketQua;
  }

  /// Gieo theo 2 số tùy hứng — hào động (s1+s2+giờ) mod 6.
  Future<KetQuaGieo> gieoSo(int so1, int so2) async {
    await _loadQue();
    state = const AsyncLoading<KetQuaGieo?>();
    final now = DateTime.now();
    final lunar = LunarService.toLunar(now);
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
    state = AsyncData(ketQua);
    return ketQua;
  }
}

final kinhdichControllerProvider =
    AsyncNotifierProvider<KinhdichController, KetQuaGieo?>(() => KinhdichController());
