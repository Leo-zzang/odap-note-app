import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 요금제: 무료 / 프리미엄(구글 플레이 정기결제).
///
/// - 무료: 하루 [freeDailyLimit]장까지 등록, 과목 폴더는 직접 고르기,
///   정답·해설은 사진으로 직접 붙이기.
/// - 프리미엄(월 4,900원 / 연 39,000원): 한 달 [premiumMonthlyLimit]장, AI 자동 정리, AI 정답·해설.
///
/// 프리미엄 여부는 구글 플레이 구독 상태로 정해요 ([Billing]이 앱을 켤 때마다 확인).
/// 인터넷이 없을 때를 위해 마지막으로 확인한 값을 폰에 기억해 둬요.
class Plan {
  Plan._();
  static final instance = Plan._();

  /// 무료 버전에서 하루에 등록할 수 있는 문제 수.
  static const freeDailyLimit = 5;

  /// 프리미엄에서 한 달에 등록할 수 있는 문제 수 (서버도 같은 값으로 막아요).
  /// 이만큼 다 써도 AI 비용이 구독료 안에서 끝나도록 정한 값이에요.
  /// 구독료가 싼 나라는 100장 (서버 functions/src/index.ts의 LOW_PRICE_REGIONS와 같게).
  static int get premiumMonthlyLimit =>
      lowPriceCountries.contains(country) ? 100 : 300;

  static const lowPriceCountries = {
    'VN', 'ID', 'IN', 'PH', 'BD', 'PK', 'LK', 'NP', 'KH', 'MM', 'LA', 'EG',
    'NG', 'KE',
  };

  /// 구글 플레이 결제 국가 (예: KR, VN). [Billing]이 앱을 켤 때 채워요.
  static String country = '';

  /// 테스트용 APK에서만 켜지는 "결제 없이 프리미엄 켜기" 스위치.
  /// 플레이 스토어에 올리는 빌드에는 들어가지 않아요.
  /// (빌드할 때 --dart-define=TEST_PREMIUM_SWITCH=true 를 줘야 켜져요)
  static const testSwitch = bool.fromEnvironment('TEST_PREMIUM_SWITCH');

  /// 값이 바뀌면 화면들이 다시 그려요.
  final premium = ValueNotifier<bool>(false);

  /// 구글 플레이에서 확인한 구독 상태.
  bool _subscribed = false;

  /// 테스트 스위치로 켠 프리미엄 ([testSwitch]가 켜진 빌드에서만 의미 있어요).
  bool _testPremium = false;

  bool get subscribed => _subscribed;
  bool get testPremium => testSwitch && _testPremium;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/settings.json');
  }

  Future<void> load() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        _subscribed = m['subscribed'] == true;
        _testPremium = m['testPremium'] == true;
      }
    } catch (_) {}
    _refresh();
  }

  /// 구글 플레이 구독 확인 결과를 반영해요.
  Future<void> setSubscribed(bool v) async {
    if (_subscribed == v) return;
    _subscribed = v;
    await _save();
  }

  /// 테스트용 APK의 스위치.
  Future<void> setTestPremium(bool v) async {
    _testPremium = v;
    await _save();
  }

  void _refresh() => premium.value = _subscribed || testPremium;

  Future<void> _save() async {
    _refresh();
    try {
      await (await _file()).writeAsString(
        jsonEncode({'subscribed': _subscribed, 'testPremium': _testPremium}),
      );
    } catch (_) {}
  }
}
