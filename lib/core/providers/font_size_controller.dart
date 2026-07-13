import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_controller.dart'; // Để lấy sharedPreferencesProvider

part 'font_size_controller.g.dart';

@riverpod
class FontSizeController extends _$FontSizeController {
  static const _key = 'font_size_scale';

  @override
  double build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getDouble(_key) ?? 1.0;
  }

  Future<void> setScale(double scale) async {
    state = scale;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_key, scale);
  }
}
