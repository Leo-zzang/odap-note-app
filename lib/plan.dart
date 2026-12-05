import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 요금제: 무료(AI 없음) / 프리미엄(AI 정리·해설).
/// 지금은 테스트용으로 앱 안에서 바로 바꿔요.
/// 구글 플레이 출시 때는 "프리미엄으로 바꾸기"가 플레이 결제(구독·이용권)로 이어져요.
class Plan {
  Plan._();
  static final instance = Plan._();

  /// 값이 바뀌면 화면들이 다시 그려요.
  final premium = ValueNotifier<bool>(false);

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/settings.json');
  }

  Future<void> load() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        premium.value = m['premium'] == true;
      }
    } catch (_) {}
  }

  Future<void> setPremium(bool v) async {
    premium.value = v;
    await (await _file()).writeAsString(jsonEncode({'premium': v}));
  }
}
