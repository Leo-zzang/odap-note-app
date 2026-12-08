// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mistake Note';

  @override
  String get askSubjectTitle => 'Which subject should this go in?';

  @override
  String get savedPickSubjectLater =>
      'Saved. You can choose the subject later in \"Unsorted\".';

  @override
  String savedToFolder(String folder) {
    return 'Saved to \"$folder\".';
  }

  @override
  String get savedUnsorted => 'Saved. It\'s in \"Unsorted\" for now.';

  @override
  String get savedAiOrganizing => 'Saved. AI is finding the grade and subject…';

  @override
  String organizedToFolder(String folder) {
    return 'Filed under \"$folder\".';
  }

  @override
  String organizeFailed(String error) {
    return 'Couldn\'t organize: $error';
  }

  @override
  String get planPremiumInUse => 'Using Premium';

  @override
  String get planFreeSwitch => 'Free version, switch to Premium';

  @override
  String get planPremium => 'Premium';

  @override
  String get planFree => 'Free';

  @override
  String get myFolders => 'My folders';

  @override
  String get takePhoto => 'Snap a problem';

  @override
  String folderCreated(String folder) {
    return 'Created \"$folder\".';
  }

  @override
  String get levelOther => 'Other';

  @override
  String get emptyHome =>
      'No problems saved yet.\nUse the camera below to snap a problem you got wrong.';

  @override
  String get unsortedNoSubject => 'Problems without a subject';

  @override
  String get unsortedForAi => 'Waiting for AI to sort';

  @override
  String get unsortedAiPending =>
      'Saved · sorted automatically once AI is connected';

  @override
  String get organizing => 'Sorting';

  @override
  String get unsorted => 'Unsorted';

  @override
  String get newSubjectFolder => 'New subject folder';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Same as device';

  @override
  String get aiNotConnected => 'The AI server isn\'t connected yet.';

  @override
  String get organizeError => 'Couldn\'t organize it.';

  @override
  String get explainError => 'Couldn\'t write the explanation.';

  @override
  String get cannotOpenPhoto => 'Can\'t open the photo.';

  @override
  String get saveToNoteTitle => 'Save to your mistake notes?';

  @override
  String saveAttachTitle(String label) {
    return 'Save this part as the $label?';
  }

  @override
  String get saveToNoteBody =>
      'The problem inside the box will be saved.\nIf the box is off, tap \"Adjust\" and drag the corners.';

  @override
  String saveAttachBody(String label) {
    return 'The $label inside the box will be attached to this problem.\nIf the box is off, tap \"Adjust\" and drag the corners.';
  }

  @override
  String get retake => 'Retake';

  @override
  String get adjustRange => 'Adjust';

  @override
  String get save => 'Save';

  @override
  String saveFailed(String error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String detectFailed(String error) {
    return 'Couldn\'t find the problem: $error';
  }

  @override
  String get recognizeTitle => 'Find the problem';

  @override
  String get saving => 'Saving…';

  @override
  String get detecting => 'Looking for the problem…';

  @override
  String cameraOpenFailed(String error) {
    return 'Can\'t open the camera: $error';
  }

  @override
  String captureFailed(String error) {
    return 'Couldn\'t take the photo: $error';
  }

  @override
  String get cameraHint => 'Fit the problem inside the frame · silent shot';

  @override
  String get pickFromGallery => 'Choose from photos';

  @override
  String get closeCamera => 'Close';

  @override
  String get flash => 'Flash';

  @override
  String planCurrent(String plan) {
    return 'You\'re on $plan';
  }

  @override
  String get planFreeLine1 => 'Asks which subject to file each photo under';

  @override
  String get planFreeLine2 =>
      'Snap the answer key yourself to attach answers and explanations';

  @override
  String get planPremiumTitle => 'Premium (AI)';

  @override
  String get planPremiumLine1 =>
      'AI files problems into grade and subject folders';

  @override
  String get planPremiumLine2 => 'Rewrites the problem in clean text';

  @override
  String get planPremiumLine3 =>
      'Tap [Answer] or [Explanation] and AI writes the solution';

  @override
  String get inUse => 'Current';

  @override
  String get moveToWhichFolder => 'Move to which folder?';

  @override
  String get currentFolder => 'Current folder';

  @override
  String get newFolder => 'New folder';

  @override
  String get newFolderTitle => 'New folder';

  @override
  String get levelFieldLabel => 'Grade or exam (optional)';

  @override
  String get levelFieldHint => 'e.g. Grade 10, SAT';

  @override
  String get subjectFieldLabel => 'Subject';

  @override
  String get subjectFieldHint => 'e.g. Math';

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String get myLevelDefault => 'My subjects';

  @override
  String get answer => 'Answer';

  @override
  String get explanation => 'Explanation';

  @override
  String noPhotoYetTitle(String label) {
    return 'No $label photo yet';
  }

  @override
  String noPhotoYetBody(String label) {
    return 'Snap the $label from your book or answer key and attach it to this problem?';
  }

  @override
  String get later => 'Later';

  @override
  String shootLabel(String label) {
    return 'Snap $label';
  }

  @override
  String movedToFolder(String folder) {
    return 'Moved to \"$folder\".';
  }

  @override
  String get hideOriginal => 'Hide original photo';

  @override
  String get showOriginal => 'Show original photo';

  @override
  String get shootAnswerPhoto => 'Snap answer photo';

  @override
  String get reshootAnswerPhoto => 'Retake answer photo';

  @override
  String get shootExplainPhoto => 'Snap explanation photo';

  @override
  String get reshootExplainPhoto => 'Retake explanation photo';

  @override
  String get reorganizeAi => 'Re-sort with AI';

  @override
  String get usesOneCredit => 'Uses 1 credit';

  @override
  String get moveToOtherFolder => 'Move to another folder';

  @override
  String get deleteProblem => 'Delete this problem';

  @override
  String get deleteConfirmTitle => 'Delete this problem?';

  @override
  String get deleteConfirmBody => 'This can\'t be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Problem deleted.';

  @override
  String get organizeAllAi => 'Sort all with AI';

  @override
  String get emptyFolder =>
      'No problems here yet.\nSnap a problem and pick this subject to add it here.';

  @override
  String get deleteEmptyFolder => 'Delete empty folder';

  @override
  String get writingSolution => 'Writing the solution…';

  @override
  String get more => 'More';

  @override
  String get aiTranscribing => 'AI is rewriting the problem neatly…';

  @override
  String get organizeWithAi => 'Sort with AI';

  @override
  String get pickSubject => 'Choose subject';

  @override
  String get notConfident =>
      'The photo was blurry or cut off, so the AI isn\'t sure.';

  @override
  String get noExplanationYet => 'No explanation yet.';

  @override
  String problemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems',
      one: '1 problem',
    );
    return '$_temp0';
  }

  @override
  String planFreeLimitLine(int count) {
    return 'Save up to $count problems a day';
  }

  @override
  String buyMonthly(String price) {
    return '$price / month';
  }

  @override
  String buyYearly(String price) {
    return '$price / year';
  }

  @override
  String get yearlySave => 'Best value';

  @override
  String get priceMonthlyDefault => '₩4,900';

  @override
  String get priceYearlyDefault => '₩39,000';

  @override
  String get subscriptionNote =>
      'Cancel anytime in Google Play. After you cancel, Premium stays on until the end of the period you paid for.';

  @override
  String get restorePurchase => 'Already subscribed? Restore';

  @override
  String get manageSubscription => 'Manage or cancel (Google Play)';

  @override
  String get testPremiumSwitch => 'Test only: turn on Premium without paying';

  @override
  String get freeLimitTitle => 'You\'ve used today\'s free saves';

  @override
  String freeLimitBody(int count) {
    return 'The free version saves up to $count problems a day. Come back tomorrow, or get Premium for unlimited saves.';
  }

  @override
  String get seePremium => 'See Premium';

  @override
  String get billingNotReady =>
      'Payment isn\'t available right now. Make sure the app was installed from Google Play and you\'re online.';

  @override
  String billingFailed(String error) {
    return 'Payment didn\'t go through. $error';
  }

  @override
  String get billingPending =>
      'Your payment is processing. Premium turns on when it\'s done.';

  @override
  String get billingThanks => 'Premium is on. Thank you!';

  @override
  String get billingRestored => 'Your Premium subscription is restored.';

  @override
  String get billingNothingToRestore =>
      'No Premium subscription found on this Google account.';

  @override
  String planPremiumMonthlyLine(int count) {
    return 'Save up to $count problems a month';
  }

  @override
  String get monthlyLimitTitle => 'You\'ve used this month\'s saves';

  @override
  String monthlyLimitBody(int count) {
    return 'Premium includes $count saves a month. They reset on the 1st of next month.';
  }

  @override
  String get similarButton => 'Similar';

  @override
  String get similarTitle => 'Similar problems';

  @override
  String get similarMaking => 'AI is writing 3 similar problems…';

  @override
  String get similarMakingEasy => 'AI is writing 2 easier problems…';

  @override
  String get similarError => 'Couldn\'t make similar problems.';

  @override
  String get similarOriginal => 'The problem I got wrong';

  @override
  String get similarKindTwin => 'Same problem, new numbers';

  @override
  String get similarKindVariant => 'Changed conditions';

  @override
  String get similarKindHarder => 'One step harder';

  @override
  String get similarKindEasier => 'Easier problem';

  @override
  String get similarShowAnswer => 'Show answer';

  @override
  String get similarIGotIt => 'I got it right';

  @override
  String get similarIMissed => 'I got it wrong';

  @override
  String get similarCorrect => 'Correct!';

  @override
  String get similarWrong => 'Not quite. Read the solution.';

  @override
  String get similarAllCorrect => 'All correct! You\'ve got this concept.';

  @override
  String get similarSomeWrong =>
      'You missed one. Want 2 easier problems to rebuild it?';

  @override
  String get similarMoreEasy => 'Try 2 easier problems';

  @override
  String get similarFinished =>
      'Done! Read the solutions once more, then retry the original problem.';

  @override
  String get similarRestart => 'Start over';

  @override
  String get similarRetry => 'Try again';

  @override
  String get similarPremiumTitle => 'Similar problems are a Premium feature';

  @override
  String get similarPremiumBody =>
      'For each problem you miss, AI writes 3 similar problems, plus 2 easier ones if you miss again.';

  @override
  String get similarSeePlans => 'See plans';

  @override
  String get similarNeedsAi =>
      'Only AI-organized problems can get similar problems. Use \'Re-sort with AI\' in the … menu first.';

  @override
  String get planPremiumLine4 =>
      '3 AI similar problems per mistake (+2 easier if you miss again)';

  @override
  String get classButton => 'Class';

  @override
  String get classNeedsInternet => 'This needs an internet connection.';

  @override
  String get classError => 'Something went wrong. Please try again shortly.';

  @override
  String get classTabStudent => 'Student';

  @override
  String get classTabTeacher => 'Teacher mode';

  @override
  String get joinClassIntro =>
      'Enter the 6-digit code from your teacher to join their class. Your teacher only sees the problems you choose to share.';

  @override
  String get joinClassButton => 'Join with a code';

  @override
  String get joinCodeLabel => 'Class code (6 digits)';

  @override
  String get myNameLabel => 'Your name (shown to your teacher)';

  @override
  String get join => 'Join';

  @override
  String joinedClass(String name) {
    return 'You joined \"$name\". Use \'Share with teacher\' in a problem\'s … menu.';
  }

  @override
  String get myClassesTitle => 'My classes';

  @override
  String get noJoinedClass => 'You haven\'t joined a class yet.';

  @override
  String teacherOf(String name) {
    return 'Teacher: $name';
  }

  @override
  String get leaveClass => 'Leave class';

  @override
  String leaveClassConfirm(String name) {
    return 'Leave \"$name\"? This class\'s teacher will no longer see your problems.';
  }

  @override
  String sharedCount(int count) {
    return '$count problems shared with your teacher';
  }

  @override
  String get teacherIntro =>
      'Create a class to get a 6-digit code. Give it to your students to see the problems they share, check their review progress, and leave comments.';

  @override
  String get createClass => 'Create a class';

  @override
  String get classNameLabel => 'Class name (e.g. Grade 8 Math A)';

  @override
  String get teacherNameLabel => 'Your name (shown to students)';

  @override
  String classCreated(String name, String code) {
    return 'Created \"$name\". Code: $code';
  }

  @override
  String get myTeacherClasses => 'Classes I teach';

  @override
  String get noTeacherClass => 'You haven\'t created a class yet.';

  @override
  String studentCount(int count) {
    return '$count students';
  }

  @override
  String classCodeLine(String code) {
    return 'Code $code';
  }

  @override
  String get classCodeTitle => 'Class code';

  @override
  String get copyCode => 'Copy code';

  @override
  String get codeCopied => 'Code copied. Send it to your students.';

  @override
  String get shareCodeHint =>
      'Students enter this code from [Class] → Student → Join with a code on the home screen.';

  @override
  String get noStudentsYet =>
      'No students yet. Share the code above with your students.';

  @override
  String studentStats(int shared, int reviewed) {
    return 'Shared $shared · Reviewed $reviewed';
  }

  @override
  String neglectedCount(int count) {
    return 'Neglected $count';
  }

  @override
  String get deleteClass => 'Delete class';

  @override
  String deleteClassConfirm(String name) {
    return 'Delete \"$name\"? Students will be removed and the code will stop working.';
  }

  @override
  String get removeStudent => 'Remove from class';

  @override
  String removeStudentConfirm(String name) {
    return 'Remove $name from this class?';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterNotReviewed => 'Not reviewed';

  @override
  String get filterNeglected => 'Neglected';

  @override
  String get filterReviewed => 'Reviewed';

  @override
  String get noSharedNotes => 'No shared problems here.';

  @override
  String get statusNeglected => 'Neglected (not reviewed for 2+ weeks)';

  @override
  String similarProgress(int correct, int total) {
    return 'Similar problems: $correct of $total correct';
  }

  @override
  String get commentHint => 'Leave a comment';

  @override
  String get send => 'Send';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get teacherComment => 'Teacher\'s comment';

  @override
  String savedOn(String date) {
    return 'Saved $date';
  }

  @override
  String get shareWithTeacher => 'Share with teacher';

  @override
  String get stopSharing => 'Stop sharing with teacher';

  @override
  String get sharedDone => 'Shared with your teacher.';

  @override
  String get stopSharingDone => 'Stopped sharing.';

  @override
  String get sharedBadge => 'Shared with teacher';

  @override
  String get markReviewed => 'Mark as reviewed';

  @override
  String get unmarkReviewed => 'Unmark reviewed';

  @override
  String get markedReviewed => 'Marked as reviewed.';

  @override
  String get refresh => 'Refresh';

  @override
  String get classSubjectLabel => 'Subject (e.g. Math, English)';

  @override
  String get classSubjectHelp =>
      'With a subject, you only see students\' shared problems in that subject. Leave empty to see all subjects.';

  @override
  String get allSubjects => 'All subjects';

  @override
  String subjectLine(String subject) {
    return 'Subject: $subject · Only shared $subject problems appear here.';
  }

  @override
  String get subjectLineAll =>
      'Subject: all · Every shared problem appears here.';

  @override
  String sharedTo(String names) {
    return 'Shared with $names.';
  }

  @override
  String get roleQuestion => 'How will you use the app?';

  @override
  String get roleStudent => 'Student';

  @override
  String get roleStudentDesc =>
      'Collect missed problems, join your teacher\'s class, and hand in homework';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get roleTeacherDesc =>
      'Create classes, see students\' mistakes, and give and check homework (paid)';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleParentDesc =>
      'See your child\'s mistakes and review progress (paid)';

  @override
  String get roleChangeLater =>
      'You can change this later from the language button at the top left.';

  @override
  String get roleChange => 'Change role (student · teacher · parent)';

  @override
  String roleNow(String role) {
    return 'Now: $role';
  }

  @override
  String get teacherHomeButton => 'My classes';

  @override
  String get parentHomeButton => 'My child\'s notes';

  @override
  String get teacherPaidTitle => 'Teacher mode is a paid feature';

  @override
  String get teacherPaidBody =>
      'With Premium you can create classes and check students\' mistakes and homework.';

  @override
  String get parentPaidTitle => 'Parent features are paid';

  @override
  String get parentPaidBody =>
      'With Premium you can see your child\'s mistakes and review progress.';

  @override
  String get parentLinkTitle => 'Connect a parent';

  @override
  String get parentLinkIntro =>
      'When a parent enters the code in their app, they can see your mistakes and review progress. The code works once within 24 hours.';

  @override
  String get makeParentCode => 'Make a parent code';

  @override
  String get parentCodeHint =>
      'Parents enter this in their app: Parent → My child\'s notes → Connect a child.';

  @override
  String parentsLinked(int count) {
    return 'Connected to $count parent(s).';
  }

  @override
  String get unlinkParents => 'Disconnect parents';

  @override
  String get unlinkParentsConfirm =>
      'Disconnect all parents? They will no longer see your problems.';

  @override
  String get parentIntro =>
      'Enter the 6-digit code your child makes in their app ([Class] → Connect a parent) to see their mistakes and review progress.';

  @override
  String get linkChild => 'Connect a child';

  @override
  String get parentCodeLabel => 'Connection code (6 digits)';

  @override
  String get childNameLabel => 'Child\'s name';

  @override
  String linkedChild(String name) {
    return 'Connected to $name.';
  }

  @override
  String get noChildren => 'No child connected yet.';

  @override
  String childStats(int total, int reviewed) {
    return 'Mistakes $total · Reviewed $reviewed';
  }

  @override
  String thisWeek(int count) {
    return '$count this week';
  }

  @override
  String get unlinkChild => 'Disconnect';

  @override
  String unlinkChildConfirm(String name) {
    return 'Disconnect $name?';
  }

  @override
  String get homeworkTitle => 'Homework';

  @override
  String get myHomework => 'My homework';

  @override
  String get addHomework => 'Give homework';

  @override
  String get hwAdded => 'Homework posted. Students will see it in their app.';

  @override
  String get hwTitleLabel => 'Title';

  @override
  String get hwBodyLabel => 'Details (e.g. workbook pages 32–35)';

  @override
  String get hwNoDue => 'No due date';

  @override
  String get hwPickDue => 'Due date';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String hwSubmitted(int done, int total) {
    return 'Submitted $done/$total';
  }

  @override
  String get noHomework => 'No homework yet.';

  @override
  String get deleteHomework => 'Delete homework';

  @override
  String hwDeleteConfirm(String title) {
    return 'Delete \"$title\"? Students\' photos will be deleted too.';
  }

  @override
  String get hwNotSubmitted => 'Not submitted';

  @override
  String get hwDone => 'Submitted';

  @override
  String hwSubmittedAt(String date) {
    return 'Submitted $date';
  }

  @override
  String get hwLate => 'Late';

  @override
  String get hwOverdue => 'Past due';

  @override
  String get hwChecked => 'Checked';

  @override
  String get hwCheck => 'Mark as checked';

  @override
  String get hwStudentChecked => 'Your teacher checked it';

  @override
  String hwPhotoCount(int count) {
    return '$count photo(s)';
  }

  @override
  String get hwSubmit => 'Take a photo to submit';

  @override
  String get hwResubmit => 'Retake and resubmit';

  @override
  String get hwAddPhoto => 'Add a photo';

  @override
  String get hwSend => 'Submit';

  @override
  String get hwSubmittedDone => 'Homework submitted.';

  @override
  String get payIntroTitle => 'Free and Premium';

  @override
  String get payIntroFree => 'Free';

  @override
  String get payIntroFreeClass =>
      'Join your teacher\'s class, share mistakes, hand in homework';

  @override
  String payIntroPremium(String monthly, String yearly) {
    return 'Premium ($monthly/month · $yearly/year)';
  }

  @override
  String get payIntroTeacherParent =>
      'Teacher mode (classes, homework) and parent features (child\'s notes)';

  @override
  String get payHowTitle => 'How to pay (Google Play)';

  @override
  String get payHowCard => 'A card saved in Google Play';

  @override
  String get payHowGiftCard => 'Google Play gift card (sold in stores)';

  @override
  String get payHowPhone =>
      'Carrier billing (added to your phone bill, where available)';

  @override
  String get payHowParent =>
      'If your account is managed by a parent (Family Link), they get a request to approve the purchase';

  @override
  String get payHowCancel => 'Cancel anytime in Google Play';

  @override
  String get classServerNotReady =>
      'Class features aren\'t on the server yet. They\'ll work after the server update.';

  @override
  String get consentAgeTitle => 'Are you 14 or older?';

  @override
  String get consentAgeBody =>
      'If you are under 14, a parent or guardian must agree before you use AI and class features. You can take photos and organize folders right away.';

  @override
  String get consentOver14 => 'I\'m 14 or older';

  @override
  String get consentUnder14 => 'I\'m under 14';

  @override
  String get consentGuardianTitle => 'For parents and guardians';

  @override
  String get consentGuardianLead =>
      'Your child needs your consent to use this app. Please read the following and agree yourself.';

  @override
  String get consentItemDevice =>
      'Photos and notes are stored only on the phone.';

  @override
  String get consentItemAi =>
      'AI sorting, explanations and similar problems: the problem photo and text go through our server in Seoul to an AI company (Anthropic, USA) and are not kept on our server afterward.';

  @override
  String get consentItemClass =>
      'Classes and parent link: the name used in a class (a nickname is fine) and the problems and homework photos your child chooses to share are stored on our server, visible only to that teacher and linked parents.';

  @override
  String get consentItemStats =>
      'Usage statistics: only numbers such as how often the app is opened (no problem content, photos or names). Can be turned off in the menu.';

  @override
  String get consentItemNoAds =>
      'No ads or tracking. We don\'t collect email, phone number or location.';

  @override
  String get consentReadPolicy => 'Read the full privacy policy';

  @override
  String get consentCheck =>
      'I am this student\'s parent or legal guardian, and I agree to the above and the privacy policy.';

  @override
  String get consentAgree => 'I agree as guardian';

  @override
  String get consentSkip => 'Later\n(use without AI and classes)';

  @override
  String get consentNeeded =>
      'A parent\'s consent is needed. Open the language button (top left) › Parental consent.';

  @override
  String get consentMenu => 'Parental consent (under 14)';

  @override
  String get consentStatusNone => 'Not yet agreed';

  @override
  String get consentStatusOver14 => '14 or older';

  @override
  String get consentStatusAgreed => 'Guardian agreed';

  @override
  String consentAgreedOn(String date) {
    return 'Guardian agreed on $date.';
  }

  @override
  String get consentWithdraw => 'Withdraw consent';

  @override
  String get consentWithdrawBody =>
      'After withdrawing, AI and class/parent features can\'t be used. To delete data on our server, leave classes and delete shares, or contact us using the details in the privacy policy.';

  @override
  String get privacyPolicy => 'Privacy policy';
}
