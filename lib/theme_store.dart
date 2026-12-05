import 'dart:io';

import 'package:flutter/services.dart';

import 'theme.dart';

/// 主题偏好持久化。
///
/// 不引入平台插件：
/// - Windows 写入 `%APPDATA%/ship_protocol_tool/ship_protocol_theme.txt`；
/// - Android 通过 [MethodChannel] 调用原生 SharedPreferences，避免落在系统会
///   清理的缓存目录里。
///
/// 任何读写失败都静默回退到深色，不影响应用启动。
class ThemeStore {
  static const _fileName = 'ship_protocol_theme.txt';
  static const _key = 'theme_mode';
  static const _channel = MethodChannel('ship_protocol_tool/prefs');

  static String get _baseDir {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null && appData.isNotEmpty) {
        return '$appData/ship_protocol_tool';
      }
    }
    return Directory.systemTemp.path;
  }

  static File get _file => File('$_baseDir/$_fileName');

  static Future<AppThemeMode> load() async {
    try {
      final value = Platform.isAndroid ? await _loadAndroid() : await _loadFile();
      return value == 'light' ? AppThemeMode.light : AppThemeMode.dark;
    } catch (_) {
      return AppThemeMode.dark;
    }
  }

  static Future<void> save(AppThemeMode mode) async {
    final value = mode == AppThemeMode.light ? 'light' : 'dark';
    try {
      if (Platform.isAndroid) {
        await _channel.invokeMethod<bool>(
            'setString', {'key': _key, 'value': value});
      } else {
        await _saveFile(value);
      }
    } catch (_) {
      // 偏好写入失败不阻断 UI；下次启动回退到深色即可。
    }
  }

  static Future<String?> _loadAndroid() =>
      _channel.invokeMethod<String>('getString', {'key': _key});

  static Future<String?> _loadFile() async {
    final file = _file;
    if (!await file.exists()) return null;
    return (await file.readAsString()).trim();
  }

  static Future<void> _saveFile(String value) async {
    final file = _file;
    await file.parent.create(recursive: true);
    await file.writeAsString(value, flush: true);
  }
}
