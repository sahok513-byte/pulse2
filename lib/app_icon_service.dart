import 'package:flutter/services.dart';

class AppIconService {
  static const MethodChannel _channel = MethodChannel('app_icon_service');

  static Future<bool> isDisguised() async {
    try {
      return await _channel.invokeMethod('isDisguised') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setDisguised(bool value) async {
    await _channel.invokeMethod('setDisguised', {'disguised': value});
  }

  static Future<void> setAlias(String key) async {
    await _channel.invokeMethod('setAlias', {'key': key});
  }

  static Future<String> getAlias() async {
    try {
      return await _channel.invokeMethod('getAlias') ?? 'pulse';
    } catch (_) {
      return 'pulse';
    }
  }
}
