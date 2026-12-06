import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('ja'),
    Locale('ko'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'오답노트'**
  String get appTitle;

  /// No description provided for @askSubjectTitle.
  ///
  /// In ko, this message translates to:
  /// **'어느 과목에 저장할까요?'**
  String get askSubjectTitle;

  /// No description provided for @savedPickSubjectLater.
  ///
  /// In ko, this message translates to:
  /// **'저장했어요. 과목은 나중에 \"정리 전\"에서 정할 수 있어요.'**
  String get savedPickSubjectLater;

  /// No description provided for @savedToFolder.
  ///
  /// In ko, this message translates to:
  /// **'\"{folder}\" 폴더에 저장했어요.'**
  String savedToFolder(String folder);

  /// No description provided for @savedUnsorted.
  ///
  /// In ko, this message translates to:
  /// **'저장했어요. 지금은 \"정리 전\"에 있어요.'**
  String get savedUnsorted;

  /// No description provided for @savedAiOrganizing.
  ///
  /// In ko, this message translates to:
  /// **'저장했어요. AI가 학년·과목을 찾아 정리하는 중이에요…'**
  String get savedAiOrganizing;

  /// No description provided for @organizedToFolder.
  ///
  /// In ko, this message translates to:
  /// **'\"{folder}\" 폴더에 정리했어요.'**
  String organizedToFolder(String folder);

  /// No description provided for @organizeFailed.
  ///
  /// In ko, this message translates to:
  /// **'정리하지 못했어요: {error}'**
  String organizeFailed(String error);

  /// No description provided for @planPremiumInUse.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 사용 중'**
  String get planPremiumInUse;

  /// No description provided for @planFreeSwitch.
  ///
  /// In ko, this message translates to:
  /// **'무료 버전, 프리미엄으로 바꾸기'**
  String get planFreeSwitch;

  /// No description provided for @planPremium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄'**
  String get planPremium;

  /// No description provided for @planFree.
  ///
  /// In ko, this message translates to:
  /// **'무료'**
  String get planFree;

  /// No description provided for @myFolders.
  ///
  /// In ko, this message translates to:
  /// **'내 오답 폴더'**
  String get myFolders;

  /// No description provided for @takePhoto.
  ///
  /// In ko, this message translates to:
  /// **'문제 찍기'**
  String get takePhoto;

  /// No description provided for @folderCreated.
  ///
  /// In ko, this message translates to:
  /// **'\"{folder}\" 폴더를 만들었어요.'**
  String folderCreated(String folder);

  /// No description provided for @levelOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get levelOther;

  /// No description provided for @emptyHome.
  ///
  /// In ko, this message translates to:
  /// **'아직 저장한 문제가 없어요.\n아래 카메라로 틀린 문제를 찍어 보세요.'**
  String get emptyHome;

  /// No description provided for @unsortedNoSubject.
  ///
  /// In ko, this message translates to:
  /// **'과목을 정하지 않은 문제'**
  String get unsortedNoSubject;

  /// No description provided for @unsortedForAi.
  ///
  /// In ko, this message translates to:
  /// **'AI가 분류할 문제'**
  String get unsortedForAi;

  /// No description provided for @unsortedAiPending.
  ///
  /// In ko, this message translates to:
  /// **'저장 완료 · AI 연결 후 자동 분류'**
  String get unsortedAiPending;

  /// No description provided for @organizing.
  ///
  /// In ko, this message translates to:
  /// **'정리 중'**
  String get organizing;

  /// No description provided for @unsorted.
  ///
  /// In ko, this message translates to:
  /// **'정리 전'**
  String get unsorted;

  /// No description provided for @newSubjectFolder.
  ///
  /// In ko, this message translates to:
  /// **'새 과목 폴더 만들기'**
  String get newSubjectFolder;

  /// No description provided for @language.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In ko, this message translates to:
  /// **'기기 설정 따르기'**
  String get systemLanguage;

  /// No description provided for @aiNotConnected.
  ///
  /// In ko, this message translates to:
  /// **'아직 AI 서버가 연결되지 않았어요.'**
  String get aiNotConnected;

  /// No description provided for @organizeError.
  ///
  /// In ko, this message translates to:
  /// **'정리하지 못했어요.'**
  String get organizeError;

  /// No description provided for @explainError.
  ///
  /// In ko, this message translates to:
  /// **'해설을 만들지 못했어요.'**
  String get explainError;

  /// No description provided for @cannotOpenPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진을 열 수 없어요.'**
  String get cannotOpenPhoto;

  /// No description provided for @saveToNoteTitle.
  ///
  /// In ko, this message translates to:
  /// **'오답노트에 저장할까요?'**
  String get saveToNoteTitle;

  /// No description provided for @saveAttachTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 부분을 {label}(으)로 저장할까요?'**
  String saveAttachTitle(String label);

  /// No description provided for @saveToNoteBody.
  ///
  /// In ko, this message translates to:
  /// **'사각형 안의 문제를 오답노트에 저장해요.\n범위가 맞지 않으면 \"범위 조정\"을 눌러 모서리를 움직여 주세요.'**
  String get saveToNoteBody;

  /// No description provided for @saveAttachBody.
  ///
  /// In ko, this message translates to:
  /// **'사각형 안의 {label}을(를) 이 문제에 붙여요.\n범위가 맞지 않으면 \"범위 조정\"을 눌러 모서리를 움직여 주세요.'**
  String saveAttachBody(String label);

  /// No description provided for @retake.
  ///
  /// In ko, this message translates to:
  /// **'다시 찍기'**
  String get retake;

  /// No description provided for @adjustRange.
  ///
  /// In ko, this message translates to:
  /// **'범위 조정'**
  String get adjustRange;

  /// No description provided for @save.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get save;

  /// No description provided for @saveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요: {error}'**
  String saveFailed(String error);

  /// No description provided for @detectFailed.
  ///
  /// In ko, this message translates to:
  /// **'문제를 찾지 못했어요: {error}'**
  String detectFailed(String error);

  /// No description provided for @recognizeTitle.
  ///
  /// In ko, this message translates to:
  /// **'문제 인식'**
  String get recognizeTitle;

  /// No description provided for @saving.
  ///
  /// In ko, this message translates to:
  /// **'저장하는 중…'**
  String get saving;

  /// No description provided for @detecting.
  ///
  /// In ko, this message translates to:
  /// **'문제를 찾는 중…'**
  String get detecting;

  /// No description provided for @cameraOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'카메라를 열 수 없어요: {error}'**
  String cameraOpenFailed(String error);

  /// No description provided for @captureFailed.
  ///
  /// In ko, this message translates to:
  /// **'찍지 못했어요: {error}'**
  String captureFailed(String error);

  /// No description provided for @cameraHint.
  ///
  /// In ko, this message translates to:
  /// **'문제를 테두리 안에 맞춰 주세요 · 무음 촬영'**
  String get cameraHint;

  /// No description provided for @pickFromGallery.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 고르기'**
  String get pickFromGallery;

  /// No description provided for @closeCamera.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get closeCamera;

  /// No description provided for @flash.
  ///
  /// In ko, this message translates to:
  /// **'플래시'**
  String get flash;

  /// No description provided for @planCurrent.
  ///
  /// In ko, this message translates to:
  /// **'지금은 {plan} 버전이에요'**
  String planCurrent(String plan);

  /// No description provided for @planFreeLine1.
  ///
  /// In ko, this message translates to:
  /// **'문제를 찍으면 어느 과목에 저장할지 물어봐요'**
  String get planFreeLine1;

  /// No description provided for @planFreeLine2.
  ///
  /// In ko, this message translates to:
  /// **'정답·해설은 책이나 답지를 직접 찍어서 붙여요'**
  String get planFreeLine2;

  /// No description provided for @planPremiumTitle.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 (AI)'**
  String get planPremiumTitle;

  /// No description provided for @planPremiumLine1.
  ///
  /// In ko, this message translates to:
  /// **'AI가 학년·과목 폴더를 알아서 정리해요'**
  String get planPremiumLine1;

  /// No description provided for @planPremiumLine2.
  ///
  /// In ko, this message translates to:
  /// **'문제를 깔끔한 글씨로 다시 써 줘요'**
  String get planPremiumLine2;

  /// No description provided for @planPremiumLine3.
  ///
  /// In ko, this message translates to:
  /// **'[정답]·[해설]을 누르면 AI가 풀이를 써 줘요'**
  String get planPremiumLine3;

  /// No description provided for @inUse.
  ///
  /// In ko, this message translates to:
  /// **'사용 중'**
  String get inUse;

  /// No description provided for @moveToWhichFolder.
  ///
  /// In ko, this message translates to:
  /// **'어느 폴더로 옮길까요?'**
  String get moveToWhichFolder;

  /// No description provided for @currentFolder.
  ///
  /// In ko, this message translates to:
  /// **'지금 폴더'**
  String get currentFolder;

  /// No description provided for @newFolder.
  ///
  /// In ko, this message translates to:
  /// **'새 폴더 만들기'**
  String get newFolder;

  /// No description provided for @newFolderTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 폴더'**
  String get newFolderTitle;

  /// No description provided for @levelFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'학년 또는 시험 (안 써도 돼요)'**
  String get levelFieldLabel;

  /// No description provided for @levelFieldHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 고1, 정보처리기사'**
  String get levelFieldHint;

  /// No description provided for @subjectFieldLabel.
  ///
  /// In ko, this message translates to:
  /// **'과목'**
  String get subjectFieldLabel;

  /// No description provided for @subjectFieldHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 영어'**
  String get subjectFieldHint;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In ko, this message translates to:
  /// **'만들기'**
  String get create;

  /// No description provided for @myLevelDefault.
  ///
  /// In ko, this message translates to:
  /// **'내 과목'**
  String get myLevelDefault;

  /// No description provided for @answer.
  ///
  /// In ko, this message translates to:
  /// **'정답'**
  String get answer;

  /// No description provided for @explanation.
  ///
  /// In ko, this message translates to:
  /// **'해설'**
  String get explanation;

  /// No description provided for @noPhotoYetTitle.
  ///
  /// In ko, this message translates to:
  /// **'{label} 사진이 아직 없어요'**
  String noPhotoYetTitle(String label);

  /// No description provided for @noPhotoYetBody.
  ///
  /// In ko, this message translates to:
  /// **'책이나 답지의 {label}을(를) 찍어서 이 문제에 붙일까요?'**
  String noPhotoYetBody(String label);

  /// No description provided for @later.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get later;

  /// No description provided for @shootLabel.
  ///
  /// In ko, this message translates to:
  /// **'{label} 찍기'**
  String shootLabel(String label);

  /// No description provided for @movedToFolder.
  ///
  /// In ko, this message translates to:
  /// **'\"{folder}\" 폴더로 옮겼어요.'**
  String movedToFolder(String folder);

  /// No description provided for @hideOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원본 사진 접기'**
  String get hideOriginal;

  /// No description provided for @showOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원본 사진 보기'**
  String get showOriginal;

  /// No description provided for @shootAnswerPhoto.
  ///
  /// In ko, this message translates to:
  /// **'정답 사진 찍기'**
  String get shootAnswerPhoto;

  /// No description provided for @reshootAnswerPhoto.
  ///
  /// In ko, this message translates to:
  /// **'정답 사진 다시 찍기'**
  String get reshootAnswerPhoto;

  /// No description provided for @shootExplainPhoto.
  ///
  /// In ko, this message translates to:
  /// **'해설 사진 찍기'**
  String get shootExplainPhoto;

  /// No description provided for @reshootExplainPhoto.
  ///
  /// In ko, this message translates to:
  /// **'해설 사진 다시 찍기'**
  String get reshootExplainPhoto;

  /// No description provided for @reorganizeAi.
  ///
  /// In ko, this message translates to:
  /// **'AI로 다시 정리하기'**
  String get reorganizeAi;

  /// No description provided for @usesOneCredit.
  ///
  /// In ko, this message translates to:
  /// **'이용권 1회를 써요'**
  String get usesOneCredit;

  /// No description provided for @moveToOtherFolder.
  ///
  /// In ko, this message translates to:
  /// **'다른 폴더로 옮기기'**
  String get moveToOtherFolder;

  /// No description provided for @deleteProblem.
  ///
  /// In ko, this message translates to:
  /// **'이 문제 지우기'**
  String get deleteProblem;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 문제를 지울까요?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In ko, this message translates to:
  /// **'지운 문제는 되돌릴 수 없어요.'**
  String get deleteConfirmBody;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In ko, this message translates to:
  /// **'문제를 지웠어요.'**
  String get deleted;

  /// No description provided for @organizeAllAi.
  ///
  /// In ko, this message translates to:
  /// **'모두 AI로 정리하기'**
  String get organizeAllAi;

  /// No description provided for @emptyFolder.
  ///
  /// In ko, this message translates to:
  /// **'아직 문제가 없어요.\n문제를 찍고 이 과목을 고르면 여기에 쌓여요.'**
  String get emptyFolder;

  /// No description provided for @deleteEmptyFolder.
  ///
  /// In ko, this message translates to:
  /// **'빈 폴더 지우기'**
  String get deleteEmptyFolder;

  /// No description provided for @writingSolution.
  ///
  /// In ko, this message translates to:
  /// **'풀이 쓰는 중…'**
  String get writingSolution;

  /// No description provided for @more.
  ///
  /// In ko, this message translates to:
  /// **'더 보기'**
  String get more;

  /// No description provided for @aiTranscribing.
  ///
  /// In ko, this message translates to:
  /// **'AI가 문제를 깔끔하게 옮기는 중이에요…'**
  String get aiTranscribing;

  /// No description provided for @organizeWithAi.
  ///
  /// In ko, this message translates to:
  /// **'AI로 정리하기'**
  String get organizeWithAi;

  /// No description provided for @pickSubject.
  ///
  /// In ko, this message translates to:
  /// **'과목 정하기'**
  String get pickSubject;

  /// No description provided for @notConfident.
  ///
  /// In ko, this message translates to:
  /// **'사진이 흐리거나 잘려서 AI가 확신하지 못했어요.'**
  String get notConfident;

  /// No description provided for @noExplanationYet.
  ///
  /// In ko, this message translates to:
  /// **'해설이 아직 없어요.'**
  String get noExplanationYet;

  /// No description provided for @problemCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}문제'**
  String problemCount(int count);

  /// No description provided for @planFreeLimitLine.
  ///
  /// In ko, this message translates to:
  /// **'하루 {count}장까지 문제 등록'**
  String planFreeLimitLine(int count);

  /// No description provided for @buyMonthly.
  ///
  /// In ko, this message translates to:
  /// **'1개월 {price}'**
  String buyMonthly(String price);

  /// No description provided for @buyYearly.
  ///
  /// In ko, this message translates to:
  /// **'1년 {price}'**
  String buyYearly(String price);

  /// No description provided for @yearlySave.
  ///
  /// In ko, this message translates to:
  /// **'가장 알뜰'**
  String get yearlySave;

  /// No description provided for @priceMonthlyDefault.
  ///
  /// In ko, this message translates to:
  /// **'4,900원'**
  String get priceMonthlyDefault;

  /// No description provided for @priceYearlyDefault.
  ///
  /// In ko, this message translates to:
  /// **'39,000원'**
  String get priceYearlyDefault;

  /// No description provided for @subscriptionNote.
  ///
  /// In ko, this message translates to:
  /// **'구독은 구글 플레이에서 언제든 해지할 수 있어요. 해지해도 결제한 기간이 끝날 때까지 프리미엄을 쓸 수 있어요.'**
  String get subscriptionNote;

  /// No description provided for @restorePurchase.
  ///
  /// In ko, this message translates to:
  /// **'이미 구독했어요 (구매 복원)'**
  String get restorePurchase;

  /// No description provided for @manageSubscription.
  ///
  /// In ko, this message translates to:
  /// **'구독 관리·해지 (구글 플레이)'**
  String get manageSubscription;

  /// No description provided for @testPremiumSwitch.
  ///
  /// In ko, this message translates to:
  /// **'테스트용: 결제 없이 프리미엄 켜기'**
  String get testPremiumSwitch;

  /// No description provided for @freeLimitTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 무료 등록을 다 썼어요'**
  String get freeLimitTitle;

  /// No description provided for @freeLimitBody.
  ///
  /// In ko, this message translates to:
  /// **'무료 버전은 하루 {count}장까지 등록할 수 있어요. 내일 다시 등록하거나, 프리미엄으로 무제한 등록해 보세요.'**
  String freeLimitBody(int count);

  /// No description provided for @seePremium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 보기'**
  String get seePremium;

  /// No description provided for @billingNotReady.
  ///
  /// In ko, this message translates to:
  /// **'지금은 결제할 수 없어요. 구글 플레이 스토어에서 받은 앱인지, 인터넷이 연결됐는지 확인해 주세요.'**
  String get billingNotReady;

  /// No description provided for @billingFailed.
  ///
  /// In ko, this message translates to:
  /// **'결제하지 못했어요. {error}'**
  String billingFailed(String error);

  /// No description provided for @billingPending.
  ///
  /// In ko, this message translates to:
  /// **'결제를 처리하고 있어요. 끝나면 프리미엄이 켜져요.'**
  String get billingPending;

  /// No description provided for @billingThanks.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄이 시작됐어요. 고마워요!'**
  String get billingThanks;

  /// No description provided for @billingRestored.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 구독을 되찾았어요.'**
  String get billingRestored;

  /// No description provided for @billingNothingToRestore.
  ///
  /// In ko, this message translates to:
  /// **'이 구글 계정에는 프리미엄 구독이 없어요.'**
  String get billingNothingToRestore;

  /// No description provided for @planPremiumMonthlyLine.
  ///
  /// In ko, this message translates to:
  /// **'한 달 {count}장까지 문제 등록'**
  String planPremiumMonthlyLine(int count);

  /// No description provided for @monthlyLimitTitle.
  ///
  /// In ko, this message translates to:
  /// **'이번 달 등록을 다 썼어요'**
  String get monthlyLimitTitle;

  /// No description provided for @monthlyLimitBody.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄은 한 달 {count}장까지 등록할 수 있어요. 다음 달 1일에 다시 채워져요.'**
  String monthlyLimitBody(int count);

  /// No description provided for @similarButton.
  ///
  /// In ko, this message translates to:
  /// **'유사문제'**
  String get similarButton;

  /// No description provided for @similarTitle.
  ///
  /// In ko, this message translates to:
  /// **'유사문제 풀기'**
  String get similarTitle;

  /// No description provided for @similarMaking.
  ///
  /// In ko, this message translates to:
  /// **'AI가 비슷한 문제 3개를 만들고 있어요…'**
  String get similarMaking;

  /// No description provided for @similarMakingEasy.
  ///
  /// In ko, this message translates to:
  /// **'AI가 쉬운 문제 2개를 만들고 있어요…'**
  String get similarMakingEasy;

  /// No description provided for @similarError.
  ///
  /// In ko, this message translates to:
  /// **'유사문제를 만들지 못했어요.'**
  String get similarError;

  /// No description provided for @similarOriginal.
  ///
  /// In ko, this message translates to:
  /// **'내가 틀린 문제'**
  String get similarOriginal;

  /// No description provided for @similarKindTwin.
  ///
  /// In ko, this message translates to:
  /// **'숫자만 바꾼 쌍둥이 문제'**
  String get similarKindTwin;

  /// No description provided for @similarKindVariant.
  ///
  /// In ko, this message translates to:
  /// **'조건을 바꾼 문제'**
  String get similarKindVariant;

  /// No description provided for @similarKindHarder.
  ///
  /// In ko, this message translates to:
  /// **'한 단계 어려운 문제'**
  String get similarKindHarder;

  /// No description provided for @similarKindEasier.
  ///
  /// In ko, this message translates to:
  /// **'쉬운 문제'**
  String get similarKindEasier;

  /// No description provided for @similarShowAnswer.
  ///
  /// In ko, this message translates to:
  /// **'정답 보기'**
  String get similarShowAnswer;

  /// No description provided for @similarIGotIt.
  ///
  /// In ko, this message translates to:
  /// **'맞았어요'**
  String get similarIGotIt;

  /// No description provided for @similarIMissed.
  ///
  /// In ko, this message translates to:
  /// **'틀렸어요'**
  String get similarIMissed;

  /// No description provided for @similarCorrect.
  ///
  /// In ko, this message translates to:
  /// **'정답이에요!'**
  String get similarCorrect;

  /// No description provided for @similarWrong.
  ///
  /// In ko, this message translates to:
  /// **'아쉬워요. 풀이를 읽어 보세요.'**
  String get similarWrong;

  /// No description provided for @similarAllCorrect.
  ///
  /// In ko, this message translates to:
  /// **'모두 맞혔어요! 이 개념은 이제 내 거예요.'**
  String get similarAllCorrect;

  /// No description provided for @similarSomeWrong.
  ///
  /// In ko, this message translates to:
  /// **'또 틀린 문제가 있어요. 쉬운 문제 2개로 다시 잡아 볼까요?'**
  String get similarSomeWrong;

  /// No description provided for @similarMoreEasy.
  ///
  /// In ko, this message translates to:
  /// **'쉬운 문제 2개 더 풀기'**
  String get similarMoreEasy;

  /// No description provided for @similarFinished.
  ///
  /// In ko, this message translates to:
  /// **'끝까지 풀었어요. 해설을 한 번 더 읽고, 내가 틀린 문제를 다시 풀어 보세요.'**
  String get similarFinished;

  /// No description provided for @similarRestart.
  ///
  /// In ko, this message translates to:
  /// **'처음부터 다시 풀기'**
  String get similarRestart;

  /// No description provided for @similarRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get similarRetry;

  /// No description provided for @similarPremiumTitle.
  ///
  /// In ko, this message translates to:
  /// **'유사문제는 프리미엄 기능이에요'**
  String get similarPremiumTitle;

  /// No description provided for @similarPremiumBody.
  ///
  /// In ko, this message translates to:
  /// **'틀린 문제마다 AI가 비슷한 문제 3개를 만들어 줘요. 또 틀리면 쉬운 문제 2개를 더 줘요.'**
  String get similarPremiumBody;

  /// No description provided for @similarSeePlans.
  ///
  /// In ko, this message translates to:
  /// **'요금제 보기'**
  String get similarSeePlans;

  /// No description provided for @similarNeedsAi.
  ///
  /// In ko, this message translates to:
  /// **'AI로 정리한 문제만 유사문제를 만들 수 있어요. … 메뉴에서 \'AI로 다시 정리하기\'를 먼저 눌러 주세요.'**
  String get similarNeedsAi;

  /// No description provided for @planPremiumLine4.
  ///
  /// In ko, this message translates to:
  /// **'틀린 문제마다 AI 유사문제 3개 (또 틀리면 쉬운 문제 2개 더)'**
  String get planPremiumLine4;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'ja', 'ko', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
