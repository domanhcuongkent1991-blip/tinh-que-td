/// Lưu lựa chọn bộ bài tarot — dùng SharedPreferences, key `tarot_deck_id`.
library;

import 'package:shared_preferences/shared_preferences.dart';

class TarotDeckPreference {
  TarotDeckPreference._();

  static const String _key = 'tarot_deck_id';

  static Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> save(String deckId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, deckId);
  }
}
