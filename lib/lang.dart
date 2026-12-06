import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'l10n/app_localizations.dart';

export 'l10n/app_localizations.dart';

/// 앱 언어. 기본은 기기 언어를 따르고, 지원하지 않는 언어면 영어로 보여요.
/// 새 언어를 넣으려면 lib/l10n/app_<코드>.arb 파일을 하나 더 만들고
/// [names]에 이름을 추가하면 돼요. (서버 functions/src/index.ts의 LANGS에도 추가)
class AppLang {
  AppLang._();

  /// 언어 고르기 메뉴에 보이는 이름 (각 언어로).
  static const names = {
    'ko': '한국어',
    'en': 'English',
    'ja': '日本語',
    'vi': 'Tiếng Việt',
    'id': 'Bahasa Indonesia',
  };

  /// 사용자가 고른 언어 코드. null이면 기기 설정을 따라요.
  static final chosen = ValueNotifier<String?>(null);

  /// 지금 화면에 쓰는 언어 코드 (ko, en, ja, vi, id).
  static String get code => chosen.value ?? _device();

  static Locale get locale => Locale(code);

  /// 화면(context) 밖에서 문구가 필요할 때 써요.
  static AppLocalizations get t => lookupAppLocalizations(locale);

  static String _device() {
    for (final l in PlatformDispatcher.instance.locales) {
      if (names.containsKey(l.languageCode)) return l.languageCode;
    }
    return 'en';
  }

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/lang.json');
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        final c = m['lang'];
        if (c is String && names.containsKey(c)) chosen.value = c;
      }
    } catch (_) {}
  }

  static Future<void> set(String? code) async {
    chosen.value = code;
    try {
      await (await _file()).writeAsString(jsonEncode({'lang': code}));
    } catch (_) {}
  }
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
