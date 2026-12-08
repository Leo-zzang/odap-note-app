// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '오답노트';

  @override
  String get askSubjectTitle => '어느 과목에 저장할까요?';

  @override
  String get savedPickSubjectLater => '저장했어요. 과목은 나중에 \"정리 전\"에서 정할 수 있어요.';

  @override
  String savedToFolder(String folder) {
    return '\"$folder\" 폴더에 저장했어요.';
  }

  @override
  String get savedUnsorted => '저장했어요. 지금은 \"정리 전\"에 있어요.';

  @override
  String get savedAiOrganizing => '저장했어요. AI가 학년·과목을 찾아 정리하는 중이에요…';

  @override
  String organizedToFolder(String folder) {
    return '\"$folder\" 폴더에 정리했어요.';
  }

  @override
  String organizeFailed(String error) {
    return '정리하지 못했어요: $error';
  }

  @override
  String get planPremiumInUse => '프리미엄 사용 중';

  @override
  String get planFreeSwitch => '무료 버전, 프리미엄으로 바꾸기';

  @override
  String get planPremium => '프리미엄';

  @override
  String get planFree => '무료';

  @override
  String get myFolders => '내 오답 폴더';

  @override
  String get takePhoto => '문제 찍기';

  @override
  String folderCreated(String folder) {
    return '\"$folder\" 폴더를 만들었어요.';
  }

  @override
  String get levelOther => '기타';

  @override
  String get emptyHome => '아직 저장한 문제가 없어요.\n아래 카메라로 틀린 문제를 찍어 보세요.';

  @override
  String get unsortedNoSubject => '과목을 정하지 않은 문제';

  @override
  String get unsortedForAi => 'AI가 분류할 문제';

  @override
  String get unsortedAiPending => '저장 완료 · AI 연결 후 자동 분류';

  @override
  String get organizing => '정리 중';

  @override
  String get unsorted => '정리 전';

  @override
  String get newSubjectFolder => '새 과목 폴더 만들기';

  @override
  String get language => '언어';

  @override
  String get systemLanguage => '기기 설정 따르기';

  @override
  String get aiNotConnected => '아직 AI 서버가 연결되지 않았어요.';

  @override
  String get organizeError => '정리하지 못했어요.';

  @override
  String get explainError => '해설을 만들지 못했어요.';

  @override
  String get cannotOpenPhoto => '사진을 열 수 없어요.';

  @override
  String get saveToNoteTitle => '오답노트에 저장할까요?';

  @override
  String saveAttachTitle(String label) {
    return '이 부분을 $label(으)로 저장할까요?';
  }

  @override
  String get saveToNoteBody =>
      '사각형 안의 문제를 오답노트에 저장해요.\n범위가 맞지 않으면 \"범위 조정\"을 눌러 모서리를 움직여 주세요.';

  @override
  String saveAttachBody(String label) {
    return '사각형 안의 $label을(를) 이 문제에 붙여요.\n범위가 맞지 않으면 \"범위 조정\"을 눌러 모서리를 움직여 주세요.';
  }

  @override
  String get retake => '다시 찍기';

  @override
  String get adjustRange => '범위 조정';

  @override
  String get save => '저장';

  @override
  String saveFailed(String error) {
    return '저장하지 못했어요: $error';
  }

  @override
  String detectFailed(String error) {
    return '문제를 찾지 못했어요: $error';
  }

  @override
  String get recognizeTitle => '문제 인식';

  @override
  String get saving => '저장하는 중…';

  @override
  String get detecting => '문제를 찾는 중…';

  @override
  String cameraOpenFailed(String error) {
    return '카메라를 열 수 없어요: $error';
  }

  @override
  String captureFailed(String error) {
    return '찍지 못했어요: $error';
  }

  @override
  String get cameraHint => '문제를 테두리 안에 맞춰 주세요 · 무음 촬영';

  @override
  String get pickFromGallery => '앨범에서 고르기';

  @override
  String get closeCamera => '닫기';

  @override
  String get flash => '플래시';

  @override
  String planCurrent(String plan) {
    return '지금은 $plan 버전이에요';
  }

  @override
  String get planFreeLine1 => '문제를 찍으면 어느 과목에 저장할지 물어봐요';

  @override
  String get planFreeLine2 => '정답·해설은 책이나 답지를 직접 찍어서 붙여요';

  @override
  String get planPremiumTitle => '프리미엄 (AI)';

  @override
  String get planPremiumLine1 => 'AI가 학년·과목 폴더를 알아서 정리해요';

  @override
  String get planPremiumLine2 => '문제를 깔끔한 글씨로 다시 써 줘요';

  @override
  String get planPremiumLine3 => '[정답]·[해설]을 누르면 AI가 풀이를 써 줘요';

  @override
  String get inUse => '사용 중';

  @override
  String get moveToWhichFolder => '어느 폴더로 옮길까요?';

  @override
  String get currentFolder => '지금 폴더';

  @override
  String get newFolder => '새 폴더 만들기';

  @override
  String get newFolderTitle => '새 폴더';

  @override
  String get levelFieldLabel => '학년 또는 시험 (안 써도 돼요)';

  @override
  String get levelFieldHint => '예: 고1, 정보처리기사';

  @override
  String get subjectFieldLabel => '과목';

  @override
  String get subjectFieldHint => '예: 영어';

  @override
  String get cancel => '취소';

  @override
  String get create => '만들기';

  @override
  String get myLevelDefault => '내 과목';

  @override
  String get answer => '정답';

  @override
  String get explanation => '해설';

  @override
  String noPhotoYetTitle(String label) {
    return '$label 사진이 아직 없어요';
  }

  @override
  String noPhotoYetBody(String label) {
    return '책이나 답지의 $label을(를) 찍어서 이 문제에 붙일까요?';
  }

  @override
  String get later => '나중에';

  @override
  String shootLabel(String label) {
    return '$label 찍기';
  }

  @override
  String movedToFolder(String folder) {
    return '\"$folder\" 폴더로 옮겼어요.';
  }

  @override
  String get hideOriginal => '원본 사진 접기';

  @override
  String get showOriginal => '원본 사진 보기';

  @override
  String get shootAnswerPhoto => '정답 사진 찍기';

  @override
  String get reshootAnswerPhoto => '정답 사진 다시 찍기';

  @override
  String get shootExplainPhoto => '해설 사진 찍기';

  @override
  String get reshootExplainPhoto => '해설 사진 다시 찍기';

  @override
  String get reorganizeAi => 'AI로 다시 정리하기';

  @override
  String get usesOneCredit => '이용권 1회를 써요';

  @override
  String get moveToOtherFolder => '다른 폴더로 옮기기';

  @override
  String get deleteProblem => '이 문제 지우기';

  @override
  String get deleteConfirmTitle => '이 문제를 지울까요?';

  @override
  String get deleteConfirmBody => '지운 문제는 되돌릴 수 없어요.';

  @override
  String get delete => '지우기';

  @override
  String get deleted => '문제를 지웠어요.';

  @override
  String get organizeAllAi => '모두 AI로 정리하기';

  @override
  String get emptyFolder => '아직 문제가 없어요.\n문제를 찍고 이 과목을 고르면 여기에 쌓여요.';

  @override
  String get deleteEmptyFolder => '빈 폴더 지우기';

  @override
  String get writingSolution => '풀이 쓰는 중…';

  @override
  String get more => '더 보기';

  @override
  String get aiTranscribing => 'AI가 문제를 깔끔하게 옮기는 중이에요…';

  @override
  String get organizeWithAi => 'AI로 정리하기';

  @override
  String get pickSubject => '과목 정하기';

  @override
  String get notConfident => '사진이 흐리거나 잘려서 AI가 확신하지 못했어요.';

  @override
  String get noExplanationYet => '해설이 아직 없어요.';

  @override
  String problemCount(int count) {
    return '$count문제';
  }

  @override
  String planFreeLimitLine(int count) {
    return '하루 $count장까지 문제 등록';
  }

  @override
  String buyMonthly(String price) {
    return '1개월 $price';
  }

  @override
  String buyYearly(String price) {
    return '1년 $price';
  }

  @override
  String get yearlySave => '가장 알뜰';

  @override
  String get priceMonthlyDefault => '4,900원';

  @override
  String get priceYearlyDefault => '39,000원';

  @override
  String get subscriptionNote =>
      '구독은 구글 플레이에서 언제든 해지할 수 있어요. 해지해도 결제한 기간이 끝날 때까지 프리미엄을 쓸 수 있어요.';

  @override
  String get restorePurchase => '이미 구독했어요 (구매 복원)';

  @override
  String get manageSubscription => '구독 관리·해지 (구글 플레이)';

  @override
  String get testPremiumSwitch => '테스트용: 결제 없이 프리미엄 켜기';

  @override
  String get freeLimitTitle => '오늘 무료 등록을 다 썼어요';

  @override
  String freeLimitBody(int count) {
    return '무료 버전은 하루 $count장까지 등록할 수 있어요. 내일 다시 등록하거나, 프리미엄으로 무제한 등록해 보세요.';
  }

  @override
  String get seePremium => '프리미엄 보기';

  @override
  String get billingNotReady =>
      '지금은 결제할 수 없어요. 구글 플레이 스토어에서 받은 앱인지, 인터넷이 연결됐는지 확인해 주세요.';

  @override
  String billingFailed(String error) {
    return '결제하지 못했어요. $error';
  }

  @override
  String get billingPending => '결제를 처리하고 있어요. 끝나면 프리미엄이 켜져요.';

  @override
  String get billingThanks => '프리미엄이 시작됐어요. 고마워요!';

  @override
  String get billingRestored => '프리미엄 구독을 되찾았어요.';

  @override
  String get billingNothingToRestore => '이 구글 계정에는 프리미엄 구독이 없어요.';

  @override
  String planPremiumMonthlyLine(int count) {
    return '한 달 $count장까지 문제 등록';
  }

  @override
  String get monthlyLimitTitle => '이번 달 등록을 다 썼어요';

  @override
  String monthlyLimitBody(int count) {
    return '프리미엄은 한 달 $count장까지 등록할 수 있어요. 다음 달 1일에 다시 채워져요.';
  }

  @override
  String get similarButton => '유사문제';

  @override
  String get similarTitle => '유사문제 풀기';

  @override
  String get similarMaking => 'AI가 비슷한 문제 3개를 만들고 있어요…';

  @override
  String get similarMakingEasy => 'AI가 쉬운 문제 2개를 만들고 있어요…';

  @override
  String get similarError => '유사문제를 만들지 못했어요.';

  @override
  String get similarOriginal => '내가 틀린 문제';

  @override
  String get similarKindTwin => '숫자만 바꾼 쌍둥이 문제';

  @override
  String get similarKindVariant => '조건을 바꾼 문제';

  @override
  String get similarKindHarder => '한 단계 어려운 문제';

  @override
  String get similarKindEasier => '쉬운 문제';

  @override
  String get similarShowAnswer => '정답 보기';

  @override
  String get similarIGotIt => '맞았어요';

  @override
  String get similarIMissed => '틀렸어요';

  @override
  String get similarCorrect => '정답이에요!';

  @override
  String get similarWrong => '아쉬워요. 풀이를 읽어 보세요.';

  @override
  String get similarAllCorrect => '모두 맞혔어요! 이 개념은 이제 내 거예요.';

  @override
  String get similarSomeWrong => '또 틀린 문제가 있어요. 쉬운 문제 2개로 다시 잡아 볼까요?';

  @override
  String get similarMoreEasy => '쉬운 문제 2개 더 풀기';

  @override
  String get similarFinished => '끝까지 풀었어요. 해설을 한 번 더 읽고, 내가 틀린 문제를 다시 풀어 보세요.';

  @override
  String get similarRestart => '처음부터 다시 풀기';

  @override
  String get similarRetry => '다시 시도';

  @override
  String get similarPremiumTitle => '유사문제는 프리미엄 기능이에요';

  @override
  String get similarPremiumBody =>
      '틀린 문제마다 AI가 비슷한 문제 3개를 만들어 줘요. 또 틀리면 쉬운 문제 2개를 더 줘요.';

  @override
  String get similarSeePlans => '요금제 보기';

  @override
  String get similarNeedsAi =>
      'AI로 정리한 문제만 유사문제를 만들 수 있어요. … 메뉴에서 \'AI로 다시 정리하기\'를 먼저 눌러 주세요.';

  @override
  String get planPremiumLine4 => '틀린 문제마다 AI 유사문제 3개 (또 틀리면 쉬운 문제 2개 더)';

  @override
  String get classButton => '반';

  @override
  String get classNeedsInternet => '인터넷에 연결되어야 쓸 수 있어요.';

  @override
  String get classError => '처리하지 못했어요. 잠시 후 다시 해 주세요.';

  @override
  String get classTabStudent => '학생';

  @override
  String get classTabTeacher => '선생님 모드';

  @override
  String get joinClassIntro =>
      '선생님께 받은 6자리 코드를 넣으면 반에 들어가요. 들어간 뒤에도 내가 고른 오답만 선생님이 볼 수 있어요.';

  @override
  String get joinClassButton => '코드로 반 들어가기';

  @override
  String get joinCodeLabel => '반 코드 (6자리 숫자)';

  @override
  String get myNameLabel => '내 이름 (선생님에게 보여요)';

  @override
  String get join => '들어가기';

  @override
  String joinedClass(String name) {
    return '\"$name\" 반에 들어갔어요. 오답의 … 메뉴에서 \'선생님에게 공유\'를 눌러 보세요.';
  }

  @override
  String get myClassesTitle => '내가 들어간 반';

  @override
  String get noJoinedClass => '아직 들어간 반이 없어요.';

  @override
  String teacherOf(String name) {
    return '$name 선생님';
  }

  @override
  String get leaveClass => '반 나가기';

  @override
  String leaveClassConfirm(String name) {
    return '\"$name\" 반에서 나갈까요? 이 반 선생님은 내 오답을 더 이상 볼 수 없어요.';
  }

  @override
  String sharedCount(int count) {
    return '선생님에게 공유한 문제 $count개';
  }

  @override
  String get teacherIntro =>
      '반을 만들면 6자리 코드가 생겨요. 학생에게 코드를 알려 주면, 학생이 공유한 오답과 복습 현황을 보고 코멘트를 남길 수 있어요.';

  @override
  String get createClass => '새 반 만들기';

  @override
  String get classNameLabel => '반 이름 (예: 중2 수학 A반)';

  @override
  String get teacherNameLabel => '선생님 이름 (학생에게 보여요)';

  @override
  String classCreated(String name, String code) {
    return '\"$name\" 반을 만들었어요. 코드: $code';
  }

  @override
  String get myTeacherClasses => '내가 만든 반';

  @override
  String get noTeacherClass => '아직 만든 반이 없어요.';

  @override
  String studentCount(int count) {
    return '학생 $count명';
  }

  @override
  String classCodeLine(String code) {
    return '코드 $code';
  }

  @override
  String get classCodeTitle => '반 코드';

  @override
  String get copyCode => '코드 복사';

  @override
  String get codeCopied => '코드를 복사했어요. 학생에게 보내 주세요.';

  @override
  String get shareCodeHint => '학생은 앱 첫 화면의 [반] → 학생 → 코드로 반 들어가기에서 이 코드를 넣어요.';

  @override
  String get noStudentsYet => '아직 들어온 학생이 없어요. 위 코드를 학생에게 알려 주세요.';

  @override
  String studentStats(int shared, int reviewed) {
    return '공유 $shared · 복습 완료 $reviewed';
  }

  @override
  String neglectedCount(int count) {
    return '오래 방치 $count';
  }

  @override
  String get deleteClass => '반 없애기';

  @override
  String deleteClassConfirm(String name) {
    return '\"$name\" 반을 없앨까요? 학생들은 반에서 나가고, 코드는 더 이상 쓸 수 없어요.';
  }

  @override
  String get removeStudent => '반에서 내보내기';

  @override
  String removeStudentConfirm(String name) {
    return '$name 학생을 반에서 내보낼까요?';
  }

  @override
  String get filterAll => '전체';

  @override
  String get filterNotReviewed => '복습 전';

  @override
  String get filterNeglected => '오래 방치';

  @override
  String get filterReviewed => '복습 완료';

  @override
  String get noSharedNotes => '여기에 해당하는 공유 오답이 없어요.';

  @override
  String get statusNeglected => '오래 방치 (2주 넘게 복습 안 함)';

  @override
  String similarProgress(int correct, int total) {
    return '유사문제 $total개 중 $correct개 맞힘';
  }

  @override
  String get commentHint => '코멘트 남기기';

  @override
  String get send => '보내기';

  @override
  String get deleteComment => '코멘트 지우기';

  @override
  String get teacherComment => '선생님 코멘트';

  @override
  String savedOn(String date) {
    return '$date 저장';
  }

  @override
  String get shareWithTeacher => '선생님에게 공유';

  @override
  String get stopSharing => '선생님 공유 그만하기';

  @override
  String get sharedDone => '선생님에게 공유했어요.';

  @override
  String get stopSharingDone => '공유를 그만했어요.';

  @override
  String get sharedBadge => '선생님 공유 중';

  @override
  String get markReviewed => '복습 완료로 표시';

  @override
  String get unmarkReviewed => '복습 완료 취소';

  @override
  String get markedReviewed => '복습 완료로 표시했어요.';

  @override
  String get refresh => '새로 고침';

  @override
  String get classSubjectLabel => '과목 (예: 수학, 영어)';

  @override
  String get classSubjectHelp =>
      '과목을 적으면 학생이 공유한 오답 중 그 과목 문제만 보여요. 비워 두면 모든 과목을 봐요.';

  @override
  String get allSubjects => '모든 과목';

  @override
  String subjectLine(String subject) {
    return '과목: $subject · 학생이 공유한 $subject 오답만 보여요.';
  }

  @override
  String get subjectLineAll => '과목: 모든 과목 · 학생이 공유한 오답이 모두 보여요.';

  @override
  String sharedTo(String names) {
    return '$names에게 공유했어요.';
  }

  @override
  String get roleQuestion => '어떻게 쓰실 건가요?';

  @override
  String get roleStudent => '학생';

  @override
  String get roleStudentDesc => '틀린 문제를 찍어 모으고, 선생님 반에 들어가 숙제를 내요';

  @override
  String get roleTeacher => '선생님';

  @override
  String get roleTeacherDesc => '반을 만들어 학생 오답을 보고, 숙제를 내고 확인해요 (유료)';

  @override
  String get roleParent => '학부모';

  @override
  String get roleParentDesc => '자녀의 오답과 복습 현황을 봐요 (유료)';

  @override
  String get roleChangeLater => '나중에 왼쪽 위 언어 버튼에서 바꿀 수 있어요.';

  @override
  String get roleChange => '역할 바꾸기 (학생 · 선생님 · 학부모)';

  @override
  String roleNow(String role) {
    return '지금: $role';
  }

  @override
  String get teacherHomeButton => '내 반';

  @override
  String get parentHomeButton => '자녀 오답';

  @override
  String get teacherPaidTitle => '선생님 모드는 유료예요';

  @override
  String get teacherPaidBody => '프리미엄을 쓰면 반을 만들고, 학생 오답과 숙제를 확인할 수 있어요.';

  @override
  String get parentPaidTitle => '학부모 기능은 유료예요';

  @override
  String get parentPaidBody => '프리미엄을 쓰면 자녀의 오답과 복습 현황을 볼 수 있어요.';

  @override
  String get parentLinkTitle => '부모님 연결';

  @override
  String get parentLinkIntro =>
      '부모님 앱에 연결 코드를 넣으면 부모님이 내 오답과 복습 현황을 볼 수 있어요. 코드는 24시간 동안 한 번만 쓸 수 있어요.';

  @override
  String get makeParentCode => '부모님 연결 코드 만들기';

  @override
  String get parentCodeHint => '부모님 앱 → 학부모 → 자녀 오답 → 자녀 연결하기에서 이 코드를 넣어요.';

  @override
  String parentsLinked(int count) {
    return '부모님 $count명과 연결되어 있어요.';
  }

  @override
  String get unlinkParents => '부모님 연결 끊기';

  @override
  String get unlinkParentsConfirm =>
      '부모님 연결을 모두 끊을까요? 부모님은 내 오답을 더 이상 볼 수 없어요.';

  @override
  String get parentIntro =>
      '자녀 앱의 [반] → 부모님 연결에서 만든 6자리 코드를 넣으면 자녀의 오답과 복습 현황을 볼 수 있어요.';

  @override
  String get linkChild => '자녀 연결하기';

  @override
  String get parentCodeLabel => '연결 코드 (6자리 숫자)';

  @override
  String get childNameLabel => '자녀 이름';

  @override
  String linkedChild(String name) {
    return '$name 연결했어요.';
  }

  @override
  String get noChildren => '아직 연결한 자녀가 없어요.';

  @override
  String childStats(int total, int reviewed) {
    return '오답 $total · 복습 완료 $reviewed';
  }

  @override
  String thisWeek(int count) {
    return '이번 주 $count문제';
  }

  @override
  String get unlinkChild => '연결 끊기';

  @override
  String unlinkChildConfirm(String name) {
    return '$name 연결을 끊을까요?';
  }

  @override
  String get homeworkTitle => '숙제';

  @override
  String get myHomework => '내 숙제';

  @override
  String get addHomework => '숙제 내기';

  @override
  String get hwAdded => '숙제를 냈어요. 반 학생들 앱에 보여요.';

  @override
  String get hwTitleLabel => '제목';

  @override
  String get hwBodyLabel => '내용 (예: 교재 32~35쪽 풀기)';

  @override
  String get hwNoDue => '마감일 없음';

  @override
  String get hwPickDue => '마감일';

  @override
  String dueOn(String date) {
    return '$date까지';
  }

  @override
  String hwSubmitted(int done, int total) {
    return '제출 $done/$total명';
  }

  @override
  String get noHomework => '아직 숙제가 없어요.';

  @override
  String get deleteHomework => '숙제 지우기';

  @override
  String hwDeleteConfirm(String title) {
    return '\"$title\" 숙제를 지울까요? 학생들이 낸 사진도 함께 지워져요.';
  }

  @override
  String get hwNotSubmitted => '안 냄';

  @override
  String get hwDone => '냄';

  @override
  String hwSubmittedAt(String date) {
    return '$date 제출';
  }

  @override
  String get hwLate => '늦게 냄';

  @override
  String get hwOverdue => '마감 지남';

  @override
  String get hwChecked => '확인함';

  @override
  String get hwCheck => '확인했어요';

  @override
  String get hwStudentChecked => '선생님이 확인했어요';

  @override
  String hwPhotoCount(int count) {
    return '사진 $count장';
  }

  @override
  String get hwSubmit => '사진 찍어 제출하기';

  @override
  String get hwResubmit => '다시 찍어 제출하기';

  @override
  String get hwAddPhoto => '사진 더 찍기';

  @override
  String get hwSend => '제출하기';

  @override
  String get hwSubmittedDone => '숙제를 제출했어요.';

  @override
  String get payIntroTitle => '무료와 프리미엄';

  @override
  String get payIntroFree => '무료로 할 수 있어요';

  @override
  String get payIntroFreeClass => '선생님 반에 들어가 오답 공유·숙제 제출';

  @override
  String payIntroPremium(String monthly, String yearly) {
    return '프리미엄 (월 $monthly · 연 $yearly)';
  }

  @override
  String get payIntroTeacherParent => '선생님 모드(반·숙제), 학부모 기능(자녀 오답 보기)';

  @override
  String get payHowTitle => '결제 방법 (구글 플레이)';

  @override
  String get payHowCard => '구글 플레이에 등록한 카드';

  @override
  String get payHowGiftCard => '구글 플레이 기프트카드 (편의점에서 살 수 있어요)';

  @override
  String get payHowPhone => '휴대폰 소액결제 (통신사 요금에 합산)';

  @override
  String get payHowParent => '부모님이 관리하는 계정(패밀리 링크)이면 결제할 때 부모님께 승인 요청이 가요';

  @override
  String get payHowCancel => '구독은 구글 플레이에서 언제든 해지할 수 있어요';

  @override
  String get classServerNotReady =>
      '반 기능 서버가 아직 준비되지 않았어요. 서버 업데이트 후에 쓸 수 있어요.';

  @override
  String get surveyTitle => '오답노트 어떠셨어요?';

  @override
  String get surveyIntro => '1분이면 끝나요. 이름은 보내지 않아요.';

  @override
  String get surveySatisfaction => '얼마나 만족하세요?';

  @override
  String get surveyWantAgain => '앞으로도 계속 쓰고 싶어요?';

  @override
  String get surveyYes => '네';

  @override
  String get surveyNo => '아니요';

  @override
  String get surveyHelpedStudent => '성적이나 공부에 도움이 됐나요?';

  @override
  String get surveyHelpedParent => '자녀 공부를 살피는 데 도움이 됐나요?';

  @override
  String get surveyHelpedTeacher => '학생 관리에 도움이 됐나요?';

  @override
  String get surveyReview => '한 줄 후기 (선택)';

  @override
  String get surveyReviewHint => '예: 틀린 문제를 다시 풀어 보니 시험에서 안 틀렸어요';

  @override
  String get surveyQuoteOk => '이 후기를 이름 없이 소개해도 좋아요 (선생님 화면·앱 소개 자료)';

  @override
  String get surveySend => '보내기';

  @override
  String get surveyThanks => '고마워요! 의견이 잘 전달됐어요.';

  @override
  String get surveyMenu => '의견 보내기 (짧은 설문)';

  @override
  String get statsShareMenu => '사용 통계 보내기';

  @override
  String get statsShareDesc => '앱을 연 횟수·오답 수 같은 숫자만 보내요. 선생님은 반 전체 합계만 봐요.';

  @override
  String get statsButton => '사용 통계·설문 결과';

  @override
  String get statsIntro =>
      '반 학생들의 합계와 평균만 보여요. 학생 한 명 한 명의 기록은 보이지 않아요. [요약 복사]를 누르면 창업지원·학교·학원 제안서에 붙여 넣을 글이 복사돼요.';

  @override
  String get statsAllClasses => '모든 반';

  @override
  String statsWeeks(int n) {
    return '최근 $n주';
  }

  @override
  String statsTooSmall(int n) {
    return '반 학생이 $n명 이상이어야 숫자를 보여 줘요 (누구인지 짐작하지 못하게).';
  }

  @override
  String get statsActive => '한 번이라도 쓴 학생';

  @override
  String statsActiveValue(int a, int b) {
    return '$a/$b명';
  }

  @override
  String get statsWeeklyActive => '매주 쓰는 학생 (평균)';

  @override
  String get statsOpens => '학생 1명이 1주일에 연 횟수';

  @override
  String get statsDays => '1주일에 쓴 날 (평균)';

  @override
  String get statsAdded => '올린 오답';

  @override
  String get statsReviewed => '복습 완료한 오답';

  @override
  String get statsRepeat => '같은 유형 재오답률';

  @override
  String statsRepeatChange(String a, String b) {
    return '처음 2주 $a% → 최근 2주 $b%';
  }

  @override
  String get statsRepeatHint =>
      '오답과 같은 유형의 유사문제를 풀어 다시 틀린 비율이에요. 낮을수록 좋아요. 푼 문제가 5개 미만인 기간은 빼요.';

  @override
  String get statsHomework => '숙제 제출률';

  @override
  String statsHomeworkLine(int n, int sub, int exp) {
    return '숙제 $n개 · $sub/$exp건 제출';
  }

  @override
  String get statsSurvey => '설문 결과';

  @override
  String statsSurveyLine(int n, String sat, int want) {
    return '$n명 응답 · 만족도 $sat/5 · 계속 쓰고 싶다 $want%';
  }

  @override
  String statsHelpedLine(String v) {
    return '도움이 됐다 $v/5';
  }

  @override
  String get statsNoSurvey =>
      '아직 설문 응답이 없어요. 2주쯤 쓰면 앱이 한 번 물어봐요. 언어 메뉴의 [의견 보내기]로 바로 받을 수도 있어요.';

  @override
  String get statsQuotes => '한 줄 후기 (이름 없이 소개 동의)';

  @override
  String get statsWeekly => '주별 기록';

  @override
  String get statsColWeek => '주';

  @override
  String get statsColActive => '학생';

  @override
  String get statsColOpens => '열기';

  @override
  String get statsColAdded => '오답';

  @override
  String get statsColReviewed => '복습';

  @override
  String get statsColRepeat => '재오답';

  @override
  String get statsCopy => '요약 복사';

  @override
  String get statsCopied => '요약을 복사했어요. 신청서나 제안서에 붙여 넣으세요.';

  @override
  String statsSummaryHeader(String start, int n, int students) {
    return '오답노트 사용 결과 ($start부터 $n주, 학생 $students명)';
  }

  @override
  String get statsButtonDesc => '반 학생들의 사용 숫자와 설문 결과 (합계만)';

  @override
  String get surveyNeedsGuardian => '만 14세 미만은 보호자가 동의한 뒤에 설문을 보낼 수 있어요.';
}
