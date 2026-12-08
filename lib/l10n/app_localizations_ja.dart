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

  @override
  String get classButton => 'クラス';

  @override
  String get classNeedsInternet => 'インターネット接続が必要です。';

  @override
  String get classError => '処理できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get classTabStudent => '生徒';

  @override
  String get classTabTeacher => '先生モード';

  @override
  String get joinClassIntro =>
      '先生からもらった6桁のコードを入れるとクラスに参加できます。先生が見られるのは、あなたが選んで共有した問題だけです。';

  @override
  String get joinClassButton => 'コードで参加する';

  @override
  String get joinCodeLabel => 'クラスコード(6桁の数字)';

  @override
  String get myNameLabel => '名前(先生に表示されます)';

  @override
  String get join => '参加';

  @override
  String joinedClass(String name) {
    return '「$name」に参加しました。問題の … メニューから「先生に共有」を押してください。';
  }

  @override
  String get myClassesTitle => '参加中のクラス';

  @override
  String get noJoinedClass => 'まだ参加しているクラスはありません。';

  @override
  String teacherOf(String name) {
    return '$name 先生';
  }

  @override
  String get leaveClass => 'クラスを抜ける';

  @override
  String leaveClassConfirm(String name) {
    return '「$name」を抜けますか?このクラスの先生はあなたの問題を見られなくなります。';
  }

  @override
  String sharedCount(int count) {
    return '先生に共有した問題 $count問';
  }

  @override
  String get teacherIntro =>
      'クラスを作ると6桁のコードができます。生徒にコードを伝えると、共有された問題と復習状況を見てコメントできます。';

  @override
  String get createClass => '新しいクラスを作る';

  @override
  String get classNameLabel => 'クラス名(例: 中2 数学 Aクラス)';

  @override
  String get teacherNameLabel => '先生の名前(生徒に表示されます)';

  @override
  String classCreated(String name, String code) {
    return '「$name」を作りました。コード: $code';
  }

  @override
  String get myTeacherClasses => '作ったクラス';

  @override
  String get noTeacherClass => 'まだクラスを作っていません。';

  @override
  String studentCount(int count) {
    return '生徒 $count人';
  }

  @override
  String classCodeLine(String code) {
    return 'コード $code';
  }

  @override
  String get classCodeTitle => 'クラスコード';

  @override
  String get copyCode => 'コードをコピー';

  @override
  String get codeCopied => 'コードをコピーしました。生徒に送ってください。';

  @override
  String get shareCodeHint => '生徒はホーム画面の[クラス] → 生徒 → コードで参加する からこのコードを入れます。';

  @override
  String get noStudentsYet => 'まだ生徒がいません。上のコードを生徒に伝えてください。';

  @override
  String studentStats(int shared, int reviewed) {
    return '共有 $shared · 復習済み $reviewed';
  }

  @override
  String neglectedCount(int count) {
    return '放置 $count';
  }

  @override
  String get deleteClass => 'クラスを削除';

  @override
  String deleteClassConfirm(String name) {
    return '「$name」を削除しますか?生徒はクラスから外れ、コードは使えなくなります。';
  }

  @override
  String get removeStudent => 'クラスから外す';

  @override
  String removeStudentConfirm(String name) {
    return '$nameさんをクラスから外しますか?';
  }

  @override
  String get filterAll => 'すべて';

  @override
  String get filterNotReviewed => '未復習';

  @override
  String get filterNeglected => '放置';

  @override
  String get filterReviewed => '復習済み';

  @override
  String get noSharedNotes => '該当する共有問題はありません。';

  @override
  String get statusNeglected => '放置(2週間以上復習なし)';

  @override
  String similarProgress(int correct, int total) {
    return '類題 $total問中 $correct問正解';
  }

  @override
  String get commentHint => 'コメントを書く';

  @override
  String get send => '送信';

  @override
  String get deleteComment => 'コメントを削除';

  @override
  String get teacherComment => '先生のコメント';

  @override
  String savedOn(String date) {
    return '$date 保存';
  }

  @override
  String get shareWithTeacher => '先生に共有';

  @override
  String get stopSharing => '先生への共有をやめる';

  @override
  String get sharedDone => '先生に共有しました。';

  @override
  String get stopSharingDone => '共有をやめました。';

  @override
  String get sharedBadge => '先生に共有中';

  @override
  String get markReviewed => '復習済みにする';

  @override
  String get unmarkReviewed => '復習済みを取り消す';

  @override
  String get markedReviewed => '復習済みにしました。';

  @override
  String get refresh => '更新';

  @override
  String get classSubjectLabel => '教科(例: 数学、英語)';

  @override
  String get classSubjectHelp =>
      '教科を入れると、生徒が共有した問題のうちその教科だけが表示されます。空欄ならすべての教科です。';

  @override
  String get allSubjects => 'すべての教科';

  @override
  String subjectLine(String subject) {
    return '教科: $subject · 共有された$subjectの問題だけが表示されます。';
  }

  @override
  String get subjectLineAll => '教科: すべて · 共有された問題がすべて表示されます。';

  @override
  String sharedTo(String names) {
    return '$namesに共有しました。';
  }

  @override
  String get roleQuestion => 'どのように使いますか?';

  @override
  String get roleStudent => '生徒';

  @override
  String get roleStudentDesc => '間違えた問題を集め、先生のクラスに参加して宿題を出します';

  @override
  String get roleTeacher => '先生';

  @override
  String get roleTeacherDesc => 'クラスを作り、生徒の間違いを見て、宿題を出して確認します(有料)';

  @override
  String get roleParent => '保護者';

  @override
  String get roleParentDesc => 'お子さまの間違いと復習状況を見ます(有料)';

  @override
  String get roleChangeLater => 'あとで左上の言語ボタンから変更できます。';

  @override
  String get roleChange => '役割を変更(生徒・先生・保護者)';

  @override
  String roleNow(String role) {
    return '現在: $role';
  }

  @override
  String get teacherHomeButton => 'マイクラス';

  @override
  String get parentHomeButton => '子どもの間違いノート';

  @override
  String get teacherPaidTitle => '先生モードは有料です';

  @override
  String get teacherPaidBody => 'プレミアムでクラスを作り、生徒の間違いと宿題を確認できます。';

  @override
  String get parentPaidTitle => '保護者機能は有料です';

  @override
  String get parentPaidBody => 'プレミアムでお子さまの間違いと復習状況を見られます。';

  @override
  String get parentLinkTitle => '保護者と連携';

  @override
  String get parentLinkIntro =>
      '保護者がアプリにコードを入れると、あなたの間違いと復習状況を見られます。コードは24時間以内に1回だけ使えます。';

  @override
  String get makeParentCode => '保護者用コードを作る';

  @override
  String get parentCodeHint => '保護者アプリの 保護者 → 子どもの間違いノート → 子どもと連携 で入力します。';

  @override
  String parentsLinked(int count) {
    return '保護者 $count人と連携中です。';
  }

  @override
  String get unlinkParents => '保護者との連携を解除';

  @override
  String get unlinkParentsConfirm => '保護者との連携をすべて解除しますか?保護者はあなたの問題を見られなくなります。';

  @override
  String get parentIntro =>
      'お子さまのアプリの[クラス] → 保護者と連携 で作った6桁のコードを入れると、間違いと復習状況が見られます。';

  @override
  String get linkChild => '子どもと連携';

  @override
  String get parentCodeLabel => '連携コード(6桁の数字)';

  @override
  String get childNameLabel => 'お子さまの名前';

  @override
  String linkedChild(String name) {
    return '$nameと連携しました。';
  }

  @override
  String get noChildren => 'まだ連携したお子さまはいません。';

  @override
  String childStats(int total, int reviewed) {
    return '間違い $total · 復習済み $reviewed';
  }

  @override
  String thisWeek(int count) {
    return '今週 $count問';
  }

  @override
  String get unlinkChild => '連携を解除';

  @override
  String unlinkChildConfirm(String name) {
    return '$nameとの連携を解除しますか?';
  }

  @override
  String get homeworkTitle => '宿題';

  @override
  String get myHomework => '私の宿題';

  @override
  String get addHomework => '宿題を出す';

  @override
  String get hwAdded => '宿題を出しました。生徒のアプリに表示されます。';

  @override
  String get hwTitleLabel => 'タイトル';

  @override
  String get hwBodyLabel => '内容(例: 教材32~35ページを解く)';

  @override
  String get hwNoDue => '締め切りなし';

  @override
  String get hwPickDue => '締め切り';

  @override
  String dueOn(String date) {
    return '$dateまで';
  }

  @override
  String hwSubmitted(int done, int total) {
    return '提出 $done/$total人';
  }

  @override
  String get noHomework => 'まだ宿題はありません。';

  @override
  String get deleteHomework => '宿題を削除';

  @override
  String hwDeleteConfirm(String title) {
    return '「$title」を削除しますか?生徒が出した写真も削除されます。';
  }

  @override
  String get hwNotSubmitted => '未提出';

  @override
  String get hwDone => '提出済み';

  @override
  String hwSubmittedAt(String date) {
    return '$date 提出';
  }

  @override
  String get hwLate => '遅れて提出';

  @override
  String get hwOverdue => '締め切り超過';

  @override
  String get hwChecked => '確認済み';

  @override
  String get hwCheck => '確認しました';

  @override
  String get hwStudentChecked => '先生が確認しました';

  @override
  String hwPhotoCount(int count) {
    return '写真 $count枚';
  }

  @override
  String get hwSubmit => '写真を撮って提出';

  @override
  String get hwResubmit => '撮り直して再提出';

  @override
  String get hwAddPhoto => '写真を追加';

  @override
  String get hwSend => '提出する';

  @override
  String get hwSubmittedDone => '宿題を提出しました。';

  @override
  String get payIntroTitle => '無料とプレミアム';

  @override
  String get payIntroFree => '無料でできること';

  @override
  String get payIntroFreeClass => '先生のクラスに参加して問題共有・宿題提出';

  @override
  String payIntroPremium(String monthly, String yearly) {
    return 'プレミアム(月 $monthly・年 $yearly)';
  }

  @override
  String get payIntroTeacherParent => '先生モード(クラス・宿題)、保護者機能(子どもの間違いを見る)';

  @override
  String get payHowTitle => '支払い方法(Google Play)';

  @override
  String get payHowCard => 'Google Playに登録したカード';

  @override
  String get payHowGiftCard => 'Google Playギフトカード(コンビニで買えます)';

  @override
  String get payHowPhone => 'キャリア決済(携帯料金と合算、対応地域のみ)';

  @override
  String get payHowParent => '保護者が管理するアカウント(ファミリーリンク)なら、購入時に保護者へ承認リクエストが届きます';

  @override
  String get payHowCancel => '定期購入はGoogle Playでいつでも解約できます';

  @override
  String get classServerNotReady => 'クラス機能のサーバーがまだ準備できていません。サーバー更新後に使えます。';

  @override
  String get consentAgeTitle => '14歳以上ですか？';

  @override
  String get consentAgeBody =>
      '14歳未満の場合、AI機能とクラス機能を使う前に保護者の同意が必要です。写真の撮影やフォルダ整理はすぐに使えます。';

  @override
  String get consentOver14 => '14歳以上です';

  @override
  String get consentUnder14 => '14歳未満です';

  @override
  String get consentGuardianTitle => '保護者の方へ';

  @override
  String get consentGuardianLead =>
      'お子さまがこのアプリを使うには保護者の方の同意が必要です。以下をお読みのうえ、保護者ご本人が同意してください。';

  @override
  String get consentItemDevice => '撮った写真とノートはスマートフォンの中だけに保存されます。';

  @override
  String get consentItemAi =>
      'AI整理・解説・類似問題：問題の写真と文章がソウルのサーバーを経由してAI企業（Anthropic、米国）に送られ、処理後はサーバーに残しません。';

  @override
  String get consentItemClass =>
      'クラス・保護者連携：クラスで使う名前（ニックネーム可）と、お子さまが選んだ問題・宿題の写真がサーバーに保存され、そのクラスの先生と連携した保護者だけが見られます。';

  @override
  String get consentItemStats =>
      '利用統計：アプリを開いた回数などの数字だけを集めます（問題の内容・写真・名前は含みません）。メニューでオフにできます。';

  @override
  String get consentItemNoAds => '広告や追跡はなく、メール・電話番号・位置情報は集めません。';

  @override
  String get consentReadPolicy => 'プライバシーポリシー全文を見る';

  @override
  String get consentCheck => '私はこの生徒の保護者（法定代理人）であり、上記の内容とプライバシーポリシーに同意します。';

  @override
  String get consentAgree => '保護者として同意する';

  @override
  String get consentSkip => 'あとで\n（AI・クラスなしで使う）';

  @override
  String get consentNeeded => '保護者の同意が必要です。左上の言語ボタン › 保護者の同意 から行えます。';

  @override
  String get consentMenu => '保護者の同意（14歳未満）';

  @override
  String get consentStatusNone => 'まだ同意していません';

  @override
  String get consentStatusOver14 => '14歳以上';

  @override
  String get consentStatusAgreed => '保護者が同意済み';

  @override
  String consentAgreedOn(String date) {
    return '保護者が$dateに同意しました。';
  }

  @override
  String get consentWithdraw => '同意を撤回する';

  @override
  String get consentWithdrawBody =>
      '撤回するとAI機能とクラス・保護者連携機能は使えません。サーバーの情報は、クラスを退出・共有を削除するか、プライバシーポリシーの連絡先に削除を依頼してください。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';
}
