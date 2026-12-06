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
  String get planFreeLine3 => 'Mọi ảnh chỉ lưu trên điện thoại của bạn';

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
  String get planSwitchedPremium =>
      'Đã chuyển sang Premium. (Miễn phí trong thời gian thử nghiệm)';

  @override
  String get planSwitchedPremiumNoAi =>
      'Đã chuyển sang Premium. Tính năng AI sẽ bật khi kết nối máy chủ AI.';

  @override
  String get planSwitchToPremium =>
      'Chuyển sang Premium (miễn phí khi thử nghiệm)';

  @override
  String get planBackToFree => 'Quay lại bản miễn phí';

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
}
