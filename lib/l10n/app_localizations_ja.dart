// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '間違いノート';

  @override
  String get askSubjectTitle => 'どの科目に保存しますか？';

  @override
  String get savedPickSubjectLater => '保存しました。科目はあとで「未整理」から選べます。';

  @override
  String savedToFolder(String folder) {
    return '「$folder」に保存しました。';
  }

  @override
  String get savedUnsorted => '保存しました。今は「未整理」にあります。';

  @override
  String get savedAiOrganizing => '保存しました。AIが学年・科目を判定して整理しています…';

  @override
  String organizedToFolder(String folder) {
    return '「$folder」に整理しました。';
  }

  @override
  String organizeFailed(String error) {
    return '整理できませんでした：$error';
  }

  @override
  String get planPremiumInUse => 'プレミアム利用中';

  @override
  String get planFreeSwitch => '無料版、プレミアムに切り替える';

  @override
  String get planPremium => 'プレミアム';

  @override
  String get planFree => '無料';

  @override
  String get myFolders => 'マイフォルダ';

  @override
  String get takePhoto => '問題を撮る';

  @override
  String folderCreated(String folder) {
    return '「$folder」フォルダを作りました。';
  }

  @override
  String get levelOther => 'その他';

  @override
  String get emptyHome => 'まだ保存した問題はありません。\n下のカメラで間違えた問題を撮ってみましょう。';

  @override
  String get unsortedNoSubject => '科目未設定の問題';

  @override
  String get unsortedForAi => 'AIが分類する問題';

  @override
  String get unsortedAiPending => '保存済み・AI接続後に自動分類';

  @override
  String get organizing => '整理中';

  @override
  String get unsorted => '未整理';

  @override
  String get newSubjectFolder => '新しい科目フォルダ';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => '端末の設定に合わせる';

  @override
  String get aiNotConnected => 'AIサーバーにまだ接続されていません。';

  @override
  String get organizeError => '整理できませんでした。';

  @override
  String get explainError => '解説を作れませんでした。';

  @override
  String get cannotOpenPhoto => '写真を開けません。';

  @override
  String get saveToNoteTitle => '間違いノートに保存しますか？';

  @override
  String saveAttachTitle(String label) {
    return 'この部分を$labelとして保存しますか？';
  }

  @override
  String get saveToNoteBody => '枠内の問題を保存します。\n範囲が合わないときは「範囲を調整」を押して角を動かしてください。';

  @override
  String saveAttachBody(String label) {
    return '枠内の$labelをこの問題に添付します。\n範囲が合わないときは「範囲を調整」を押して角を動かしてください。';
  }

  @override
  String get retake => '撮り直す';

  @override
  String get adjustRange => '範囲を調整';

  @override
  String get save => '保存';

  @override
  String saveFailed(String error) {
    return '保存できませんでした：$error';
  }

  @override
  String detectFailed(String error) {
    return '問題を見つけられませんでした：$error';
  }

  @override
  String get recognizeTitle => '問題の認識';

  @override
  String get saving => '保存中…';

  @override
  String get detecting => '問題を探しています…';

  @override
  String cameraOpenFailed(String error) {
    return 'カメラを開けません：$error';
  }

  @override
  String captureFailed(String error) {
    return '撮影できませんでした：$error';
  }

  @override
  String get cameraHint => '問題を枠に合わせてください・無音撮影';

  @override
  String get pickFromGallery => 'アルバムから選ぶ';

  @override
  String get closeCamera => '閉じる';

  @override
  String get flash => 'ライト';

  @override
  String planCurrent(String plan) {
    return '現在は$plan版です';
  }

  @override
  String get planFreeLine1 => '撮った問題をどの科目に保存するか聞きます';

  @override
  String get planFreeLine2 => '正解・解説は本や解答を自分で撮って添付します';

  @override
  String get planPremiumTitle => 'プレミアム（AI）';

  @override
  String get planPremiumLine1 => 'AIが学年・科目フォルダに自動で整理します';

  @override
  String get planPremiumLine2 => '問題をきれいな文字で書き直します';

  @override
  String get planPremiumLine3 => '［正解］・［解説］を押すとAIが解き方を書きます';

  @override
  String get inUse => '利用中';

  @override
  String get moveToWhichFolder => 'どのフォルダに移しますか？';

  @override
  String get currentFolder => '現在のフォルダ';

  @override
  String get newFolder => '新しいフォルダ';

  @override
  String get newFolderTitle => '新しいフォルダ';

  @override
  String get levelFieldLabel => '学年または試験（空欄でもOK）';

  @override
  String get levelFieldHint => '例：高1、英検2級';

  @override
  String get subjectFieldLabel => '科目';

  @override
  String get subjectFieldHint => '例：数学';

  @override
  String get cancel => 'キャンセル';

  @override
  String get create => '作成';

  @override
  String get myLevelDefault => 'マイ科目';

  @override
  String get answer => '正解';

  @override
  String get explanation => '解説';

  @override
  String noPhotoYetTitle(String label) {
    return '$labelの写真がまだありません';
  }

  @override
  String noPhotoYetBody(String label) {
    return '本や解答の$labelを撮って、この問題に添付しますか？';
  }

  @override
  String get later => 'あとで';

  @override
  String shootLabel(String label) {
    return '$labelを撮る';
  }

  @override
  String movedToFolder(String folder) {
    return '「$folder」に移しました。';
  }

  @override
  String get hideOriginal => '元の写真を閉じる';

  @override
  String get showOriginal => '元の写真を見る';

  @override
  String get shootAnswerPhoto => '正解の写真を撮る';

  @override
  String get reshootAnswerPhoto => '正解の写真を撮り直す';

  @override
  String get shootExplainPhoto => '解説の写真を撮る';

  @override
  String get reshootExplainPhoto => '解説の写真を撮り直す';

  @override
  String get reorganizeAi => 'AIでもう一度整理';

  @override
  String get usesOneCredit => '利用券を1回使います';

  @override
  String get moveToOtherFolder => '別のフォルダに移す';

  @override
  String get deleteProblem => 'この問題を削除';

  @override
  String get deleteConfirmTitle => 'この問題を削除しますか？';

  @override
  String get deleteConfirmBody => '削除した問題は元に戻せません。';

  @override
  String get delete => '削除';

  @override
  String get deleted => '問題を削除しました。';

  @override
  String get organizeAllAi => 'すべてAIで整理';

  @override
  String get emptyFolder => 'まだ問題がありません。\n問題を撮ってこの科目を選ぶとここにたまります。';

  @override
  String get deleteEmptyFolder => '空のフォルダを削除';

  @override
  String get writingSolution => '解き方を書いています…';

  @override
  String get more => 'その他';

  @override
  String get aiTranscribing => 'AIが問題をきれいに書き写しています…';

  @override
  String get organizeWithAi => 'AIで整理';

  @override
  String get pickSubject => '科目を選ぶ';

  @override
  String get notConfident => '写真がぼやけているか切れているため、AIは確信が持てませんでした。';

  @override
  String get noExplanationYet => '解説はまだありません。';

  @override
  String problemCount(int count) {
    return '$count問';
  }

  @override
  String planFreeLimitLine(int count) {
    return '1日$count問まで登録';
  }

  @override
  String buyMonthly(String price) {
    return '月額 $price';
  }

  @override
  String buyYearly(String price) {
    return '年額 $price';
  }

  @override
  String get yearlySave => 'いちばんお得';

  @override
  String get priceMonthlyDefault => '₩4,900';

  @override
  String get priceYearlyDefault => '₩39,000';

  @override
  String get subscriptionNote =>
      'Google Play でいつでも解約できます。解約しても、支払い済みの期間が終わるまでプレミアムを使えます。';

  @override
  String get restorePurchase => '購入済みの方（復元）';

  @override
  String get manageSubscription => 'サブスクの管理・解約（Google Play）';

  @override
  String get testPremiumSwitch => 'テスト用：支払いなしでプレミアムをオン';

  @override
  String get freeLimitTitle => '今日の無料登録を使い切りました';

  @override
  String freeLimitBody(int count) {
    return '無料版は1日$count問まで登録できます。明日また登録するか、プレミアムで無制限に登録しましょう。';
  }

  @override
  String get seePremium => 'プレミアムを見る';

  @override
  String get billingNotReady =>
      '現在お支払いできません。Google Play からインストールしたアプリか、インターネットに接続しているか確認してください。';

  @override
  String billingFailed(String error) {
    return 'お支払いできませんでした。$error';
  }

  @override
  String get billingPending => 'お支払いを処理中です。完了するとプレミアムになります。';

  @override
  String get billingThanks => 'プレミアムが始まりました。ありがとうございます！';

  @override
  String get billingRestored => 'プレミアムを復元しました。';

  @override
  String get billingNothingToRestore => 'この Google アカウントにはプレミアムの購読がありません。';

  @override
  String planPremiumMonthlyLine(int count) {
    return '1か月$count問まで登録';
  }

  @override
  String get monthlyLimitTitle => '今月の登録上限に達しました';

  @override
  String monthlyLimitBody(int count) {
    return 'プレミアムは1か月$count問まで登録できます。来月1日にリセットされます。';
  }

  @override
  String get similarButton => '類題';

  @override
  String get similarTitle => '類題を解く';

  @override
  String get similarMaking => 'AIが似た問題を3つ作っています…';

  @override
  String get similarMakingEasy => 'AIがやさしい問題を2つ作っています…';

  @override
  String get similarError => '類題を作れませんでした。';

  @override
  String get similarOriginal => '間違えた問題';

  @override
  String get similarKindTwin => '数字だけ変えた問題';

  @override
  String get similarKindVariant => '条件を変えた問題';

  @override
  String get similarKindHarder => '一段階むずかしい問題';

  @override
  String get similarKindEasier => 'やさしい問題';

  @override
  String get similarShowAnswer => '正解を見る';

  @override
  String get similarIGotIt => '正解した';

  @override
  String get similarIMissed => '間違えた';

  @override
  String get similarCorrect => '正解！';

  @override
  String get similarWrong => 'おしい！解説を読んでみよう。';

  @override
  String get similarAllCorrect => '全問正解！この考え方はもう大丈夫。';

  @override
  String get similarSomeWrong => 'また間違えた問題があります。やさしい問題2つで確認しよう。';

  @override
  String get similarMoreEasy => 'やさしい問題を2つ解く';

  @override
  String get similarFinished => '最後まで解きました。解説をもう一度読んで、元の問題を解き直そう。';

  @override
  String get similarRestart => '最初から解き直す';

  @override
  String get similarRetry => 'もう一度';

  @override
  String get similarPremiumTitle => '類題はプレミアム機能です';

  @override
  String get similarPremiumBody =>
      '間違えた問題ごとにAIが類題を3つ作ります。また間違えたら、やさしい問題をさらに2つ。';

  @override
  String get similarSeePlans => 'プランを見る';

  @override
  String get similarNeedsAi =>
      'AIで整理した問題だけ類題を作れます。…メニューの「AIでもう一度整理」を先に押してください。';

  @override
  String get planPremiumLine4 => '間違えた問題ごとにAI類題3つ（また間違えたらやさしい問題2つ）';
}
