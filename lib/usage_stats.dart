import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'ai_service.dart';
import 'lang.dart';
import 'role.dart';

/// 사용 통계: 앱을 연 횟수, 올린 오답 수, 복습 수, 유사문제 맞힘·틀림 수 (숫자만).
/// 문제 내용·사진·이름은 보내지 않아요. 선생님은 반 전체 합계만 봐요.
/// 메뉴에서 끄면 더 보내지 않고 서버에 있던 내 숫자도 지워요.
///
/// 설문: 처음 쓴 지 [surveyAfterDays]일이 지나고 [surveyMinOpens]번 이상 열었으면
/// 첫 화면에서 한 번 물어봐요. [나중에]를 누르면 일주일 뒤 한 번 더 묻고 끝나요.
class UsageStats with WidgetsBindingObserver {
  UsageStats._();
  static final instance = UsageStats._();

  static const surveyAfterDays = 14;
  static const surveyMinOpens = 5;
  static const _maxAsks = 2;

  /// 사용 통계 보내기 (기본 켜짐).
  final enabled = ValueNotifier<bool>(true);

  /// 서버로 보내도 되는지 (만 14세 미만은 보호자 동의 뒤에만).
  /// 보호자 동의 기능(lib/consent.dart)과 합쳐지면 main()에서
  /// `UsageStats.allowed = () => Consent.allowed;` 로 연결해요.
  static bool Function() allowed = () => true;

  DateTime? _firstOpen;
  int _totalOpens = 0;
  bool _surveyDone = false;
  int _surveyAsks = 0;
  DateTime? _surveyAskedAt;
  DateTime? _pausedAt;

  /// 아직 서버에 안 보낸 숫자.
  final Map<String, int> _pending = {};
  DateTime? _lastFlush;
  bool _flushing = false;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/usage_stats.json');
  }

  /// main()에서 불러요 (AiService.init 다음). 앱 열기 1회를 세요.
  Future<void> init() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        enabled.value = m['enabled'] as bool? ?? true;
        _firstOpen = DateTime.tryParse(m['firstOpen'] as String? ?? '');
        _totalOpens = (m['totalOpens'] as num?)?.toInt() ?? 0;
        _surveyDone = m['surveyDone'] as bool? ?? false;
        _surveyAsks = (m['surveyAsks'] as num?)?.toInt() ?? 0;
        _surveyAskedAt = DateTime.tryParse(m['surveyAskedAt'] as String? ?? '');
        final p = (m['pending'] as Map?) ?? const {};
        p.forEach((k, v) => _pending['$k'] = (v as num).toInt());
      }
    } catch (_) {}
    _firstOpen ??= DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    _countOpen();
  }

  void _countOpen() {
    _totalOpens++;
    bump('opens');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
      flush().ignore();
    } else if (state == AppLifecycleState.resumed) {
      // 30분 넘게 나가 있다가 돌아오면 새로 연 것으로 세요.
      final p = _pausedAt;
      if (p != null && DateTime.now().difference(p).inMinutes >= 30) {
        _countOpen();
      }
      _pausedAt = null;
    }
  }

  /// 숫자 하나 올리기: opens | added | reviewed | simRight | simWrong
  void bump(String key, [int n = 1]) {
    // 끄거나 보호자 동의 전이면 세지도 보내지도 않아요.
    if (!enabled.value || !allowed() || n <= 0) {
      _save().ignore();
      return;
    }
    _pending[key] = (_pending[key] ?? 0) + n;
    _save().ignore();
    // 1분에 한 번까지만 바로 보내요. 나머지는 앱을 내릴 때·다음에 열 때 보내요.
    final last = _lastFlush;
    if (last == null || DateTime.now().difference(last).inSeconds >= 60) {
      flush().ignore();
    }
  }

  Future<void> _save() async {
    try {
      await (await _file()).writeAsString(
        jsonEncode({
          'enabled': enabled.value,
          'firstOpen': _firstOpen?.toIso8601String(),
          'totalOpens': _totalOpens,
          'surveyDone': _surveyDone,
          'surveyAsks': _surveyAsks,
          'surveyAskedAt': _surveyAskedAt?.toIso8601String(),
          'pending': _pending,
        }),
      );
    } catch (_) {}
  }

  Future<Map<String, dynamic>> _call(
    String action, [
    Map<String, dynamic> data = const {},
  ]) async {
    final res = await FirebaseFunctions.instanceFor(region: 'asia-northeast3')
        .httpsCallable(
          'usage',
          options: HttpsCallableOptions(timeout: const Duration(seconds: 60)),
        )
        .call<Map<String, dynamic>>({
          ...data,
          'action': action,
          'lang': AppLang.code,
        });
    return Map<String, dynamic>.from(res.data);
  }

  /// 모아 둔 숫자를 서버에 보내요. 인터넷이 없거나 서버가 아직 없으면 다음에 다시 보내요.
  Future<void> flush() async {
    if (_flushing || !enabled.value || _pending.isEmpty) return;
    if (!allowed()) {
      _pending.clear();
      await _save();
      return;
    }
    if (!AiService.instance.available) return;
    _flushing = true;
    _lastFlush = DateTime.now();
    final sending = Map<String, int>.from(_pending);
    try {
      await _call('report', {...sending, 'role': AppRole.role.value});
      sending.forEach((k, v) {
        final left = (_pending[k] ?? 0) - v;
        if (left > 0) {
          _pending[k] = left;
        } else {
          _pending.remove(k);
        }
      });
      await _save();
    } catch (_) {
      // 조용히 넘어가요. 다음에 다시 보내요.
    } finally {
      _flushing = false;
    }
  }

  /// 메뉴의 "사용 통계 보내기" 켜기·끄기. 끄면 서버에 있던 내 숫자도 지워요.
  Future<void> setEnabled(bool on) async {
    enabled.value = on;
    if (!on) {
      _pending.clear();
      if (AiService.instance.available) {
        try {
          await _call('deleteMine');
        } catch (_) {}
      }
    }
    await _save();
  }

  // ───────────── 설문 ─────────────

  /// 지금 첫 화면에서 설문을 물어볼 때인지.
  bool get shouldAskSurvey {
    if (_surveyDone || _surveyAsks >= _maxAsks || !allowed()) return false;
    if (!AiService.instance.available) return false;
    final first = _firstOpen;
    if (first == null) return false;
    final now = DateTime.now();
    if (now.difference(first).inDays < surveyAfterDays) return false;
    if (_totalOpens < surveyMinOpens) return false;
    final asked = _surveyAskedAt;
    return asked == null || now.difference(asked).inDays >= 7;
  }

  bool get surveyDone => _surveyDone;

  /// 설문 창을 띄웠어요 ([나중에]를 눌러도 셉니다).
  Future<void> markSurveyAsked() async {
    _surveyAsks++;
    _surveyAskedAt = DateTime.now();
    await _save();
  }

  /// 앱을 다시 깔았을 때 이미 낸 설문을 또 묻지 않게 서버에 물어봐요.
  Future<void> checkSurveyOnServer() async {
    if (_surveyDone || !AiService.instance.available) return;
    try {
      final r = await _call('mySurvey');
      if (r['done'] == true) {
        _surveyDone = true;
        await _save();
      }
    } catch (_) {}
  }

  Future<void> submitSurvey({
    required int satisfaction,
    required bool wantAgain,
    int? helped,
    required String review,
    required bool quoteOk,
  }) async {
    if (!AiService.instance.available) throw AppLang.t.classNeedsInternet;
    if (!allowed()) throw AppLang.t.surveyNeedsGuardian;
    try {
      await _call('submitSurvey', {
        'role': AppRole.role.value,
        'satisfaction': satisfaction,
        'wantAgain': wantAgain,
        'helped': helped,
        'review': review,
        'quoteOk': quoteOk,
      });
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.classError;
    }
    _surveyDone = true;
    await _save();
  }

  // ───────────── 선생님: 내 반 통계 ─────────────

  Future<ClassStats> classStats({String? classId, int weeks = 8}) async {
    if (!AiService.instance.available) throw AppLang.t.classNeedsInternet;
    try {
      final r = await _call('classStats', {
        'classId': ?classId,
        'weeks': weeks,
      });
      return ClassStats.fromJson(r);
    } on FirebaseFunctionsException catch (e) {
      final missing =
          e.code == 'unimplemented' ||
          (e.code == 'not-found' &&
              (e.message == null || e.message!.toUpperCase() == 'NOT_FOUND'));
      if (missing) throw AppLang.t.classServerNotReady;
      throw e.message ?? AppLang.t.classError;
    }
  }
}

/// 선생님 반 통계 (반 전체 합계·평균만).
class ClassStats {
  ClassStats(this.j);
  final Map<String, dynamic> j;

  factory ClassStats.fromJson(Map<String, dynamic> j) => ClassStats(j);

  int _i(String k) => (j[k] as num?)?.toInt() ?? 0;
  double? _d(String k) => (j[k] as num?)?.toDouble();

  int get weeks => _i('weeks');
  DateTime get since => DateTime.fromMillisecondsSinceEpoch(_i('since'));
  int get students => _i('students');
  int get minGroup => _i('minGroup');
  bool get tooSmall => j['tooSmall'] == true;
  int get everActive => _i('everActive');
  double get avgWeeklyActive => _d('avgWeeklyActive') ?? 0;
  double get opensPerStudentWeek => _d('opensPerStudentWeek') ?? 0;
  double get daysPerStudentWeek => _d('daysPerStudentWeek') ?? 0;
  int get added => _i('added');
  int get reviewed => _i('reviewed');
  int get simRight => _i('simRight');
  int get simWrong => _i('simWrong');
  double? get repeatRateAll => _d('repeatRateAll');
  double? get repeatRateFirst => _d('repeatRateFirst');
  double? get repeatRateLast => _d('repeatRateLast');

  Map<String, dynamic> get _hw =>
      Map<String, dynamic>.from((j['homework'] as Map?) ?? const {});
  int get hwCount => (_hw['count'] as num?)?.toInt() ?? 0;
  int get hwSubmitted => (_hw['submitted'] as num?)?.toInt() ?? 0;
  int get hwExpected => (_hw['expected'] as num?)?.toInt() ?? 0;
  int? get hwPct => (_hw['pct'] as num?)?.toInt();

  int get surveyCount => _i('surveyCount');

  List<SurveySummary> get surveys => [
    for (final e in (j['surveys'] as List?) ?? const [])
      SurveySummary(Map<String, dynamic>.from(e as Map)),
  ];

  List<(String role, String text, int satisfaction)> get quotes => [
    for (final e in (j['quotes'] as List?) ?? const [])
      (
        (e as Map)['role'] as String? ?? 'student',
        e['text'] as String? ?? '',
        (e['satisfaction'] as num?)?.toInt() ?? 0,
      ),
  ];

  List<WeekStats> get series => [
    for (final e in (j['series'] as List?) ?? const [])
      WeekStats(Map<String, dynamic>.from(e as Map)),
  ];
}

class SurveySummary {
  SurveySummary(this.j);
  final Map<String, dynamic> j;
  String get role => j['role'] as String? ?? 'student';
  int get count => (j['count'] as num?)?.toInt() ?? 0;
  double? get satisfactionAvg => (j['satisfactionAvg'] as num?)?.toDouble();
  int? get wantAgainPct => (j['wantAgainPct'] as num?)?.toInt();
  double? get helpedAvg => (j['helpedAvg'] as num?)?.toDouble();
}

class WeekStats {
  WeekStats(this.j);
  final Map<String, dynamic> j;
  String get week => j['week'] as String? ?? '';
  int _i(String k) => (j[k] as num?)?.toInt() ?? 0;
  int get active => _i('active');
  int get opens => _i('opens');
  int get added => _i('added');
  int get reviewed => _i('reviewed');
  int get simRight => _i('simRight');
  int get simWrong => _i('simWrong');

  /// 이번 주 같은 유형 재오답률(%). 푼 문제가 5개 미만이면 null.
  double? get repeatRate {
    final t = simRight + simWrong;
    return t >= 5 ? simWrong * 100 / t : null;
  }
}
