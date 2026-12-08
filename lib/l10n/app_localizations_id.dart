// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Catatan Salah';

  @override
  String get askSubjectTitle => 'Simpan ke mata pelajaran apa?';

  @override
  String get savedPickSubjectLater =>
      'Tersimpan. Mata pelajaran bisa dipilih nanti di \"Belum diatur\".';

  @override
  String savedToFolder(String folder) {
    return 'Tersimpan di \"$folder\".';
  }

  @override
  String get savedUnsorted =>
      'Tersimpan. Untuk sekarang ada di \"Belum diatur\".';

  @override
  String get savedAiOrganizing =>
      'Tersimpan. AI sedang menentukan kelas dan mata pelajaran…';

  @override
  String organizedToFolder(String folder) {
    return 'Dimasukkan ke \"$folder\".';
  }

  @override
  String organizeFailed(String error) {
    return 'Gagal mengatur: $error';
  }

  @override
  String get planPremiumInUse => 'Menggunakan Premium';

  @override
  String get planFreeSwitch => 'Versi gratis, beralih ke Premium';

  @override
  String get planPremium => 'Premium';

  @override
  String get planFree => 'Gratis';

  @override
  String get myFolders => 'Folder saya';

  @override
  String get takePhoto => 'Foto soal';

  @override
  String folderCreated(String folder) {
    return 'Folder \"$folder\" dibuat.';
  }

  @override
  String get levelOther => 'Lainnya';

  @override
  String get emptyHome =>
      'Belum ada soal yang disimpan.\nFoto soal yang salah dengan kamera di bawah.';

  @override
  String get unsortedNoSubject => 'Soal tanpa mata pelajaran';

  @override
  String get unsortedForAi => 'Menunggu diurutkan AI';

  @override
  String get unsortedAiPending =>
      'Tersimpan · diurutkan otomatis setelah AI terhubung';

  @override
  String get organizing => 'Sedang diatur';

  @override
  String get unsorted => 'Belum diatur';

  @override
  String get newSubjectFolder => 'Folder mata pelajaran baru';

  @override
  String get language => 'Bahasa';

  @override
  String get systemLanguage => 'Ikuti perangkat';

  @override
  String get aiNotConnected => 'Server AI belum terhubung.';

  @override
  String get organizeError => 'Gagal mengatur.';

  @override
  String get explainError => 'Gagal membuat pembahasan.';

  @override
  String get cannotOpenPhoto => 'Foto tidak bisa dibuka.';

  @override
  String get saveToNoteTitle => 'Simpan ke catatan salah?';

  @override
  String saveAttachTitle(String label) {
    return 'Simpan bagian ini sebagai $label?';
  }

  @override
  String get saveToNoteBody =>
      'Soal di dalam kotak akan disimpan.\nJika kotaknya kurang pas, ketuk \"Atur\" lalu geser sudutnya.';

  @override
  String saveAttachBody(String label) {
    return '$label di dalam kotak akan dilampirkan ke soal ini.\nJika kotaknya kurang pas, ketuk \"Atur\" lalu geser sudutnya.';
  }

  @override
  String get retake => 'Foto ulang';

  @override
  String get adjustRange => 'Atur';

  @override
  String get save => 'Simpan';

  @override
  String saveFailed(String error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String detectFailed(String error) {
    return 'Soal tidak ditemukan: $error';
  }

  @override
  String get recognizeTitle => 'Kenali soal';

  @override
  String get saving => 'Menyimpan…';

  @override
  String get detecting => 'Mencari soal…';

  @override
  String cameraOpenFailed(String error) {
    return 'Kamera tidak bisa dibuka: $error';
  }

  @override
  String captureFailed(String error) {
    return 'Gagal memotret: $error';
  }

  @override
  String get cameraHint => 'Posisikan soal di dalam bingkai · foto tanpa suara';

  @override
  String get pickFromGallery => 'Pilih dari galeri';

  @override
  String get closeCamera => 'Tutup';

  @override
  String get flash => 'Lampu kilat';

  @override
  String planCurrent(String plan) {
    return 'Anda memakai versi $plan';
  }

  @override
  String get planFreeLine1 =>
      'Menanyakan mata pelajaran untuk setiap foto soal';

  @override
  String get planFreeLine2 =>
      'Foto kunci jawaban dan pembahasan sendiri untuk dilampirkan';

  @override
  String get planPremiumTitle => 'Premium (AI)';

  @override
  String get planPremiumLine1 =>
      'AI mengatur soal ke folder kelas dan mata pelajaran';

  @override
  String get planPremiumLine2 => 'Menulis ulang soal dengan teks yang rapi';

  @override
  String get planPremiumLine3 =>
      'Ketuk [Jawaban] atau [Pembahasan] dan AI menulis penyelesaiannya';

  @override
  String get inUse => 'Aktif';

  @override
  String get moveToWhichFolder => 'Pindahkan ke folder mana?';

  @override
  String get currentFolder => 'Folder saat ini';

  @override
  String get newFolder => 'Folder baru';

  @override
  String get newFolderTitle => 'Folder baru';

  @override
  String get levelFieldLabel => 'Kelas atau ujian (opsional)';

  @override
  String get levelFieldHint => 'cth: Kelas 10, UTBK';

  @override
  String get subjectFieldLabel => 'Mata pelajaran';

  @override
  String get subjectFieldHint => 'cth: Matematika';

  @override
  String get cancel => 'Batal';

  @override
  String get create => 'Buat';

  @override
  String get myLevelDefault => 'Mata pelajaran saya';

  @override
  String get answer => 'Jawaban';

  @override
  String get explanation => 'Pembahasan';

  @override
  String noPhotoYetTitle(String label) {
    return 'Belum ada foto $label';
  }

  @override
  String noPhotoYetBody(String label) {
    return 'Foto $label dari buku atau kunci jawaban dan lampirkan ke soal ini?';
  }

  @override
  String get later => 'Nanti';

  @override
  String shootLabel(String label) {
    return 'Foto $label';
  }

  @override
  String movedToFolder(String folder) {
    return 'Dipindahkan ke \"$folder\".';
  }

  @override
  String get hideOriginal => 'Sembunyikan foto asli';

  @override
  String get showOriginal => 'Lihat foto asli';

  @override
  String get shootAnswerPhoto => 'Foto jawaban';

  @override
  String get reshootAnswerPhoto => 'Foto ulang jawaban';

  @override
  String get shootExplainPhoto => 'Foto pembahasan';

  @override
  String get reshootExplainPhoto => 'Foto ulang pembahasan';

  @override
  String get reorganizeAi => 'Atur ulang dengan AI';

  @override
  String get usesOneCredit => 'Memakai 1 kredit';

  @override
  String get moveToOtherFolder => 'Pindahkan ke folder lain';

  @override
  String get deleteProblem => 'Hapus soal ini';

  @override
  String get deleteConfirmTitle => 'Hapus soal ini?';

  @override
  String get deleteConfirmBody => 'Soal yang dihapus tidak bisa dikembalikan.';

  @override
  String get delete => 'Hapus';

  @override
  String get deleted => 'Soal dihapus.';

  @override
  String get organizeAllAi => 'Atur semua dengan AI';

  @override
  String get emptyFolder =>
      'Belum ada soal.\nFoto soal lalu pilih mata pelajaran ini untuk menambahkannya.';

  @override
  String get deleteEmptyFolder => 'Hapus folder kosong';

  @override
  String get writingSolution => 'Menulis penyelesaian…';

  @override
  String get more => 'Lainnya';

  @override
  String get aiTranscribing => 'AI sedang menulis ulang soal…';

  @override
  String get organizeWithAi => 'Atur dengan AI';

  @override
  String get pickSubject => 'Pilih mata pelajaran';

  @override
  String get notConfident => 'Foto buram atau terpotong, jadi AI kurang yakin.';

  @override
  String get noExplanationYet => 'Belum ada pembahasan.';

  @override
  String problemCount(int count) {
    return '$count soal';
  }

  @override
  String planFreeLimitLine(int count) {
    return 'Simpan hingga $count soal per hari';
  }

  @override
  String buyMonthly(String price) {
    return '$price / bulan';
  }

  @override
  String buyYearly(String price) {
    return '$price / tahun';
  }

  @override
  String get yearlySave => 'Paling hemat';

  @override
  String get priceMonthlyDefault => '₩4,900';

  @override
  String get priceYearlyDefault => '₩39,000';

  @override
  String get subscriptionNote =>
      'Batalkan kapan saja di Google Play. Setelah dibatalkan, Premium tetap aktif sampai akhir periode yang sudah dibayar.';

  @override
  String get restorePurchase => 'Sudah berlangganan? Pulihkan';

  @override
  String get manageSubscription => 'Kelola atau batalkan (Google Play)';

  @override
  String get testPremiumSwitch =>
      'Khusus uji coba: aktifkan Premium tanpa bayar';

  @override
  String get freeLimitTitle => 'Jatah simpan gratis hari ini sudah habis';

  @override
  String freeLimitBody(int count) {
    return 'Versi gratis bisa menyimpan hingga $count soal per hari. Coba lagi besok, atau pakai Premium untuk simpan tanpa batas.';
  }

  @override
  String get seePremium => 'Lihat Premium';

  @override
  String get billingNotReady =>
      'Pembayaran belum bisa dilakukan. Pastikan aplikasi dipasang dari Google Play dan internet tersambung.';

  @override
  String billingFailed(String error) {
    return 'Pembayaran gagal. $error';
  }

  @override
  String get billingPending =>
      'Pembayaran sedang diproses. Premium aktif setelah selesai.';

  @override
  String get billingThanks => 'Premium sudah aktif. Terima kasih!';

  @override
  String get billingRestored => 'Langganan Premium dipulihkan.';

  @override
  String get billingNothingToRestore =>
      'Tidak ada langganan Premium di akun Google ini.';

  @override
  String planPremiumMonthlyLine(int count) {
    return 'Simpan hingga $count soal per bulan';
  }

  @override
  String get monthlyLimitTitle => 'Jatah simpan bulan ini sudah habis';

  @override
  String monthlyLimitBody(int count) {
    return 'Premium mencakup $count simpan per bulan. Akan diisi ulang tanggal 1 bulan depan.';
  }

  @override
  String get similarButton => 'Soal serupa';

  @override
  String get similarTitle => 'Latihan soal serupa';

  @override
  String get similarMaking => 'AI sedang membuat 3 soal serupa…';

  @override
  String get similarMakingEasy => 'AI sedang membuat 2 soal yang lebih mudah…';

  @override
  String get similarError => 'Gagal membuat soal serupa.';

  @override
  String get similarOriginal => 'Soal yang salah';

  @override
  String get similarKindTwin => 'Soal kembar, angka diganti';

  @override
  String get similarKindVariant => 'Syarat diubah';

  @override
  String get similarKindHarder => 'Satu tingkat lebih sulit';

  @override
  String get similarKindEasier => 'Soal lebih mudah';

  @override
  String get similarShowAnswer => 'Lihat jawaban';

  @override
  String get similarIGotIt => 'Saya benar';

  @override
  String get similarIMissed => 'Saya salah';

  @override
  String get similarCorrect => 'Benar!';

  @override
  String get similarWrong => 'Belum tepat. Baca pembahasannya.';

  @override
  String get similarAllCorrect => 'Semua benar! Konsep ini sudah kamu kuasai.';

  @override
  String get similarSomeWrong =>
      'Masih ada yang salah. Coba 2 soal yang lebih mudah?';

  @override
  String get similarMoreEasy => 'Kerjakan 2 soal lebih mudah';

  @override
  String get similarFinished =>
      'Selesai! Baca lagi pembahasannya, lalu kerjakan ulang soal aslinya.';

  @override
  String get similarRestart => 'Ulangi dari awal';

  @override
  String get similarRetry => 'Coba lagi';

  @override
  String get similarPremiumTitle => 'Soal serupa adalah fitur Premium';

  @override
  String get similarPremiumBody =>
      'Untuk setiap soal yang salah, AI membuat 3 soal serupa, dan 2 soal lebih mudah jika salah lagi.';

  @override
  String get similarSeePlans => 'Lihat paket';

  @override
  String get similarNeedsAi =>
      'Hanya soal yang dirapikan AI yang bisa dibuatkan soal serupa. Pilih \'Atur ulang dengan AI\' di menu … dulu.';

  @override
  String get planPremiumLine4 =>
      '3 soal serupa dari AI untuk tiap soal salah (+2 lebih mudah jika salah lagi)';

  @override
  String get classButton => 'Kelas';

  @override
  String get classNeedsInternet => 'Perlu koneksi internet.';

  @override
  String get classError => 'Terjadi kesalahan. Coba lagi sebentar lagi.';

  @override
  String get classTabStudent => 'Siswa';

  @override
  String get classTabTeacher => 'Mode guru';

  @override
  String get joinClassIntro =>
      'Masukkan kode 6 angka dari guru untuk bergabung ke kelas. Guru hanya bisa melihat soal yang Anda pilih untuk dibagikan.';

  @override
  String get joinClassButton => 'Gabung dengan kode';

  @override
  String get joinCodeLabel => 'Kode kelas (6 angka)';

  @override
  String get myNameLabel => 'Nama Anda (terlihat oleh guru)';

  @override
  String get join => 'Gabung';

  @override
  String joinedClass(String name) {
    return 'Anda bergabung ke \"$name\". Pilih \'Bagikan ke guru\' di menu … pada soal.';
  }

  @override
  String get myClassesTitle => 'Kelas saya';

  @override
  String get noJoinedClass => 'Anda belum bergabung ke kelas mana pun.';

  @override
  String teacherOf(String name) {
    return 'Guru: $name';
  }

  @override
  String get leaveClass => 'Keluar kelas';

  @override
  String leaveClassConfirm(String name) {
    return 'Keluar dari \"$name\"? Guru kelas ini tidak bisa lagi melihat soal Anda.';
  }

  @override
  String sharedCount(int count) {
    return '$count soal dibagikan ke guru';
  }

  @override
  String get teacherIntro =>
      'Buat kelas untuk mendapat kode 6 angka. Berikan ke siswa untuk melihat soal yang mereka bagikan, progres mengulang, dan memberi komentar.';

  @override
  String get createClass => 'Buat kelas baru';

  @override
  String get classNameLabel => 'Nama kelas (mis. Matematika 8A)';

  @override
  String get teacherNameLabel => 'Nama guru (terlihat oleh siswa)';

  @override
  String classCreated(String name, String code) {
    return 'Kelas \"$name\" dibuat. Kode: $code';
  }

  @override
  String get myTeacherClasses => 'Kelas yang saya ajar';

  @override
  String get noTeacherClass => 'Anda belum membuat kelas.';

  @override
  String studentCount(int count) {
    return '$count siswa';
  }

  @override
  String classCodeLine(String code) {
    return 'Kode $code';
  }

  @override
  String get classCodeTitle => 'Kode kelas';

  @override
  String get copyCode => 'Salin kode';

  @override
  String get codeCopied => 'Kode disalin. Kirimkan ke siswa.';

  @override
  String get shareCodeHint =>
      'Siswa memasukkan kode ini dari layar utama: [Kelas] → Siswa → Gabung dengan kode.';

  @override
  String get noStudentsYet => 'Belum ada siswa. Bagikan kode di atas ke siswa.';

  @override
  String studentStats(int shared, int reviewed) {
    return 'Dibagikan $shared · Sudah diulang $reviewed';
  }

  @override
  String neglectedCount(int count) {
    return 'Terabaikan $count';
  }

  @override
  String get deleteClass => 'Hapus kelas';

  @override
  String deleteClassConfirm(String name) {
    return 'Hapus \"$name\"? Siswa akan dikeluarkan dan kode tidak bisa dipakai lagi.';
  }

  @override
  String get removeStudent => 'Keluarkan dari kelas';

  @override
  String removeStudentConfirm(String name) {
    return 'Keluarkan $name dari kelas?';
  }

  @override
  String get filterAll => 'Semua';

  @override
  String get filterNotReviewed => 'Belum diulang';

  @override
  String get filterNeglected => 'Terabaikan';

  @override
  String get filterReviewed => 'Sudah diulang';

  @override
  String get noSharedNotes => 'Tidak ada soal yang dibagikan di sini.';

  @override
  String get statusNeglected =>
      'Terabaikan (lebih dari 2 minggu belum diulang)';

  @override
  String similarProgress(int correct, int total) {
    return 'Soal serupa: $correct dari $total benar';
  }

  @override
  String get commentHint => 'Tulis komentar';

  @override
  String get send => 'Kirim';

  @override
  String get deleteComment => 'Hapus komentar';

  @override
  String get teacherComment => 'Komentar guru';

  @override
  String savedOn(String date) {
    return 'Disimpan $date';
  }

  @override
  String get shareWithTeacher => 'Bagikan ke guru';

  @override
  String get stopSharing => 'Berhenti berbagi ke guru';

  @override
  String get sharedDone => 'Dibagikan ke guru.';

  @override
  String get stopSharingDone => 'Berhenti berbagi.';

  @override
  String get sharedBadge => 'Dibagikan ke guru';

  @override
  String get markReviewed => 'Tandai sudah diulang';

  @override
  String get unmarkReviewed => 'Batalkan tanda sudah diulang';

  @override
  String get markedReviewed => 'Ditandai sudah diulang.';

  @override
  String get refresh => 'Muat ulang';

  @override
  String get classSubjectLabel =>
      'Mata pelajaran (mis. Matematika, Bahasa Inggris)';

  @override
  String get classSubjectHelp =>
      'Jika diisi, Anda hanya melihat soal yang dibagikan untuk mata pelajaran itu. Kosongkan untuk melihat semua.';

  @override
  String get allSubjects => 'Semua mata pelajaran';

  @override
  String subjectLine(String subject) {
    return 'Mata pelajaran: $subject · Hanya soal $subject yang dibagikan yang tampil.';
  }

  @override
  String get subjectLineAll =>
      'Mata pelajaran: semua · Semua soal yang dibagikan tampil di sini.';

  @override
  String sharedTo(String names) {
    return 'Dibagikan ke $names.';
  }

  @override
  String get roleQuestion => 'Bagaimana Anda akan memakai aplikasi ini?';

  @override
  String get roleStudent => 'Siswa';

  @override
  String get roleStudentDesc =>
      'Kumpulkan soal yang salah, gabung kelas guru, dan kumpulkan PR';

  @override
  String get roleTeacher => 'Guru';

  @override
  String get roleTeacherDesc =>
      'Buat kelas, lihat kesalahan siswa, beri dan periksa PR (berbayar)';

  @override
  String get roleParent => 'Orang tua';

  @override
  String get roleParentDesc =>
      'Lihat kesalahan dan progres mengulang anak (berbayar)';

  @override
  String get roleChangeLater =>
      'Anda bisa menggantinya nanti dari tombol bahasa di kiri atas.';

  @override
  String get roleChange => 'Ganti peran (siswa · guru · orang tua)';

  @override
  String roleNow(String role) {
    return 'Sekarang: $role';
  }

  @override
  String get teacherHomeButton => 'Kelas saya';

  @override
  String get parentHomeButton => 'Catatan anak';

  @override
  String get teacherPaidTitle => 'Mode guru adalah fitur berbayar';

  @override
  String get teacherPaidBody =>
      'Dengan Premium Anda bisa membuat kelas dan memeriksa kesalahan serta PR siswa.';

  @override
  String get parentPaidTitle => 'Fitur orang tua berbayar';

  @override
  String get parentPaidBody =>
      'Dengan Premium Anda bisa melihat kesalahan dan progres mengulang anak.';

  @override
  String get parentLinkTitle => 'Hubungkan orang tua';

  @override
  String get parentLinkIntro =>
      'Saat orang tua memasukkan kode di aplikasinya, mereka bisa melihat kesalahan dan progres Anda. Kode berlaku sekali dalam 24 jam.';

  @override
  String get makeParentCode => 'Buat kode orang tua';

  @override
  String get parentCodeHint =>
      'Orang tua memasukkan kode di: Orang tua → Catatan anak → Hubungkan anak.';

  @override
  String parentsLinked(int count) {
    return 'Terhubung dengan $count orang tua.';
  }

  @override
  String get unlinkParents => 'Putuskan orang tua';

  @override
  String get unlinkParentsConfirm =>
      'Putuskan semua orang tua? Mereka tidak bisa lagi melihat soal Anda.';

  @override
  String get parentIntro =>
      'Masukkan kode 6 angka yang dibuat anak di aplikasinya ([Kelas] → Hubungkan orang tua) untuk melihat kesalahan dan progresnya.';

  @override
  String get linkChild => 'Hubungkan anak';

  @override
  String get parentCodeLabel => 'Kode penghubung (6 angka)';

  @override
  String get childNameLabel => 'Nama anak';

  @override
  String linkedChild(String name) {
    return 'Terhubung dengan $name.';
  }

  @override
  String get noChildren => 'Belum ada anak yang terhubung.';

  @override
  String childStats(int total, int reviewed) {
    return 'Kesalahan $total · Sudah diulang $reviewed';
  }

  @override
  String thisWeek(int count) {
    return 'Minggu ini $count soal';
  }

  @override
  String get unlinkChild => 'Putuskan';

  @override
  String unlinkChildConfirm(String name) {
    return 'Putuskan $name?';
  }

  @override
  String get homeworkTitle => 'PR';

  @override
  String get myHomework => 'PR saya';

  @override
  String get addHomework => 'Beri PR';

  @override
  String get hwAdded => 'PR diberikan. Siswa akan melihatnya di aplikasi.';

  @override
  String get hwTitleLabel => 'Judul';

  @override
  String get hwBodyLabel => 'Isi (mis. kerjakan halaman 32–35)';

  @override
  String get hwNoDue => 'Tanpa tenggat';

  @override
  String get hwPickDue => 'Tenggat';

  @override
  String dueOn(String date) {
    return 'Tenggat $date';
  }

  @override
  String hwSubmitted(int done, int total) {
    return 'Terkumpul $done/$total';
  }

  @override
  String get noHomework => 'Belum ada PR.';

  @override
  String get deleteHomework => 'Hapus PR';

  @override
  String hwDeleteConfirm(String title) {
    return 'Hapus \"$title\"? Foto yang dikumpulkan siswa juga terhapus.';
  }

  @override
  String get hwNotSubmitted => 'Belum';

  @override
  String get hwDone => 'Sudah';

  @override
  String hwSubmittedAt(String date) {
    return 'Dikumpulkan $date';
  }

  @override
  String get hwLate => 'Terlambat';

  @override
  String get hwOverdue => 'Lewat tenggat';

  @override
  String get hwChecked => 'Diperiksa';

  @override
  String get hwCheck => 'Tandai diperiksa';

  @override
  String get hwStudentChecked => 'Guru sudah memeriksa';

  @override
  String hwPhotoCount(int count) {
    return '$count foto';
  }

  @override
  String get hwSubmit => 'Foto untuk mengumpulkan';

  @override
  String get hwResubmit => 'Foto ulang dan kumpulkan lagi';

  @override
  String get hwAddPhoto => 'Tambah foto';

  @override
  String get hwSend => 'Kumpulkan';

  @override
  String get hwSubmittedDone => 'PR dikumpulkan.';

  @override
  String get payIntroTitle => 'Gratis dan Premium';

  @override
  String get payIntroFree => 'Gratis';

  @override
  String get payIntroFreeClass =>
      'Gabung kelas guru, bagikan kesalahan, kumpulkan PR';

  @override
  String payIntroPremium(String monthly, String yearly) {
    return 'Premium ($monthly/bulan · $yearly/tahun)';
  }

  @override
  String get payIntroTeacherParent =>
      'Mode guru (kelas, PR) dan fitur orang tua (catatan anak)';

  @override
  String get payHowTitle => 'Cara bayar (Google Play)';

  @override
  String get payHowCard => 'Kartu yang tersimpan di Google Play';

  @override
  String get payHowGiftCard => 'Kartu hadiah Google Play (dijual di toko)';

  @override
  String get payHowPhone =>
      'Tagihan operator (ditambahkan ke tagihan ponsel, jika tersedia)';

  @override
  String get payHowParent =>
      'Jika akun dikelola orang tua (Family Link), orang tua akan menerima permintaan persetujuan';

  @override
  String get payHowCancel => 'Bisa dibatalkan kapan saja di Google Play';

  @override
  String get classServerNotReady =>
      'Server fitur kelas belum siap. Bisa dipakai setelah server diperbarui.';

  @override
  String get surveyTitle =>
      'Bagaimana pengalaman Anda dengan Catatan Kesalahan?';

  @override
  String get surveyIntro => 'Hanya 1 menit. Nama Anda tidak dikirim.';

  @override
  String get surveySatisfaction => 'Seberapa puas Anda?';

  @override
  String get surveyWantAgain => 'Apakah Anda ingin terus memakainya?';

  @override
  String get surveyYes => 'Ya';

  @override
  String get surveyNo => 'Tidak';

  @override
  String get surveyHelpedStudent => 'Apakah membantu belajar atau nilai Anda?';

  @override
  String get surveyHelpedParent =>
      'Apakah membantu Anda memantau belajar anak?';

  @override
  String get surveyHelpedTeacher => 'Apakah membantu Anda mengelola siswa?';

  @override
  String get surveyReview => 'Ulasan satu kalimat (opsional)';

  @override
  String get surveyReviewHint =>
      'mis. Saya mengulang soal yang salah dan benar saat ujian';

  @override
  String get surveyQuoteOk =>
      'Ulasan ini boleh dibagikan tanpa nama (layar guru, materi aplikasi)';

  @override
  String get surveySend => 'Kirim';

  @override
  String get surveyThanks => 'Terima kasih! Masukan Anda terkirim.';

  @override
  String get surveyMenu => 'Kirim masukan (survei singkat)';

  @override
  String get statsShareMenu => 'Kirim statistik penggunaan';

  @override
  String get statsShareDesc =>
      'Hanya angka seperti jumlah buka aplikasi dan soal salah. Guru hanya melihat total kelas.';

  @override
  String get statsButton => 'Statistik & survei';

  @override
  String get statsIntro =>
      'Hanya total dan rata-rata kelas yang ditampilkan, bukan data tiap siswa. Ketuk [Salin ringkasan] untuk teks proposal atau pengajuan.';

  @override
  String get statsAllClasses => 'Semua kelas';

  @override
  String statsWeeks(int n) {
    return '$n minggu terakhir';
  }

  @override
  String statsTooSmall(int n) {
    return 'Angka muncul jika kelas punya minimal $n siswa (agar tidak bisa ditebak siapa).';
  }

  @override
  String get statsActive => 'Siswa yang memakai';

  @override
  String statsActiveValue(int a, int b) {
    return '$a/$b';
  }

  @override
  String get statsWeeklyActive => 'Siswa aktif per minggu (rata-rata)';

  @override
  String get statsOpens => 'Buka per siswa per minggu';

  @override
  String get statsDays => 'Hari dipakai per minggu (rata-rata)';

  @override
  String get statsAdded => 'Soal salah ditambahkan';

  @override
  String get statsReviewed => 'Soal salah selesai diulas';

  @override
  String get statsRepeat => 'Tingkat salah ulang (tipe sama)';

  @override
  String statsRepeatChange(String a, String b) {
    return '2 minggu pertama $a% → 2 minggu terakhir $b%';
  }

  @override
  String get statsRepeatHint =>
      'Persentase soal serupa (tipe sama) yang dijawab salah. Makin rendah makin baik. Periode dengan kurang dari 5 percobaan dilewati.';

  @override
  String get statsHomework => 'Tingkat pengumpulan PR';

  @override
  String statsHomeworkLine(int n, int sub, int exp) {
    return '$n PR · $sub/$exp dikumpulkan';
  }

  @override
  String get statsSurvey => 'Hasil survei';

  @override
  String statsSurveyLine(int n, String sat, int want) {
    return '$n respons · kepuasan $sat/5 · ingin terus memakai $want%';
  }

  @override
  String statsHelpedLine(String v) {
    return 'Membantu $v/5';
  }

  @override
  String get statsNoSurvey =>
      'Belum ada respons. Aplikasi bertanya sekali setelah sekitar 2 minggu, atau pakai [Kirim masukan] di menu bahasa.';

  @override
  String get statsQuotes => 'Ulasan (setuju dibagikan tanpa nama)';

  @override
  String get statsWeekly => 'Per minggu';

  @override
  String get statsColWeek => 'Minggu';

  @override
  String get statsColActive => 'Siswa';

  @override
  String get statsColOpens => 'Buka';

  @override
  String get statsColAdded => 'Salah';

  @override
  String get statsColReviewed => 'Ulas';

  @override
  String get statsColRepeat => 'Ulang';

  @override
  String get statsCopy => 'Salin ringkasan';

  @override
  String get statsCopied =>
      'Ringkasan disalin. Tempel ke pengajuan atau proposal Anda.';

  @override
  String statsSummaryHeader(String start, int n, int students) {
    return 'Hasil Catatan Kesalahan (sejak $start, $n minggu, $students siswa)';
  }

  @override
  String get statsButtonDesc =>
      'Angka penggunaan dan hasil survei kelas (total saja)';

  @override
  String get surveyNeedsGuardian =>
      'Jika di bawah 14 tahun, orang tua/wali perlu menyetujui sebelum survei dikirim.';
}
