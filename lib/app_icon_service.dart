import 'package:flutter/services.dart';

/// Смена иконки приложения: «Pulse» ⇄ «Заметки».
class AppIconService {
  static const MethodChannel _channel = MethodChannel('app_icon_service');

  static Future<bool> isDisguised() async {
    try {
      return await _channel.invokeMethod<bool>('isDisguised') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setDisguised(bool value) async {
    await _channel.invokeMethod('setDisguised', {'disguised': value});
  }
}