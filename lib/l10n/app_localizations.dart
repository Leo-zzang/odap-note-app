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

  /// No description provided for @classButton.
  ///
  /// In ko, this message translates to:
  /// **'반'**
  String get classButton;

  /// No description provided for @classNeedsInternet.
  ///
  /// In ko, this message translates to:
  /// **'인터넷에 연결되어야 쓸 수 있어요.'**
  String get classNeedsInternet;

  /// No description provided for @classError.
  ///
  /// In ko, this message translates to:
  /// **'처리하지 못했어요. 잠시 후 다시 해 주세요.'**
  String get classError;

  /// No description provided for @classTabStudent.
  ///
  /// In ko, this message translates to:
  /// **'학생'**
  String get classTabStudent;

  /// No description provided for @classTabTeacher.
  ///
  /// In ko, this message translates to:
  /// **'선생님 모드'**
  String get classTabTeacher;

  /// No description provided for @joinClassIntro.
  ///
  /// In ko, this message translates to:
  /// **'선생님께 받은 6자리 코드를 넣으면 반에 들어가요. 들어간 뒤에도 내가 고른 오답만 선생님이 볼 수 있어요.'**
  String get joinClassIntro;

  /// No description provided for @joinClassButton.
  ///
  /// In ko, this message translates to:
  /// **'코드로 반 들어가기'**
  String get joinClassButton;

  /// No description provided for @joinCodeLabel.
  ///
  /// In ko, this message translates to:
  /// **'반 코드 (6자리 숫자)'**
  String get joinCodeLabel;

  /// No description provided for @myNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'내 이름 (선생님에게 보여요)'**
  String get myNameLabel;

  /// No description provided for @join.
  ///
  /// In ko, this message translates to:
  /// **'들어가기'**
  String get join;

  /// No description provided for @joinedClass.
  ///
  /// In ko, this message translates to:
  /// **'\"{name}\" 반에 들어갔어요. 오답의 … 메뉴에서 \'선생님에게 공유\'를 눌러 보세요.'**
  String joinedClass(String name);

  /// No description provided for @myClassesTitle.
  ///
  /// In ko, this message translates to:
  /// **'내가 들어간 반'**
  String get myClassesTitle;

  /// No description provided for @noJoinedClass.
  ///
  /// In ko, this message translates to:
  /// **'아직 들어간 반이 없어요.'**
  String get noJoinedClass;

  /// No description provided for @teacherOf.
  ///
  /// In ko, this message translates to:
  /// **'{name} 선생님'**
  String teacherOf(String name);

  /// No description provided for @leaveClass.
  ///
  /// In ko, this message translates to:
  /// **'반 나가기'**
  String get leaveClass;

  /// No description provided for @leaveClassConfirm.
  ///
  /// In ko, this message translates to:
  /// **'\"{name}\" 반에서 나갈까요? 이 반 선생님은 내 오답을 더 이상 볼 수 없어요.'**
  String leaveClassConfirm(String name);

  /// No description provided for @sharedCount.
  ///
  /// In ko, this message translates to:
  /// **'선생님에게 공유한 문제 {count}개'**
  String sharedCount(int count);

  /// No description provided for @teacherIntro.
  ///
  /// In ko, this message translates to:
  /// **'반을 만들면 6자리 코드가 생겨요. 학생에게 코드를 알려 주면, 학생이 공유한 오답과 복습 현황을 보고 코멘트를 남길 수 있어요.'**
  String get teacherIntro;

  /// No description provided for @createClass.
  ///
  /// In ko, this message translates to:
  /// **'새 반 만들기'**
  String get createClass;

  /// No description provided for @classNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'반 이름 (예: 중2 수학 A반)'**
  String get classNameLabel;

  /// No description provided for @teacherNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'선생님 이름 (학생에게 보여요)'**
  String get teacherNameLabel;

  /// No description provided for @classCreated.
  ///
  /// In ko, this message translates to:
  /// **'\"{name}\" 반을 만들었어요. 코드: {code}'**
  String classCreated(String name, String code);

  /// No description provided for @myTeacherClasses.
  ///
  /// In ko, this message translates to:
  /// **'내가 만든 반'**
  String get myTeacherClasses;

  /// No description provided for @noTeacherClass.
  ///
  /// In ko, this message translates to:
  /// **'아직 만든 반이 없어요.'**
  String get noTeacherClass;

  /// No description provided for @studentCount.
  ///
  /// In ko, this message translates to:
  /// **'학생 {count}명'**
  String studentCount(int count);

  /// No description provided for @classCodeLine.
  ///
  /// In ko, this message translates to:
  /// **'코드 {code}'**
  String classCodeLine(String code);

  /// No description provided for @classCodeTitle.
  ///
  /// In ko, this message translates to:
  /// **'반 코드'**
  String get classCodeTitle;

  /// No description provided for @copyCode.
  ///
  /// In ko, this message translates to:
  /// **'코드 복사'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In ko, this message translates to:
  /// **'코드를 복사했어요. 학생에게 보내 주세요.'**
  String get codeCopied;

  /// No description provided for @shareCodeHint.
  ///
  /// In ko, this message translates to:
  /// **'학생은 앱 첫 화면의 [반] → 학생 → 코드로 반 들어가기에서 이 코드를 넣어요.'**
  String get shareCodeHint;

  /// No description provided for @noStudentsYet.
  ///
  /// In ko, this message translates to:
  /// **'아직 들어온 학생이 없어요. 위 코드를 학생에게 알려 주세요.'**
  String get noStudentsYet;

  /// No description provided for @studentStats.
  ///
  /// In ko, this message translates to:
  /// **'공유 {shared} · 복습 완료 {reviewed}'**
  String studentStats(int shared, int reviewed);

  /// No description provided for @neglectedCount.
  ///
  /// In ko, this message translates to:
  /// **'오래 방치 {count}'**
  String neglectedCount(int count);

  /// No description provided for @deleteClass.
  ///
  /// In ko, this message translates to:
  /// **'반 없애기'**
  String get deleteClass;

  /// No description provided for @deleteClassConfirm.
  ///
  /// In ko, this message translates to:
  /// **'\"{name}\" 반을 없앨까요? 학생들은 반에서 나가고, 코드는 더 이상 쓸 수 없어요.'**
  String deleteClassConfirm(String name);

  /// No description provided for @removeStudent.
  ///
  /// In ko, this message translates to:
  /// **'반에서 내보내기'**
  String get removeStudent;

  /// No description provided for @removeStudentConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{name} 학생을 반에서 내보낼까요?'**
  String removeStudentConfirm(String name);

  /// No description provided for @filterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get filterAll;

  /// No description provided for @filterNotReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 전'**
  String get filterNotReviewed;

  /// No description provided for @filterNeglected.
  ///
  /// In ko, this message translates to:
  /// **'오래 방치'**
  String get filterNeglected;

  /// No description provided for @filterReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 완료'**
  String get filterReviewed;

  /// No description provided for @noSharedNotes.
  ///
  /// In ko, this message translates to:
  /// **'여기에 해당하는 공유 오답이 없어요.'**
  String get noSharedNotes;

  /// No description provided for @statusNeglected.
  ///
  /// In ko, this message translates to:
  /// **'오래 방치 (2주 넘게 복습 안 함)'**
  String get statusNeglected;

  /// No description provided for @similarProgress.
  ///
  /// In ko, this message translates to:
  /// **'유사문제 {total}개 중 {correct}개 맞힘'**
  String similarProgress(int correct, int total);

  /// No description provided for @commentHint.
  ///
  /// In ko, this message translates to:
  /// **'코멘트 남기기'**
  String get commentHint;

  /// No description provided for @send.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get send;

  /// No description provided for @deleteComment.
  ///
  /// In ko, this message translates to:
  /// **'코멘트 지우기'**
  String get deleteComment;

  /// No description provided for @teacherComment.
  ///
  /// In ko, this message translates to:
  /// **'선생님 코멘트'**
  String get teacherComment;

  /// No description provided for @savedOn.
  ///
  /// In ko, this message translates to:
  /// **'{date} 저장'**
  String savedOn(String date);

  /// No description provided for @shareWithTeacher.
  ///
  /// In ko, this message translates to:
  /// **'선생님에게 공유'**
  String get shareWithTeacher;

  /// No description provided for @stopSharing.
  ///
  /// In ko, this message translates to:
  /// **'선생님 공유 그만하기'**
  String get stopSharing;

  /// No description provided for @sharedDone.
  ///
  /// In ko, this message translates to:
  /// **'선생님에게 공유했어요.'**
  String get sharedDone;

  /// No description provided for @stopSharingDone.
  ///
  /// In ko, this message translates to:
  /// **'공유를 그만했어요.'**
  String get stopSharingDone;

  /// No description provided for @sharedBadge.
  ///
  /// In ko, this message translates to:
  /// **'선생님 공유 중'**
  String get sharedBadge;

  /// No description provided for @markReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 완료로 표시'**
  String get markReviewed;

  /// No description provided for @unmarkReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 완료 취소'**
  String get unmarkReviewed;

  /// No description provided for @markedReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 완료로 표시했어요.'**
  String get markedReviewed;

  /// No description provided for @refresh.
  ///
  /// In ko, this message translates to:
  /// **'새로 고침'**
  String get refresh;

  /// No description provided for @classSubjectLabel.
  ///
  /// In ko, this message translates to:
  /// **'과목 (예: 수학, 영어)'**
  String get classSubjectLabel;

  /// No description provided for @classSubjectHelp.
  ///
  /// In ko, this message translates to:
  /// **'과목을 적으면 학생이 공유한 오답 중 그 과목 문제만 보여요. 비워 두면 모든 과목을 봐요.'**
  String get classSubjectHelp;

  /// No description provided for @allSubjects.
  ///
  /// In ko, this message translates to:
  /// **'모든 과목'**
  String get allSubjects;

  /// No description provided for @subjectLine.
  ///
  /// In ko, this message translates to:
  /// **'과목: {subject} · 학생이 공유한 {subject} 오답만 보여요.'**
  String subjectLine(String subject);

  /// No description provided for @subjectLineAll.
  ///
  /// In ko, this message translates to:
  /// **'과목: 모든 과목 · 학생이 공유한 오답이 모두 보여요.'**
  String get subjectLineAll;

  /// No description provided for @sharedTo.
  ///
  /// In ko, this message translates to:
  /// **'{names}에게 공유했어요.'**
  String sharedTo(String names);

  /// No description provided for @roleQuestion.
  ///
  /// In ko, this message translates to:
  /// **'어떻게 쓰실 건가요?'**
  String get roleQuestion;

  /// No description provided for @roleStudent.
  ///
  /// In ko, this message translates to:
  /// **'학생'**
  String get roleStudent;

  /// No description provided for @roleStudentDesc.
  ///
  /// In ko, this message translates to:
  /// **'틀린 문제를 찍어 모으고, 선생님 반에 들어가 숙제를 내요'**
  String get roleStudentDesc;

  /// No description provided for @roleTeacher.
  ///
  /// In ko, this message translates to:
  /// **'선생님'**
  String get roleTeacher;

  /// No description provided for @roleTeacherDesc.
  ///
  /// In ko, this message translates to:
  /// **'반을 만들어 학생 오답을 보고, 숙제를 내고 확인해요 (유료)'**
  String get roleTeacherDesc;

  /// No description provided for @roleParent.
  ///
  /// In ko, this message translates to:
  /// **'학부모'**
  String get roleParent;

  /// No description provided for @roleParentDesc.
  ///
  /// In ko, this message translates to:
  /// **'자녀의 오답과 복습 현황을 봐요 (유료)'**
  String get roleParentDesc;

  /// No description provided for @roleChangeLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에 왼쪽 위 언어 버튼에서 바꿀 수 있어요.'**
  String get roleChangeLater;

  /// No description provided for @roleChange.
  ///
  /// In ko, this message translates to:
  /// **'역할 바꾸기 (학생 · 선생님 · 학부모)'**
  String get roleChange;

  /// No description provided for @roleNow.
  ///
  /// In ko, this message translates to:
  /// **'지금: {role}'**
  String roleNow(String role);

  /// No description provided for @teacherHomeButton.
  ///
  /// In ko, this message translates to:
  /// **'내 반'**
  String get teacherHomeButton;

  /// No description provided for @parentHomeButton.
  ///
  /// In ko, this message translates to:
  /// **'자녀 오답'**
  String get parentHomeButton;

  /// No description provided for @teacherPaidTitle.
  ///
  /// In ko, this message translates to:
  /// **'선생님 모드는 유료예요'**
  String get teacherPaidTitle;

  /// No description provided for @teacherPaidBody.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄을 쓰면 반을 만들고, 학생 오답과 숙제를 확인할 수 있어요.'**
  String get teacherPaidBody;

  /// No description provided for @parentPaidTitle.
  ///
  /// In ko, this message translates to:
  /// **'학부모 기능은 유료예요'**
  String get parentPaidTitle;

  /// No description provided for @parentPaidBody.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄을 쓰면 자녀의 오답과 복습 현황을 볼 수 있어요.'**
  String get parentPaidBody;

  /// No description provided for @parentLinkTitle.
  ///
  /// In ko, this message translates to:
  /// **'부모님 연결'**
  String get parentLinkTitle;

  /// No description provided for @parentLinkIntro.
  ///
  /// In ko, this message translates to:
  /// **'부모님 앱에 연결 코드를 넣으면 부모님이 내 오답과 복습 현황을 볼 수 있어요. 코드는 24시간 동안 한 번만 쓸 수 있어요.'**
  String get parentLinkIntro;

  /// No description provided for @makeParentCode.
  ///
  /// In ko, this message translates to:
  /// **'부모님 연결 코드 만들기'**
  String get makeParentCode;

  /// No description provided for @parentCodeHint.
  ///
  /// In ko, this message translates to:
  /// **'부모님 앱 → 학부모 → 자녀 오답 → 자녀 연결하기에서 이 코드를 넣어요.'**
  String get parentCodeHint;

  /// No description provided for @parentsLinked.
  ///
  /// In ko, this message translates to:
  /// **'부모님 {count}명과 연결되어 있어요.'**
  String parentsLinked(int count);

  /// No description provided for @unlinkParents.
  ///
  /// In ko, this message translates to:
  /// **'부모님 연결 끊기'**
  String get unlinkParents;

  /// No description provided for @unlinkParentsConfirm.
  ///
  /// In ko, this message translates to:
  /// **'부모님 연결을 모두 끊을까요? 부모님은 내 오답을 더 이상 볼 수 없어요.'**
  String get unlinkParentsConfirm;

  /// No description provided for @parentIntro.
  ///
  /// In ko, this message translates to:
  /// **'자녀 앱의 [반] → 부모님 연결에서 만든 6자리 코드를 넣으면 자녀의 오답과 복습 현황을 볼 수 있어요.'**
  String get parentIntro;

  /// No description provided for @linkChild.
  ///
  /// In ko, this message translates to:
  /// **'자녀 연결하기'**
  String get linkChild;

  /// No description provided for @parentCodeLabel.
  ///
  /// In ko, this message translates to:
  /// **'연결 코드 (6자리 숫자)'**
  String get parentCodeLabel;

  /// No description provided for @childNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'자녀 이름'**
  String get childNameLabel;

  /// No description provided for @linkedChild.
  ///
  /// In ko, this message translates to:
  /// **'{name} 연결했어요.'**
  String linkedChild(String name);

  /// No description provided for @noChildren.
  ///
  /// In ko, this message translates to:
  /// **'아직 연결한 자녀가 없어요.'**
  String get noChildren;

  /// No description provided for @childStats.
  ///
  /// In ko, this message translates to:
  /// **'오답 {total} · 복습 완료 {reviewed}'**
  String childStats(int total, int reviewed);

  /// No description provided for @thisWeek.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 {count}문제'**
  String thisWeek(int count);

  /// No description provided for @unlinkChild.
  ///
  /// In ko, this message translates to:
  /// **'연결 끊기'**
  String get unlinkChild;

  /// No description provided for @unlinkChildConfirm.
  ///
  /// In ko, this message translates to:
  /// **'{name} 연결을 끊을까요?'**
  String unlinkChildConfirm(String name);

  /// No description provided for @homeworkTitle.
  ///
  /// In ko, this message translates to:
  /// **'숙제'**
  String get homeworkTitle;

  /// No description provided for @myHomework.
  ///
  /// In ko, this message translates to:
  /// **'내 숙제'**
  String get myHomework;

  /// No description provided for @addHomework.
  ///
  /// In ko, this message translates to:
  /// **'숙제 내기'**
  String get addHomework;

  /// No description provided for @hwAdded.
  ///
  /// In ko, this message translates to:
  /// **'숙제를 냈어요. 반 학생들 앱에 보여요.'**
  String get hwAdded;

  /// No description provided for @hwTitleLabel.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get hwTitleLabel;

  /// No description provided for @hwBodyLabel.
  ///
  /// In ko, this message translates to:
  /// **'내용 (예: 교재 32~35쪽 풀기)'**
  String get hwBodyLabel;

  /// No description provided for @hwNoDue.
  ///
  /// In ko, this message translates to:
  /// **'마감일 없음'**
  String get hwNoDue;

  /// No description provided for @hwPickDue.
  ///
  /// In ko, this message translates to:
  /// **'마감일'**
  String get hwPickDue;

  /// No description provided for @dueOn.
  ///
  /// In ko, this message translates to:
  /// **'{date}까지'**
  String dueOn(String date);

  /// No description provided for @hwSubmitted.
  ///
  /// In ko, this message translates to:
  /// **'제출 {done}/{total}명'**
  String hwSubmitted(int done, int total);

  /// No description provided for @noHomework.
  ///
  /// In ko, this message translates to:
  /// **'아직 숙제가 없어요.'**
  String get noHomework;

  /// No description provided for @deleteHomework.
  ///
  /// In ko, this message translates to:
  /// **'숙제 지우기'**
  String get deleteHomework;

  /// No description provided for @hwDeleteConfirm.
  ///
  /// In ko, this message translates to:
  /// **'\"{title}\" 숙제를 지울까요? 학생들이 낸 사진도 함께 지워져요.'**
  String hwDeleteConfirm(String title);

  /// No description provided for @hwNotSubmitted.
  ///
  /// In ko, this message translates to:
  /// **'안 냄'**
  String get hwNotSubmitted;

  /// No description provided for @hwDone.
  ///
  /// In ko, this message translates to:
  /// **'냄'**
  String get hwDone;

  /// No description provided for @hwSubmittedAt.
  ///
  /// In ko, this message translates to:
  /// **'{date} 제출'**
  String hwSubmittedAt(String date);

  /// No description provided for @hwLate.
  ///
  /// In ko, this message translates to:
  /// **'늦게 냄'**
  String get hwLate;

  /// No description provided for @hwOverdue.
  ///
  /// In ko, this message translates to:
  /// **'마감 지남'**
  String get hwOverdue;

  /// No description provided for @hwChecked.
  ///
  /// In ko, this message translates to:
  /// **'확인함'**
  String get hwChecked;

  /// No description provided for @hwCheck.
  ///
  /// In ko, this message translates to:
  /// **'확인했어요'**
  String get hwCheck;

  /// No description provided for @hwStudentChecked.
  ///
  /// In ko, this message translates to:
  /// **'선생님이 확인했어요'**
  String get hwStudentChecked;

  /// No description provided for @hwPhotoCount.
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장'**
  String hwPhotoCount(int count);

  /// No description provided for @hwSubmit.
  ///
  /// In ko, this message translates to:
  /// **'사진 찍어 제출하기'**
  String get hwSubmit;

  /// No description provided for @hwResubmit.
  ///
  /// In ko, this message translates to:
  /// **'다시 찍어 제출하기'**
  String get hwResubmit;

  /// No description provided for @hwAddPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 더 찍기'**
  String get hwAddPhoto;

  /// No description provided for @hwSend.
  ///
  /// In ko, this message translates to:
  /// **'제출하기'**
  String get hwSend;

  /// No description provided for @hwSubmittedDone.
  ///
  /// In ko, this message translates to:
  /// **'숙제를 제출했어요.'**
  String get hwSubmittedDone;

  /// No description provided for @payIntroTitle.
  ///
  /// In ko, this message translates to:
  /// **'무료와 프리미엄'**
  String get payIntroTitle;

  /// No description provided for @payIntroFree.
  ///
  /// In ko, this message translates to:
  /// **'무료로 할 수 있어요'**
  String get payIntroFree;

  /// No description provided for @payIntroFreeClass.
  ///
  /// In ko, this message translates to:
  /// **'선생님 반에 들어가 오답 공유·숙제 제출'**
  String get payIntroFreeClass;

  /// No description provided for @payIntroPremium.
  ///
  /// In ko, this message translates to:
  /// **'프리미엄 (월 {monthly} · 연 {yearly})'**
  String payIntroPremium(String monthly, String yearly);

  /// No description provided for @payIntroTeacherParent.
  ///
  /// In ko, this message translates to:
  /// **'선생님 모드(반·숙제), 학부모 기능(자녀 오답 보기)'**
  String get payIntroTeacherParent;

  /// No description provided for @payHowTitle.
  ///
  /// In ko, this message translates to:
  /// **'결제 방법 (구글 플레이)'**
  String get payHowTitle;

  /// No description provided for @payHowCard.
  ///
  /// In ko, this message translates to:
  /// **'구글 플레이에 등록한 카드'**
  String get payHowCard;

  /// No description provided for @payHowGiftCard.
  ///
  /// In ko, this message translates to:
  /// **'구글 플레이 기프트카드 (편의점에서 살 수 있어요)'**
  String get payHowGiftCard;

  /// No description provided for @payHowPhone.
  ///
  /// In ko, this message translates to:
  /// **'휴대폰 소액결제 (통신사 요금에 합산)'**
  String get payHowPhone;

  /// No description provided for @payHowParent.
  ///
  /// In ko, this message translates to:
  /// **'부모님이 관리하는 계정(패밀리 링크)이면 결제할 때 부모님께 승인 요청이 가요'**
  String get payHowParent;

  /// No description provided for @payHowCancel.
  ///
  /// In ko, this message translates to:
  /// **'구독은 구글 플레이에서 언제든 해지할 수 있어요'**
  String get payHowCancel;

  /// No description provided for @classServerNotReady.
  ///
  /// In ko, this message translates to:
  /// **'반 기능 서버가 아직 준비되지 않았어요. 서버 업데이트 후에 쓸 수 있어요.'**
  String get classServerNotReady;

  /// No description provided for @surveyTitle.
  ///
  /// In ko, this message translates to:
  /// **'오답노트 어떠셨어요?'**
  String get surveyTitle;

  /// No description provided for @surveyIntro.
  ///
  /// In ko, this message translates to:
  /// **'1분이면 끝나요. 이름은 보내지 않아요.'**
  String get surveyIntro;

  /// No description provided for @surveySatisfaction.
  ///
  /// In ko, this message translates to:
  /// **'얼마나 만족하세요?'**
  String get surveySatisfaction;

  /// No description provided for @surveyWantAgain.
  ///
  /// In ko, this message translates to:
  /// **'앞으로도 계속 쓰고 싶어요?'**
  String get surveyWantAgain;

  /// No description provided for @surveyYes.
  ///
  /// In ko, this message translates to:
  /// **'네'**
  String get surveyYes;

  /// No description provided for @surveyNo.
  ///
  /// In ko, this message translates to:
  /// **'아니요'**
  String get surveyNo;

  /// No description provided for @surveyHelpedStudent.
  ///
  /// In ko, this message translates to:
  /// **'성적이나 공부에 도움이 됐나요?'**
  String get surveyHelpedStudent;

  /// No description provided for @surveyHelpedParent.
  ///
  /// In ko, this message translates to:
  /// **'자녀 공부를 살피는 데 도움이 됐나요?'**
  String get surveyHelpedParent;

  /// No description provided for @surveyHelpedTeacher.
  ///
  /// In ko, this message translates to:
  /// **'학생 관리에 도움이 됐나요?'**
  String get surveyHelpedTeacher;

  /// No description provided for @surveyReview.
  ///
  /// In ko, this message translates to:
  /// **'한 줄 후기 (선택)'**
  String get surveyReview;

  /// No description provided for @surveyReviewHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 틀린 문제를 다시 풀어 보니 시험에서 안 틀렸어요'**
  String get surveyReviewHint;

  /// No description provided for @surveyQuoteOk.
  ///
  /// In ko, this message translates to:
  /// **'이 후기를 이름 없이 소개해도 좋아요 (선생님 화면·앱 소개 자료)'**
  String get surveyQuoteOk;

  /// No description provided for @surveySend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get surveySend;

  /// No description provided for @surveyThanks.
  ///
  /// In ko, this message translates to:
  /// **'고마워요! 의견이 잘 전달됐어요.'**
  String get surveyThanks;

  /// No description provided for @surveyMenu.
  ///
  /// In ko, this message translates to:
  /// **'의견 보내기 (짧은 설문)'**
  String get surveyMenu;

  /// No description provided for @statsShareMenu.
  ///
  /// In ko, this message translates to:
  /// **'사용 통계 보내기'**
  String get statsShareMenu;

  /// No description provided for @statsShareDesc.
  ///
  /// In ko, this message translates to:
  /// **'앱을 연 횟수·오답 수 같은 숫자만 보내요. 선생님은 반 전체 합계만 봐요.'**
  String get statsShareDesc;

  /// No description provided for @statsButton.
  ///
  /// In ko, this message translates to:
  /// **'사용 통계·설문 결과'**
  String get statsButton;

  /// No description provided for @statsIntro.
  ///
  /// In ko, this message translates to:
  /// **'반 학생들의 합계와 평균만 보여요. 학생 한 명 한 명의 기록은 보이지 않아요. [요약 복사]를 누르면 창업지원·학교·학원 제안서에 붙여 넣을 글이 복사돼요.'**
  String get statsIntro;

  /// No description provided for @statsAllClasses.
  ///
  /// In ko, this message translates to:
  /// **'모든 반'**
  String get statsAllClasses;

  /// No description provided for @statsWeeks.
  ///
  /// In ko, this message translates to:
  /// **'최근 {n}주'**
  String statsWeeks(int n);

  /// No description provided for @statsTooSmall.
  ///
  /// In ko, this message translates to:
  /// **'반 학생이 {n}명 이상이어야 숫자를 보여 줘요 (누구인지 짐작하지 못하게).'**
  String statsTooSmall(int n);

  /// No description provided for @statsActive.
  ///
  /// In ko, this message translates to:
  /// **'한 번이라도 쓴 학생'**
  String get statsActive;

  /// No description provided for @statsActiveValue.
  ///
  /// In ko, this message translates to:
  /// **'{a}/{b}명'**
  String statsActiveValue(int a, int b);

  /// No description provided for @statsWeeklyActive.
  ///
  /// In ko, this message translates to:
  /// **'매주 쓰는 학생 (평균)'**
  String get statsWeeklyActive;

  /// No description provided for @statsOpens.
  ///
  /// In ko, this message translates to:
  /// **'학생 1명이 1주일에 연 횟수'**
  String get statsOpens;

  /// No description provided for @statsDays.
  ///
  /// In ko, this message translates to:
  /// **'1주일에 쓴 날 (평균)'**
  String get statsDays;

  /// No description provided for @statsAdded.
  ///
  /// In ko, this message translates to:
  /// **'올린 오답'**
  String get statsAdded;

  /// No description provided for @statsReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습 완료한 오답'**
  String get statsReviewed;

  /// No description provided for @statsRepeat.
  ///
  /// In ko, this message translates to:
  /// **'같은 유형 재오답률'**
  String get statsRepeat;

  /// No description provided for @statsRepeatChange.
  ///
  /// In ko, this message translates to:
  /// **'처음 2주 {a}% → 최근 2주 {b}%'**
  String statsRepeatChange(String a, String b);

  /// No description provided for @statsRepeatHint.
  ///
  /// In ko, this message translates to:
  /// **'오답과 같은 유형의 유사문제를 풀어 다시 틀린 비율이에요. 낮을수록 좋아요. 푼 문제가 5개 미만인 기간은 빼요.'**
  String get statsRepeatHint;

  /// No description provided for @statsHomework.
  ///
  /// In ko, this message translates to:
  /// **'숙제 제출률'**
  String get statsHomework;

  /// No description provided for @statsHomeworkLine.
  ///
  /// In ko, this message translates to:
  /// **'숙제 {n}개 · {sub}/{exp}건 제출'**
  String statsHomeworkLine(int n, int sub, int exp);

  /// No description provided for @statsSurvey.
  ///
  /// In ko, this message translates to:
  /// **'설문 결과'**
  String get statsSurvey;

  /// No description provided for @statsSurveyLine.
  ///
  /// In ko, this message translates to:
  /// **'{n}명 응답 · 만족도 {sat}/5 · 계속 쓰고 싶다 {want}%'**
  String statsSurveyLine(int n, String sat, int want);

  /// No description provided for @statsHelpedLine.
  ///
  /// In ko, this message translates to:
  /// **'도움이 됐다 {v}/5'**
  String statsHelpedLine(String v);

  /// No description provided for @statsNoSurvey.
  ///
  /// In ko, this message translates to:
  /// **'아직 설문 응답이 없어요. 2주쯤 쓰면 앱이 한 번 물어봐요. 언어 메뉴의 [의견 보내기]로 바로 받을 수도 있어요.'**
  String get statsNoSurvey;

  /// No description provided for @statsQuotes.
  ///
  /// In ko, this message translates to:
  /// **'한 줄 후기 (이름 없이 소개 동의)'**
  String get statsQuotes;

  /// No description provided for @statsWeekly.
  ///
  /// In ko, this message translates to:
  /// **'주별 기록'**
  String get statsWeekly;

  /// No description provided for @statsColWeek.
  ///
  /// In ko, this message translates to:
  /// **'주'**
  String get statsColWeek;

  /// No description provided for @statsColActive.
  ///
  /// In ko, this message translates to:
  /// **'학생'**
  String get statsColActive;

  /// No description provided for @statsColOpens.
  ///
  /// In ko, this message translates to:
  /// **'열기'**
  String get statsColOpens;

  /// No description provided for @statsColAdded.
  ///
  /// In ko, this message translates to:
  /// **'오답'**
  String get statsColAdded;

  /// No description provided for @statsColReviewed.
  ///
  /// In ko, this message translates to:
  /// **'복습'**
  String get statsColReviewed;

  /// No description provided for @statsColRepeat.
  ///
  /// In ko, this message translates to:
  /// **'재오답'**
  String get statsColRepeat;

  /// No description provided for @statsCopy.
  ///
  /// In ko, this message translates to:
  /// **'요약 복사'**
  String get statsCopy;

  /// No description provided for @statsCopied.
  ///
  /// In ko, this message translates to:
  /// **'요약을 복사했어요. 신청서나 제안서에 붙여 넣으세요.'**
  String get statsCopied;

  /// No description provided for @statsSummaryHeader.
  ///
  /// In ko, this message translates to:
  /// **'오답노트 사용 결과 ({start}부터 {n}주, 학생 {students}명)'**
  String statsSummaryHeader(String start, int n, int students);

  /// No description provided for @statsButtonDesc.
  ///
  /// In ko, this message translates to:
  /// **'반 학생들의 사용 숫자와 설문 결과 (합계만)'**
  String get statsButtonDesc;

  /// No description provided for @surveyNeedsGuardian.
  ///
  /// In ko, this message translates to:
  /// **'만 14세 미만은 보호자가 동의한 뒤에 설문을 보낼 수 있어요.'**
  String get surveyNeedsGuardian;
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
