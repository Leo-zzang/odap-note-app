// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Sổ lỗi sai';

  @override
  String get askSubjectTitle => 'Lưu vào môn học nào?';

  @override
  String get savedPickSubjectLater =>
      'Đã lưu. Bạn có thể chọn môn học sau trong mục \"Chưa phân loại\".';

  @override
  String savedToFolder(String folder) {
    return 'Đã lưu vào \"$folder\".';
  }

  @override
  String get savedUnsorted => 'Đã lưu. Hiện đang ở mục \"Chưa phân loại\".';

  @override
  String get savedAiOrganizing => 'Đã lưu. AI đang xác định lớp và môn học…';

  @override
  String organizedToFolder(String folder) {
    return 'Đã xếp vào \"$folder\".';
  }

  @override
  String organizeFailed(String error) {
    return 'Không thể phân loại: $error';
  }

  @override
  String get planPremiumInUse => 'Đang dùng Premium';

  @override
  String get planFreeSwitch => 'Bản miễn phí, chuyển sang Premium';

  @override
  String get planPremium => 'Premium';

  @override
  String get planFree => 'Miễn phí';

  @override
  String get myFolders => 'Thư mục của tôi';

  @override
  String get takePhoto => 'Chụp bài';

  @override
  String folderCreated(String folder) {
    return 'Đã tạo thư mục \"$folder\".';
  }

  @override
  String get levelOther => 'Khác';

  @override
  String get emptyHome =>
      'Chưa có bài nào được lưu.\nHãy dùng máy ảnh bên dưới để chụp bài bạn làm sai.';

  @override
  String get unsortedNoSubject => 'Bài chưa chọn môn';

  @override
  String get unsortedForAi => 'Bài chờ AI phân loại';

  @override
  String get unsortedAiPending => 'Đã lưu · tự phân loại khi AI được kết nối';

  @override
  String get organizing => 'Đang phân loại';

  @override
  String get unsorted => 'Chưa phân loại';

  @override
  String get newSubjectFolder => 'Tạo thư mục môn học';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get systemLanguage => 'Theo thiết bị';

  @override
  String get aiNotConnected => 'Chưa kết nối máy chủ AI.';

  @override
  String get organizeError => 'Không thể phân loại.';

  @override
  String get explainError => 'Không thể tạo lời giải.';

  @override
  String get cannotOpenPhoto => 'Không mở được ảnh.';

  @override
  String get saveToNoteTitle => 'Lưu vào sổ lỗi sai?';

  @override
  String saveAttachTitle(String label) {
    return 'Lưu phần này làm $label?';
  }

  @override
  String get saveToNoteBody =>
      'Bài trong khung sẽ được lưu.\nNếu khung chưa đúng, nhấn \"Chỉnh khung\" rồi kéo các góc.';

  @override
  String saveAttachBody(String label) {
    return '$label trong khung sẽ được gắn vào bài này.\nNếu khung chưa đúng, nhấn \"Chỉnh khung\" rồi kéo các góc.';
  }

  @override
  String get retake => 'Chụp lại';

  @override
  String get adjustRange => 'Chỉnh khung';

  @override
  String get save => 'Lưu';

  @override
  String saveFailed(String error) {
    return 'Không lưu được: $error';
  }

  @override
  String detectFailed(String error) {
    return 'Không tìm thấy bài: $error';
  }

  @override
  String get recognizeTitle => 'Nhận diện bài';

  @override
  String get saving => 'Đang lưu…';

  @override
  String get detecting => 'Đang tìm bài…';

  @override
  String cameraOpenFailed(String error) {
    return 'Không mở được máy ảnh: $error';
  }

  @override
  String captureFailed(String error) {
    return 'Không chụp được: $error';
  }

  @override
  String get cameraHint => 'Đặt bài vào trong khung · chụp không tiếng';

  @override
  String get pickFromGallery => 'Chọn từ thư viện ảnh';

  @override
  String get closeCamera => 'Đóng';

  @override
  String get flash => 'Đèn flash';

  @override
  String planCurrent(String plan) {
    return 'Bạn đang dùng bản $plan';
  }

  @override
  String get planFreeLine1 => 'Hỏi bạn lưu bài vừa chụp vào môn nào';

  @override
  String get planFreeLine2 => 'Tự chụp đáp án, lời giải từ sách để gắn vào';

  @override
  String get planPremiumTitle => 'Premium (AI)';

  @override
  String get planPremiumLine1 => 'AI tự xếp bài vào thư mục theo lớp và môn';

  @override
  String get planPremiumLine2 => 'Chép lại đề bài thành chữ rõ ràng';

  @override
  String get planPremiumLine3 =>
      'Nhấn [Đáp án] hoặc [Lời giải] để AI viết cách giải';

  @override
  String get inUse => 'Đang dùng';

  @override
  String get moveToWhichFolder => 'Chuyển sang thư mục nào?';

  @override
  String get currentFolder => 'Thư mục hiện tại';

  @override
  String get newFolder => 'Tạo thư mục mới';

  @override
  String get newFolderTitle => 'Thư mục mới';

  @override
  String get levelFieldLabel => 'Lớp hoặc kỳ thi (không bắt buộc)';

  @override
  String get levelFieldHint => 'VD: Lớp 10, IELTS';

  @override
  String get subjectFieldLabel => 'Môn học';

  @override
  String get subjectFieldHint => 'VD: Toán';

  @override
  String get cancel => 'Hủy';

  @override
  String get create => 'Tạo';

  @override
  String get myLevelDefault => 'Môn của tôi';

  @override
  String get answer => 'Đáp án';

  @override
  String get explanation => 'Lời giải';

  @override
  String noPhotoYetTitle(String label) {
    return 'Chưa có ảnh $label';
  }

  @override
  String noPhotoYetBody(String label) {
    return 'Chụp $label trong sách hoặc đáp án để gắn vào bài này?';
  }

  @override
  String get later => 'Để sau';

  @override
  String shootLabel(String label) {
    return 'Chụp $label';
  }

  @override
  String movedToFolder(String folder) {
    return 'Đã chuyển sang \"$folder\".';
  }

  @override
  String get hideOriginal => 'Ẩn ảnh gốc';

  @override
  String get showOriginal => 'Xem ảnh gốc';

  @override
  String get shootAnswerPhoto => 'Chụp ảnh đáp án';

  @override
  String get reshootAnswerPhoto => 'Chụp lại ảnh đáp án';

  @override
  String get shootExplainPhoto => 'Chụp ảnh lời giải';

  @override
  String get reshootExplainPhoto => 'Chụp lại ảnh lời giải';

  @override
  String get reorganizeAi => 'Phân loại lại bằng AI';

  @override
  String get usesOneCredit => 'Dùng 1 lượt';

  @override
  String get moveToOtherFolder => 'Chuyển sang thư mục khác';

  @override
  String get deleteProblem => 'Xóa bài này';

  @override
  String get deleteConfirmTitle => 'Xóa bài này?';

  @override
  String get deleteConfirmBody => 'Không thể khôi phục bài đã xóa.';

  @override
  String get delete => 'Xóa';

  @override
  String get deleted => 'Đã xóa bài.';

  @override
  String get organizeAllAi => 'Phân loại tất cả bằng AI';

  @override
  String get emptyFolder =>
      'Chưa có bài nào.\nChụp bài và chọn môn này để thêm vào đây.';

  @override
  String get deleteEmptyFolder => 'Xóa thư mục trống';

  @override
  String get writingSolution => 'Đang viết lời giải…';

  @override
  String get more => 'Thêm';

  @override
  String get aiTranscribing => 'AI đang chép lại đề bài…';

  @override
  String get organizeWithAi => 'Phân loại bằng AI';

  @override
  String get pickSubject => 'Chọn môn';

  @override
  String get notConfident => 'Ảnh bị mờ hoặc bị cắt nên AI chưa chắc chắn.';

  @override
  String get noExplanationYet => 'Chưa có lời giải.';

  @override
  String problemCount(int count) {
    return '$count bài';
  }

  @override
  String planFreeLimitLine(int count) {
    return 'Lưu tối đa $count bài mỗi ngày';
  }

  @override
  String buyMonthly(String price) {
    return '$price / tháng';
  }

  @override
  String buyYearly(String price) {
    return '$price / năm';
  }

  @override
  String get yearlySave => 'Tiết kiệm nhất';

  @override
  String get priceMonthlyDefault => '₩4,900';

  @override
  String get priceYearlyDefault => '₩39,000';

  @override
  String get subscriptionNote =>
      'Bạn có thể hủy bất cứ lúc nào trên Google Play. Sau khi hủy, Premium vẫn dùng được đến hết thời gian đã thanh toán.';

  @override
  String get restorePurchase => 'Đã đăng ký? Khôi phục';

  @override
  String get manageSubscription => 'Quản lý hoặc hủy (Google Play)';

  @override
  String get testPremiumSwitch => 'Chỉ để thử: bật Premium không cần trả tiền';

  @override
  String get freeLimitTitle => 'Bạn đã dùng hết lượt lưu miễn phí hôm nay';

  @override
  String freeLimitBody(int count) {
    return 'Bản miễn phí lưu được tối đa $count bài mỗi ngày. Hãy quay lại vào ngày mai, hoặc dùng Premium để lưu không giới hạn.';
  }

  @override
  String get seePremium => 'Xem Premium';

  @override
  String get billingNotReady =>
      'Hiện chưa thể thanh toán. Hãy kiểm tra ứng dụng được cài từ Google Play và có kết nối mạng.';

  @override
  String billingFailed(String error) {
    return 'Thanh toán không thành công. $error';
  }

  @override
  String get billingPending =>
      'Đang xử lý thanh toán. Premium sẽ bật khi xong.';

  @override
  String get billingThanks => 'Premium đã bật. Cảm ơn bạn!';

  @override
  String get billingRestored => 'Đã khôi phục gói Premium.';

  @override
  String get billingNothingToRestore =>
      'Không tìm thấy gói Premium trên tài khoản Google này.';

  @override
  String planPremiumMonthlyLine(int count) {
    return 'Lưu tối đa $count bài mỗi tháng';
  }

  @override
  String get monthlyLimitTitle => 'Bạn đã dùng hết lượt lưu tháng này';

  @override
  String monthlyLimitBody(int count) {
    return 'Premium cho phép lưu $count bài mỗi tháng. Lượt sẽ được làm mới vào ngày 1 tháng sau.';
  }

  @override
  String get similarButton => 'Bài tương tự';

  @override
  String get similarTitle => 'Luyện bài tương tự';

  @override
  String get similarMaking => 'AI đang soạn 3 bài tương tự…';

  @override
  String get similarMakingEasy => 'AI đang soạn 2 bài dễ hơn…';

  @override
  String get similarError => 'Không tạo được bài tương tự.';

  @override
  String get similarOriginal => 'Bài mình đã làm sai';

  @override
  String get similarKindTwin => 'Cùng dạng, đổi số';

  @override
  String get similarKindVariant => 'Đổi điều kiện';

  @override
  String get similarKindHarder => 'Khó hơn một bậc';

  @override
  String get similarKindEasier => 'Bài dễ hơn';

  @override
  String get similarShowAnswer => 'Xem đáp án';

  @override
  String get similarIGotIt => 'Mình làm đúng';

  @override
  String get similarIMissed => 'Mình làm sai';

  @override
  String get similarCorrect => 'Chính xác!';

  @override
  String get similarWrong => 'Chưa đúng. Hãy đọc lời giải.';

  @override
  String get similarAllCorrect => 'Đúng hết! Bạn đã nắm vững khái niệm này.';

  @override
  String get similarSomeWrong =>
      'Vẫn còn bài sai. Thử 2 bài dễ hơn để củng cố nhé?';

  @override
  String get similarMoreEasy => 'Làm thêm 2 bài dễ';

  @override
  String get similarFinished =>
      'Xong rồi! Đọc lại lời giải rồi làm lại bài gốc nhé.';

  @override
  String get similarRestart => 'Làm lại từ đầu';

  @override
  String get similarRetry => 'Thử lại';

  @override
  String get similarPremiumTitle => 'Bài tương tự là tính năng Premium';

  @override
  String get similarPremiumBody =>
      'Với mỗi bài làm sai, AI soạn 3 bài tương tự, và thêm 2 bài dễ hơn nếu bạn lại sai.';

  @override
  String get similarSeePlans => 'Xem gói';

  @override
  String get similarNeedsAi =>
      'Chỉ bài đã được AI sắp xếp mới tạo được bài tương tự. Hãy chọn \'Phân loại lại bằng AI\' trong menu … trước.';

  @override
  String get planPremiumLine4 =>
      '3 bài tương tự do AI soạn cho mỗi bài sai (+2 bài dễ nếu lại sai)';

  @override
  String get classButton => 'Lớp';

  @override
  String get classNeedsInternet => 'Cần kết nối Internet.';

  @override
  String get classError => 'Đã xảy ra lỗi. Vui lòng thử lại sau.';

  @override
  String get classTabStudent => 'Học sinh';

  @override
  String get classTabTeacher => 'Chế độ giáo viên';

  @override
  String get joinClassIntro =>
      'Nhập mã 6 chữ số giáo viên đưa để vào lớp. Giáo viên chỉ xem được những bài bạn chọn chia sẻ.';

  @override
  String get joinClassButton => 'Vào lớp bằng mã';

  @override
  String get joinCodeLabel => 'Mã lớp (6 chữ số)';

  @override
  String get myNameLabel => 'Tên của bạn (giáo viên sẽ thấy)';

  @override
  String get join => 'Vào lớp';

  @override
  String joinedClass(String name) {
    return 'Bạn đã vào lớp \"$name\". Hãy chọn \'Chia sẻ với giáo viên\' trong menu … của bài.';
  }

  @override
  String get myClassesTitle => 'Lớp của tôi';

  @override
  String get noJoinedClass => 'Bạn chưa vào lớp nào.';

  @override
  String teacherOf(String name) {
    return 'Giáo viên: $name';
  }

  @override
  String get leaveClass => 'Rời lớp';

  @override
  String leaveClassConfirm(String name) {
    return 'Rời lớp \"$name\"? Giáo viên lớp này sẽ không còn xem được bài của bạn.';
  }

  @override
  String sharedCount(int count) {
    return 'Đã chia sẻ $count bài với giáo viên';
  }

  @override
  String get teacherIntro =>
      'Tạo lớp để nhận mã 6 chữ số. Đưa mã cho học sinh để xem bài các em chia sẻ, tiến độ ôn tập và để lại nhận xét.';

  @override
  String get createClass => 'Tạo lớp mới';

  @override
  String get classNameLabel => 'Tên lớp (vd: Toán lớp 8A)';

  @override
  String get teacherNameLabel => 'Tên giáo viên (học sinh sẽ thấy)';

  @override
  String classCreated(String name, String code) {
    return 'Đã tạo lớp \"$name\". Mã: $code';
  }

  @override
  String get myTeacherClasses => 'Lớp tôi dạy';

  @override
  String get noTeacherClass => 'Bạn chưa tạo lớp nào.';

  @override
  String studentCount(int count) {
    return '$count học sinh';
  }

  @override
  String classCodeLine(String code) {
    return 'Mã $code';
  }

  @override
  String get classCodeTitle => 'Mã lớp';

  @override
  String get copyCode => 'Sao chép mã';

  @override
  String get codeCopied => 'Đã sao chép mã. Hãy gửi cho học sinh.';

  @override
  String get shareCodeHint =>
      'Học sinh nhập mã này ở màn hình chính: [Lớp] → Học sinh → Vào lớp bằng mã.';

  @override
  String get noStudentsYet =>
      'Chưa có học sinh. Hãy đưa mã ở trên cho học sinh.';

  @override
  String studentStats(int shared, int reviewed) {
    return 'Đã chia sẻ $shared · Đã ôn $reviewed';
  }

  @override
  String neglectedCount(int count) {
    return 'Bỏ quên $count';
  }

  @override
  String get deleteClass => 'Xóa lớp';

  @override
  String deleteClassConfirm(String name) {
    return 'Xóa lớp \"$name\"? Học sinh sẽ bị rời lớp và mã sẽ không dùng được nữa.';
  }

  @override
  String get removeStudent => 'Xóa khỏi lớp';

  @override
  String removeStudentConfirm(String name) {
    return 'Xóa $name khỏi lớp?';
  }

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterNotReviewed => 'Chưa ôn';

  @override
  String get filterNeglected => 'Bỏ quên';

  @override
  String get filterReviewed => 'Đã ôn';

  @override
  String get noSharedNotes => 'Không có bài chia sẻ nào ở đây.';

  @override
  String get statusNeglected => 'Bỏ quên (hơn 2 tuần chưa ôn)';

  @override
  String similarProgress(int correct, int total) {
    return 'Bài tương tự: đúng $correct/$total';
  }

  @override
  String get commentHint => 'Viết nhận xét';

  @override
  String get send => 'Gửi';

  @override
  String get deleteComment => 'Xóa nhận xét';

  @override
  String get teacherComment => 'Nhận xét của giáo viên';

  @override
  String savedOn(String date) {
    return 'Lưu $date';
  }

  @override
  String get shareWithTeacher => 'Chia sẻ với giáo viên';

  @override
  String get stopSharing => 'Ngừng chia sẻ với giáo viên';

  @override
  String get sharedDone => 'Đã chia sẻ với giáo viên.';

  @override
  String get stopSharingDone => 'Đã ngừng chia sẻ.';

  @override
  String get sharedBadge => 'Đang chia sẻ';

  @override
  String get markReviewed => 'Đánh dấu đã ôn';

  @override
  String get unmarkReviewed => 'Bỏ đánh dấu đã ôn';

  @override
  String get markedReviewed => 'Đã đánh dấu đã ôn.';

  @override
  String get refresh => 'Làm mới';

  @override
  String get classSubjectLabel => 'Môn học (vd: Toán, Tiếng Anh)';

  @override
  String get classSubjectHelp =>
      'Nếu nhập môn, bạn chỉ thấy bài chia sẻ của môn đó. Để trống để xem tất cả các môn.';

  @override
  String get allSubjects => 'Tất cả các môn';

  @override
  String subjectLine(String subject) {
    return 'Môn: $subject · Chỉ hiện bài $subject được chia sẻ.';
  }

  @override
  String get subjectLineAll =>
      'Môn: tất cả · Mọi bài được chia sẻ đều hiện ở đây.';

  @override
  String sharedTo(String names) {
    return 'Đã chia sẻ với $names.';
  }

  @override
  String get roleQuestion => 'Bạn sẽ dùng ứng dụng thế nào?';

  @override
  String get roleStudent => 'Học sinh';

  @override
  String get roleStudentDesc =>
      'Lưu bài làm sai, vào lớp của giáo viên và nộp bài tập';

  @override
  String get roleTeacher => 'Giáo viên';

  @override
  String get roleTeacherDesc =>
      'Tạo lớp, xem bài sai của học sinh, giao và kiểm tra bài tập (trả phí)';

  @override
  String get roleParent => 'Phụ huynh';

  @override
  String get roleParentDesc =>
      'Xem bài sai và tiến độ ôn tập của con (trả phí)';

  @override
  String get roleChangeLater =>
      'Bạn có thể đổi sau ở nút ngôn ngữ góc trên bên trái.';

  @override
  String get roleChange => 'Đổi vai trò (học sinh · giáo viên · phụ huynh)';

  @override
  String roleNow(String role) {
    return 'Hiện tại: $role';
  }

  @override
  String get teacherHomeButton => 'Lớp của tôi';

  @override
  String get parentHomeButton => 'Bài sai của con';

  @override
  String get teacherPaidTitle => 'Chế độ giáo viên là tính năng trả phí';

  @override
  String get teacherPaidBody =>
      'Với Premium, bạn có thể tạo lớp và kiểm tra bài sai, bài tập của học sinh.';

  @override
  String get parentPaidTitle => 'Tính năng phụ huynh là trả phí';

  @override
  String get parentPaidBody =>
      'Với Premium, bạn có thể xem bài sai và tiến độ ôn tập của con.';

  @override
  String get parentLinkTitle => 'Kết nối phụ huynh';

  @override
  String get parentLinkIntro =>
      'Khi phụ huynh nhập mã vào ứng dụng, họ có thể xem bài sai và tiến độ ôn tập của bạn. Mã dùng được một lần trong 24 giờ.';

  @override
  String get makeParentCode => 'Tạo mã cho phụ huynh';

  @override
  String get parentCodeHint =>
      'Phụ huynh nhập mã ở: Phụ huynh → Bài sai của con → Kết nối với con.';

  @override
  String parentsLinked(int count) {
    return 'Đang kết nối với $count phụ huynh.';
  }

  @override
  String get unlinkParents => 'Ngắt kết nối phụ huynh';

  @override
  String get unlinkParentsConfirm =>
      'Ngắt kết nối tất cả phụ huynh? Họ sẽ không còn xem được bài của bạn.';

  @override
  String get parentIntro =>
      'Nhập mã 6 chữ số con tạo trong ứng dụng ([Lớp] → Kết nối phụ huynh) để xem bài sai và tiến độ ôn tập.';

  @override
  String get linkChild => 'Kết nối với con';

  @override
  String get parentCodeLabel => 'Mã kết nối (6 chữ số)';

  @override
  String get childNameLabel => 'Tên của con';

  @override
  String linkedChild(String name) {
    return 'Đã kết nối với $name.';
  }

  @override
  String get noChildren => 'Chưa kết nối với con nào.';

  @override
  String childStats(int total, int reviewed) {
    return 'Bài sai $total · Đã ôn $reviewed';
  }

  @override
  String thisWeek(int count) {
    return 'Tuần này $count bài';
  }

  @override
  String get unlinkChild => 'Ngắt kết nối';

  @override
  String unlinkChildConfirm(String name) {
    return 'Ngắt kết nối với $name?';
  }

  @override
  String get homeworkTitle => 'Bài tập';

  @override
  String get myHomework => 'Bài tập của tôi';

  @override
  String get addHomework => 'Giao bài tập';

  @override
  String get hwAdded => 'Đã giao bài tập. Học sinh sẽ thấy trong ứng dụng.';

  @override
  String get hwTitleLabel => 'Tiêu đề';

  @override
  String get hwBodyLabel => 'Nội dung (vd: làm trang 32–35)';

  @override
  String get hwNoDue => 'Không có hạn';

  @override
  String get hwPickDue => 'Hạn nộp';

  @override
  String dueOn(String date) {
    return 'Hạn $date';
  }

  @override
  String hwSubmitted(int done, int total) {
    return 'Đã nộp $done/$total';
  }

  @override
  String get noHomework => 'Chưa có bài tập.';

  @override
  String get deleteHomework => 'Xóa bài tập';

  @override
  String hwDeleteConfirm(String title) {
    return 'Xóa \"$title\"? Ảnh học sinh nộp cũng sẽ bị xóa.';
  }

  @override
  String get hwNotSubmitted => 'Chưa nộp';

  @override
  String get hwDone => 'Đã nộp';

  @override
  String hwSubmittedAt(String date) {
    return 'Nộp $date';
  }

  @override
  String get hwLate => 'Nộp muộn';

  @override
  String get hwOverdue => 'Quá hạn';

  @override
  String get hwChecked => 'Đã xem';

  @override
  String get hwCheck => 'Đánh dấu đã xem';

  @override
  String get hwStudentChecked => 'Giáo viên đã xem';

  @override
  String hwPhotoCount(int count) {
    return '$count ảnh';
  }

  @override
  String get hwSubmit => 'Chụp ảnh để nộp';

  @override
  String get hwResubmit => 'Chụp lại và nộp lại';

  @override
  String get hwAddPhoto => 'Thêm ảnh';

  @override
  String get hwSend => 'Nộp';

  @override
  String get hwSubmittedDone => 'Đã nộp bài tập.';

  @override
  String get payIntroTitle => 'Miễn phí và Premium';

  @override
  String get payIntroFree => 'Miễn phí';

  @override
  String get payIntroFreeClass => 'Vào lớp, chia sẻ bài sai, nộp bài tập';

  @override
  String payIntroPremium(String monthly, String yearly) {
    return 'Premium ($monthly/tháng · $yearly/năm)';
  }

  @override
  String get payIntroTeacherParent =>
      'Chế độ giáo viên (lớp, bài tập), tính năng phụ huynh (xem bài sai của con)';

  @override
  String get payHowTitle => 'Cách thanh toán (Google Play)';

  @override
  String get payHowCard => 'Thẻ đã lưu trong Google Play';

  @override
  String get payHowGiftCard => 'Thẻ quà tặng Google Play (bán ở cửa hàng)';

  @override
  String get payHowPhone =>
      'Thanh toán qua nhà mạng (cộng vào cước điện thoại, nếu có)';

  @override
  String get payHowParent =>
      'Nếu tài khoản do phụ huynh quản lý (Family Link), phụ huynh sẽ nhận yêu cầu duyệt khi mua';

  @override
  String get payHowCancel => 'Có thể hủy bất cứ lúc nào trong Google Play';

  @override
  String get classServerNotReady =>
      'Máy chủ cho tính năng lớp chưa sẵn sàng. Sẽ dùng được sau khi cập nhật máy chủ.';

  @override
  String get consentAgeTitle => 'Bạn đã đủ 14 tuổi chưa?';

  @override
  String get consentAgeBody =>
      'Nếu bạn dưới 14 tuổi, cần có sự đồng ý của cha mẹ hoặc người giám hộ trước khi dùng tính năng AI và lớp học. Bạn có thể chụp ảnh và sắp xếp thư mục ngay.';

  @override
  String get consentOver14 => 'Tôi từ 14 tuổi trở lên';

  @override
  String get consentUnder14 => 'Tôi dưới 14 tuổi';

  @override
  String get consentGuardianTitle => 'Gửi phụ huynh';

  @override
  String get consentGuardianLead =>
      'Con bạn cần sự đồng ý của bạn để dùng ứng dụng này. Vui lòng đọc nội dung dưới đây và tự mình đồng ý.';

  @override
  String get consentItemDevice =>
      'Ảnh và ghi chú chỉ được lưu trên điện thoại.';

  @override
  String get consentItemAi =>
      'Sắp xếp, giải thích và bài tương tự bằng AI: ảnh và nội dung bài được gửi qua máy chủ ở Seoul đến công ty AI (Anthropic, Mỹ) và không được giữ lại trên máy chủ sau khi xử lý.';

  @override
  String get consentItemClass =>
      'Lớp học và liên kết phụ huynh: tên dùng trong lớp (có thể là biệt danh) và các bài, ảnh bài tập con bạn chọn chia sẻ được lưu trên máy chủ, chỉ giáo viên lớp đó và phụ huynh đã liên kết mới xem được.';

  @override
  String get consentItemStats =>
      'Thống kê sử dụng: chỉ thu thập các con số như số lần mở ứng dụng (không có nội dung bài, ảnh hay tên). Có thể tắt trong menu.';

  @override
  String get consentItemNoAds =>
      'Không có quảng cáo hay theo dõi. Chúng tôi không thu thập email, số điện thoại hay vị trí.';

  @override
  String get consentReadPolicy => 'Xem toàn bộ chính sách quyền riêng tư';

  @override
  String get consentCheck =>
      'Tôi là cha mẹ hoặc người giám hộ hợp pháp của học sinh này và đồng ý với nội dung trên cùng chính sách quyền riêng tư.';

  @override
  String get consentAgree => 'Tôi đồng ý (phụ huynh)';

  @override
  String get consentSkip => 'Để sau\n(dùng không có AI và lớp)';

  @override
  String get consentNeeded =>
      'Cần sự đồng ý của phụ huynh. Mở nút ngôn ngữ (góc trên bên trái) › Đồng ý của phụ huynh.';

  @override
  String get consentMenu => 'Đồng ý của phụ huynh (dưới 14 tuổi)';

  @override
  String get consentStatusNone => 'Chưa đồng ý';

  @override
  String get consentStatusOver14 => 'Từ 14 tuổi trở lên';

  @override
  String get consentStatusAgreed => 'Phụ huynh đã đồng ý';

  @override
  String consentAgreedOn(String date) {
    return 'Phụ huynh đã đồng ý vào $date.';
  }

  @override
  String get consentWithdraw => 'Rút lại sự đồng ý';

  @override
  String get consentWithdrawBody =>
      'Sau khi rút lại, không thể dùng tính năng AI và lớp học/liên kết phụ huynh. Để xóa dữ liệu trên máy chủ, hãy rời lớp và xóa chia sẻ, hoặc liên hệ theo thông tin trong chính sách quyền riêng tư.';

  @override
  String get privacyPolicy => 'Chính sách quyền riêng tư';
}
