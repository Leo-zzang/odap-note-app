import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ai_service.dart';
import 'lang.dart';
import 'plan.dart';

/// 구글 플레이 정기결제(구독).
///
/// 플레이 콘솔에 만들 구독 상품 ID (README의 "결제 설정" 참고):
/// - [monthlyId] 월 4,900원
/// - [yearlyId]  연 39,000원
///
/// 화면에 보이는 가격은 플레이 스토어가 알려주는 값을 그대로 써요
/// (나라·통화에 맞게 자동으로 바뀌어요).
class Billing {
  Billing._();
  static final instance = Billing._();

  static const monthlyId = 'premium_monthly';
  static const yearlyId = 'premium_yearly';
  static const ids = {monthlyId, yearlyId};
  static const packageName = 'com.odapnote.odap_note';

  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  /// 플레이 스토어에 연결됐는지 (구글 플레이가 없는 폰이면 false).
  bool storeAvailable = false;

  /// 플레이 스토어에서 받아온 상품 (id → 상품). 상품 등록 전이면 비어 있어요.
  final products = ValueNotifier<Map<String, ProductDetails>>({});

  /// 결제 창이 떠 있거나 처리 중이면 true.
  final busy = ValueNotifier<bool>(false);

  /// 결제 결과를 화면에 알려줘요 (스낵바용 문장).
  final message = ValueNotifier<String?>(null);

  /// main()에서 한 번 불러요. 실패해도 앱은 그대로 써요.
  Future<void> init() async {
    if (!Platform.isAndroid) return;
    try {
      storeAvailable = await _iap.isAvailable();
      if (!storeAvailable) return;
      _sub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => busy.value = false,
      );
      try {
        Plan.country = (await _iap.countryCode()).toUpperCase();
      } catch (_) {}
      await loadProducts();
      await refreshSubscription();
    } catch (e) {
      debugPrint('Billing init failed: $e');
    }
  }

  void dispose() => _sub?.cancel();

  Future<void> loadProducts() async {
    if (!storeAvailable) return;
    final res = await _iap.queryProductDetails(ids);
    final map = <String, ProductDetails>{};
    for (final p in res.productDetails) {
      // 한 구독에 기본 요금제와 할인(혜택)이 함께 오면 기본 요금제를 써요.
      final current = map[p.id];
      if (current == null || (_isBasePlan(p) && !_isBasePlan(current))) {
        map[p.id] = p;
      }
    }
    products.value = map;
  }

  bool _isBasePlan(ProductDetails p) {
    if (p is! GooglePlayProductDetails) return true;
    final i = p.subscriptionIndex;
    final offers = p.productDetails.subscriptionOfferDetails;
    if (i == null || offers == null) return true;
    return offers[i].offerId == null;
  }

  /// 지금 구독 중인지 플레이 스토어에 물어봐서 요금제에 반영해요.
  /// 구독이 끝났거나 취소되어 기간이 지나면 무료로 돌아가요.
  /// 인터넷이 없어 확인을 못 하면 마지막 상태를 그대로 둬요.
  Future<void> refreshSubscription() async {
    if (!storeAvailable) return;
    final android =
        _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final res = await android.queryPastPurchases();
    if (res.error != null) return;
    final active = res.pastPurchases.where(
      (p) =>
          ids.contains(p.productID) &&
          p.billingClientPurchase.purchaseState == PurchaseStateWrapper.purchased,
    );
    await Plan.instance.setSubscribed(active.isNotEmpty);
    for (final p in active) {
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
      unawaited(_tellServer(p));
    }
  }

  /// 구독 시작. 결과는 [_onPurchases]로 와요.
  Future<void> buy(String productId) async {
    final t = AppLang.t;
    final p = products.value[productId];
    if (p == null) {
      message.value = t.billingNotReady;
      return;
    }
    busy.value = true;
    try {
      final param = p is GooglePlayProductDetails
          ? GooglePlayPurchaseParam(productDetails: p, offerToken: p.offerToken)
          : PurchaseParam(productDetails: p);
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) busy.value = false;
    } catch (e) {
      busy.value = false;
      message.value = t.billingFailed('$e');
    }
  }

  /// 다른 폰에서 산 구독이나, 앱을 지웠다 다시 깔았을 때 되살리기.
  Future<void> restore() async {
    final t = AppLang.t;
    if (!storeAvailable) {
      message.value = t.billingNotReady;
      return;
    }
    busy.value = true;
    try {
      await refreshSubscription();
      message.value =
          Plan.instance.subscribed ? t.billingRestored : t.billingNothingToRestore;
    } finally {
      busy.value = false;
    }
  }

  /// 구독 해지·결제 수단 변경은 구글 플레이의 "정기 결제" 화면에서 해요.
  Future<void> openManage() async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions?package=$packageName',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    final t = AppLang.t;
    for (final p in list) {
      if (!ids.contains(p.productID)) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          busy.value = true;
          message.value = t.billingPending;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await Plan.instance.setSubscribed(true);
          unawaited(_tellServer(p));
          busy.value = false;
          if (p.status == PurchaseStatus.purchased) {
            message.value = t.billingThanks;
          }
        case PurchaseStatus.error:
          busy.value = false;
          message.value = t.billingFailed(p.error?.message ?? '');
        case PurchaseStatus.canceled:
          busy.value = false;
      }
      // 구글 플레이는 3일 안에 "확인(acknowledge)"하지 않으면 결제를 자동 환불해요.
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  /// 서버에 구독 영수증을 보내요. 서버가 구글에 직접 확인한 뒤
  /// 이 사용자의 AI 해설을 이용권 차감 없이(무제한) 열어줘요.
  Future<void> _tellServer(PurchaseDetails p) async {
    if (!AiService.instance.available) return;
    try {
      await FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable('verifySubscription')
          .call<Map<String, dynamic>>({
            'productId': p.productID,
            'purchaseToken': p.verificationData.serverVerificationData,
            'lang': AppLang.code,
          });
    } catch (e) {
      // 서버 설정 전이거나 인터넷이 없으면 다음에 앱을 켤 때 다시 보내요.
      debugPrint('verifySubscription failed: $e');
    }
  }
}
