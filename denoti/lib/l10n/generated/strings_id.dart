// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class StringsId extends Strings {
  StringsId([String locale = 'id']) : super(locale);

  @override
  String get welcomeTitle => 'Apa yang membuat\nharimu lebih baik?';

  @override
  String get welcomeJournal => 'Suasana hati dan catatan';

  @override
  String get welcomeJournalDetail => 'Nilai pekerjaan, olahraga, dan hubungan.';

  @override
  String get welcomePlans => 'Jadwal berulang';

  @override
  String get welcomePlansDetail => 'Tugas, pengingat, dan alarm.';

  @override
  String get welcomeStats => 'Statistik dan kalender';

  @override
  String get welcomeStatsDetail => 'Kapan suasana hatimu lebih baik?';

  @override
  String get localPhone => 'Catatan hanya di ponselmu';

  @override
  String get localMac => 'Catatan hanya di Mac milikmu';

  @override
  String get localDetail => 'Gratis tanpa perlu mendaftar.';

  @override
  String get sync => 'Sinkronisasi antarperangkat';

  @override
  String get syncDetail => 'Segera hadir · US\$5 per bulan';

  @override
  String get syncPrivacy =>
      'Server menyimpan perubahan terenkripsi hingga diterima, paling lama 30 hari.';

  @override
  String get syncOnlineOnly =>
      'Kedua perangkat harus online secara bersamaan. Perubahan tetap tersimpan di perangkat asal sampai perangkat lain mengonfirmasi penerimaannya.';

  @override
  String get syncConsentRequired =>
      'Pengiriman tertunda memerlukan persetujuanmu lagi.';

  @override
  String get syncQueueConsent => 'Aktifkan pengiriman tertunda';

  @override
  String get syncQueueTerms =>
      'Saat kamu membuka Denoti, perubahan diterima otomatis meskipun perangkat lain sedang offline. Sinkronisasi memakai enkripsi ujung ke ujung. Menonaktifkannya akan menghentikan transfer. Server menghapus perubahan yang sudah diterima setelah perangkat tujuan mengonfirmasi penyimpanan atau paling lambat setelah 30 hari.';

  @override
  String get authTitle => 'Akun';

  @override
  String get authLocal => 'Mode lokal';

  @override
  String get authLocalInfo =>
      'Saat Anda masuk, Denoti otomatis menyinkronkan riwayat, perubahan, dan penghapusan antarperangkat dengan akun yang sama untuk kategori yang dipilih di keduanya. Jika kategori terkait diaktifkan, nilai harian penghitung dan tautan tugas ke “Hubungan” juga disinkronkan.';

  @override
  String get authUnavailable => 'Fitur masuk belum dikonfigurasi di versi ini.';

  @override
  String get authSignIn => 'Masuk tanpa kata sandi Denoti';

  @override
  String get authEnter => 'Masuk ke Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Masuk dengan $provider';
  }

  @override
  String get authConnected => 'Berhasil masuk';

  @override
  String get authMethods => 'Metode masuk';

  @override
  String get authCode => 'Kode sekali pakai';

  @override
  String get authCodeHint =>
      'Salin kode 12 karakter dari halaman Denoti di browser dan tempel di sini dalam 2 menit.';

  @override
  String get authCodeInvalid =>
      'Kode tidak valid atau sudah kedaluwarsa. Ulangi proses masuk.';

  @override
  String get authLink => 'Tambahkan metode masuk';

  @override
  String get authConfirmLink =>
      'Tambahkan metode masuk ini ke profil saat ini? Gunakan hanya akun milikmu sendiri.';

  @override
  String get authConflict =>
      'Metode masuk ini sudah terhubung ke profil lain atau sudah ditambahkan.';

  @override
  String get authError => 'Gagal masuk. Coba lagi.';

  @override
  String get authSignOut => 'Keluar dari akun';

  @override
  String get authSessionEnded => 'Sesimu telah berakhir. Silakan masuk lagi.';

  @override
  String get authSignOutError =>
      'Gagal mengakhiri sesi di server. Periksa koneksimu lalu coba lagi.';

  @override
  String get trustTitle => 'Perangkat tepercaya';

  @override
  String get trustStart => 'Coba hubungkan lagi';

  @override
  String get trustHere => 'Perangkat ini';

  @override
  String get trustReady => 'Tepercaya';

  @override
  String get trustRefresh => 'Muat ulang daftar';

  @override
  String get trustRevoke => 'Cabut akses';

  @override
  String get trustRevokeHint =>
      'Akun di perangkat tersebut akan keluar. Entri lokal tetap tersimpan. Untuk menghubungkannya kembali, masuk lagi di perangkat tersebut.';

  @override
  String get trustReset => 'Ganti kunci perangkat';

  @override
  String get trustResetHint =>
      'Kunci saat ini akan dihapus dan sesi akan berakhir. Masuk lagi untuk membuat kunci baru.';

  @override
  String get trustDelete => 'Hapus profil';

  @override
  String get trustDeleteHint =>
      'Profil, metode masuk, dan sesi di semua perangkat akan dihapus secara permanen. Catatan lokalmu akan tetap tersimpan.';

  @override
  String get trustError =>
      'Akses tidak dapat dikonfirmasi. Muat ulang daftar dan coba lagi.';

  @override
  String get trustUnlock => 'Izinkan akses Rantai Kunci';

  @override
  String get trustUnlockHint =>
      'Untuk masuk kembali, izinkan Denoti membaca sesi yang disimpan di Rantai Kunci macOS. Masukkan kata sandi hanya di dialog sistem.';

  @override
  String get syncAwaitingPair =>
      'Masuk ke akun yang sama di perangkat lain. Sinkronisasi akan dimulai otomatis.';

  @override
  String get syncUpdateDevice => 'Perbarui dan buka Denoti di perangkat lain.';

  @override
  String get trustVaultError =>
      'Penyimpanan aman tidak tersedia. Buka kunci perangkat dan coba lagi.';

  @override
  String get trustSignOutHint =>
      'Jika kamu keluar, kunci perangkat ini akan dihapus. Catatan lokalmu akan tetap tersimpan.';

  @override
  String get syncConflicts => 'Perubahan yang bertentangan';

  @override
  String get syncConflictHint =>
      'Pilih versi yang ingin kamu simpan. Kolom lain tidak akan berubah.';

  @override
  String get syncNoConflicts => 'Semua konflik sudah diselesaikan.';

  @override
  String get syncQueue => 'Menunggu pengiriman';

  @override
  String get syncToSend => 'Menunggu dikirim';

  @override
  String get syncOnServer => 'Di server';

  @override
  String get syncNeedsChoice => 'Perlu keputusan';

  @override
  String get syncCompare => 'Bandingkan versi';

  @override
  String get syncDecideLater => 'Putuskan nanti';

  @override
  String get syncOtherDevice => 'Perangkat lain';

  @override
  String get syncMergeManually => 'Gabungkan manual';

  @override
  String get syncKeepBoth => 'Simpan keduanya';

  @override
  String get syncPreview => 'Pratinjau';

  @override
  String get syncOriginal => 'Asli';

  @override
  String get syncCopy => 'Salinan';

  @override
  String get syncLinks => 'Tautan';

  @override
  String get syncNoLinks => 'Tanpa tautan';

  @override
  String get syncChoose => 'Gunakan versi ini';

  @override
  String get syncRemoved => 'Hapus catatan';

  @override
  String get syncKeep => 'Pertahankan catatan';

  @override
  String get syncCleared => 'Kosongkan kolom';

  @override
  String get syncLocalVersion => 'Di perangkat ini';

  @override
  String get syncStale =>
      'Catatan sudah berubah. Periksa kembali setiap versi.';

  @override
  String get syncAreaName => 'Nama aspek';

  @override
  String get syncAreaIcon => 'Ikon aspek';

  @override
  String get syncAreaQuestion => 'Pertanyaan tentang aspek';

  @override
  String get syncCounterValue => 'Nilai harian penghitung';

  @override
  String get syncRelationshipLink => 'Tautan tugas ke “Hubungan”';

  @override
  String get syncEntry => 'Catatan';

  @override
  String get syncQueueHint =>
      'Perubahan tetap dalam antrean di perangkat ini hingga setiap penerima mengonfirmasi penyimpanan. Jika pengiriman tertunda aktif, server menyimpan perubahan terenkripsi paling lama 30 hari.';

  @override
  String get syncStart => 'Aktifkan sinkronisasi';

  @override
  String get syncScope =>
      'Perangkat terverifikasi hanya akan menyinkronkan riwayat tersimpan, entri baru, perubahan, dan penghapusan untuk kategori yang aktif di kedua perangkat. Ini dapat mencakup pengaturan dan nilai harian penghitung serta tautan tugas ke “Hubungan”.';

  @override
  String get syncCategories => 'Kategori sinkronisasi';

  @override
  String get syncCategoriesHint =>
      'Pilihan ini berlaku untuk perangkat ini. Riwayat tersimpan, entri baru, perubahan, dan penghapusan hanya disinkronkan untuk kategori yang aktif di kedua perangkat. Jika Anda menonaktifkan suatu kategori, kategori yang bergantung padanya juga dinonaktifkan. Data lokal tetap tersimpan. Aktifkan lampiran secara terpisah.';

  @override
  String syncRequires(String categories) {
    return 'Aktifkan $categories terlebih dahulu';
  }

  @override
  String get syncCatDay => 'Suasana hati dan teks harian';

  @override
  String get syncCatAreas => 'Bidang, kolom, dan urutan';

  @override
  String get syncCatEntries => 'Entri dan penilaian bidang';

  @override
  String get syncCatPlans => 'Tugas, pengulangan, dan subtugas';

  @override
  String get syncCatNotes => 'Catatan dan tautan';

  @override
  String get syncCatTimers => 'Timer';

  @override
  String get syncCatGoals => 'Target dan hadiah';

  @override
  String get syncCatReminders => 'Pengingat dan peringatan';

  @override
  String get syncCatAlarms => 'Alarm';

  @override
  String get syncCatCounter => 'Penghitung dan nilai harian';

  @override
  String get syncCatRelationships => 'Tautan tugas ke “Hubungan”';

  @override
  String get syncCatRules => 'Aturan batas waktu aplikasi';

  @override
  String get syncCatPreferences => 'Bahasa, tema, dan kartu statistik';

  @override
  String get syncAttachments => 'Catatan suara dan gambar';

  @override
  String get syncAttachmentsHint =>
      'Aktifkan secara terpisah di kedua perangkat yang kompatibel.';

  @override
  String get syncAttachmentsConsent =>
      'Perangkat terverifikasi akan menyinkronkan catatan suara dan gambar dari semua hari yang disimpan, termasuk hari sebelumnya, beserta perubahan dan penghapusan. Draf dan file di atas 5 MiB tetap di sini. Menonaktifkannya tidak menghapus salinan tersimpan.';

  @override
  String get syncAttachmentsLarge => 'File lokal di atas 5 MiB';

  @override
  String get syncAttachmentKeep => 'Simpan lampiran';

  @override
  String get syncExcluded =>
      'Catatan dan entri lain di bidang “Hubungan”, data siklus, draf, data kesehatan, dan pengaturan keamanan tetap di perangkat ini. Catatan suara dan gambar memerlukan persetujuan terpisah.';

  @override
  String get syncWaiting => 'Menunggu sinkronisasi';

  @override
  String get syncSending => 'Mengirim perubahan…';

  @override
  String get syncOnline => 'Terhubung';

  @override
  String get syncRetrying => 'Akan mencoba lagi secara otomatis';

  @override
  String get syncLastExchange => 'Sinkronisasi terakhir yang berhasil';

  @override
  String get syncNever => 'Belum pernah disinkronkan';

  @override
  String get syncQueued => 'Di antaranya di server';

  @override
  String get syncExpires => 'Masa simpan terdekat berakhir';

  @override
  String get syncNoPackets => 'Antrean kosong';

  @override
  String get syncRecovering => 'Memeriksa ulang';

  @override
  String get syncFailed => 'Sinkronisasi gagal';

  @override
  String get syncConnectionError =>
      'Periksa koneksi internet dan pastikan server dapat diakses.';

  @override
  String get syncLocalError =>
      'Perubahan tidak dapat disiapkan di perangkat ini.';

  @override
  String get syncNow => 'Sinkronkan sekarang';

  @override
  String get syncServerMissing =>
      'Server sinkronisasi belum diatur untuk versi ini.';

  @override
  String get syncNeedsPeer => 'Menunggu perangkat lain';

  @override
  String get syncWaitingDelivery => 'Menunggu konfirmasi penerimaan';

  @override
  String get syncReconcileHint =>
      'Masa penyimpanan telah berakhir. Denoti akan mengirim ulang perubahan terbaru.';

  @override
  String get supportTitle => 'Bantuan';

  @override
  String get supportWrite => 'Hubungi kami';

  @override
  String get supportIntro =>
      'Tim Denoti akan menerima pesanmu melalui obrolan pribadi di Telegram.';

  @override
  String get supportTopic => 'Topik';

  @override
  String get supportBug => 'Bug';

  @override
  String get supportIdea => 'Ide';

  @override
  String get supportQuestion => 'Pertanyaan';

  @override
  String get supportMessage => 'Pesan';

  @override
  String get supportHint =>
      'Apa yang terjadi atau apa yang bisa kami perbaiki?';

  @override
  String get supportContact => 'Kontak untuk balasan';

  @override
  String get supportContactHint => 'Email atau @username';

  @override
  String get supportNoContact =>
      'Tanpa kontak, kami tidak bisa membalas pesanmu.';

  @override
  String get supportInvalidContact =>
      'Masukkan email yang valid atau nama pengguna Telegram dengan format @username.';

  @override
  String get supportDevice => 'Sertakan platform dan versi aplikasi';

  @override
  String get supportPrivacyTitle => 'Apa yang dikirim';

  @override
  String get supportScreenshotAdd => 'Tambah tangkapan layar';

  @override
  String get supportScreenshot => 'Tangkapan layar';

  @override
  String get supportScreenshotPreview => 'Lihat tangkapan layar';

  @override
  String get supportScreenshotRemove => 'Hapus tangkapan layar';

  @override
  String get supportScreenshotError =>
      'Gambar tidak dapat dibuka. Pilih gambar lain.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Pesan dengan tangkapan layar dibatasi hingga $limit karakter. Persingkat teks atau hapus tangkapan layar.';
  }

  @override
  String get supportPrivacy =>
      'Hanya tangkapan layar yang kamu pilih yang dilampirkan. Sembunyikan kata sandi dan kode akses. Entri jurnal dan log kesalahan tidak ditambahkan otomatis.';

  @override
  String get supportSend => 'Kirim';

  @override
  String get supportSending => 'Mengirim…';

  @override
  String get supportSent => 'Pesan diterima';

  @override
  String get supportThanks =>
      'Terima kasih sudah membantu kami menyempurnakan Denoti!';

  @override
  String get supportNew => 'Pesan baru';

  @override
  String get supportOffline => 'Tidak ada koneksi';

  @override
  String get supportDraftSaved => 'Draf disimpan di perangkat ini.';

  @override
  String get supportDraftError => 'Draf tidak dapat disimpan di perangkat ini.';

  @override
  String get supportUnknown => 'Menunggu konfirmasi';

  @override
  String get supportUnknownDetail =>
      'Kami belum tahu apakah pesanmu sudah sampai. Periksa statusnya agar tidak terkirim dua kali.';

  @override
  String get supportCheck => 'Periksa status';

  @override
  String get supportLimited =>
      'Terlalu banyak permintaan. Coba lagi dalam satu menit.';

  @override
  String get supportDailyLimit =>
      'Dari jaringan ini, kamu bisa mengirim hingga 5 permintaan dalam 24 jam. Coba lagi nanti.';

  @override
  String get supportUnavailable => 'Gagal mengirim. Coba lagi nanti.';

  @override
  String get supportInvalid => 'Periksa pesan dan kontakmu.';

  @override
  String get supportRetry => 'Kirim ulang';

  @override
  String get supportNumber => 'Nomor permintaan';

  @override
  String get supportReply =>
      'Kami akan membalas melalui kontak yang kamu berikan.';

  @override
  String get supportTeam => 'Tim Denoti';

  @override
  String get supportExplain =>
      'Jelaskan masalah atau bagikan idemu. Tidak perlu berlangganan.';

  @override
  String get supportRequired => 'Wajib';

  @override
  String get supportSyncTitle => 'Jika perubahan belum muncul';

  @override
  String get supportSyncOnline =>
      'Hubungkan kedua perangkat ke internet dan buka Denoti di keduanya.';

  @override
  String get supportSyncAccount =>
      'Pastikan kedua perangkat menggunakan profil Denoti yang sama.';

  @override
  String get supportSyncTrust =>
      'Periksa apakah kedua perangkat tepercaya dan sinkronisasi aktif untuk data yang kamu perlukan.';

  @override
  String get supportMine => 'Permintaan saya';

  @override
  String get supportNotProvided => 'Tidak diisi';

  @override
  String get supportCheckInfo =>
      'Memeriksa status tidak akan membuat permintaan baru.';

  @override
  String get supportChecking => 'Memeriksa…';

  @override
  String get analyticsTitle => 'Analitik teknis';

  @override
  String get analyticsLocal =>
      'Denoti menghitung statistik jurnal di perangkat ini.';

  @override
  String get analyticsReport =>
      'Dengan izinmu, server sinkronisasi Denoti hanya menerima versi aplikasi, platform, dan kategori hasil sinkronisasi. Laporan tidak memuat entri jurnal atau pengenal.';

  @override
  String get analyticsRetention =>
      'Server hanya menyimpan jumlah agregat dalam memori dan mengatur ulang hitungan setiap hari pukul 00:00 UTC.';

  @override
  String get analyticsToggle => 'Kirim laporan teknis';

  @override
  String get analyticsChoice =>
      'Kamu bisa menonaktifkan laporan di sini kapan saja. Sinkronisasi akan tetap berjalan.';

  @override
  String get analyticsUnavailable =>
      'Server sinkronisasi belum diatur untuk versi ini. Laporan tidak dikirim.';

  @override
  String get planColor => 'Warna tugas';

  @override
  String get colorAuto => 'Otomatis';

  @override
  String get colorAccent => 'Aksen';

  @override
  String get colorLavender => 'Lavender';

  @override
  String get colorBlue => 'Biru';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorGold => 'Emas';

  @override
  String get colorPink => 'Merah muda';

  @override
  String get backupTitle => 'Cadangan terenkripsi';

  @override
  String get backupAutomatic => 'Pencadangan otomatis';

  @override
  String get backupAutomaticHint =>
      'Denoti menyimpan cadangan terpisah di perangkat ini 5 menit setelah perubahan terakhir.';

  @override
  String get backupAutomaticUnlock =>
      'Buat atau verifikasi cadangan manual agar Denoti dapat menyimpan kunci di Rantai Kunci perangkat ini.';

  @override
  String get backupAutomaticActive =>
      'Pencadangan otomatis dilanjutkan saat aplikasi dibuka kuncinya atau dimulai ulang.';

  @override
  String get backupAutomaticKeyError =>
      'Kunci cadangan di Rantai Kunci tidak dapat diakses. Verifikasi ulang cadangan manual.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Pencadangan otomatis nonaktif. Buka kunci Rantai Kunci untuk menghapus kunci yang tersimpan.';

  @override
  String get backupAutomaticKeyPending => 'Memeriksa Rantai Kunci…';

  @override
  String get backupAutomaticFailed => 'Cadangan otomatis gagal diperbarui.';

  @override
  String get backupAutomaticExport => 'Simpan cadangan otomatis…';

  @override
  String get backupAutomaticLatest => 'Cadangan terakhir di perangkat ini';

  @override
  String get backupFolderLatest => 'Terakhir disimpan ke folder';

  @override
  String get backupTimeUnknown => 'Belum ada data';

  @override
  String get backupFolder => 'Folder cadangan tambahan';

  @override
  String get backupFolderHint =>
      'Denoti menyimpan 7 cadangan terenkripsi terbaru dari perangkat ini di folder pilihanmu pada perangkat atau di iCloud Drive.';

  @override
  String get backupFolderChoose => 'Pilih folder…';

  @override
  String get backupFolderChange => 'Ganti folder…';

  @override
  String get backupFolderRemove => 'Berhenti memakai folder ini';

  @override
  String get backupFolderError =>
      'Folder ini tidak dapat digunakan. Periksa izin atau pilih folder lain.';

  @override
  String get backupFolderWriteError =>
      'Salinan lokal aman. Salinan tambahan gagal disimpan.';

  @override
  String get backupFolderLocal => 'Hanya di perangkat ini';

  @override
  String get backupAutomaticReadError => 'Gagal memuat pengaturan ini.';

  @override
  String get backupAutomaticError => 'Pilihanmu gagal disimpan. Coba lagi.';

  @override
  String get backupIntro =>
      'Cadangan berisi entri jurnal, catatan suara, dan gambar. Kamu bisa membuat dan memeriksanya tanpa masuk ke akun.';

  @override
  String get backupPasswordHint =>
      'Gunakan kata sandi tersendiri dengan minimal 12 karakter. Simpan di tempat yang aman. Denoti tidak dapat memulihkannya.';

  @override
  String get backupCreate => 'Buat dan verifikasi';

  @override
  String get backupReplace => 'Ganti cadangan';

  @override
  String get backupReplacePrompt =>
      'Ganti cadangan sebelumnya setelah cadangan baru berhasil diverifikasi?';

  @override
  String get backupVerify => 'Uji pemulihan';

  @override
  String get backupSuccess =>
      'Pemulihan berhasil diuji. Catatan jurnalmu tidak berubah.';

  @override
  String get backupCreateError =>
      'Gagal membuat dan memverifikasi cadangan. Periksa ruang penyimpanan yang tersedia lalu coba lagi.';

  @override
  String get backupVerifyError =>
      'Periksa kata sandi. Cadangan mungkin rusak atau tidak tersedia.';

  @override
  String get backupReadError => 'Gagal memeriksa apakah ada cadangan.';

  @override
  String get backupTooLarge =>
      'Jurnalmu terlalu besar untuk dicadangkan di perangkat ini.';

  @override
  String get backupExport => 'Simpan file…';

  @override
  String get backupExportHint =>
      'File akan berisi datamu saat cadangan dibuat. Kamu perlu kata sandi cadangan itu untuk membuka file.';

  @override
  String get backupExportSuccess => 'File terenkripsi berhasil disimpan.';

  @override
  String get backupExportError =>
      'File tidak dapat disimpan. Periksa ruang penyimpanan yang tersedia atau pilih folder lain.';

  @override
  String get backupExportStale =>
      'Cadangan lokal telah berubah atau tidak tersedia. Muat ulang dan coba lagi.';

  @override
  String get backupImport => 'Pulihkan dari file…';

  @override
  String get backupImportHint =>
      'Masukkan kata sandi cadangan yang dipilih untuk memeriksanya tanpa mengubah jurnalmu.';

  @override
  String get backupImportCheck => 'Periksa file';

  @override
  String get backupImportPreview => 'Pratinjau';

  @override
  String get backupImportDate => 'Tanggal perubahan file';

  @override
  String get backupImportAttachments => 'Lampiran';

  @override
  String get backupImportWarning =>
      'Pemulihan akan mengganti jurnalmu saat ini dengan data dari cadangan. Semua perubahan yang tidak ada dalam cadangan akan hilang.';

  @override
  String get backupImportReadError =>
      'File tidak dapat dibuka. Pilih cadangan berformat .denoti yang bisa kamu akses.';

  @override
  String get backupImportIncompatible =>
      'Versi Denoti ini tidak mendukung format atau struktur data cadangan ini.';

  @override
  String get backupImportTooLarge =>
      'Ukuran file melebihi batas maksimum untuk cadangan.';

  @override
  String get backupRestore => 'Pulihkan jurnal…';

  @override
  String get backupRestoreConfirm => 'Ganti jurnal';

  @override
  String get backupRestoreHint =>
      'Masukkan lagi kata sandi cadangan ini untuk mengonfirmasi penggantian. Sinkronisasi di perangkat ini akan dinonaktifkan. Jika terjadi kesalahan, data saat ini akan tetap utuh.';

  @override
  String get backupRestoreProgress => 'Memulihkan jurnal…';

  @override
  String get backupRestoreSuccess =>
      'Jurnal dipulihkan. Sinkronisasi di perangkat ini nonaktif.';

  @override
  String get backupRestoreError =>
      'Jurnal tidak dapat dipulihkan. Datamu saat ini tetap utuh.';

  @override
  String get backupRestorePasswordError =>
      'Kata sandi cadangan salah. Coba lagi.';

  @override
  String get backupRestoreWarning =>
      'Perubahan yang belum terkirim akan dihapus dari antrean. Entri yang dipulihkan akan tetap di perangkat ini hingga kamu mengaktifkan kembali sinkronisasi.';

  @override
  String get backupRestoreAlarms => 'Alarm yang dipulihkan akan dijeda.';

  @override
  String get start => 'Mulai';

  @override
  String get storage => 'Penyimpanan data';

  @override
  String get close => 'Tutup';

  @override
  String get macFree => 'Di Mac milikmu · Gratis';

  @override
  String get phoneFree => 'Di ponselmu · Gratis';

  @override
  String get offline =>
      'Tulis tanpa koneksi internet. Entri jurnalmu disimpan di perangkat ini.';

  @override
  String get comingPrice => 'Segera hadir · US\$5 per bulan';

  @override
  String get planDetails =>
      'Kamu hanya perlu berlangganan jika ingin menyinkronkan jurnal di beberapa perangkat.';

  @override
  String get goJournal => 'Buka jurnal';

  @override
  String get day => 'Hari';

  @override
  String get calendar => 'Kalender';

  @override
  String get plans => 'Rencana';

  @override
  String get tasks => 'Tugas';

  @override
  String get reminders => 'Pengingat';

  @override
  String get alarms => 'Alarm';

  @override
  String get alarm => 'Alarm';

  @override
  String get alarmAdd => 'Tambah alarm';

  @override
  String get alarmNew => 'Alarm baru';

  @override
  String get alarmEdit => 'Edit alarm';

  @override
  String get alarmDelete => 'Hapus alarm';

  @override
  String get alarmRemoveHint =>
      'Alarm ini dan bunyi alarm yang ditunda akan dihapus.';

  @override
  String get alarmName => 'Nama alarm';

  @override
  String get alarmWake => 'Bangun tidur';

  @override
  String get alarmNext => 'Alarm berikutnya';

  @override
  String get alarmEmpty => 'Belum ada alarm';

  @override
  String get alarmNoNext => 'Tidak ada alarm terjadwal';

  @override
  String get alarmSnooze => 'Tunda 10 menit';

  @override
  String get alarmStop => 'Hentikan';

  @override
  String get alarmSnoozed => 'Ditunda';

  @override
  String get alarmRinging => 'Sudah waktunya';

  @override
  String get alarmTest => 'Uji bunyi';

  @override
  String get alarmPermission => 'Izinkan alarm';

  @override
  String get alarmDenied =>
      'Alarm dinonaktifkan di pengaturan sistem. Jadwal sudah disimpan.';

  @override
  String get alarmFallback =>
      'Perangkat ini hanya mendukung pengingat biasa. Bunyi bergantung pada pengaturan notifikasi dan mode Fokus.';

  @override
  String get alarmLimit =>
      'Beberapa alarm tidak dapat dijadwalkan. Matikan alarm yang tidak digunakan atau perpendek jadwal.';

  @override
  String get alarmPast => 'Pilih waktu yang akan datang atau ubah pengulangan.';

  @override
  String get alarmDevice => 'Perangkat alarm';

  @override
  String get alarmDeviceHint =>
      'Buka Denoti di perangkat yang dipilih untuk menerima jadwal dan mengizinkan alarm.';

  @override
  String get alarmSignal => 'Waktu alarm';

  @override
  String get alarmEnabled => 'Aktif';

  @override
  String get alarmDisabled => 'Nonaktif';

  @override
  String get alarmUnavailable =>
      'Alarm tidak dapat dijadwalkan. Periksa izin lalu coba lagi.';

  @override
  String get alarmHorizon =>
      'Untuk jadwal yang rumit, Denoti menyiapkan beberapa alarm terdekat. Buka aplikasi secara berkala untuk menjadwalkan alarm berikutnya.';

  @override
  String get alarmUsage =>
      'Denoti menggunakan alarm untuk memberi tahu Anda pada waktu yang dipilih, meskipun layar terkunci.';

  @override
  String get alarmPreview => 'Pratinjau';

  @override
  String get alarmCancelSnooze => 'Batalkan penundaan';

  @override
  String get alarmCheck => 'Pratinjau alarm';

  @override
  String get alarmMacNotice =>
      'Mac menggunakan notifikasi. Bunyi bergantung pada pengaturan notifikasi dan Fokus. Peringatan mungkin tidak berbunyi saat Mac tertidur.';

  @override
  String get alarmHaptics => 'Getaran';

  @override
  String get alarmHapticsSystem => 'Diatur oleh iOS';

  @override
  String get alarmTrial => 'Alarm uji coba';

  @override
  String get alarmTrialAction => 'Jadwalkan alarm uji coba';

  @override
  String get alarmTrialHint =>
      'Simpan untuk menjadwalkan satu alarm sungguhan. Alarm bisa berbunyi meski mode hening aktif.';

  @override
  String get alarmTrialFallback =>
      'Simpan untuk menjadwalkan satu notifikasi uji coba.';

  @override
  String get alarmSoundFallback =>
      'Bunyi tidak tersedia. Bunyi sistem akan digunakan sebagai gantinya.';

  @override
  String get newReminder => 'Pengingat baru';

  @override
  String get editReminder => 'Edit pengingat';

  @override
  String get addReminder => 'Tambah pengingat';

  @override
  String get createReminder => 'Buat pengingat';

  @override
  String get deleteReminder => 'Hapus pengingat';

  @override
  String get deleteReminderHint =>
      'Pengingat ini beserta semua notifikasi mendatangnya akan dihapus.';

  @override
  String get reminderText => 'Teks pengingat';

  @override
  String get reminderPlaceholder => 'Misalnya, menyiram tanaman';

  @override
  String get reminderTimes => 'Waktu notifikasi';

  @override
  String get reminderTimeHint =>
      'Hingga tiga kali sehari. Setiap notifikasi dihitung terpisah.';

  @override
  String get addTime => 'Tambah waktu';

  @override
  String get removeTime => 'Hapus waktu';

  @override
  String get duplicateTime => 'Waktu ini sudah dipilih';

  @override
  String get noReminderTimes =>
      'Semua waktu notifikasi sudah lewat. Ubah waktu atau tanggalnya.';

  @override
  String get activeReminders => 'Aktif';

  @override
  String get taskReminders => 'Pengingat tugas';

  @override
  String get noReminders => 'Belum ada pengingat';

  @override
  String get noRemindersHint =>
      'Pilih hari dan waktu untuk menerima notifikasi.';

  @override
  String get pauseReminder => 'Jeda';

  @override
  String get resumeReminder => 'Lanjutkan';

  @override
  String get paused => 'Dijeda';

  @override
  String get active => 'Aktif';

  @override
  String get ended => 'Selesai';

  @override
  String get nextAlert => 'Notifikasi berikutnya';

  @override
  String get alertSound => 'Bunyi';

  @override
  String get alertSounds => 'Bunyi notifikasi';

  @override
  String get alerts => 'Notifikasi';

  @override
  String get alertOff => 'Tanpa notifikasi';

  @override
  String get alertAtStart => 'Saat mulai';

  @override
  String get alertBefore => 'Sebelum mulai';

  @override
  String get alertDenied =>
      'Notifikasi dinonaktifkan. Izinkan notifikasi di pengaturan sistem.';

  @override
  String get alertFailed => 'Gagal memperbarui notifikasi. Coba lagi.';

  @override
  String get enableAlerts => 'Aktifkan notifikasi';

  @override
  String get alertEnabled => 'Notifikasi diizinkan';

  @override
  String get alertHorizon =>
      'Denoti menjadwalkan hingga 60 notifikasi berikutnya. Buka aplikasi untuk memperbarui jadwal.';

  @override
  String get soundSystem => 'Bunyi sistem';

  @override
  String get soundSilent => 'Hening';

  @override
  String get soundInherit => 'Default';

  @override
  String get soundDew => 'Tetes air';

  @override
  String get soundOrbit => 'Nada lembut';

  @override
  String get soundChime => 'Lonceng';

  @override
  String get soundTide => 'Pasang';

  @override
  String get soundAdd => 'Impor bunyi';

  @override
  String get soundBuiltIn => 'Bunyi bawaan';

  @override
  String get soundCustom => 'Bunyi saya';

  @override
  String get soundPreview => 'Dengarkan';

  @override
  String get soundRemove => 'Hapus bunyi';

  @override
  String get soundRemoveHint =>
      'Pengaturan yang menggunakan bunyi ini akan kembali ke default.';

  @override
  String get soundInvalid =>
      'Tidak dapat membuka bunyi ini. Pilih file audio lain.';

  @override
  String get soundLimit => 'Pilih file audio berdurasi kurang dari 30 detik.';

  @override
  String get soundGroups => 'Jenis notifikasi';

  @override
  String get soundAreaHint =>
      'Bunyi aspek lebih diutamakan daripada bunyi grup. Kamu juga bisa memilih bunyi khusus untuk setiap pengingat.';

  @override
  String get soundImportHint =>
      'Audio harus berdurasi kurang dari 30 detik. File disimpan di perangkat ini.';

  @override
  String get reminderLabel => 'Pengingat';

  @override
  String get planAdd => 'Tambah tugas';

  @override
  String get planNew => 'Tugas baru';

  @override
  String get planCreate => 'Buat tugas';

  @override
  String get planNameHint => 'Misalnya, jalan santai di tepi sungai';

  @override
  String get planEdit => 'Edit tugas';

  @override
  String get planRemove => 'Hapus tugas';

  @override
  String get planRemoveConfirm => 'Hapus tugas ini?';

  @override
  String get planOnlyThis => 'Hanya tugas ini';

  @override
  String get planFollowing => 'Tugas ini dan seterusnya';

  @override
  String get planOnce => 'Sekali';

  @override
  String get planDaily => 'Setiap hari';

  @override
  String get planWeekly => 'Pilih hari';

  @override
  String get planWeekdays => 'Hari kerja';

  @override
  String get planRepeat => 'Ulangi';

  @override
  String get planChooseDays => 'Pilih setidaknya satu hari dalam seminggu';

  @override
  String get planNoArea => 'Tanpa aspek';

  @override
  String get planDate => 'Tanggal';

  @override
  String get planTime => 'Waktu';

  @override
  String get planPending => 'Terjadwal';

  @override
  String get planCompleted => 'Selesai';

  @override
  String get planEmpty => 'Tidak ada tugas pada tanggal ini';

  @override
  String get planNext => 'Pengulangan berikutnya';

  @override
  String get planPrevWeek => 'Minggu sebelumnya';

  @override
  String get planNextWeek => 'Minggu berikutnya';

  @override
  String get planError => 'Gagal menyimpan perubahan. Coba lagi.';

  @override
  String get planUndo => 'Tandai belum selesai';

  @override
  String get planCheck => 'Tandai selesai';

  @override
  String get planAllDone => 'Semua tugas selesai';

  @override
  String get planOnceHint => 'Tugas ini tidak akan berulang setelah selesai.';

  @override
  String get planDailyHint => 'Tugas ini akan muncul setiap hari.';

  @override
  String get planScope => 'Apa yang ingin kamu ubah?';

  @override
  String get planSeriesHint => 'Hari-hari sebelumnya tidak akan berubah.';

  @override
  String get repeatNone => 'Jangan ulangi';

  @override
  String get repeatWeekends => 'Akhir pekan';

  @override
  String get repeatWeekly => 'Setiap minggu';

  @override
  String get repeatMonthly => 'Setiap bulan';

  @override
  String get repeatYearly => 'Setiap tahun';

  @override
  String get repeatCustom => 'Jadwal khusus';

  @override
  String get repeatCustomHint =>
      'Interval, hari dalam seminggu atau tanggal dalam sebulan';

  @override
  String get repeatApply => 'Terapkan';

  @override
  String get repeatEnd => 'Berakhir';

  @override
  String get repeatNever => 'Tidak pernah';

  @override
  String get repeatUnlimited => 'Tanpa tanggal akhir';

  @override
  String get repeatUntil => 'Pada tanggal tertentu';

  @override
  String get repeatCount => 'Setelah beberapa kali';

  @override
  String get repeatCountHint => 'Setiap pengulangan dihitung terpisah.';

  @override
  String get repeatInclusive => 'Termasuk tanggal ini';

  @override
  String get repeatEndTitle => 'Kapan pengulangan berakhir?';

  @override
  String get repeatDays => 'Hari';

  @override
  String get repeatWeeks => 'Minggu';

  @override
  String get repeatMonths => 'Bulan';

  @override
  String get repeatYears => 'Tahun';

  @override
  String get repeatDayUnit => 'hari';

  @override
  String get repeatWeekUnit => 'minggu';

  @override
  String get repeatMonthUnit => 'bulan';

  @override
  String get repeatYearUnit => 'tahun';

  @override
  String get repeatEvery => 'Ulangi setiap';

  @override
  String get repeatOnDays => 'Hari dalam seminggu';

  @override
  String get repeatByDate => 'Berdasarkan tanggal';

  @override
  String get repeatByWeekday => 'Berdasarkan hari';

  @override
  String get repeatOrdinal => 'Minggu dalam bulan';

  @override
  String get repeatFirst => 'Pertama';

  @override
  String get repeatSecond => 'Kedua';

  @override
  String get repeatThird => 'Ketiga';

  @override
  String get repeatFourth => 'Keempat';

  @override
  String get repeatLast => 'Terakhir';

  @override
  String get repeatDayOfMonth => 'Tanggal dalam bulan';

  @override
  String get repeatSchedule => 'Jadwal';

  @override
  String get repeatNoDates =>
      'Tidak ada tanggal yang sesuai. Ubah pola pengulangan atau tanggal akhir.';

  @override
  String get repeatMonday => 'Minggu dimulai pada hari Senin.';

  @override
  String get repeatUpcoming => 'Tanggal mendatang';

  @override
  String get repeatShortMonth =>
      'Jika tanggal yang dipilih tidak ada, tugas dijadwalkan pada hari terakhir bulan itu. Pengulangan berikutnya tetap mengikuti tanggal awal.';

  @override
  String repeatEveryDays(String value) {
    return 'Setiap $value hari';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Setiap $value minggu';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Setiap $value bulan';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Setiap $value tahun';
  }

  @override
  String repeatOnDate(String value) {
    return 'Tanggal $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Sampai dengan $value';
  }

  @override
  String repeatAfter(String value) {
    return 'Setelah $value kali';
  }

  @override
  String get stats => 'Statistik';

  @override
  String get apps => 'Aplikasi';

  @override
  String get usageDevices => 'Per perangkat';

  @override
  String get usagePhone => 'Ponsel';

  @override
  String get usageComputer => 'Komputer';

  @override
  String get usageSum => 'Total waktu semua perangkat';

  @override
  String get usageSumHint =>
      'Saat beberapa perangkat digunakan bersamaan, waktu tiap perangkat dihitung terpisah. Batas berlaku per perangkat.';

  @override
  String get usageShare => 'Bagikan total harian';

  @override
  String get usageShareHint =>
      'Hanya total waktu harian dan jenis perangkat yang dibagikan, tanpa nama aplikasi. Jika berbagi dinonaktifkan, total akan dihapus saat sinkronisasi berikutnya.';

  @override
  String get usageManual => 'Masukkan total harian';

  @override
  String get usageManualSource => 'Dimasukkan manual';

  @override
  String get usageAppleHint =>
      'Apple hanya menampilkan Durasi Layar di laporan sistem. Untuk melihat waktu penggunaan iPhone di komputer, masukkan total harian secara manual.';

  @override
  String get usageWaiting =>
      'Aktifkan berbagi total harian di kedua perangkat.';

  @override
  String get usageNoSource =>
      'Perangkat ini belum mengirim data untuk periode ini.';

  @override
  String get usageUpdated => 'Diperbarui';

  @override
  String get usageInvalid => 'Masukkan durasi antara 0 dan 24 jam.';

  @override
  String get usageNotConnected =>
      'Untuk berbagi total harian, aktifkan sinkronisasi Denoti di kedua perangkat.';

  @override
  String get usageUpgrade =>
      'Server dan kedua perangkat harus mendukung berbagi total harian.';

  @override
  String get usagePartial => 'Hanya hari yang memiliki data yang dihitung.';

  @override
  String get usageClear => 'Hapus total harian';

  @override
  String get usageDeviceLocal => 'Perangkat ini';

  @override
  String get usageAutomatic => 'Otomatis';

  @override
  String get usageOff => 'Pelacakan waktu nonaktif';

  @override
  String get appTimeTitle => 'Waktu penggunaan aplikasi';

  @override
  String get appTimeEmpty => 'Belum ada data untuk periode ini';

  @override
  String get appTimeUnavailable =>
      'Pelacakan otomatis tidak tersedia di versi ini.';

  @override
  String get appTimePermission => 'Izinkan pelacakan waktu?';

  @override
  String get appTimeConsent =>
      'Beri Denoti akses ke Durasi Layar. Izin ini bisa dicabut di pengaturan sistem.';

  @override
  String get appTimeAndroidConsent =>
      'Di setelan Android, izinkan Denoti mengakses statistik penggunaan aplikasi. Data tiap aplikasi tetap di perangkat ini. Total harian hanya dibagikan dengan izinmu.';

  @override
  String get appTimeAndroidSettings => 'Buka setelan';

  @override
  String get appTimeAndroidAlerts =>
      'Aplikasi tetap bisa digunakan. Notifikasi dari Android mungkin terlambat sampai.';

  @override
  String get appTimeAndroidTask =>
      'Laporan mencakup seluruh waktu penggunaan aplikasi. Timer tugas berjalan secara terpisah.';

  @override
  String get appTimeAllow => 'Izinkan akses';

  @override
  String get appTimeDenied =>
      'Akses ke Durasi Layar dinonaktifkan. Periksa pengaturan sistem.';

  @override
  String get appTimeCheck => 'Periksa akses';

  @override
  String get appTimeAppleGuide =>
      'Di Pengaturan, buka Durasi Layar dan nyalakan Aktivitas App & Situs Web. Sistem mencatat waktu meskipun Denoti ditutup.';

  @override
  String get appTimePrivacy => 'Denoti tidak membaca isi layar.';

  @override
  String get appTimeTracking => 'Pelacakan waktu';

  @override
  String get appTimeTrackingHint =>
      'Jika fitur ini diaktifkan, Denoti mencatat waktu penggunaan aplikasi yang aktif selama Denoti berjalan. Data tiap aplikasi tetap di perangkat ini. Total harian hanya dibagikan dengan izinmu.';

  @override
  String get appTimeDesktopHint =>
      'Selama berjalan, Denoti mencatat waktu penggunaan aplikasi yang aktif. Data tiap aplikasi tetap di perangkat ini. Total harian hanya dibagikan dengan izinmu.';

  @override
  String get appTimeWayland =>
      'Denoti tidak dapat mengenali aplikasi yang aktif dalam sesi Wayland ini. Kamu bisa menggunakan timer tugas atau beralih ke sesi X11.';

  @override
  String get appTimeIdle =>
      'Pencatatan waktu dijeda setelah 5 menit tanpa aktivitas.';

  @override
  String get appTimeWaiting =>
      'Gunakan aplikasi lain selama beberapa detik, lalu kembali ke sini.';

  @override
  String get appTimeError =>
      'Pelacakan waktu tidak dapat diperbarui. Coba lagi.';

  @override
  String get appTimeManual =>
      'Untuk melacak waktu secara manual, mulai timer pada tugas.';

  @override
  String get appTimeTasks => 'Buka daftar tugas';

  @override
  String get appTimeLink => 'Tautkan ke jurnal';

  @override
  String get appTimeByArea => 'Per aspek';

  @override
  String get appTimeUnlinked => 'Tanpa tautan';

  @override
  String get appTimeAutomatic =>
      'Seluruh waktu penggunaan aplikasi dihitung untuk aspek yang dipilih.';

  @override
  String get appTimeDuringTask =>
      'Waktu penggunaan aplikasi hanya dihitung saat timer tugas yang dipilih atau salah satu subtugasnya berjalan. Timer tidak berubah.';

  @override
  String get appTimeSelectApps => 'Pilih aplikasi';

  @override
  String get appTimeFilterHint =>
      'Pilih aplikasi satu per satu tanpa menyertakan kategori atau situs web. Laporan menampilkan total waktu penggunaan aplikasi tersebut secara terpisah dari timer.';

  @override
  String get appTimeNoTask => 'Tanpa tugas';

  @override
  String get appTimeLinkError => 'Tautan tidak dapat diubah. Coba lagi.';

  @override
  String get appTimeAllApps => 'Semua aplikasi';

  @override
  String get appRules => 'Aturan bersama';

  @override
  String get appRuleName => 'Nama aturan';

  @override
  String get appRuleCreate => 'Buat aturan bersama';

  @override
  String get appRuleUse => 'Terapkan aturan';

  @override
  String get appRulesHint =>
      'Nama aturan, batas waktu, pengingat, dan tautan ke jurnal disinkronkan antarperangkat terverifikasi. Pilih aplikasi secara terpisah di setiap perangkat. Waktu penggunaan dan pengaturan pemblokiran tetap tersimpan di masing-masing perangkat.';

  @override
  String get appRuleStop => 'Putuskan tautan aplikasi';

  @override
  String get appRuleStopHint =>
      'Pengaturan saat ini akan tetap tersimpan di perangkat ini.';

  @override
  String get appRuleDelete => 'Hapus aturan ini dari semua perangkat?';

  @override
  String get appRulePending => 'Tinjau perubahan';

  @override
  String get appRulesUpdate =>
      'Untuk berbagi aturan, perbarui Denoti di kedua perangkat dan di server.';

  @override
  String get appRulesOffline =>
      'Aktifkan sinkronisasi jurnal untuk berbagi aturan.';

  @override
  String get appRulePrivate =>
      'Tautan ini tidak dapat dibagikan ke perangkat lain.';

  @override
  String get appLimits => 'Batas waktu';

  @override
  String get appLimit => 'Batas waktu';

  @override
  String get appLimitAdd => 'Tambah batas';

  @override
  String get appLimitRemove => 'Hapus batas';

  @override
  String get appLimitDaily => 'Harian';

  @override
  String get appLimitWeekly => 'Mingguan';

  @override
  String get appLimitMonthly => 'Bulanan';

  @override
  String get appLimitCustom => 'Periode khusus';

  @override
  String get appLimitGoal => 'Target periode ini';

  @override
  String get appLimitLeft => 'Sisa waktu';

  @override
  String get appLimitReached => 'Batas tercapai';

  @override
  String get appLimitOver => 'Kelebihan waktu';

  @override
  String get appLimitUpcoming => 'Belum dimulai';

  @override
  String get appLimitEnded => 'Periode berakhir';

  @override
  String get appLimitUsed => 'Waktu terpakai';

  @override
  String get appLimitHint =>
      'Batas ini menunjukkan waktu penggunaan aplikasi selama periode yang dipilih. Aplikasi tetap bisa digunakan.';

  @override
  String get appLimitSelect =>
      'Pilih satu aplikasi tanpa menyertakan kategori atau situs web.';

  @override
  String get appLimitError => 'Batas waktu tidak dapat diperbarui. Coba lagi.';

  @override
  String get appLimitMax => 'Maksimum';

  @override
  String get appLimitAtEnd => 'Saat batas tercapai';

  @override
  String get appLimitNotifyHint =>
      'Kami akan memberi tahu saat waktu habis. Kamu juga bisa memilih untuk mendapat peringatan lebih awal.';

  @override
  String appLimitWarning(int minutes) {
    return 'Tersisa $minutes menit sebelum batas tercapai.';
  }

  @override
  String get appLimitRestrict => 'Batasi akses';

  @override
  String get appLimitRestricted => 'Akses dibatasi';

  @override
  String appLimitRestore(String date) {
    return 'Aplikasi bisa digunakan lagi pada $date pukul 00.00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Saat waktu habis, Durasi Layar akan memblokir akses ke aplikasi ini.';

  @override
  String get appLimitAlertsOnly => 'Hanya notifikasi';

  @override
  String get appLimitRestrictError =>
      'Pembatasan tidak dapat diatur. Periksa izin akses ke Durasi Layar dan coba lagi.';

  @override
  String get appLimitGoalHint =>
      'Untuk periode lebih dari 7 hari, perangkat ini hanya menampilkan waktu penggunaan tanpa mengirim notifikasi atau memblokir aplikasi.';

  @override
  String get appLimitMonitorError =>
      'Notifikasi untuk batas ini tidak dapat diaktifkan. Coba nonaktifkan batas lain atau ubah periodenya.';

  @override
  String get settings => 'Pengaturan';

  @override
  String get settingsJournal => 'Jurnal saya';

  @override
  String get settingsData => 'Data saya';

  @override
  String get settingsOffline => 'Bisa digunakan offline';

  @override
  String get settingsOn => 'Aktif';

  @override
  String get settingsOff => 'Nonaktif';

  @override
  String get settingsVisibleAreas => 'Di jurnal';

  @override
  String get settingsCustomSounds => 'Bunyi yang diubah';

  @override
  String get settingsSystemSounds => 'Bunyi sistem';

  @override
  String get settingsSync => 'Sinkronisasi';

  @override
  String get settingsSoon => 'Segera hadir';

  @override
  String get settingsFree => 'Gratis';

  @override
  String get settingsNow => 'Sekarang';

  @override
  String get settingsPrice => 'US\$5 per bulan';

  @override
  String get settingsPhone => 'Di ponselmu';

  @override
  String get settingsMac => 'Di Mac milikmu';

  @override
  String get settingsSyncInfo =>
      'Saat kamu membuka Denoti, perubahan diterima otomatis meskipun perangkat lain sedang offline.';

  @override
  String get protectTitle => 'Perlindungan aplikasi';

  @override
  String get protectEnabled => 'Jurnal terlindungi';

  @override
  String get protectDisabled => 'Akses tanpa kata sandi';

  @override
  String get protectIntro =>
      'Buat kata sandi agar hanya kamu yang bisa membuka jurnal di perangkat ini.';

  @override
  String get protectLocal => 'Kata sandi hanya berlaku di perangkat ini.';

  @override
  String get protectUnlocking => 'Buka kunci';

  @override
  String get protectAppPassword => 'Kata sandi aplikasi';

  @override
  String get protectPassword => 'Kata sandi';

  @override
  String get protectCreate => 'Buat kata sandi';

  @override
  String get protectChange => 'Ubah kata sandi';

  @override
  String get protectDisable => 'Nonaktifkan perlindungan';

  @override
  String get protectDisableHint =>
      'Setelah perlindungan dinonaktifkan, jurnal bisa dibuka tanpa kata sandi.';

  @override
  String get protectBioHint => 'Sebagai pengganti kata sandi';

  @override
  String get protectBioUnavailable =>
      'Biometrik tidak tersedia. Gunakan kata sandi.';

  @override
  String get protectBioReason =>
      'Verifikasi identitasmu untuk membuka jurnal Denoti.';

  @override
  String get protectConfirm => 'Verifikasi identitas';

  @override
  String get protectAuto => 'Kunci otomatis';

  @override
  String get protectWhen =>
      'Kapan jurnal dikunci setelah kamu keluar dari aplikasi?';

  @override
  String get protectNow => 'Segera';

  @override
  String get protectOne => 'Setelah 1 menit';

  @override
  String get protectFive => 'Setelah 5 menit';

  @override
  String get protectLock => 'Kunci sekarang';

  @override
  String get protectNew => 'Kata sandi baru';

  @override
  String get protectHeading => 'Kata sandi jurnal';

  @override
  String get protectCurrent => 'Kata sandi saat ini';

  @override
  String get protectRepeat => 'Ulangi kata sandi';

  @override
  String get protectMinimum => 'Minimal 8 karakter';

  @override
  String get protectMatches => 'Kata sandi cocok';

  @override
  String get protectMismatch => 'Kata sandi tidak cocok';

  @override
  String get protectSave => 'Simpan kata sandi';

  @override
  String get protectSaved => 'Kata sandi disimpan';

  @override
  String get protectChanged => 'Kata sandi diubah';

  @override
  String get protectNext => 'Gunakan kata sandi baru saat membuka jurnal lagi.';

  @override
  String get protectCheck => 'Coba kunci jurnal';

  @override
  String get protectCheckHint =>
      'Kunci jurnal sekarang untuk melihat layar masuk.';

  @override
  String get protectLocked => 'Jurnal terkunci';

  @override
  String get protectEnter => 'Masukkan kata sandi aplikasi.';

  @override
  String get protectOpen => 'Buka jurnal';

  @override
  String get protectInvalid => 'Kata sandi salah. Coba lagi.';

  @override
  String get protectWait =>
      'Terlalu banyak percobaan. Tunggu beberapa menit atau pulihkan akses.';

  @override
  String get protectForgot => 'Lupa kata sandi?';

  @override
  String get protectRecover => 'Pulihkan akses';

  @override
  String get protectRecoveryHint =>
      'Kata sandi bisa diatur ulang melalui verifikasi sistem. Siapa pun yang tahu kode sandi atau kata sandi perangkat ini juga bisa melakukannya.';

  @override
  String get protectRecoveryReason =>
      'Verifikasi identitasmu untuk mengatur ulang kata sandi Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Verifikasi identitas gagal. Periksa pengaturan keamanan perangkat.';

  @override
  String get protectError =>
      'Status perlindungan tidak bisa diperiksa. Coba lagi.';

  @override
  String get protectShow => 'Tampilkan kata sandi';

  @override
  String get protectHide => 'Sembunyikan kata sandi';

  @override
  String get protectBiometrics => 'Biometrik';

  @override
  String protectBiometricLogin(String method) {
    return 'Masuk dengan $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Masukkan kata sandi aplikasi atau gunakan $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Saat membuka jurnal lagi, masukkan kata sandi baru atau gunakan $method.';
  }

  @override
  String get myDay => 'Hariku';

  @override
  String get today => 'Hari ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get moodTitle => 'Bagaimana harimu?';

  @override
  String get mood1 => 'Sangat buruk';

  @override
  String get mood2 => 'Buruk';

  @override
  String get mood3 => 'Biasa saja';

  @override
  String get mood4 => 'Baik';

  @override
  String get mood5 => 'Luar biasa';

  @override
  String get note => 'Catatanku';

  @override
  String get noteHint => 'Apa yang paling berkesan hari ini?';

  @override
  String get save => 'Simpan';

  @override
  String get saveError => 'Gagal menyimpan. Coba lagi.';

  @override
  String get readError =>
      'Entri jurnalmu tidak bisa dibaca. Semuanya masih tersimpan di perangkat ini.';

  @override
  String get retry => 'Coba lagi';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLocalOnly => 'Tema hanya di perangkat ini';

  @override
  String get themeLocalHint =>
      'Nonaktifkan untuk memulihkan tema akun terbaru.';

  @override
  String get themeSharedHint =>
      'Tema saat ini dibagikan. Aktifkan untuk mempertahankan tema ini di sini.';

  @override
  String get themeOrbit => 'Orbit';

  @override
  String get themePorcelain => 'Porselen';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Pendar senja';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standar';

  @override
  String get themeHoliday => 'Hari raya';

  @override
  String themeBase(String name) {
    return 'Tema utama · $name';
  }

  @override
  String themeActive(String name) {
    return 'Sekarang · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'Tema “$name” kembali pada $date';
  }

  @override
  String themeUntil(String date) {
    return 'Sampai akhir $date';
  }

  @override
  String get holidayEnabled => 'Ganti tema saat hari raya';

  @override
  String get holidayHint => 'Dari 7 hari sebelum hingga 7 hari sesudahnya';

  @override
  String get holidayCalendar => 'Kalender hari raya';

  @override
  String get holidayAutomatic => 'Otomatis';

  @override
  String get holidayInternational => 'Hari besar internasional';

  @override
  String holidayDeviceRegion(String name) {
    return 'Wilayah perangkat · $name';
  }

  @override
  String get holidayLanguageHint => 'Bahasa aplikasi tidak akan berubah';

  @override
  String get holidayRegionSearch => 'Negara atau wilayah';

  @override
  String get holidayRegions => 'Negara dan wilayah';

  @override
  String get holidayNow => 'Sekarang';

  @override
  String get holidayUpNext => 'Tema berikutnya';

  @override
  String holidayFrom(String date, String name) {
    return 'Mulai $date — $name';
  }

  @override
  String get holidayPreview => 'Pratinjau';

  @override
  String get holidayPreviewAction => 'Pratinjau tema';

  @override
  String get holidayPreviewTitle => 'Pratinjau tema';

  @override
  String get holidayBrowse => 'Semua hari raya';

  @override
  String get holidayCatalog => 'Tema hari raya';

  @override
  String get holidayPreviewHint => 'Pratinjau tidak mengubah tema utama';

  @override
  String get holidaySearch => 'Nama hari raya';

  @override
  String get holidayEndPreview => 'Akhiri pratinjau';

  @override
  String get holidayDisable => 'Nonaktifkan tema hari raya';

  @override
  String get holidayEmpty => 'Belum ada tema hari raya';

  @override
  String get holidayEmptyHint =>
      'Setelah tema pertama tersedia, kamu bisa mengaktifkan pergantian otomatis di sini.';

  @override
  String get holidayBackToStandard => 'Kembali ke tema standar';

  @override
  String get holidayNoResults => 'Tidak ada hasil';

  @override
  String get holidayNoUpcoming => 'Tidak ada perubahan terjadwal';

  @override
  String get holidayLocalHint => 'Tema dan kalender disimpan di sini';

  @override
  String get holidaySharedHint =>
      'Tema dan kalender hari libur disinkronkan antarperangkat yang kompatibel';

  @override
  String get holidayNewYear => 'Tahun Baru';

  @override
  String get holidayChristmas => 'Natal';

  @override
  String get holidayEaster => 'Paskah';

  @override
  String get holidayValentinesDay => 'Hari Valentine';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Hari Buruh';

  @override
  String get holidayPolandConstitution => 'Hari Konstitusi Polandia';

  @override
  String get holidayVyshyvanka => 'Hari Vyshyvanka';

  @override
  String get holidayUkraineConstitution => 'Hari Konstitusi Ukraina';

  @override
  String get holidayUkraineIndependence => 'Hari Kemerdekaan Ukraina';

  @override
  String get holidaySaintNicholas => 'Hari Santo Nikolas';

  @override
  String get holidaySpringFestival => 'Imlek';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Idulfitri';

  @override
  String get holidayEidAlAdha => 'Iduladha';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Thanksgiving';

  @override
  String get holidayCanadaDay => 'Hari Kanada';

  @override
  String get holidayUsIndependence => 'Hari Kemerdekaan Amerika Serikat';

  @override
  String get holidayQuebecNationalDay => 'Hari Nasional Quebec';

  @override
  String get holidayBastilleDay => 'Hari Nasional Prancis';

  @override
  String get holidayKingsDay => 'Hari Raja';

  @override
  String get holidayBelgiumNationalDay => 'Hari Nasional Belgia';

  @override
  String get holidayGermanUnity => 'Hari Persatuan Jerman';

  @override
  String get holidayPolandIndependence => 'Hari Kemerdekaan Polandia';

  @override
  String get holidayItalyRepublic => 'Hari Republik Italia';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Hari Tiga Raja';

  @override
  String get holidaySpainNationalDay => 'Hari Nasional Spanyol';

  @override
  String get holidayPortugalFreedom => 'Hari Kebebasan';

  @override
  String get holidayPortugalDay => 'Hari Portugal';

  @override
  String get holidayBrazilCarnival => 'Karnaval Brasil';

  @override
  String get holidayBrazilIndependence => 'Hari Kemerdekaan Brasil';

  @override
  String get holidayMexicoIndependence => 'Hari Kemerdekaan Meksiko';

  @override
  String get holidayDayOfTheDead => 'Hari Orang Mati';

  @override
  String get holidayLanternFestival => 'Festival Lampion';

  @override
  String get holidayDragonBoat => 'Festival Perahu Naga';

  @override
  String get holidayMidAutumn => 'Festival Pertengahan Musim Gugur';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Hari Hijau';

  @override
  String get holidayChildrensDay => 'Hari Anak';

  @override
  String get holidayMarineDay => 'Hari Laut';

  @override
  String get holidayMountainDay => 'Hari Gunung';

  @override
  String get holidayHangulDay => 'Hari Hangeul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Hari Kemerdekaan Vietnam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Hari Republik India';

  @override
  String get holidayIndiaIndependence => 'Hari Kemerdekaan India';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Tahun Baru Bengali';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Waisak';

  @override
  String get holidayIndonesiaIndependence => 'Hari Kemerdekaan Indonesia';

  @override
  String get holidayBangladeshIndependence => 'Hari Kemerdekaan Bangladesh';

  @override
  String get holidayUaeUnion => 'Hari Persatuan UEA';

  @override
  String get holidayShamElNessim => 'Sham El-Nessim';

  @override
  String get holidayTurkeyChildren => 'Hari Kedaulatan Nasional dan Hari Anak';

  @override
  String get holidayTurkeyRepublic => 'Hari Republik Turki';

  @override
  String get holidaySaintDavid => 'Hari Santo David';

  @override
  String get holidaySaintGeorge => 'Hari Santo George';

  @override
  String get holidayWomensDay => 'Hari Perempuan Internasional';

  @override
  String get holidaySaintPatrick => 'Hari Santo Patrick';

  @override
  String get holidayAprilFools => 'April Mop';

  @override
  String get holidayInternationalCatDay => 'Hari Kucing Internasional';

  @override
  String get holidayInternationalDogDay => 'Hari Anjing Internasional';

  @override
  String get holidayWorldTourismDay => 'Hari Pariwisata Sedunia';

  @override
  String get holidayInternationalCoffeeDay => 'Hari Kopi Internasional';

  @override
  String get holidayInternationalMusicDay => 'Hari Musik Internasional';

  @override
  String get holidayWorldSmileDay => 'Hari Senyum Sedunia';

  @override
  String get holidayWorldAnimalDay => 'Hari Hewan Sedunia';

  @override
  String get holidayWorldKindnessDay => 'Hari Kebaikan Sedunia';

  @override
  String get holidayInternationalMensDay => 'Hari Pria Internasional';

  @override
  String get holidayInternationalHappinessDay =>
      'Hari Kebahagiaan Internasional';

  @override
  String get holidayWorldHealthDay => 'Hari Kesehatan Sedunia';

  @override
  String get holidayEarthDay => 'Hari Bumi';

  @override
  String get holidayWorldBookDay => 'Hari Buku Sedunia';

  @override
  String get holidayMothersDay => 'Hari Ibu';

  @override
  String get holidayInternationalFamilyDay => 'Hari Keluarga Internasional';

  @override
  String get holidayWorldOceansDay => 'Hari Laut Sedunia';

  @override
  String get holidayFathersDay => 'Hari Ayah';

  @override
  String get holidayInternationalYogaDay => 'Hari Yoga Internasional';

  @override
  String get holidayInternationalFriendshipDay =>
      'Hari Persahabatan Internasional';

  @override
  String get holidayInternationalPeaceDay => 'Hari Perdamaian Internasional';

  @override
  String get holidayWorldMentalHealthDay => 'Hari Kesehatan Mental Sedunia';

  @override
  String get holidayWorldChildrensDay => 'Hari Anak Sedunia';

  @override
  String get holidayWorldMeditationDay => 'Hari Meditasi Sedunia';

  @override
  String get holidayUkraineUnity => 'Hari Persatuan Ukraina';

  @override
  String get holidayUkraineTrinity => 'Pentakosta';

  @override
  String get holidayIvanKupala => 'Ivan Kupala';

  @override
  String get holidayUkraineStatehood => 'Hari Kenegaraan Ukraina';

  @override
  String get holidayUkraineFlag => 'Hari Bendera Nasional Ukraina';

  @override
  String get holidayUkraineDefenders => 'Hari Pembela Ukraina';

  @override
  String get holidayUkraineArmedForces => 'Hari Angkatan Bersenjata Ukraina';

  @override
  String get holidayBirthday => 'Ulang tahun';

  @override
  String get holidayBirthdaySet => 'Atur tanggal';

  @override
  String get holidayBirthdayHint =>
      'Hanya tanggal dan bulan yang disimpan. Tema muncul di perangkat ini hanya pada hari ulang tahun Anda.';

  @override
  String get holidayBirthdayRemove => 'Hapus tanggal';

  @override
  String get language => 'Bahasa';

  @override
  String get systemLanguage => 'Bahasa sistem';

  @override
  String get languageSyncHint =>
      'Bahasa disinkronkan melalui akunmu. Dengan “Bahasa sistem”, tiap perangkat memakai bahasanya sendiri.';

  @override
  String get searchLanguage => 'Cari bahasa';

  @override
  String get noResults => 'Bahasa tidak ditemukan';

  @override
  String get preferences => 'Preferensi';

  @override
  String get localOnly => 'Hanya di perangkat ini';

  @override
  String get monthEmpty => 'Belum ada entri bulan ini';

  @override
  String get weekEmpty => 'Tambahkan entri pertamamu untuk melihat statistik.';

  @override
  String get entries => 'Entri';

  @override
  String get lastWeek => '7 hari terakhir';

  @override
  String get averageMood => 'Rata-rata suasana hati';

  @override
  String get mood => 'Suasana hati';

  @override
  String get notes => 'Catatan';

  @override
  String get noEntry => 'Tidak ada entri pada hari ini';

  @override
  String get editDay => 'Buka di tab Hari';

  @override
  String get statsAllTime => 'Sepanjang waktu';

  @override
  String get statsCustomDates => 'Tanggal khusus';

  @override
  String get statsEmptyRange => 'Tidak ada data untuk tanggal ini';

  @override
  String get statsCompare => 'Bandingkan dengan periode sebelumnya';

  @override
  String get statsReset => 'Atur ulang';

  @override
  String get statsAreas => 'Bidang';

  @override
  String get statsMyAi => 'AI saya';

  @override
  String get statsCards => 'Atur metrik';

  @override
  String get statsByArea => 'Metrik per bidang';

  @override
  String get statsCompletedDaily => 'Selesai per hari';

  @override
  String get statsRemaining => 'Tersisa';

  @override
  String get statsMultiHint =>
      'Ketuk nama untuk satu bidang atau centang beberapa bidang.';

  @override
  String get statsSeparate => 'Waktu fokus dan pewaktu dihitung terpisah.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maksimum';

  @override
  String get statsDaily => 'Per hari';

  @override
  String get statsSavedTimers => 'Waktu pewaktu tersimpan';

  @override
  String get statsTimerHint =>
      'Menyelesaikan tugas menjeda pewaktunya dan menyimpan waktu yang tercatat.';

  @override
  String get statsShortGoals => 'Tujuan';

  @override
  String get statsShortFocus => 'Fokus';

  @override
  String get statsShortMeetings => 'Rapat';

  @override
  String get statsAiIntro =>
      'Pilih periode, bidang, dan metrik. Tinjau laporan, lalu salin beserta instruksinya dan tempel di obrolan dengan AI-mu.';

  @override
  String get statsAiPrompt =>
      'Ini laporan dari jurnal Denoti saya. Jawab dalam bahasa Indonesia hanya berdasarkan data yang ditampilkan. Jika saya menyertakan pertanyaan, jawab pertanyaan itu terlebih dahulu. Tunjukkan pola yang terlihat, bandingkan periode jika memungkinkan, dan sarankan dua langkah praktis selanjutnya. Sebutkan data yang belum tersedia dan jangan anggap nilai yang kosong sebagai nol.';

  @override
  String get statsAiNoteCount => 'Jumlah catatan';

  @override
  String get statsAiDaysWithData => 'Hanya hari dengan data';

  @override
  String get statsAiWeeklyGoals => 'Tujuan mingguan';

  @override
  String get statsAiSummary => 'Ringkasan';

  @override
  String get statsAiMetrics => 'Sertakan dalam laporan';

  @override
  String get statsAiQuestion => 'Pertanyaan untuk AI';

  @override
  String get statsAiTemplates => 'Templat pertanyaan';

  @override
  String get statsAiPatterns => 'Temukan pola';

  @override
  String get statsAiCompare => 'Bandingkan periode';

  @override
  String get statsAiPlan => 'Sarankan rencana';

  @override
  String get statsAiNoQuestion => 'Tanpa pertanyaan';

  @override
  String get statsAiExcluded => 'Tidak disertakan dalam laporan';

  @override
  String get statsAiPrivate =>
      'Teks entri dan catatan, lampiran, nama tugas dan bidang buatan sendiri, pelacak pribadi, data Apple Health, durasi layar, dan acara kalender. Dari bidang “Hubungan”, hanya penilaian dengan simbol hati yang disertakan.';

  @override
  String get statsAiOpen => 'Pratinjau laporan';

  @override
  String get statsAiPreview => 'Pratinjau';

  @override
  String get statsAiMissing => '—  Tidak ada nilai untuk hari ini';

  @override
  String get statsAiSelect => 'Pilih setidaknya satu metrik';

  @override
  String get statsAiNoData => 'Tidak ada data untuk laporan';

  @override
  String get statsAiCopied => 'Laporan disalin';

  @override
  String get statsAiFailed => 'Laporan tidak dapat dibagikan. Coba cara lain.';

  @override
  String get statsOverview => 'Ringkasan';

  @override
  String get calendarAll => 'Semua aspek';

  @override
  String get calendarDots => 'Titik';

  @override
  String get calendarScores => 'Skor';

  @override
  String get calendarFaces => 'Ekspresi';

  @override
  String get calendarFilter => 'Aspek';

  @override
  String get calendarFilterHint =>
      'Apa yang ingin ditampilkan di bawah tanggal?';

  @override
  String get calendarMood => 'Suasana hati harian';

  @override
  String get calendarUnrated => 'Tanpa nilai';

  @override
  String get calendarAreaEmpty =>
      'Tidak ada entri untuk aspek ini pada hari tersebut';

  @override
  String get calendarDotsHint => 'Titik menandai hari dengan entri.';

  @override
  String get calendarHeartHint => 'Ikon hati menunjukkan nilai hari itu.';

  @override
  String get calendarAreaScore => 'Nilai aspek';

  @override
  String get calendarDayDetails => 'Entri harian';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String get dataInfo => 'Jurnalmu';

  @override
  String get recentEntries => 'Entri terbaru';

  @override
  String get back => 'Kembali';

  @override
  String get noMood => 'Suasana hati belum dipilih';

  @override
  String get editLanguage => 'Ubah bahasa';

  @override
  String get migrationWarning =>
      'Beberapa entri lama gagal diimpor. Entri aslinya masih ada di perangkat ini.';

  @override
  String get done => 'Selesai';

  @override
  String get areas => 'Aspek kehidupan';

  @override
  String get manageAreas => 'Kelola aspek';

  @override
  String get manage => 'Kelola';

  @override
  String get addArea => 'Tambah aspek';

  @override
  String get editArea => 'Edit aspek';

  @override
  String get areaName => 'Nama';

  @override
  String get areaExample => 'Misalnya, membaca';

  @override
  String get areaScale => 'Skala penilaian';

  @override
  String get faces => 'Ekspresi';

  @override
  String get points => 'Skor 1–5';

  @override
  String get hearts => 'Hati';

  @override
  String get heartLow => 'Sulit';

  @override
  String get heartHigh => 'Bersama';

  @override
  String get scaleHint =>
      'Penilaian baru akan menggunakan skala ini. Penilaian sebelumnya tetap menggunakan skala semula.';

  @override
  String get metricName => 'Kolom angka tambahan';

  @override
  String get metricExample => 'Misalnya, jumlah halaman';

  @override
  String get unit => 'Satuan';

  @override
  String get showInJournal => 'Tampilkan di jurnal';

  @override
  String get saveArea => 'Simpan aspek';

  @override
  String get emptyName => 'Masukkan nama';

  @override
  String get duplicateName => 'Nama ini sudah digunakan';

  @override
  String get hidden => 'Tersembunyi';

  @override
  String get moveUp => 'Geser ke atas';

  @override
  String get moveDown => 'Geser ke bawah';

  @override
  String get work => 'Pekerjaan';

  @override
  String get sport => 'Olahraga';

  @override
  String get love => 'Hubungan';

  @override
  String get sleep => 'Tidur';

  @override
  String get duration => 'Durasi';

  @override
  String get minutes => 'mnt';

  @override
  String get hours => 'jam';

  @override
  String get walk => 'Jalan kaki';

  @override
  String get draft => 'Draf';

  @override
  String get savedState => 'Tersimpan';

  @override
  String get dayEdit => 'Edit';

  @override
  String get dayDiscard => 'Buang perubahan';

  @override
  String get dayDiscardTitle => 'Buang draf?';

  @override
  String get dayDiscardHint =>
      'Perubahan yang belum disimpan untuk hari itu akan hilang. Entri yang sudah disimpan tetap ada.';

  @override
  String get dayDelete => 'Hapus entri';

  @override
  String dayDeleteTitle(String date) {
    return 'Hapus entri tanggal $date?';
  }

  @override
  String get dayDeleteHint =>
      'Suasana hati, isi jurnal, penilaian dan komentar tiap aspek, serta draf untuk hari itu akan dihapus. Catatan tertaut dan riwayat pelacak tetap ada. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get dayDeleted => 'Entri dihapus';

  @override
  String get dayDraftError => 'Draf tidak bisa disimpan di perangkat ini.';

  @override
  String get dayInvalidFields =>
      'Periksa nilai yang dimasukkan untuk setiap aspek';

  @override
  String get dayDeleteError => 'Entri tidak bisa dihapus. Coba lagi.';

  @override
  String get dayActions => 'Tindakan untuk entri';

  @override
  String get dayReadOnly => 'Hanya lihat';

  @override
  String get dayOlderDrafts => 'Draf sebelumnya';

  @override
  String get dayReadOnlyHint =>
      'Kamu hanya bisa mengedit entri hari ini dan lima hari sebelumnya.';

  @override
  String get dayGoalAdd => 'Tambah target';

  @override
  String get dayGoalHint => 'Misalnya, berjalan kaki tiga kali seminggu.';

  @override
  String get dayGoalWalk => 'Lebih sering berjalan kaki';

  @override
  String get dayGoalWork => 'Catatan tentang pekerjaan';

  @override
  String get dayGoalFrequency => 'Jumlah hari per minggu';

  @override
  String get dayGoalMinutes => 'Durasi minimum setiap kali jalan kaki';

  @override
  String get dayGoalSave => 'Simpan target';

  @override
  String get dayGoalEdit => 'Edit target';

  @override
  String get dayGoalRemove => 'Hapus target';

  @override
  String get dayGoalRule =>
      'Hanya entri minggu ini yang sudah disimpan yang dihitung.';

  @override
  String get dayGoalError => 'Target tidak bisa diperbarui. Coba lagi.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count dari $target';
  }

  @override
  String get dayGoalWeek => 'Target mingguan';

  @override
  String get areaNote => 'Catatan';

  @override
  String get invalidNumber => 'Masukkan bilangan bulat';

  @override
  String get manageHint =>
      'Ketuk aspek untuk mengeditnya. Seret gagang untuk mengubah urutan.';

  @override
  String get removeArea => 'Hapus aspek';

  @override
  String get removeAreaHint =>
      'Catatan sebelumnya tetap tersimpan. Kamu bisa memulihkan aspek ini lewat “Tambah aspek”.';

  @override
  String get removeCycleHint =>
      'Pengingat siklus haid juga akan dinonaktifkan.';

  @override
  String get removeLoveHint => 'Penghitung emoji akan dinonaktifkan.';

  @override
  String get dragArea => 'Seret untuk mengubah urutan';

  @override
  String get areaTemplates => 'Aspek bawaan';

  @override
  String get restoreArea => 'Pulihkan aspek';

  @override
  String get customArea => 'Aspek khusus';

  @override
  String get removedAreas => 'Aspek yang dihapus';

  @override
  String get activeArea => 'Sudah ditambahkan';

  @override
  String get enableArea => 'Tambahkan ke jurnal';

  @override
  String get privateTrackers => 'Pelacak';

  @override
  String get privacyHint =>
      'Saat sinkronisasi aktif, pengaturan dan nilai harian penghitung disinkronkan antarperangkat terverifikasi. Data siklus tetap di perangkat ini.';

  @override
  String get emojiCounter => 'Penghitung';

  @override
  String get counterHint =>
      'Muncul di Hubungan. Pilih simbol yang hanya kamu pahami.';

  @override
  String get counterStats => 'Riwayat hitungan';

  @override
  String get counterUp => 'Tambah satu';

  @override
  String get counterDown => 'Kurangi satu';

  @override
  String get activeDays => 'Hari aktif';

  @override
  String get totalCount => 'Total';

  @override
  String get week => 'Minggu';

  @override
  String get month => 'Bulan';

  @override
  String get year => 'Tahun';

  @override
  String get withEvents => 'Hari dengan peristiwa';

  @override
  String get withoutEvents => 'Hari lain yang tercatat';

  @override
  String get noEvents => 'Tidak ada peristiwa yang tersimpan untuk rentang ini';

  @override
  String get cycle => 'Siklus haid';

  @override
  String get cycleDay => 'Hari siklus';

  @override
  String get periodDay => 'Hari haid';

  @override
  String get estimatedStart => 'Perkiraan awal haid berikutnya';

  @override
  String get estimateHint =>
      'Tanggal ini hanya perkiraan. Jangan gunakan sebagai metode kontrasepsi.';

  @override
  String get periodStart => 'Haid dimulai';

  @override
  String get periodEnd => 'Akhiri haid';

  @override
  String get periodHistory => 'Kalender haid';

  @override
  String get periodOverlap =>
      'Periksa tanggalnya. Periode haid tidak boleh tumpang tindih atau dimulai di masa depan.';

  @override
  String get flow => 'Volume darah haid';

  @override
  String get lightFlow => 'Sedikit';

  @override
  String get mediumFlow => 'Sedang';

  @override
  String get heavyFlow => 'Banyak';

  @override
  String get feeling => 'Bagaimana rasanya?';

  @override
  String get symptoms => 'Gejala';

  @override
  String get pain => 'Nyeri';

  @override
  String get tired => 'Lelah';

  @override
  String get bloating => 'Kembung';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get cancel => 'Batal';

  @override
  String get cycleDayHint => 'Detail disimpan otomatis bersama entri harian.';

  @override
  String get addPeriod => 'Tambah haid';

  @override
  String get editPeriod => 'Edit tanggal';

  @override
  String get startDate => 'Tanggal mulai';

  @override
  String get endDate => 'Hari terakhir';

  @override
  String get ongoing => 'Masih berlangsung';

  @override
  String get removePeriod => 'Hapus tanggal';

  @override
  String get removePeriodHint =>
      'Hanya tanggal yang akan dihapus. Detail harian tetap tersimpan.';

  @override
  String get noPeriods => 'Masukkan tanggal haid terakhir untuk mulai melacak.';

  @override
  String get cycleLength => 'Panjang siklus';

  @override
  String get periodLength => 'Durasi haid';

  @override
  String get daysUnit => 'hari';

  @override
  String get optional => 'Opsional';

  @override
  String get cycleHint =>
      'Jika tahu, masukkan jumlah hari yang biasa kamu alami. Setelah tiga siklus penuh, perkiraan akan didasarkan pada riwayat terbarumu.';

  @override
  String get reminder => 'Pengingat pribadi';

  @override
  String get reminderHint =>
      'Pada perkiraan tanggal mulai, tanpa detail pribadi.';

  @override
  String get reminderBody => 'Luangkan waktu sejenak untuk dirimu.';

  @override
  String get reminderError =>
      'Pengingat tidak dapat diatur. Periksa izin notifikasi.';

  @override
  String get reminderTime => 'Waktu pengingat';

  @override
  String get lengthError =>
      'Masukkan jumlah hari dalam bilangan bulat. Durasi haid tidak boleh melebihi panjang siklus.';

  @override
  String get cycleDetails => 'Catatan harian';

  @override
  String get areaIconTitle => 'Ikon aspek';

  @override
  String get areaQuestionLabel => 'Pertanyaan untuk catatan';

  @override
  String get areaQuestionHint => 'Apa yang paling berkesan?';

  @override
  String get areaWorkPrompt => 'Apa yang berjalan lancar hari ini?';

  @override
  String get areaSportPrompt => 'Bagaimana latihanmu?';

  @override
  String get areaLovePrompt => 'Apa yang membuat kita lebih dekat hari ini?';

  @override
  String get areaSleepPrompt => 'Bagaimana tidurmu?';

  @override
  String get areaPreviewTitle => 'Pratinjau kartu jurnal';

  @override
  String get areaCreate => 'Buat aspek';

  @override
  String get areaCreated => 'Aspek ditambahkan';

  @override
  String get areaFieldsTitle => 'Kolom harian';

  @override
  String get areaAddField => 'Tambah kolom';

  @override
  String get areaEditField => 'Edit kolom';

  @override
  String get areaRemoveField => 'Hapus kolom';

  @override
  String get areaRemoveFieldHint =>
      'Kolom ini tidak akan muncul lagi di entri baru. Jawaban sebelumnya tetap tersimpan.';

  @override
  String get areaFieldName => 'Nama kolom';

  @override
  String get areaFieldDuplicate => 'Sudah ada kolom dengan nama ini';

  @override
  String get areaFieldKind => 'Jenis jawaban';

  @override
  String get areaFieldNumber => 'Angka';

  @override
  String get areaFieldText => 'Teks';

  @override
  String get areaFieldYesNo => 'Ya atau tidak';

  @override
  String get areaYes => 'Ya';

  @override
  String get areaNo => 'Tidak';

  @override
  String get areaFocus => 'Waktu fokus';

  @override
  String get areaMeetings => 'Jumlah rapat';

  @override
  String get areaDistance => 'Jarak';

  @override
  String get areaTogether => 'Waktu bersama';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Perluas catatan';

  @override
  String get areaApplyNote => 'Kembali ke entri harian';

  @override
  String get areaDecimalHint =>
      'Masukkan angka dari 0 hingga 999999 dengan maksimal tiga angka di belakang koma.';

  @override
  String get areaNoteLimit => 'Maksimal 2.000 karakter';

  @override
  String get areaPreviousField => 'Kolom dari entri sebelumnya';

  @override
  String get areaAnswerHint => 'Jawabanmu';

  @override
  String get areaFieldSample => 'Pratinjau jurnal';

  @override
  String get areaFieldOptional => 'Semua kolom boleh dikosongkan.';

  @override
  String get areaFieldAdded => 'Kolom ditambahkan';

  @override
  String get areaGood => 'Baik';

  @override
  String get cycleNoEstimate =>
      'Untuk mendapatkan perkiraan, masukkan tanggal mulai haid dan panjang siklus normalmu, atau catat tanggal mulai haid selama empat siklus.';

  @override
  String get cycleMissed =>
      'Tanggal perkiraan sudah lewat. Tambahkan tanggal yang terlewat untuk memperbarui perkiraan.';

  @override
  String get cycleOpen => 'Saat haid selesai, catat tanggal hari terakhirnya.';

  @override
  String get privateOnly =>
      'Disimpan terpisah dari jurnal. Entri lain pada hari itu tidak akan berubah.';

  @override
  String get editCheckIn => 'Edit detail harian';

  @override
  String get privateDraft =>
      'Termasuk perubahan yang belum kamu simpan untuk tanggal ini.';

  @override
  String get privateNoData => 'Tidak ada tanda pada tanggal ini';

  @override
  String get editCounter => 'Edit jumlah';

  @override
  String get privateCounterHint =>
      'Pilih tanggal untuk menambah atau mengubah jumlah kejadian. Atur jumlah ke nol untuk menghapus tanda.';

  @override
  String get privateRestore =>
      'Aktifkan kembali pelacak untuk melihat riwayatmu. Pengingat tetap mati sampai kamu mengaktifkannya lagi.';

  @override
  String get privateCounterHidden =>
      'Tampilkan aspek Hubungan agar penghitung muncul di Hariku.';

  @override
  String get voiceTitle => 'Catatan suara';

  @override
  String get voiceStart => 'Mulai merekam';

  @override
  String get voiceRecording => 'Sedang merekam';

  @override
  String get voicePaused => 'Rekaman dijeda';

  @override
  String get voiceResume => 'Lanjutkan merekam';

  @override
  String get voicePause => 'Jeda rekaman';

  @override
  String get voiceFinish => 'Selesaikan rekaman';

  @override
  String get voicePlay => 'Dengarkan rekaman';

  @override
  String get voicePausePlay => 'Jeda pemutaran';

  @override
  String get voiceRedo => 'Rekam ulang';

  @override
  String get voiceHint =>
      'Sinkronisasi audio memerlukan persetujuan terpisah. Kamu juga bisa menambahkan teks ke entri.';

  @override
  String get voicePermission =>
      'Untuk merekam catatan suara, izinkan Denoti mengakses mikrofon di pengaturan perangkat.';

  @override
  String get voiceInterrupted =>
      'Rekaman terputus. Periksa audio sebelum melanjutkan.';

  @override
  String get voiceTooShort => 'Rekaman terlalu singkat. Coba lagi.';

  @override
  String get voiceLimit => 'Rekaman sudah mencapai batas 10 menit.';

  @override
  String get voiceUnavailable =>
      'Mikrofon tidak tersedia. Periksa perangkat input.';

  @override
  String get voiceError => 'Audio tidak tersedia. Coba lagi.';

  @override
  String get voiceDraftSaved => 'Rekaman suara tersimpan di draf hari tersebut';

  @override
  String get mediaNoSpace =>
      'Ruang penyimpanan tidak cukup. Kosongkan sebagian ruang lalu coba lagi.';

  @override
  String get mediaAttach => 'Lampirkan ke entri';

  @override
  String get mediaDiscardTitle => 'Buang perubahan?';

  @override
  String get mediaDiscardHint =>
      'Perubahan yang belum disimpan pada lampiran ini akan hilang. Entrinya tetap seperti semula.';

  @override
  String get mediaDiscard => 'Buang perubahan';

  @override
  String get inkTitle => 'Catatan tulisan tangan';

  @override
  String get inkPen => 'Pena';

  @override
  String get inkEraser => 'Penghapus';

  @override
  String get inkUndo => 'Urungkan';

  @override
  String get inkRedo => 'Ulangi';

  @override
  String get inkClear => 'Bersihkan kanvas';

  @override
  String get inkPreview => 'Pratinjau';

  @override
  String get inkEdit => 'Edit gambar';

  @override
  String get inkHint =>
      'Tulis dengan stylus, jari, atau mouse. Catatanmu disimpan sebagai gambar.';

  @override
  String get inkError => 'Gambar tidak bisa dibuka.';

  @override
  String get inkColor => 'Warna pena';

  @override
  String get inkSize => 'Ketebalan garis';

  @override
  String get inkLimit =>
      'Batas gambar tercapai. Urungkan satu goresan atau bersihkan kanvas.';

  @override
  String get mediaVoice => 'Suara';

  @override
  String get mediaInk => 'Tulisan tangan';

  @override
  String get mediaRemove => 'Hapus lampiran';

  @override
  String get mediaRemoveHint => 'Catatan lain tetap ada.';

  @override
  String get mediaOpenError => 'Lampiran tidak bisa dibuka. Coba lagi.';

  @override
  String get mediaMicUsage =>
      'Denoti perlu mikrofon untuk merekam catatan suara yang dilampirkan ke entri harianmu. Sinkronisasi audio memerlukan persetujuan terpisah.';

  @override
  String get voicePlaying => 'Sedang diputar';

  @override
  String get journalPromptTitle => 'Pengingat menulis jurnal';

  @override
  String get journalPromptQuestion =>
      'Kapan kamu ingin diingatkan untuk menulis?';

  @override
  String get journalPromptBody => 'Bagaimana harimu? Saatnya menulis catatan.';

  @override
  String get journalMorning => 'Pagi';

  @override
  String get journalNoon => 'Siang';

  @override
  String get journalEvening => 'Malam';

  @override
  String get journalCustomTime => 'Waktu khusus';

  @override
  String get journalWeekdays => 'Hari dalam seminggu';

  @override
  String get journalChooseDay => 'Pilih setidaknya satu hari dalam seminggu.';

  @override
  String get journalSkipSaved =>
      'Berhenti mengingatkan setelah entri hari ini disimpan';

  @override
  String get journalSameTime =>
      'Jika waktunya sama, kamu hanya akan menerima satu notifikasi.';

  @override
  String get journalCustomHint =>
      'Kamu bisa menambahkan waktu khusus di samping pengingat lainnya.';

  @override
  String get journalChooseTime => 'Pilih jam dan menit.';

  @override
  String get journalPermissionHint =>
      'Untuk menerima pengingat, izinkan Denoti mengirim notifikasi.';

  @override
  String get journalTimeHint => 'Kamu bisa memilih beberapa waktu.';

  @override
  String get journalChooseSlot => 'Pilih waktu pengingat.';

  @override
  String get journalSavedToday => 'Entri hari ini sudah disimpan.';

  @override
  String get journalOtherReminders => 'Pengingat lainnya';

  @override
  String get goalsTitle => 'Targetku';

  @override
  String get goalNew => 'Target baru';

  @override
  String get goalCreate => 'Buat target';

  @override
  String get goalName => 'Nama target';

  @override
  String get goalArea => 'Aspek';

  @override
  String get goalRuleTitle => 'Kapan suatu hari dihitung?';

  @override
  String get goalNoteRule =>
      'Tulis catatan di aspek yang dipilih. Hanya satu entri per hari yang dihitung.';

  @override
  String get goalWalkRule =>
      'Di aspek Olahraga, pilih Jalan kaki dan masukkan durasi.';

  @override
  String get goalNoteDays => 'Hari dengan catatan';

  @override
  String get goalWalkFrom => 'Durasi jalan kaki minimal';

  @override
  String get goalPrefs => 'Apa yang kamu suka?';

  @override
  String get goalPark => 'Taman';

  @override
  String get goalMusic => 'Musik';

  @override
  String get goalFriends => 'Teman';

  @override
  String get goalPrefsHint => 'Tips disesuaikan dengan minatmu.';

  @override
  String get goalRemindDays => 'Hari pengingat';

  @override
  String get goalRemindHint =>
      'Progres bisa dicatat setiap hari dalam seminggu.';

  @override
  String get goalAlertBody => 'Saatnya melangkah lebih dekat ke targetmu.';

  @override
  String get goalEnd => 'Akhiri target';

  @override
  String get goalEndHint =>
      'Pengingat akan berhenti. Progres minggu ini dan minggu sebelumnya tetap tersimpan di riwayat.';

  @override
  String get goalEnded => 'Target diakhiri';

  @override
  String get goalAdded => 'Target ditambahkan';

  @override
  String get goalThisWeek => 'Minggu ini';

  @override
  String get goalLastWeek => 'Minggu lalu';

  @override
  String get goalEmpty => 'Belum ada target aktif';

  @override
  String get goalEmptyHint =>
      'Pilih aspek dan tentukan berapa hari dalam seminggu kamu ingin meluangkan waktu untuknya.';

  @override
  String get goalNoAreas =>
      'Tambahkan atau aktifkan aspek di Pengaturan untuk membuat target.';

  @override
  String get goalIdea => 'Ide target baru';

  @override
  String get goalWorkHint => 'Tulis apa yang berhasil kamu lakukan hari ini.';

  @override
  String get goalParkHint => 'Susuri jalur yang kamu kenal di taman.';

  @override
  String get goalMusicHint => 'Putar musik favoritmu saat jalan kaki.';

  @override
  String get goalFriendsHint => 'Ajak teman jalan kaki bersama.';

  @override
  String get goalCounted => 'Entri yang dihitung';

  @override
  String get goalNoEntries => 'Belum ada entri yang dihitung';

  @override
  String get goalReward => 'Hadiahmu';

  @override
  String get goalRewardItems => 'Tema “Fajar” dan suara “Ombak”';

  @override
  String get goalRewardHint =>
      'Hadiah atas tercapainya targetmu sudah disimpan. Pilihan tampilan akan tersedia nanti.';

  @override
  String get goalArchived => 'Minggu sebelumnya hanya bisa dilihat.';

  @override
  String get goalHistoryEmpty => 'Tidak ada target minggu lalu';

  @override
  String get goalInactive => 'Aspek disembunyikan. Pengingat dijeda.';

  @override
  String get goalProgressTitle => 'Progres target';

  @override
  String get goalOpenEntry => 'Buka entri';

  @override
  String get goalCountedToday => 'Hari ini sudah dihitung';

  @override
  String get calendarFirstTitle => 'Entrimu akan muncul di sini';

  @override
  String get calendarFirstHint =>
      'Buat entri pertamamu agar nanti bisa kamu cari berdasarkan tanggal.';

  @override
  String get calendarFirstAction => 'Buat entri pertama';

  @override
  String get calendarNoMatches =>
      'Tidak ada entri untuk aspek yang dipilih pada bulan ini.';

  @override
  String get calendarClearFilter => 'Tampilkan semua aspek';

  @override
  String get calendarToday => 'Ke hari ini';

  @override
  String get archiveWeek => 'Statistik mingguan';

  @override
  String get archiveWeekEmpty => 'Tidak ada entri untuk minggu ini.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Hari yang dinilai · $count dari $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Kamu memberi nilai 4 atau 5 pada $count dari $total hari.';
  }

  @override
  String get statsViewEntries => 'Lihat semua entri';

  @override
  String get statsBestMonth => 'Bulan terbaik';

  @override
  String get statsStreak => 'Catatan beruntun terlama (hari)';

  @override
  String get statsUnrated => 'Entri tanpa nilai';

  @override
  String get statsRatings => 'Penilaian';

  @override
  String get statsPrevious => 'Periode sebelumnya';

  @override
  String get statsNext => 'Periode berikutnya';

  @override
  String get statsCurrent => 'Periode saat ini';

  @override
  String get statsPeriod => 'Periode ringkasan';

  @override
  String statsThrough(String date) {
    return 'Hingga $date';
  }

  @override
  String get statsYearEmpty => 'Tidak ada entri untuk tahun ini';

  @override
  String get statsSample => 'Contoh · Ringkasan mingguan';

  @override
  String get statsStart => 'Apa yang membuat suasana hatimu lebih baik?';

  @override
  String get statsHint =>
      'Beri nilai untuk harimu dan catat apa yang kamu lakukan. Setelah beberapa hari, kamu bisa melihat kapan suasana hatimu lebih baik.';

  @override
  String get statsChange =>
      'Dibandingkan dengan hari yang sama pada minggu sebelumnya';

  @override
  String get statsInsight => 'Sekilas tentang minggu ini';

  @override
  String statsPeak(String score) {
    return 'Suasana hati terbaik · $score dari 5';
  }

  @override
  String get statsNoRatings =>
      'Nilai suasana hatimu untuk melihat rata-ratanya.';

  @override
  String get statsFieldSummary => 'Kolom tambahan';

  @override
  String get statsAverage => 'Rata-rata';

  @override
  String get statsWalks => 'Frekuensi jalan kaki';

  @override
  String get statsWalkTime => 'Total waktu jalan kaki';

  @override
  String get statsTimedWalks => 'Jalan kaki dengan durasi tercatat';

  @override
  String get statsScaleNote =>
      'Hanya nilai dengan skala yang sama yang dibandingkan.';

  @override
  String get statsNoAreaScore =>
      'Belum ada nilai untuk aspek ini pada periode ini.';

  @override
  String get statsRelated => 'Entri terkait';

  @override
  String get statsWalkMood => 'Jalan kaki dan suasana hati';

  @override
  String get statsWithWalk => 'Jalan kaki ditandai';

  @override
  String get statsNoWalkMark => 'Jalan kaki tidak ditandai';

  @override
  String get statsWalkMissing =>
      'Untuk membandingkan, beri nilai suasana hatimu pada hari saat kamu menandai jalan kaki dan saat kamu tidak menandainya.';

  @override
  String get statsWalkCaution =>
      'Satu minggu terlalu singkat untuk menarik kesimpulan. Mungkin kamu juga berjalan kaki pada hari yang tidak kamu tandai.';

  @override
  String get statsLocalTip => 'Berdasarkan entrimu · Di perangkat ini';

  @override
  String statsWalkIdea(String minutes) {
    return 'Bagaimana kalau jalan kaki selama $minutes menit? Setelah itu, nilai suasana hatimu.';
  }

  @override
  String get statsWalkPlan => 'Lihat rencana jalan kaki';

  @override
  String get statsCreateWalk => 'Rencanakan jalan kaki';

  @override
  String get statsEnableSport =>
      'Aktifkan aspek Olahraga untuk merencanakan jalan kaki.';

  @override
  String get statsWalkDiff => 'Selisih rata-rata suasana hati';

  @override
  String get statsRatedDays => 'Hari yang dinilai';

  @override
  String get statsWalkDays => 'Hari dengan tanda jalan kaki';

  @override
  String get statsLowest => 'Nilai suasana hati terendah';

  @override
  String get planWhenAlert => 'Waktu pengingat';

  @override
  String get planAlertPast => 'Waktu pengingat sudah lewat.';

  @override
  String get planAlertMissing =>
      'Waktu ini tidak ada pada tanggal tersebut karena jam dimajukan.';

  @override
  String get planAlertNone => 'Tidak ada notifikasi mendatang untuk tugas ini.';

  @override
  String get planAlertSkip => 'Simpan tanpa notifikasi?';

  @override
  String get planAlertLater =>
      'Hanya pengingat yang waktunya belum lewat yang akan dijadwalkan.';

  @override
  String get planAlertFull =>
      'Antrean notifikasi penuh. Buka Denoti saat tanggal tugas sudah dekat untuk memperbarui jadwal.';

  @override
  String get planSaved => 'Tugas tersimpan';

  @override
  String get planAlertScheduled => 'Notifikasi dijadwalkan';

  @override
  String get planAlertNotSet => 'Notifikasi tidak dijadwalkan';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes menit sebelumnya';
  }

  @override
  String get planHourBefore => '1 jam sebelumnya';

  @override
  String get repeatReminderMonth =>
      'Jika tanggal yang dipilih tidak ada, pengingat akan muncul pada hari terakhir bulan itu. Pengingat berikutnya tetap mengikuti jadwal awal.';

  @override
  String get repeatAlarmMonth =>
      'Jika tanggal yang dipilih tidak ada, alarm akan berbunyi pada hari terakhir bulan itu. Alarm berikutnya tetap mengikuti jadwal awal.';

  @override
  String get repeatTaskCount =>
      'Setiap tugas terjadwal dihitung satu kali, sekalipun kamu melewatinya.';

  @override
  String get repeatReminderCount =>
      'Setiap waktu pengingat dihitung terpisah. Menjeda pengingat tidak memperpanjang jadwal.';

  @override
  String get repeatAlarmCount =>
      'Setiap alarm terjadwal dihitung satu kali. Menunda alarm tidak menambah jumlah pengulangan.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return '$times kali sehari · $days hari terjadwal';
  }

  @override
  String get repeatLastAlert => 'Notifikasi terakhir';

  @override
  String get repeatLastAlarm => 'Alarm terakhir';

  @override
  String get soundRemoveFailed => 'Bunyi tidak dapat dihapus. Coba lagi.';

  @override
  String get soundFromArea => 'Bunyi aspek';

  @override
  String get soundFromGroup => 'Bunyi grup';

  @override
  String get soundForReminder => 'Pengingat ini';

  @override
  String get scheduleStartHint => 'Jadwal dimulai pada tanggal yang dipilih.';

  @override
  String get scheduleEndTitle => 'Tanggal berakhir';

  @override
  String get scheduleEndHint => 'Tanggal yang dipilih termasuk dalam jadwal.';

  @override
  String get scheduleChooseEnd => 'Pilih tanggal';

  @override
  String scheduleTaskAt(String time) {
    return 'Tugas pukul $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Pilih tanggal mulai pada atau sebelum hari terakhir.';

  @override
  String get notesAllTab => 'Semua';

  @override
  String get notesFolders => 'Folder';

  @override
  String get notesFolder => 'Folder';

  @override
  String get notesFolderName => 'Nama folder';

  @override
  String get notesUnfiled => 'Tanpa folder';

  @override
  String get notesMyFolders => 'Folder saya';

  @override
  String get notesByDate => 'Menurut tanggal';

  @override
  String get notesNewFolder => 'Folder baru';

  @override
  String get notesEditFolder => 'Edit folder';

  @override
  String get notesFolderColor => 'Warna folder';

  @override
  String get notesMoveFolder => 'Pindahkan folder';

  @override
  String get notesMove => 'Pindahkan ke folder';

  @override
  String get notesDeleteFolder => 'Hapus folder?';

  @override
  String get notesDeleteFolderHint =>
      'Catatan masuk ke Tanpa folder. Subfolder naik satu tingkat.';

  @override
  String get notesSorting => 'Urutan';

  @override
  String get notesSortName => 'Menurut nama';

  @override
  String get notesSortChanged => 'Terakhir diubah';

  @override
  String get notesSortNew => 'Terbaru dahulu';

  @override
  String get notesSortOld => 'Terlama dahulu';

  @override
  String get notesSortManual => 'Urutan khusus';

  @override
  String get notesFolderSearch => 'Cari folder';

  @override
  String get notesEmptyFolder => 'Folder kosong';

  @override
  String get notesSubfolders => 'Subfolder';

  @override
  String get notesLinkDay => 'Tautkan ke hari';

  @override
  String get notesCreate => 'Buat catatan';

  @override
  String get notesEmptyTitle => 'Tulis ide pertamamu';

  @override
  String get notesEmptyBody => 'Mulai dengan beberapa kata.';

  @override
  String get notesSearch => 'Cari di catatan';

  @override
  String get notesPinned => 'Disematkan';

  @override
  String get notesRecent => 'Terbaru';

  @override
  String get notesResults => 'Hasil pencarian';

  @override
  String get notesNoResults => 'Catatan tidak ditemukan';

  @override
  String get notesClearSearch => 'Hapus pencarian';

  @override
  String get notesTitle => 'Judul';

  @override
  String get notesBody => 'Tulis yang kamu pikirkan…';

  @override
  String get notesSaving => 'Menyimpan…';

  @override
  String get notesSaveError =>
      'Catatan tidak dapat disimpan. Tulisanmu masih ada di editor.';

  @override
  String get notesPin => 'Sematkan catatan';

  @override
  String get notesUnpin => 'Lepas sematan catatan';

  @override
  String get notesDelete => 'Hapus catatan';

  @override
  String get notesDeleteTitle => 'Hapus catatan ini?';

  @override
  String get notesDeleteBody =>
      'Catatan dan tautannya akan dihapus. Jurnal dan tugasmu tidak akan berubah.';

  @override
  String get notesActionError => 'Catatan tidak dapat diperbarui. Coba lagi.';

  @override
  String get notesEmptyError =>
      'Tambahkan judul atau teks untuk menyimpan catatan.';

  @override
  String get notesEdit => 'Edit catatan';

  @override
  String get noteLink => 'Tautkan';

  @override
  String get noteLinkTitle => 'Tautkan catatan';

  @override
  String get noteLinkHint => 'Kamu bisa menambahkan beberapa tautan.';

  @override
  String get noteUnlink => 'Hapus tautan';

  @override
  String get noteLinkTask => 'Pilih tugas';

  @override
  String get noteLinkArea => 'Pilih aspek';

  @override
  String get noteLinkDay => 'Pilih hari';

  @override
  String get noteLinkSeries => 'Seluruh rangkaian';

  @override
  String get noteLinkOnce => 'Hanya kali ini';

  @override
  String get noteLinkDayHint =>
      'Menautkan hari tidak mengubah nilai atau statistik hari itu.';

  @override
  String get noteLinkNoResults => 'Tidak ada hasil';

  @override
  String get notesForDay => 'Catatan tanggal terpilih';

  @override
  String get notesAll => 'Semua catatan';

  @override
  String get notesLinkExisting => 'Tautkan catatan yang ada';

  @override
  String get notesNoneForDay => 'Belum ada catatan untuk tanggal ini';

  @override
  String get notesLinkEmpty => 'Tidak ada catatan lain untuk ditautkan';

  @override
  String get notesUnlinkDayHint =>
      'Catatan tetap ada di daftar. Tautan lainnya tidak berubah.';

  @override
  String get notesForDayFilter => 'Tanggal ini';

  @override
  String get notesForArea => 'Catatan aspek';

  @override
  String get notesAllInArea => 'Semua di aspek ini';

  @override
  String notesOnDate(String date) {
    return 'Pada $date';
  }

  @override
  String get notesNoneForArea => 'Belum ada catatan untuk aspek ini';

  @override
  String get notesNoneForAreaDay =>
      'Tidak ada catatan untuk aspek ini pada tanggal yang dipilih';

  @override
  String get notesUnlinkAreaHint =>
      'Catatan dan tautan lainnya tetap tersimpan.';

  @override
  String get notesInactiveArea =>
      'Aspek ini disembunyikan atau dihapus. Pulihkan di “Hariku” untuk menautkan catatan.';

  @override
  String get notesCreateHere => 'Buat di sini';

  @override
  String get notesNoActiveAreas =>
      'Tambahkan aspek di bagian “Hari” untuk menautkan catatan.';

  @override
  String get notesLinkAreaDay =>
      'Catatan akan ditautkan ke aspek dan tanggal yang dipilih.';

  @override
  String get notesForTask => 'Catatan tugas';

  @override
  String get notesThisOccurrence => 'Kali ini';

  @override
  String get notesNoneForTask => 'Belum ada catatan untuk tugas ini';

  @override
  String get notesNoneForOccurrence =>
      'Belum ada catatan untuk pengulangan ini';

  @override
  String get notesNoneForSeries => 'Belum ada catatan untuk seluruh rangkaian';

  @override
  String get notesUnlinkTaskHint =>
      'Catatan dan tautan lainnya tetap tersimpan.';

  @override
  String get notesUnlinkSeriesHint =>
      'Catatan tidak lagi berlaku untuk seluruh rangkaian. Tautan ke masing-masing pengulangan tetap tersimpan.';

  @override
  String get notesAttachSeriesHint =>
      'Catatan akan tersedia setiap kali tugas ini berulang.';

  @override
  String get notesAttachOccurrenceHint =>
      'Catatan hanya akan ditautkan ke pengulangan ini.';

  @override
  String get notesTaskUnavailable => 'Pengulangan ini tidak lagi tersedia.';

  @override
  String get notesTaskCalendarHint => 'Pilih hari saat tugas ini dijadwalkan.';

  @override
  String get notesTextMode => 'Teks';

  @override
  String get notesReadMode => 'Baca';

  @override
  String get notesFormatting => 'Pemformatan';

  @override
  String get notesPlain => 'Tanpa format';

  @override
  String get notesHeading => 'Judul';

  @override
  String get notesBold => 'Tebal';

  @override
  String get notesItalic => 'Miring';

  @override
  String get notesBullets => 'Daftar berpoin';

  @override
  String get notesNumbered => 'Daftar bernomor';

  @override
  String get notesChecklist => 'Daftar periksa';

  @override
  String get notesQuote => 'Kutipan';

  @override
  String get notesCode => 'Kode';

  @override
  String get notesStrike => 'Coret';

  @override
  String get notesLargerText => 'Perbesar teks';

  @override
  String get notesNormalText => 'Ukuran teks normal';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get notesUndo => 'Urungkan';

  @override
  String get notesRedo => 'Ulangi';

  @override
  String get notesImportFile => 'Impor .md';

  @override
  String get notesExportFile => 'Simpan .md';

  @override
  String get notesFilePreview => 'Hanya baca';

  @override
  String get notesFileCopyHint =>
      'Denoti akan menambahkan salinan. File asli tidak berubah.';

  @override
  String get notesFileAdd => 'Tambahkan ke catatan';

  @override
  String get notesFileInvalid =>
      'Pilih file teks .md atau .markdown dengan pengodean UTF-8.';

  @override
  String get notesFileTooLarge => 'Pilih file berukuran maksimal 2 MB.';

  @override
  String get notesFileEmpty => 'File tidak berisi teks.';

  @override
  String get notesFileReadError => 'File tidak dapat dibaca.';

  @override
  String get notesFileChooseAnother => 'Pilih file lain';

  @override
  String get notesFileWriteError =>
      'File tidak dapat disimpan. Pilih lokasi lain atau coba lagi.';

  @override
  String get notesFileSaved => 'File disimpan';

  @override
  String get notesFileExportTitle => 'Simpan sebagai file';

  @override
  String get notesFileExportHint =>
      'File hanya akan berisi judul dan teks. Tautan tetap di Denoti. Kata sandi aplikasi tidak akan melindungi file ini.';

  @override
  String get notesFileBack => 'Kembali ke catatan';

  @override
  String get notesFileName => 'Nama file';

  @override
  String get notesFileDuplicate =>
      'Catatan ini sudah ada. Jika dilanjutkan, salinan lain akan dibuat.';

  @override
  String get notesFileUnsupported =>
      'Pemilihan file tidak tersedia di perangkat ini.';

  @override
  String get hideKeyboard => 'Sembunyikan keyboard';

  @override
  String get localDevice => 'Entri hanya di perangkat ini';

  @override
  String get settingsDevice => 'Di perangkat ini';

  @override
  String get storagePrivacy =>
      'Catatan disimpan di perangkat ini. Dengan izinmu, Denoti menyinkronkan perubahan antarperangkat terverifikasi dengan enkripsi ujung ke ujung. Server menghapus perubahan setelah penyimpanan dikonfirmasi atau paling lambat setelah 30 hari.';

  @override
  String get welcomeTasksDetail => 'Tugas sekali saja dan tugas berulang.';

  @override
  String get subtaskList => 'Subtugas';

  @override
  String get subtaskAdd => 'Tambah subtugas';

  @override
  String get subtaskEdit => 'Edit subtugas';

  @override
  String get subtaskDetails => 'Deskripsi';

  @override
  String get subtaskClose => 'Selesaikan subtugas';

  @override
  String get subtaskRemoved => 'Subtugas selesai';

  @override
  String get areaCloseToday => 'Tandai selesai untuk hari ini';

  @override
  String get areaReopenToday => 'Hapus tanda selesai';

  @override
  String get areaClosedToday => 'Aspek ditandai selesai';

  @override
  String get areaUndo => 'Urungkan';

  @override
  String get timerNotifications => 'Notifikasi timer';

  @override
  String get timerLockScreen => 'Tampilkan di Layar Terkunci';

  @override
  String get timerLockDenied =>
      'Izinkan Aktivitas Langsung untuk Denoti di Pengaturan iPhone.';

  @override
  String get timerLockFailed =>
      'Timer tidak dapat ditampilkan di Layar Terkunci.';

  @override
  String get timerNextTask => 'Berikutnya';

  @override
  String get timerPause => 'Jeda';

  @override
  String get timerResume => 'Lanjutkan';

  @override
  String get timerEndedBody => 'Waktu habis. Periksa timer di Denoti.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Timer';

  @override
  String get workEndTime => 'Waktu selesai';

  @override
  String get workTimerReset => 'Atur ulang timer';

  @override
  String get workTimerResetHint =>
      'Timer dan waktu yang telah berlalu akan diatur ulang.';

  @override
  String get workTimerExpired => 'Waktu habis';

  @override
  String get workTimerAlert => 'Beri tahu saat waktu habis';

  @override
  String get workTimerRunning => 'Berjalan';

  @override
  String get subtaskClearConfirm =>
      'Selesaikan tugas ini dan pertahankan subtugasnya?';

  @override
  String get workScheduleConfirm =>
      'Mengubah jadwal akan menghapus beberapa pengulangan beserta timer dan subtugasnya. Simpan perubahan?';

  @override
  String get healthIntegrations => 'Integrasi';

  @override
  String get healthAutoImport => 'Tambahkan ke jurnal secara otomatis';

  @override
  String get healthAutoHint =>
      'Durasi tidur serta jenis dan durasi setiap latihan diperbarui secara otomatis, termasuk untuk hari-hari sebelumnya. Jika sinkronisasi aktif, data ini dikirim ke perangkat tepercaya Anda.';

  @override
  String get healthAutoRemove =>
      'Hapus total otomatis kategori yang dinonaktifkan dari jurnal dan perangkat yang disinkronkan? Catatan manual akan tetap ada.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Latihan';

  @override
  String get healthHint =>
      'Lihat pratinjau data yang dipilih di iPhone ini. Denoti tidak menyimpannya di jurnal atau mengirimkannya ke server.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Di Kesehatan, buka profil → App dan Layanan → Connect. Izinkan Connect mencatat tidur dan latihan. Biarkan Garmin Connect terbuka saat menyinkronkan jam tangan. Di Denoti, izinkan akses baca untuk data yang kamu pilih.';

  @override
  String get healthSourceReview =>
      'Kembali ke Denoti. Pratinjau yang terbuka akan diperbarui otomatis. Jika dua sumber menampilkan latihan yang sama, tambahkan sekali saja.';

  @override
  String get healthSources => 'Sumber data';

  @override
  String get healthSourceSetup => 'Cara menghubungkan aplikasi';

  @override
  String get healthStravaGuide =>
      'Di Strava, buka Anda → Pengaturan → Kelola aplikasi dan perangkat → Health. Ketuk “+” → “Connect”, izinkan Strava mencatat latihan, lalu aktifkan “Send to Health”.';

  @override
  String get healthPolarGuide =>
      'Di Polar Flow, buka Lainnya → Pengaturan umum, lalu aktifkan Apple Health. Izinkan Polar Flow mencatat tidur dan latihan. Jika data tidak muncul, ketuk “Sinkronkan sekarang”.';

  @override
  String get healthOuraGuide =>
      'Di menu Oura, buka Pengaturan → Berbagi data → Apple Health, lalu aktifkan “Connect to Health”. Izinkan Oura mencatat latihan dan tidur beserta tahapannya. Gen3 dan model yang lebih baru memerlukan keanggotaan Oura aktif.';

  @override
  String get healthSleepStages => 'Tahapan tidur';

  @override
  String get healthSleepCore => 'Tidur ringan';

  @override
  String get healthSleepDeep => 'Tidur lelap';

  @override
  String get healthSleepREM => 'Tidur REM';

  @override
  String get healthSleepUnspecified => 'Tahap tidak ditentukan';

  @override
  String get healthAllSources => 'Semua sumber';

  @override
  String get healthWorkoutDuplicate =>
      'Beberapa sumber mungkin mencatat latihan yang sama. Pilih catatan yang ingin kamu tambahkan.';

  @override
  String get healthRead => 'Minta akses dan lihat pratinjau';

  @override
  String get healthUnavailable =>
      'Apple Health tidak tersedia di perangkat ini.';

  @override
  String get healthEmpty => 'Tidak ada catatan yang tersedia';

  @override
  String get healthHelp =>
      'Periksa akses Denoti di Kesehatan → Profil → App. Kamu tetap bisa memasukkan data secara manual.';

  @override
  String get healthError => 'Data tidak dapat dibaca. Coba lagi.';

  @override
  String get healthCancelled => 'Permintaan dibatalkan.';

  @override
  String get healthSleepWindow =>
      'Tidur malam dihitung pada tanggal Anda bangun. Tidur siang dapat ditambahkan secara terpisah.';

  @override
  String get healthOverlap =>
      'Latihan yang waktunya tumpang tindih tidak masuk dalam total.';

  @override
  String get healthWalking => 'Jalan kaki';

  @override
  String get healthRunning => 'Lari';

  @override
  String get healthCycling => 'Bersepeda';

  @override
  String get healthSwimming => 'Berenang';

  @override
  String get healthOtherWorkout => 'Latihan lain';

  @override
  String get healthTotal => 'Total';

  @override
  String get healthPreview => 'Pratinjau';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Latihan kekuatan';

  @override
  String get healthHiking => 'Mendaki';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Interval intensitas tinggi';

  @override
  String get healthElliptical => 'Eliptikal';

  @override
  String get healthRowing => 'Mendayung';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Tambahkan ke hari tersebut';

  @override
  String get healthSkip => 'Lewati';

  @override
  String get healthAdded => 'Ditambahkan ke hari tersebut';

  @override
  String get healthSkipped => 'Dilewati';

  @override
  String get healthKeep => 'Pertahankan entri manual';

  @override
  String get healthSeparate => 'Hitung terpisah';

  @override
  String get healthConflict => 'Sudah dihitung?';

  @override
  String get healthConflictHint =>
      'Jika ini latihan yang berbeda, hitung secara terpisah. Entri dan pengatur waktu Anda tidak akan berubah.';

  @override
  String get healthManual => 'Entri manual';

  @override
  String get healthReplace => 'Ganti latihan yang waktunya tumpang tindih?';

  @override
  String get healthReplaceHint =>
      'Hanya latihan yang dipilih yang akan dihitung dalam total.';

  @override
  String get healthShowSport => 'Tampilkan Olahraga di Hari Saya';

  @override
  String get healthClear => 'Hapus pilihan latihan';

  @override
  String get healthClearHint =>
      'Hapus semua pilihan yang disimpan untuk jurnal ini di iPhone ini? Catatan Kesehatan dan entri manual tidak akan berubah.';

  @override
  String get healthMissing =>
      'Beberapa latihan yang sudah dikonfirmasi tidak tersedia. Periksa catatan dan izin akses di Apple Health.';

  @override
  String get healthClearDay => 'Hapus pilihan untuk hari tersebut';

  @override
  String get healthClearDayHint =>
      'Hapus pilihan latihan untuk hari tersebut di iPhone ini? Entri manual dan data Kesehatan tidak akan berubah.';

  @override
  String get healthWorkoutHint =>
      'Hanya latihan yang dikonfirmasi yang muncul di Olahraga di iPhone ini. Data kesehatan Anda tidak pernah dikirim ke server.';

  @override
  String get healthFrom => 'Dari Apple Health';

  @override
  String get healthReview => 'Tinjau latihan';

  @override
  String get healthNight => 'Tidur malam';

  @override
  String get healthNap => 'Tidur siang';

  @override
  String get healthReviewSleep => 'Tinjau tidur';

  @override
  String get healthSleepHint =>
      'Hanya catatan yang sudah dikonfirmasi yang muncul di Tidur pada iPhone ini. Data tetap tersimpan di perangkat ini.';

  @override
  String get healthSleepManual =>
      'Sudah ada entri manual. Anda dapat mempertahankannya atau menampilkan data tidur dari Apple Health secara terpisah. Durasi tidak dihitung dua kali.';

  @override
  String get healthSleepSeparate => 'Tampilkan terpisah';

  @override
  String get healthSleepOverlap =>
      'Pilih satu sumber untuk setiap periode tidur.';

  @override
  String get healthSleepReplace =>
      'Ganti sumber yang dipilih untuk periode tidur ini?';

  @override
  String get healthShowSleep => 'Tampilkan Tidur di Hariku';

  @override
  String get healthSleepMissing =>
      'Beberapa catatan tidur tidak tersedia. Periksa catatan dan izin akses di Apple Health.';

  @override
  String get healthClearSleep => 'Hapus pilihan tidur';

  @override
  String get healthClearSleepDay => 'Hapus pilihan tidur hari yang dipilih';

  @override
  String get healthClearSleepHint =>
      'Hapus pilihan tidur untuk jurnal ini di iPhone ini? Entri manual dan data Kesehatan tidak akan berubah.';

  @override
  String get healthClearSleepDayHint =>
      'Hapus pilihan tidur untuk hari yang dipilih? Entri manual dan data Kesehatan tidak akan berubah.';

  @override
  String get healthAsNap => 'Tandai sebagai tidur siang';

  @override
  String get healthAsNight => 'Tandai sebagai tidur malam';
}
