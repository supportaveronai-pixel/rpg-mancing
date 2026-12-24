import 'package:flutter/services.dart';

/// Menghubungi sisi Android untuk mengatur refresh-rate layar (60/90/120 Hz).
class Display {
  static const _ch = MethodChannel('rpgmancing/display');

  static Future<Map<dynamic, dynamic>?> setFps(int fps) async {
    try {
      final res = await _ch.invokeMethod('setFps', fps);
      if (res is Map) return res;
    } on MissingPluginException {
      // Web / platform lain: abaikan
    } catch (_) {
      // perangkat tidak mendukung pengaturan mode
    }
    return null;
  }
}
