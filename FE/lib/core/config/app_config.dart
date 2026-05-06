import 'package:flutter/foundation.dart';

class AppConfig {
  static const _defaultWebUrl = 'https://planzy.vpsgen.com/api';
  static const _defaultAndroidUrl = 'https://planzy.vpsgen.com/api';
  static const _defaultNativeUrl = 'https://planzy.vpsgen.com/api';

  static String get apiBaseUrl {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }

    if (kIsWeb) {
      return _defaultWebUrl;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _defaultAndroidUrl;
      default:
        return _defaultNativeUrl;
    }
  }
}
