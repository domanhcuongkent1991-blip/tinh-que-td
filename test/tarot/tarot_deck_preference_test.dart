import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/tarot/data/tarot_deck_preference.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('chưa lưu gì → load trả null', () async {
    expect(await TarotDeckPreference.load(), isNull);
  });

  test('save rồi load trả đúng id', () async {
    await TarotDeckPreference.save('rws_1910');
    expect(await TarotDeckPreference.load(), 'rws_1910');
  });

  test('save đè lần sau ghi đè lần trước', () async {
    await TarotDeckPreference.save('bo_a');
    await TarotDeckPreference.save('bo_b');
    expect(await TarotDeckPreference.load(), 'bo_b');
  });
}
