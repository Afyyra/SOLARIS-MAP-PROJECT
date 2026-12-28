import 'package:material_ui/material_ui.dart';

/// Colours that change between light and dark mode. [dark] is set in main.dart.
class AppPalette {
  static bool dark = false;
  static Color _pick(int light, int night) => Color(dark ? night : light);

  static Color get surface => _pick(0xFFFFFFFF, 0xFF1A1A1A);
  static Color get fill => _pick(0xFFF0F0F0, 0xFF2C2C2C);
  static Color get divider => _pick(0xFFE2E2E2, 0xFF3D3D3D);
  static Color get text => _pick(0xDD000000, 0xFFF1F1F1);
  static Color get textSoft => _pick(0x8A000000, 0xFFB8B8B8);
  static Color get accent => _pick(0xFF960000, 0xFFFF8A8A);
  static Color get pinkSoft => _pick(0xFFFBE4E4, 0xFF4A2A2A);
  static Color get blueSoft => _pick(0xFFE4ECFB, 0xFF26324D);
}
