// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class StringsVi extends Strings {
  StringsVi([String locale = 'vi']) : super(locale);

  @override
  String get welcomeTitle => 'Điều gì giúp bạn\ncó một ngày vui?';

  @override
  String get welcomeJournal => 'Tâm trạng và ghi chú';

  @override
  String get welcomeJournalDetail =>
      'Đánh giá riêng công việc, tập luyện và các mối quan hệ.';

  @override
  String get welcomePlans => 'Lịch lặp lại';

  @override
  String get welcomePlansDetail => 'Việc cần làm, lời nhắc và báo thức.';

  @override
  String get welcomeStats => 'Thống kê và lịch';

  @override
  String get welcomeStatsDetail => 'Xem ngày nào bạn thấy vui hơn.';

  @override
  String get localPhone => 'Nhật ký chỉ lưu trên điện thoại';

  @override
  String get localMac => 'Nhật ký chỉ lưu trên máy Mac';

  @override
  String get localDetail => 'Miễn phí, không cần đăng ký.';

  @override
  String get sync => 'Đồng bộ giữa các thiết bị';

  @override
  String get syncDetail => 'Sắp ra mắt · \$5/tháng';

  @override
  String get syncPrivacy =>
      'Máy chủ lưu các thay đổi đã mã hóa đến khi chuyển xong, tối đa 30 ngày.';

  @override
  String get syncOnlineOnly =>
      'Cả hai thiết bị phải cùng trực tuyến. Các thay đổi sẽ ở lại trên thiết bị ban đầu cho đến khi thiết bị kia xác nhận đã nhận được.';

  @override
  String get syncConsentRequired =>
      'Bạn cần đồng ý lại để cho phép chuyển thay đổi sau.';

  @override
  String get syncQueueConsent => 'Bật tính năng chuyển sau';

  @override
  String get syncQueueTerms =>
      'Khi bạn mở Denoti, ứng dụng tự động nhận các thay đổi ngay cả khi thiết bị kia đang ngoại tuyến. Tính năng đồng bộ dùng mã hóa đầu cuối. Khi bạn tắt đồng bộ, việc trao đổi sẽ dừng lại. Máy chủ xóa các thay đổi đã nhận ngay khi thiết bị đích xác nhận đã lưu hoặc chậm nhất sau 30 ngày.';

  @override
  String get authTitle => 'Tài khoản';

  @override
  String get authLocal => 'Chế độ cục bộ';

  @override
  String get authLocalInfo =>
      'Khi bạn đăng nhập, Denoti tự động đồng bộ lịch sử, thay đổi và thao tác xóa giữa các thiết bị dùng chung tài khoản đối với các danh mục đã chọn trên cả hai thiết bị. Nếu bạn bật các danh mục tương ứng, giá trị hằng ngày của bộ đếm và liên kết giữa nhiệm vụ với “Mối quan hệ” cũng được đồng bộ.';

  @override
  String get authUnavailable =>
      'Tính năng đăng nhập chưa được thiết lập trong phiên bản này.';

  @override
  String get authSignIn => 'Đăng nhập không cần mật khẩu Denoti';

  @override
  String get authEnter => 'Đăng nhập vào Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Đăng nhập bằng $provider';
  }

  @override
  String get authConnected => 'Đã đăng nhập';

  @override
  String get authMethods => 'Phương thức đăng nhập';

  @override
  String get authCode => 'Mã dùng một lần';

  @override
  String get authCodeHint =>
      'Sao chép mã gồm 12 ký tự từ trang Denoti trong trình duyệt và dán vào đây trong vòng 2 phút.';

  @override
  String get authCodeInvalid =>
      'Mã không hợp lệ hoặc đã hết hạn. Hãy đăng nhập lại.';

  @override
  String get authLink => 'Thêm phương thức đăng nhập';

  @override
  String get authConfirmLink =>
      'Thêm phương thức đăng nhập này vào hồ sơ hiện tại? Chỉ sử dụng tài khoản của chính bạn.';

  @override
  String get authConflict =>
      'Phương thức đăng nhập này đã được liên kết với hồ sơ khác hoặc đã được thêm vào hồ sơ hiện tại.';

  @override
  String get authError => 'Không thể đăng nhập. Hãy thử lại.';

  @override
  String get authSignOut => 'Đăng xuất';

  @override
  String get authSessionEnded => 'Phiên đã kết thúc. Hãy đăng nhập lại.';

  @override
  String get authSignOutError =>
      'Không thể kết thúc phiên trên máy chủ. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get trustTitle => 'Thiết bị đáng tin cậy';

  @override
  String get trustStart => 'Thử kết nối lại';

  @override
  String get trustHere => 'Thiết bị này';

  @override
  String get trustReady => 'Đã tin cậy';

  @override
  String get trustRefresh => 'Làm mới danh sách';

  @override
  String get trustRevoke => 'Thu hồi quyền truy cập';

  @override
  String get trustRevokeHint =>
      'Thiết bị đó sẽ đăng xuất. Các mục lưu cục bộ vẫn còn trên thiết bị. Để kết nối lại, hãy đăng nhập lại trên thiết bị đó.';

  @override
  String get trustReset => 'Đổi khóa thiết bị';

  @override
  String get trustResetHint =>
      'Khóa hiện tại sẽ bị xóa và phiên đăng nhập sẽ kết thúc. Hãy đăng nhập lại để tạo khóa mới.';

  @override
  String get trustDelete => 'Xóa hồ sơ';

  @override
  String get trustDeleteHint =>
      'Hồ sơ, phương thức đăng nhập và các phiên trên mọi thiết bị sẽ bị xóa vĩnh viễn. Các mục nhật ký lưu trên thiết bị vẫn được giữ lại.';

  @override
  String get trustError =>
      'Không thể xác nhận quyền truy cập. Hãy làm mới danh sách và thử lại.';

  @override
  String get trustUnlock => 'Cho phép truy cập Chuỗi khóa';

  @override
  String get trustUnlockHint =>
      'Để khôi phục đăng nhập, hãy cho phép Denoti đọc phiên đã lưu trong Chuỗi khóa macOS. Chỉ nhập mật khẩu vào hộp thoại hệ thống.';

  @override
  String get syncAwaitingPair =>
      'Đăng nhập vào cùng tài khoản trên thiết bị khác. Quá trình đồng bộ sẽ tự bắt đầu.';

  @override
  String get syncUpdateDevice => 'Cập nhật và mở Denoti trên thiết bị kia.';

  @override
  String get trustVaultError =>
      'Bộ nhớ bảo mật không khả dụng. Hãy mở khóa thiết bị và thử lại.';

  @override
  String get trustSignOutHint =>
      'Khi bạn đăng xuất, khóa của thiết bị này sẽ bị xóa. Các mục nhật ký lưu trên thiết bị vẫn được giữ lại.';

  @override
  String get syncConflicts => 'Các thay đổi xung đột';

  @override
  String get syncConflictHint =>
      'Chọn phiên bản bạn muốn giữ lại. Các trường khác sẽ không thay đổi.';

  @override
  String get syncNoConflicts => 'Đã giải quyết mọi xung đột.';

  @override
  String get syncQueue => 'Đang chờ chuyển';

  @override
  String get syncToSend => 'Chờ gửi';

  @override
  String get syncOnServer => 'Trên máy chủ';

  @override
  String get syncNeedsChoice => 'Cần lựa chọn';

  @override
  String get syncCompare => 'So sánh phiên bản';

  @override
  String get syncDecideLater => 'Quyết định sau';

  @override
  String get syncOtherDevice => 'Thiết bị khác';

  @override
  String get syncMergeManually => 'Hợp nhất thủ công';

  @override
  String get syncKeepBoth => 'Giữ cả hai';

  @override
  String get syncPreview => 'Xem trước';

  @override
  String get syncOriginal => 'Bản gốc';

  @override
  String get syncCopy => 'Bản sao';

  @override
  String get syncLinks => 'Liên kết';

  @override
  String get syncNoLinks => 'Không có liên kết';

  @override
  String get syncChoose => 'Giữ phiên bản này';

  @override
  String get syncRemoved => 'Xóa mục nhật ký';

  @override
  String get syncKeep => 'Giữ mục nhật ký';

  @override
  String get syncCleared => 'Xóa nội dung trường';

  @override
  String get syncLocalVersion => 'Trên thiết bị này';

  @override
  String get syncStale => 'Mục nhật ký đã thay đổi. Hãy xem lại các phiên bản.';

  @override
  String get syncAreaName => 'Tên mục';

  @override
  String get syncAreaIcon => 'Biểu tượng của mục';

  @override
  String get syncAreaQuestion => 'Câu hỏi của mục';

  @override
  String get syncCounterValue => 'Giá trị bộ đếm theo ngày';

  @override
  String get syncRelationshipLink => 'Liên kết nhiệm vụ với “Mối quan hệ”';

  @override
  String get syncEntry => 'Mục nhật ký';

  @override
  String get syncQueueHint =>
      'Các thay đổi vẫn nằm trong hàng đợi trên thiết bị này cho đến khi mọi thiết bị nhận xác nhận đã lưu. Khi bật tính năng chuyển sau, máy chủ lưu các thay đổi đã mã hóa tối đa 30 ngày.';

  @override
  String get syncStart => 'Bật đồng bộ';

  @override
  String get syncScope =>
      'Các thiết bị đã xác minh sẽ chỉ đồng bộ lịch sử đã lưu, mục mới, thay đổi và thao tác xóa trong các danh mục được bật trên cả hai thiết bị. Tùy lựa chọn, dữ liệu có thể bao gồm cài đặt và giá trị hằng ngày của bộ đếm cùng liên kết giữa nhiệm vụ với “Mối quan hệ”.';

  @override
  String get syncCategories => 'Danh mục đồng bộ';

  @override
  String get syncCategoriesHint =>
      'Lựa chọn này áp dụng cho thiết bị này. Lịch sử đã lưu, mục mới, thay đổi và thao tác xóa chỉ được đồng bộ trong các danh mục đã bật trên cả hai thiết bị. Khi bạn tắt một danh mục, các danh mục phụ thuộc cũng sẽ tắt. Dữ liệu trên thiết bị vẫn được giữ lại. Hãy bật riêng tính năng đồng bộ tệp đính kèm.';

  @override
  String syncRequires(String categories) {
    return 'Bật $categories trước';
  }

  @override
  String get syncCatDay => 'Tâm trạng và nội dung trong ngày';

  @override
  String get syncCatAreas => 'Lĩnh vực, trường và thứ tự';

  @override
  String get syncCatEntries => 'Mục ghi và điểm theo lĩnh vực';

  @override
  String get syncCatPlans => 'Nhiệm vụ, lịch lặp và nhiệm vụ con';

  @override
  String get syncCatNotes => 'Ghi chú và liên kết';

  @override
  String get syncCatTimers => 'Bộ hẹn giờ';

  @override
  String get syncCatGoals => 'Mục tiêu và phần thưởng';

  @override
  String get syncCatReminders => 'Lời nhắc và cảnh báo';

  @override
  String get syncCatAlarms => 'Báo thức';

  @override
  String get syncCatCounter => 'Bộ đếm và giá trị hằng ngày';

  @override
  String get syncCatRelationships => 'Liên kết nhiệm vụ với “Mối quan hệ”';

  @override
  String get syncCatRules => 'Quy tắc giới hạn thời gian dùng ứng dụng';

  @override
  String get syncCatPreferences => 'Ngôn ngữ, chủ đề và thẻ thống kê';

  @override
  String get syncAttachments => 'Ghi chú thoại và hình vẽ';

  @override
  String get syncAttachmentsHint =>
      'Bật riêng trên cả hai thiết bị tương thích.';

  @override
  String get syncAttachmentsConsent =>
      'Các thiết bị đã xác minh sẽ đồng bộ ghi chú thoại và hình vẽ của mọi ngày đã lưu, kể cả những ngày trước đây, cùng các thay đổi và thao tác xóa. Bản nháp và tệp lớn hơn 5 MiB vẫn ở đây. Tắt tùy chọn này không xóa các bản sao đã lưu.';

  @override
  String get syncAttachmentsLarge => 'Tệp cục bộ lớn hơn 5 MiB';

  @override
  String get syncAttachmentKeep => 'Giữ tệp đính kèm';

  @override
  String get syncExcluded =>
      'Ghi chú và các mục khác trong “Mối quan hệ”, dữ liệu chu kỳ, bản nháp, dữ liệu sức khỏe và cài đặt bảo mật vẫn ở trên thiết bị này. Ghi chú thoại và hình vẽ cần được cho phép riêng.';

  @override
  String get syncWaiting => 'Đang chờ đồng bộ';

  @override
  String get syncSending => 'Đang gửi thay đổi…';

  @override
  String get syncOnline => 'Đã kết nối';

  @override
  String get syncRetrying => 'Sẽ tự động thử lại';

  @override
  String get syncLastExchange => 'Lần đồng bộ thành công gần nhất';

  @override
  String get syncNever => 'Chưa từng đồng bộ';

  @override
  String get syncQueued => 'Trong đó có trên máy chủ';

  @override
  String get syncExpires => 'Hạn lưu trữ gần nhất';

  @override
  String get syncNoPackets => 'Hàng đợi trống';

  @override
  String get syncRecovering => 'Đang đối chiếu lại';

  @override
  String get syncFailed => 'Không thể đồng bộ';

  @override
  String get syncConnectionError =>
      'Kiểm tra kết nối Internet và xem máy chủ có hoạt động không.';

  @override
  String get syncLocalError =>
      'Không thể chuẩn bị các thay đổi trên thiết bị này.';

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get syncServerMissing =>
      'Bản dựng này chưa được cấu hình máy chủ đồng bộ.';

  @override
  String get syncNeedsPeer => 'Đang chờ thiết bị khác';

  @override
  String get syncWaitingDelivery => 'Đang chờ xác nhận đã nhận';

  @override
  String get syncReconcileHint =>
      'Đã hết thời hạn lưu trữ. Denoti sẽ gửi lại các thay đổi mới nhất.';

  @override
  String get supportTitle => 'Hỗ trợ';

  @override
  String get supportWrite => 'Liên hệ';

  @override
  String get supportIntro =>
      'Nhóm Denoti sẽ nhận tin nhắn của bạn qua cuộc trò chuyện riêng tư trên Telegram.';

  @override
  String get supportTopic => 'Chủ đề';

  @override
  String get supportBug => 'Lỗi';

  @override
  String get supportIdea => 'Ý tưởng';

  @override
  String get supportQuestion => 'Câu hỏi';

  @override
  String get supportMessage => 'Tin nhắn';

  @override
  String get supportHint =>
      'Điều gì đã xảy ra hoặc chúng tôi có thể cải thiện điều gì?';

  @override
  String get supportContact => 'Thông tin liên hệ';

  @override
  String get supportContactHint => 'Email hoặc @username';

  @override
  String get supportNoContact =>
      'Chúng tôi không thể trả lời nếu thiếu thông tin liên hệ.';

  @override
  String get supportInvalidContact =>
      'Nhập email hợp lệ hoặc tên người dùng Telegram theo dạng @username.';

  @override
  String get supportDevice => 'Gửi kèm nền tảng và phiên bản ứng dụng';

  @override
  String get supportPrivacyTitle => 'Nội dung gửi đi';

  @override
  String get supportScreenshotAdd => 'Thêm ảnh chụp màn hình';

  @override
  String get supportScreenshot => 'Ảnh chụp màn hình';

  @override
  String get supportScreenshotPreview => 'Xem ảnh chụp màn hình';

  @override
  String get supportScreenshotRemove => 'Gỡ ảnh chụp màn hình';

  @override
  String get supportScreenshotError =>
      'Không mở được ảnh này. Hãy chọn ảnh khác.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Tin nhắn có ảnh chụp màn hình được dài tối đa $limit ký tự. Hãy rút ngắn nội dung hoặc gỡ ảnh.';
  }

  @override
  String get supportPrivacy =>
      'Chỉ ảnh chụp màn hình bạn chọn mới được đính kèm. Hãy che mật khẩu và mã truy cập. Nội dung nhật ký và nhật ký lỗi không được tự động thêm vào.';

  @override
  String get supportSend => 'Gửi';

  @override
  String get supportSending => 'Đang gửi…';

  @override
  String get supportSent => 'Tin nhắn đã đến nơi';

  @override
  String get supportThanks => 'Cảm ơn bạn đã giúp cải thiện Denoti!';

  @override
  String get supportNew => 'Tin nhắn mới';

  @override
  String get supportOffline => 'Mất kết nối';

  @override
  String get supportDraftSaved => 'Đã lưu bản nháp trên thiết bị này.';

  @override
  String get supportDraftError => 'Không thể lưu bản nháp trên thiết bị này.';

  @override
  String get supportUnknown => 'Đang chờ xác nhận';

  @override
  String get supportUnknownDetail =>
      'Chưa rõ tin nhắn đã đến nơi chưa. Hãy kiểm tra trạng thái để tránh gửi trùng.';

  @override
  String get supportCheck => 'Kiểm tra trạng thái';

  @override
  String get supportLimited => 'Quá nhiều yêu cầu. Hãy thử lại sau một phút.';

  @override
  String get supportDailyLimit =>
      'Bạn có thể gửi tối đa 5 yêu cầu từ mạng này trong 24 giờ. Hãy thử lại sau.';

  @override
  String get supportUnavailable => 'Không thể gửi. Hãy thử lại sau.';

  @override
  String get supportInvalid => 'Kiểm tra tin nhắn và thông tin liên hệ.';

  @override
  String get supportRetry => 'Gửi lại';

  @override
  String get supportNumber => 'Mã yêu cầu';

  @override
  String get supportReply =>
      'Chúng tôi sẽ phản hồi qua thông tin liên hệ bạn đã cung cấp.';

  @override
  String get supportTeam => 'Nhóm Denoti';

  @override
  String get supportExplain =>
      'Mô tả vấn đề hoặc chia sẻ ý tưởng. Bạn không cần đăng ký gói dịch vụ.';

  @override
  String get supportRequired => 'Bắt buộc';

  @override
  String get supportSyncTitle => 'Nếu không thấy thay đổi';

  @override
  String get supportSyncOnline =>
      'Kết nối cả hai thiết bị với Internet và mở Denoti trên mỗi thiết bị.';

  @override
  String get supportSyncAccount =>
      'Đảm bảo cả hai thiết bị dùng cùng một hồ sơ Denoti.';

  @override
  String get supportSyncTrust =>
      'Kiểm tra xem cả hai thiết bị có được tin cậy và đã bật đồng bộ cho dữ liệu bạn cần chưa.';

  @override
  String get supportMine => 'Yêu cầu của tôi';

  @override
  String get supportNotProvided => 'Chưa cung cấp';

  @override
  String get supportCheckInfo =>
      'Kiểm tra trạng thái sẽ không tạo yêu cầu mới.';

  @override
  String get supportChecking => 'Đang kiểm tra…';

  @override
  String get analyticsTitle => 'Phân tích kỹ thuật';

  @override
  String get analyticsLocal =>
      'Denoti tính số liệu thống kê nhật ký trên thiết bị này.';

  @override
  String get analyticsReport =>
      'Nếu bạn đồng ý, máy chủ đồng bộ của Denoti chỉ nhận phiên bản ứng dụng, nền tảng và loại kết quả đồng bộ. Báo cáo không chứa mục nhật ký hay mã định danh.';

  @override
  String get analyticsRetention =>
      'Máy chủ chỉ giữ các số đếm tổng hợp trong bộ nhớ và đặt lại về 0 lúc 00:00 UTC hằng ngày.';

  @override
  String get analyticsToggle => 'Gửi báo cáo kỹ thuật';

  @override
  String get analyticsChoice =>
      'Bạn có thể tắt báo cáo tại đây bất cứ lúc nào. Tính năng đồng bộ vẫn hoạt động.';

  @override
  String get analyticsUnavailable =>
      'Phiên bản này chưa được cấu hình máy chủ đồng bộ nên không gửi báo cáo.';

  @override
  String get planColor => 'Màu nhiệm vụ';

  @override
  String get colorAuto => 'Tự động';

  @override
  String get colorAccent => 'Màu nhấn';

  @override
  String get colorLavender => 'Tím oải hương';

  @override
  String get colorBlue => 'Xanh dương';

  @override
  String get colorMint => 'Xanh bạc hà';

  @override
  String get colorGold => 'Vàng kim';

  @override
  String get colorPink => 'Hồng';

  @override
  String get backupTitle => 'Bản sao lưu được mã hóa';

  @override
  String get backupAutomatic => 'Sao lưu tự động';

  @override
  String get backupAutomaticHint =>
      'Denoti lưu một bản sao lưu riêng trên thiết bị này 5 phút sau lần thay đổi cuối cùng.';

  @override
  String get backupAutomaticUnlock =>
      'Tạo hoặc xác minh bản sao lưu thủ công để Denoti lưu khóa vào Chuỗi khóa của thiết bị này.';

  @override
  String get backupAutomaticActive =>
      'Quá trình sao lưu sẽ tự động tiếp tục khi bạn mở khóa hoặc khởi động lại ứng dụng.';

  @override
  String get backupAutomaticKeyError =>
      'Không thể truy cập khóa sao lưu trong Chuỗi khóa. Hãy xác minh lại bản sao lưu thủ công.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Đã tắt sao lưu tự động. Hãy mở khóa Chuỗi khóa để xóa khóa đã lưu.';

  @override
  String get backupAutomaticKeyPending => 'Đang kiểm tra Chuỗi khóa…';

  @override
  String get backupAutomaticFailed => 'Không thể cập nhật bản sao lưu tự động.';

  @override
  String get backupAutomaticExport => 'Lưu bản sao lưu tự động…';

  @override
  String get backupAutomaticLatest => 'Bản sao lưu gần nhất trên thiết bị này';

  @override
  String get backupFolderLatest => 'Lần lưu gần nhất vào thư mục';

  @override
  String get backupTimeUnknown => 'Chưa có dữ liệu';

  @override
  String get backupFolder => 'Thư mục sao lưu bổ sung';

  @override
  String get backupFolderHint =>
      'Denoti giữ 7 bản sao lưu đã mã hóa gần nhất từ thiết bị này trong thư mục bạn chọn trên thiết bị hoặc trong iCloud Drive.';

  @override
  String get backupFolderChoose => 'Chọn thư mục…';

  @override
  String get backupFolderChange => 'Đổi thư mục…';

  @override
  String get backupFolderRemove => 'Ngừng dùng thư mục này';

  @override
  String get backupFolderError =>
      'Không thể dùng thư mục này. Hãy kiểm tra quyền truy cập hoặc chọn thư mục khác.';

  @override
  String get backupFolderWriteError =>
      'Bản sao cục bộ vẫn an toàn. Không thể lưu bản sao bổ sung.';

  @override
  String get backupFolderLocal => 'Chỉ trên thiết bị này';

  @override
  String get backupAutomaticReadError => 'Không thể tải tùy chọn này.';

  @override
  String get backupAutomaticError =>
      'Không thể lưu lựa chọn của bạn. Hãy thử lại.';

  @override
  String get backupIntro =>
      'Bản sao lưu gồm các mục nhật ký, ghi chú thoại và hình vẽ. Bạn có thể tạo và kiểm tra bản sao lưu mà không cần đăng nhập.';

  @override
  String get backupPasswordHint =>
      'Dùng mật khẩu riêng có ít nhất 12 ký tự. Hãy lưu mật khẩu ở nơi an toàn vì Denoti không thể khôi phục mật khẩu này.';

  @override
  String get backupCreate => 'Tạo và xác minh';

  @override
  String get backupReplace => 'Thay bản sao lưu';

  @override
  String get backupReplacePrompt =>
      'Thay bản sao lưu cũ sau khi xác minh thành công bản mới?';

  @override
  String get backupVerify => 'Thử khôi phục';

  @override
  String get backupSuccess =>
      'Đã khôi phục thử thành công. Các mục trong nhật ký vẫn nguyên vẹn.';

  @override
  String get backupCreateError =>
      'Không thể tạo và xác minh bản sao lưu. Hãy kiểm tra dung lượng trống rồi thử lại.';

  @override
  String get backupVerifyError =>
      'Hãy kiểm tra mật khẩu. Bản sao lưu có thể bị hỏng hoặc không dùng được.';

  @override
  String get backupReadError =>
      'Không thể kiểm tra xem có bản sao lưu hay không.';

  @override
  String get backupTooLarge => 'Nhật ký quá lớn để sao lưu trên thiết bị này.';

  @override
  String get backupExport => 'Lưu tệp…';

  @override
  String get backupExportHint =>
      'Tệp sẽ chứa dữ liệu tại thời điểm tạo bản sao lưu. Bạn cần mật khẩu của bản sao lưu đó để mở tệp.';

  @override
  String get backupExportSuccess => 'Đã lưu tệp được mã hóa.';

  @override
  String get backupExportError =>
      'Không thể lưu tệp. Hãy kiểm tra dung lượng trống hoặc chọn thư mục khác.';

  @override
  String get backupExportStale =>
      'Bản sao lưu trên thiết bị đã thay đổi hoặc không khả dụng. Hãy làm mới dữ liệu rồi thử lại.';

  @override
  String get backupImport => 'Khôi phục từ tệp…';

  @override
  String get backupImportHint =>
      'Nhập mật khẩu của bản sao lưu đã chọn để kiểm tra mà không thay đổi nhật ký.';

  @override
  String get backupImportCheck => 'Kiểm tra tệp';

  @override
  String get backupImportPreview => 'Xem trước';

  @override
  String get backupImportDate => 'Ngày sửa đổi tệp';

  @override
  String get backupImportAttachments => 'Tệp đính kèm';

  @override
  String get backupImportWarning =>
      'Khi khôi phục, dữ liệu từ bản sao lưu sẽ thay thế nhật ký hiện tại. Mọi thay đổi không có trong bản sao lưu sẽ bị mất.';

  @override
  String get backupImportReadError =>
      'Không thể mở tệp. Hãy chọn một bản sao lưu có định dạng .denoti mà bạn có thể truy cập.';

  @override
  String get backupImportIncompatible =>
      'Phiên bản Denoti này không hỗ trợ định dạng hoặc cấu trúc dữ liệu của bản sao lưu này.';

  @override
  String get backupImportTooLarge =>
      'Tệp vượt quá kích thước tối đa cho phép của bản sao lưu.';

  @override
  String get backupRestore => 'Khôi phục nhật ký…';

  @override
  String get backupRestoreConfirm => 'Thay thế nhật ký';

  @override
  String get backupRestoreHint =>
      'Nhập lại mật khẩu của bản sao lưu này để xác nhận thay thế. Tính năng đồng bộ sẽ tắt trên thiết bị này. Nếu xảy ra lỗi, dữ liệu hiện tại sẽ được giữ nguyên.';

  @override
  String get backupRestoreProgress => 'Đang khôi phục nhật ký…';

  @override
  String get backupRestoreSuccess =>
      'Đã khôi phục nhật ký. Tính năng đồng bộ đã tắt trên thiết bị này.';

  @override
  String get backupRestoreError =>
      'Không thể khôi phục nhật ký. Dữ liệu hiện tại vẫn nguyên vẹn.';

  @override
  String get backupRestorePasswordError =>
      'Mật khẩu bản sao lưu không đúng. Hãy thử lại.';

  @override
  String get backupRestoreWarning =>
      'Các thay đổi chưa gửi sẽ bị xóa khỏi hàng đợi. Các mục đã khôi phục sẽ chỉ nằm trên thiết bị này cho đến khi bạn bật lại tính năng đồng bộ.';

  @override
  String get backupRestoreAlarms => 'Các báo thức được khôi phục sẽ tạm dừng.';

  @override
  String get start => 'Bắt đầu';

  @override
  String get storage => 'Lưu trữ dữ liệu';

  @override
  String get close => 'Đóng';

  @override
  String get macFree => 'Trên máy Mac · Miễn phí';

  @override
  String get phoneFree => 'Trên điện thoại · Miễn phí';

  @override
  String get offline =>
      'Bạn có thể viết khi không có mạng. Nhật ký được lưu trên thiết bị này.';

  @override
  String get comingPrice => 'Sắp ra mắt · \$5/tháng';

  @override
  String get planDetails =>
      'Bạn chỉ cần đăng ký gói trả phí nếu muốn đồng bộ nhật ký giữa các thiết bị.';

  @override
  String get goJournal => 'Mở nhật ký';

  @override
  String get day => 'Ngày';

  @override
  String get calendar => 'Lịch';

  @override
  String get plans => 'Kế hoạch';

  @override
  String get tasks => 'Việc cần làm';

  @override
  String get reminders => 'Lời nhắc';

  @override
  String get alarms => 'Báo thức';

  @override
  String get alarm => 'Báo thức';

  @override
  String get alarmAdd => 'Thêm báo thức';

  @override
  String get alarmNew => 'Báo thức mới';

  @override
  String get alarmEdit => 'Sửa báo thức';

  @override
  String get alarmDelete => 'Xóa báo thức';

  @override
  String get alarmRemoveHint => 'Báo thức này và lần báo lại đã hẹn sẽ bị xóa.';

  @override
  String get alarmName => 'Tên báo thức';

  @override
  String get alarmWake => 'Thức dậy';

  @override
  String get alarmNext => 'Lần báo tiếp theo';

  @override
  String get alarmEmpty => 'Chưa có báo thức';

  @override
  String get alarmNoNext => 'Không có báo thức sắp tới';

  @override
  String get alarmSnooze => 'Báo lại sau 10 phút';

  @override
  String get alarmStop => 'Dừng';

  @override
  String get alarmSnoozed => 'Đã hoãn';

  @override
  String get alarmRinging => 'Đến giờ rồi';

  @override
  String get alarmTest => 'Thử âm thanh';

  @override
  String get alarmPermission => 'Cho phép báo thức';

  @override
  String get alarmDenied =>
      'Báo thức đã bị tắt trong cài đặt hệ thống. Lịch của bạn đã được lưu.';

  @override
  String get alarmFallback =>
      'Thiết bị này chỉ hỗ trợ lời nhắc thông thường. Âm thanh tùy thuộc vào cài đặt thông báo và chế độ Tập trung.';

  @override
  String get alarmLimit =>
      'Không thể lên lịch cho một số báo thức. Hãy tắt các báo thức không dùng hoặc rút ngắn lịch.';

  @override
  String get alarmPast =>
      'Chọn một thời điểm trong tương lai hoặc thay đổi lịch lặp lại.';

  @override
  String get alarmDevice => 'Thiết bị phát báo thức';

  @override
  String get alarmDeviceHint =>
      'Mở Denoti trên thiết bị đã chọn để nhận lịch và cho phép báo thức.';

  @override
  String get alarmSignal => 'Giờ báo thức';

  @override
  String get alarmEnabled => 'Đã bật';

  @override
  String get alarmDisabled => 'Đã tắt';

  @override
  String get alarmUnavailable =>
      'Không thể đặt báo thức. Hãy kiểm tra quyền truy cập rồi thử lại.';

  @override
  String get alarmHorizon =>
      'Với lịch phức tạp, Denoti đặt trước các lần báo gần nhất. Hãy mở ứng dụng thường xuyên để lên lịch cho những lần tiếp theo.';

  @override
  String get alarmUsage =>
      'Denoti dùng báo thức để báo cho bạn vào giờ đã chọn, ngay cả khi màn hình bị khóa.';

  @override
  String get alarmPreview => 'Xem trước';

  @override
  String get alarmCancelSnooze => 'Hủy báo lại';

  @override
  String get alarmCheck => 'Xem trước báo thức';

  @override
  String get alarmMacNotice =>
      'Máy Mac dùng thông báo. Âm thanh tùy thuộc vào cài đặt thông báo và chế độ Tập trung. Có thể không có âm báo khi máy Mac ở chế độ ngủ.';

  @override
  String get alarmHaptics => 'Rung';

  @override
  String get alarmHapticsSystem => 'Do iOS điều khiển';

  @override
  String get alarmTrial => 'Báo thức thử';

  @override
  String get alarmTrialAction => 'Đặt báo thức thử';

  @override
  String get alarmTrialHint =>
      'Lưu để đặt báo thức thật một lần. Báo thức có thể reo ngay cả ở chế độ im lặng.';

  @override
  String get alarmTrialFallback => 'Lưu để lên lịch gửi một thông báo thử.';

  @override
  String get alarmSoundFallback =>
      'Âm thanh này không khả dụng. Âm hệ thống sẽ được dùng thay thế.';

  @override
  String get newReminder => 'Lời nhắc mới';

  @override
  String get editReminder => 'Sửa lời nhắc';

  @override
  String get addReminder => 'Thêm lời nhắc';

  @override
  String get createReminder => 'Tạo lời nhắc';

  @override
  String get deleteReminder => 'Xóa lời nhắc';

  @override
  String get deleteReminderHint =>
      'Lời nhắc này và tất cả thông báo sắp tới của lời nhắc sẽ bị xóa.';

  @override
  String get reminderText => 'Nội dung lời nhắc';

  @override
  String get reminderPlaceholder => 'Ví dụ như tưới cây';

  @override
  String get reminderTimes => 'Giờ thông báo';

  @override
  String get reminderTimeHint =>
      'Tối đa ba lần mỗi ngày. Mỗi thông báo được tính riêng.';

  @override
  String get addTime => 'Thêm giờ';

  @override
  String get removeTime => 'Xóa giờ';

  @override
  String get duplicateTime => 'Bạn đã chọn giờ này';

  @override
  String get noReminderTimes =>
      'Tất cả các giờ thông báo đều đã qua. Hãy đổi giờ hoặc ngày.';

  @override
  String get activeReminders => 'Đang bật';

  @override
  String get taskReminders => 'Lời nhắc cho việc cần làm';

  @override
  String get noReminders => 'Chưa có lời nhắc';

  @override
  String get noRemindersHint => 'Chọn ngày và giờ bạn muốn nhận thông báo.';

  @override
  String get pauseReminder => 'Tạm dừng';

  @override
  String get resumeReminder => 'Tiếp tục';

  @override
  String get paused => 'Đã tạm dừng';

  @override
  String get active => 'Đang bật';

  @override
  String get ended => 'Đã kết thúc';

  @override
  String get nextAlert => 'Thông báo tiếp theo';

  @override
  String get alertSound => 'Âm thanh';

  @override
  String get alertSounds => 'Âm báo';

  @override
  String get alerts => 'Thông báo';

  @override
  String get alertOff => 'Không thông báo';

  @override
  String get alertAtStart => 'Khi bắt đầu';

  @override
  String get alertBefore => 'Trước khi bắt đầu';

  @override
  String get alertDenied =>
      'Thông báo đang tắt. Hãy cho phép thông báo trong phần cài đặt hệ thống.';

  @override
  String get alertFailed => 'Không thể cập nhật thông báo. Vui lòng thử lại.';

  @override
  String get enableAlerts => 'Bật thông báo';

  @override
  String get alertEnabled => 'Đã cho phép thông báo';

  @override
  String get alertHorizon =>
      'Denoti lên lịch tối đa 60 thông báo sắp tới. Hãy mở ứng dụng để cập nhật lịch.';

  @override
  String get soundSystem => 'Âm hệ thống';

  @override
  String get soundSilent => 'Im lặng';

  @override
  String get soundInherit => 'Mặc định';

  @override
  String get soundDew => 'Giọt nước';

  @override
  String get soundOrbit => 'Nốt nhạc dịu nhẹ';

  @override
  String get soundChime => 'Tiếng chuông';

  @override
  String get soundTide => 'Thủy triều';

  @override
  String get soundAdd => 'Nhập âm thanh';

  @override
  String get soundBuiltIn => 'Âm thanh có sẵn';

  @override
  String get soundCustom => 'Âm thanh của tôi';

  @override
  String get soundPreview => 'Nghe thử';

  @override
  String get soundRemove => 'Xóa âm thanh';

  @override
  String get soundRemoveHint =>
      'Các mục dùng âm thanh này sẽ trở về cài đặt mặc định.';

  @override
  String get soundInvalid =>
      'Không thể mở âm thanh này. Hãy chọn tệp âm thanh khác.';

  @override
  String get soundLimit => 'Chọn tệp âm thanh ngắn hơn 30 giây.';

  @override
  String get soundGroups => 'Loại thông báo';

  @override
  String get soundAreaHint =>
      'Âm báo của mục được ưu tiên hơn âm báo của nhóm. Bạn cũng có thể chọn âm riêng cho từng lời nhắc.';

  @override
  String get soundImportHint =>
      'Âm thanh phải ngắn hơn 30 giây. Tệp được lưu trên thiết bị này.';

  @override
  String get reminderLabel => 'Lời nhắc';

  @override
  String get planAdd => 'Thêm việc cần làm';

  @override
  String get planNew => 'Việc cần làm mới';

  @override
  String get planCreate => 'Tạo việc cần làm';

  @override
  String get planNameHint => 'Ví dụ như đi dạo ven sông';

  @override
  String get planEdit => 'Sửa việc cần làm';

  @override
  String get planRemove => 'Xóa việc cần làm';

  @override
  String get planRemoveConfirm => 'Xóa việc này?';

  @override
  String get planOnlyThis => 'Chỉ lần này';

  @override
  String get planFollowing => 'Lần này và các lần sau';

  @override
  String get planOnce => 'Một lần';

  @override
  String get planDaily => 'Hằng ngày';

  @override
  String get planWeekly => 'Chọn ngày';

  @override
  String get planWeekdays => 'Thứ Hai đến thứ Sáu';

  @override
  String get planRepeat => 'Lặp lại';

  @override
  String get planChooseDays => 'Chọn ít nhất một ngày trong tuần';

  @override
  String get planNoArea => 'Không thuộc mục nào';

  @override
  String get planDate => 'Ngày';

  @override
  String get planTime => 'Giờ';

  @override
  String get planPending => 'Đã lên lịch';

  @override
  String get planCompleted => 'Đã hoàn thành';

  @override
  String get planEmpty => 'Không có việc nào cho ngày này';

  @override
  String get planNext => 'Lần lặp tiếp theo';

  @override
  String get planPrevWeek => 'Tuần trước';

  @override
  String get planNextWeek => 'Tuần sau';

  @override
  String get planError => 'Không thể lưu thay đổi. Vui lòng thử lại.';

  @override
  String get planUndo => 'Đánh dấu là chưa hoàn thành';

  @override
  String get planCheck => 'Đánh dấu là đã hoàn thành';

  @override
  String get planAllDone => 'Đã hoàn thành mọi việc';

  @override
  String get planOnceHint => 'Việc này sẽ không lặp lại sau khi hoàn thành.';

  @override
  String get planDailyHint => 'Việc này sẽ xuất hiện hằng ngày.';

  @override
  String get planScope => 'Bạn muốn thay đổi những lần nào?';

  @override
  String get planSeriesHint => 'Các ngày trước đó sẽ được giữ nguyên.';

  @override
  String get repeatNone => 'Không lặp lại';

  @override
  String get repeatWeekends => 'Cuối tuần';

  @override
  String get repeatWeekly => 'Hằng tuần';

  @override
  String get repeatMonthly => 'Hằng tháng';

  @override
  String get repeatYearly => 'Hằng năm';

  @override
  String get repeatCustom => 'Lịch tùy chỉnh';

  @override
  String get repeatCustomHint => 'Khoảng cách, ngày trong tuần hoặc tháng';

  @override
  String get repeatApply => 'Áp dụng';

  @override
  String get repeatEnd => 'Kết thúc';

  @override
  String get repeatNever => 'Không bao giờ';

  @override
  String get repeatUnlimited => 'Không có ngày kết thúc';

  @override
  String get repeatUntil => 'Vào một ngày cụ thể';

  @override
  String get repeatCount => 'Sau một số lần';

  @override
  String get repeatCountHint => 'Mỗi lần lặp được tính riêng.';

  @override
  String get repeatInclusive => 'Bao gồm cả ngày này';

  @override
  String get repeatEndTitle => 'Khi nào ngừng lặp lại?';

  @override
  String get repeatDays => 'Ngày';

  @override
  String get repeatWeeks => 'Tuần';

  @override
  String get repeatMonths => 'Tháng';

  @override
  String get repeatYears => 'Năm';

  @override
  String get repeatDayUnit => 'ngày';

  @override
  String get repeatWeekUnit => 'tuần';

  @override
  String get repeatMonthUnit => 'tháng';

  @override
  String get repeatYearUnit => 'năm';

  @override
  String get repeatEvery => 'Lặp lại sau mỗi';

  @override
  String get repeatOnDays => 'Ngày trong tuần';

  @override
  String get repeatByDate => 'Theo ngày trong tháng';

  @override
  String get repeatByWeekday => 'Theo thứ trong tuần';

  @override
  String get repeatOrdinal => 'Tuần trong tháng';

  @override
  String get repeatFirst => 'Đầu tiên';

  @override
  String get repeatSecond => 'Thứ hai';

  @override
  String get repeatThird => 'Thứ ba';

  @override
  String get repeatFourth => 'Thứ tư';

  @override
  String get repeatLast => 'Cuối cùng';

  @override
  String get repeatDayOfMonth => 'Ngày trong tháng';

  @override
  String get repeatSchedule => 'Lịch';

  @override
  String get repeatNoDates =>
      'Không có ngày nào khớp với lịch này. Hãy đổi quy tắc lặp hoặc ngày kết thúc.';

  @override
  String get repeatMonday => 'Tuần bắt đầu từ thứ Hai.';

  @override
  String get repeatUpcoming => 'Các ngày sắp tới';

  @override
  String get repeatShortMonth =>
      'Nếu tháng nào không có ngày đã chọn, công việc sẽ rơi vào ngày cuối tháng đó. Các lần lặp sau vẫn dựa trên ngày đã chọn.';

  @override
  String repeatEveryDays(String value) {
    return 'Mỗi $value ngày';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Mỗi $value tuần';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Mỗi $value tháng';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Mỗi $value năm';
  }

  @override
  String repeatOnDate(String value) {
    return 'Ngày $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Đến hết $value';
  }

  @override
  String repeatAfter(String value) {
    return 'Sau $value lần';
  }

  @override
  String get stats => 'Thống kê';

  @override
  String get apps => 'Ứng dụng';

  @override
  String get usageDevices => 'Theo thiết bị';

  @override
  String get usagePhone => 'Điện thoại';

  @override
  String get usageComputer => 'Máy tính';

  @override
  String get usageSum => 'Tổng thời gian trên các thiết bị';

  @override
  String get usageSumHint =>
      'Khi bạn dùng nhiều thiết bị cùng lúc, thời gian trên mỗi thiết bị được tính riêng. Giới hạn áp dụng độc lập cho từng thiết bị.';

  @override
  String get usageShare => 'Chia sẻ tổng thời gian mỗi ngày';

  @override
  String get usageShareHint =>
      'Chỉ chia sẻ tổng thời gian mỗi ngày và loại thiết bị, không chia sẻ tên ứng dụng. Khi bạn tắt chia sẻ, số liệu tổng sẽ bị xóa ở lần đồng bộ tiếp theo.';

  @override
  String get usageManual => 'Nhập tổng thời gian trong ngày';

  @override
  String get usageManualSource => 'Nhập thủ công';

  @override
  String get usageAppleHint =>
      'Apple chỉ hiển thị Thời gian sử dụng trong báo cáo hệ thống. Để xem thời gian dùng iPhone trên máy tính, hãy nhập tổng thời gian trong ngày theo cách thủ công.';

  @override
  String get usageWaiting => 'Bật chia sẻ tổng thời gian trên cả hai thiết bị.';

  @override
  String get usageNoSource =>
      'Thiết bị chưa gửi dữ liệu cho khoảng thời gian này.';

  @override
  String get usageUpdated => 'Đã cập nhật';

  @override
  String get usageInvalid => 'Nhập thời lượng từ 0 đến 24 giờ.';

  @override
  String get usageNotConnected =>
      'Để chia sẻ tổng thời gian, hãy bật đồng bộ Denoti trên cả hai thiết bị.';

  @override
  String get usageUpgrade =>
      'Máy chủ và cả hai thiết bị phải hỗ trợ chia sẻ tổng thời gian.';

  @override
  String get usagePartial => 'Chỉ tính những ngày có dữ liệu.';

  @override
  String get usageClear => 'Xóa tổng thời gian trong ngày';

  @override
  String get usageDeviceLocal => 'Thiết bị này';

  @override
  String get usageAutomatic => 'Tự động';

  @override
  String get usageOff => 'Đã tắt theo dõi thời gian';

  @override
  String get appTimeTitle => 'Thời gian dùng ứng dụng';

  @override
  String get appTimeEmpty => 'Chưa có dữ liệu cho khoảng thời gian này';

  @override
  String get appTimeUnavailable =>
      'Phiên bản này chưa hỗ trợ tự động ghi thời gian.';

  @override
  String get appTimePermission => 'Cho phép theo dõi thời gian?';

  @override
  String get appTimeConsent =>
      'Cho phép Denoti truy cập Thời gian sử dụng. Bạn có thể thu hồi quyền này trong phần cài đặt hệ thống.';

  @override
  String get appTimeAndroidConsent =>
      'Trong phần cài đặt Android, hãy cho phép Denoti truy cập số liệu thống kê sử dụng. Dữ liệu của từng ứng dụng chỉ được lưu trên thiết bị này. Tổng thời gian mỗi ngày chỉ được chia sẻ khi bạn cho phép.';

  @override
  String get appTimeAndroidSettings => 'Mở cài đặt';

  @override
  String get appTimeAndroidAlerts =>
      'Bạn vẫn có thể dùng ứng dụng. Android có thể gửi thông báo chậm.';

  @override
  String get appTimeAndroidTask =>
      'Báo cáo tính toàn bộ thời gian bạn dùng ứng dụng. Bộ hẹn giờ của việc này hoạt động độc lập.';

  @override
  String get appTimeAllow => 'Cho phép truy cập';

  @override
  String get appTimeDenied =>
      'Quyền truy cập Thời gian sử dụng đang tắt. Hãy kiểm tra cài đặt hệ thống.';

  @override
  String get appTimeCheck => 'Kiểm tra quyền truy cập';

  @override
  String get appTimeAppleGuide =>
      'Trong Cài đặt, mở Thời gian sử dụng và bật Hoạt động ứng dụng và web. Hệ thống vẫn ghi nhận thời gian khi bạn đóng Denoti.';

  @override
  String get appTimePrivacy => 'Denoti không đọc nội dung trên màn hình.';

  @override
  String get appTimeTracking => 'Theo dõi thời gian';

  @override
  String get appTimeTrackingHint =>
      'Khi bạn bật tính năng này, Denoti ghi lại thời gian sử dụng ứng dụng đang hoạt động trong lúc Denoti chạy. Dữ liệu của từng ứng dụng chỉ được lưu trên thiết bị này. Tổng thời gian mỗi ngày chỉ được chia sẻ khi bạn cho phép.';

  @override
  String get appTimeDesktopHint =>
      'Khi đang chạy, Denoti ghi lại thời gian bạn sử dụng ứng dụng đang hoạt động. Dữ liệu của từng ứng dụng chỉ được lưu trên thiết bị này. Tổng thời gian mỗi ngày chỉ được chia sẻ khi bạn cho phép.';

  @override
  String get appTimeWayland =>
      'Denoti không thể xác định ứng dụng đang hoạt động trong phiên Wayland này. Bạn có thể dùng bộ hẹn giờ của một việc cần làm hoặc chuyển sang phiên X11.';

  @override
  String get appTimeIdle =>
      'Việc ghi thời gian sẽ tạm dừng sau 5 phút không hoạt động.';

  @override
  String get appTimeWaiting =>
      'Hãy dùng một ứng dụng khác trong vài giây rồi quay lại đây.';

  @override
  String get appTimeError =>
      'Không thể cập nhật tính năng theo dõi thời gian. Hãy thử lại.';

  @override
  String get appTimeManual =>
      'Để tự theo dõi thời gian, hãy khởi động bộ hẹn giờ trong một việc cần làm.';

  @override
  String get appTimeTasks => 'Đến danh sách việc cần làm';

  @override
  String get appTimeLink => 'Liên kết với nhật ký';

  @override
  String get appTimeByArea => 'Theo lĩnh vực';

  @override
  String get appTimeUnlinked => 'Chưa liên kết';

  @override
  String get appTimeAutomatic =>
      'Toàn bộ thời gian sử dụng ứng dụng được tính vào lĩnh vực đã chọn.';

  @override
  String get appTimeDuringTask =>
      'Chỉ tính thời gian sử dụng ứng dụng khi bộ hẹn giờ của việc đã chọn hoặc một trong các việc phụ đang chạy. Bộ hẹn giờ không thay đổi.';

  @override
  String get appTimeSelectApps => 'Chọn ứng dụng';

  @override
  String get appTimeFilterHint =>
      'Chọn từng ứng dụng, bỏ qua danh mục và trang web. Báo cáo hiển thị tổng thời gian sử dụng các ứng dụng này riêng với thời gian của bộ hẹn giờ.';

  @override
  String get appTimeNoTask => 'Không có việc';

  @override
  String get appTimeLinkError => 'Không thể thay đổi liên kết. Hãy thử lại.';

  @override
  String get appTimeAllApps => 'Tất cả ứng dụng';

  @override
  String get appRules => 'Quy tắc dùng chung';

  @override
  String get appRuleName => 'Tên quy tắc';

  @override
  String get appRuleCreate => 'Tạo quy tắc dùng chung';

  @override
  String get appRuleUse => 'Áp dụng quy tắc';

  @override
  String get appRulesHint =>
      'Tên quy tắc, giới hạn thời gian, lời nhắc và liên kết với nhật ký được đồng bộ giữa các thiết bị đã xác minh. Hãy chọn ứng dụng riêng trên từng thiết bị. Thời gian sử dụng và cài đặt chặn chỉ được lưu trên thiết bị đó.';

  @override
  String get appRuleStop => 'Hủy liên kết ứng dụng';

  @override
  String get appRuleStopHint =>
      'Các cài đặt hiện tại sẽ được giữ lại trên thiết bị này.';

  @override
  String get appRuleDelete => 'Xóa quy tắc này trên mọi thiết bị?';

  @override
  String get appRulePending => 'Xem lại thay đổi';

  @override
  String get appRulesUpdate =>
      'Để chia sẻ quy tắc, hãy cập nhật Denoti trên cả hai thiết bị và máy chủ.';

  @override
  String get appRulesOffline => 'Bật đồng bộ nhật ký để chia sẻ quy tắc.';

  @override
  String get appRulePrivate =>
      'Không thể chia sẻ liên kết này với các thiết bị khác.';

  @override
  String get appLimits => 'Giới hạn thời gian';

  @override
  String get appLimit => 'Giới hạn thời gian';

  @override
  String get appLimitAdd => 'Thêm giới hạn';

  @override
  String get appLimitRemove => 'Xóa giới hạn';

  @override
  String get appLimitDaily => 'Mỗi ngày';

  @override
  String get appLimitWeekly => 'Mỗi tuần';

  @override
  String get appLimitMonthly => 'Mỗi tháng';

  @override
  String get appLimitCustom => 'Khoảng thời gian tùy chỉnh';

  @override
  String get appLimitGoal => 'Mục tiêu cho kỳ này';

  @override
  String get appLimitLeft => 'Còn lại';

  @override
  String get appLimitReached => 'Đã đạt giới hạn';

  @override
  String get appLimitOver => 'Thời gian vượt mức';

  @override
  String get appLimitUpcoming => 'Chưa bắt đầu';

  @override
  String get appLimitEnded => 'Đã hết kỳ';

  @override
  String get appLimitUsed => 'Đã sử dụng';

  @override
  String get appLimitHint =>
      'Giới hạn cho biết thời gian bạn đã sử dụng ứng dụng trong khoảng đã chọn. Bạn vẫn có thể sử dụng ứng dụng.';

  @override
  String get appLimitSelect =>
      'Chỉ chọn một ứng dụng, bỏ qua danh mục và trang web.';

  @override
  String get appLimitError => 'Không thể cập nhật giới hạn. Hãy thử lại.';

  @override
  String get appLimitMax => 'Tối đa';

  @override
  String get appLimitAtEnd => 'Khi đạt giới hạn';

  @override
  String get appLimitNotifyHint =>
      'Bạn sẽ nhận được thông báo khi hết giờ. Bạn cũng có thể chọn nhận cảnh báo trước.';

  @override
  String appLimitWarning(int minutes) {
    return 'Còn $minutes phút nữa là đạt giới hạn.';
  }

  @override
  String get appLimitRestrict => 'Giới hạn quyền truy cập';

  @override
  String get appLimitRestricted => 'Quyền truy cập bị giới hạn';

  @override
  String appLimitRestore(String date) {
    return 'Bạn có thể dùng lại ứng dụng vào 00:00 ngày $date.';
  }

  @override
  String get appLimitRestrictHint =>
      'Khi hết giờ, Thời gian sử dụng sẽ chặn quyền truy cập vào ứng dụng.';

  @override
  String get appLimitAlertsOnly => 'Chỉ thông báo';

  @override
  String get appLimitRestrictError =>
      'Không thể thiết lập giới hạn truy cập. Hãy kiểm tra quyền truy cập Thời gian sử dụng rồi thử lại.';

  @override
  String get appLimitGoalHint =>
      'Với khoảng thời gian dài hơn 7 ngày, thiết bị này chỉ hiển thị thời gian sử dụng, không gửi thông báo hoặc chặn ứng dụng.';

  @override
  String get appLimitMonitorError =>
      'Không thể bật thông báo cho giới hạn này. Hãy thử tắt một giới hạn khác hoặc thay đổi khoảng thời gian.';

  @override
  String get settings => 'Cài đặt';

  @override
  String get settingsJournal => 'Nhật ký của tôi';

  @override
  String get settingsData => 'Dữ liệu của tôi';

  @override
  String get settingsOffline => 'Dùng được khi ngoại tuyến';

  @override
  String get settingsOn => 'Đã bật';

  @override
  String get settingsOff => 'Đã tắt';

  @override
  String get settingsVisibleAreas => 'Trong nhật ký';

  @override
  String get settingsCustomSounds => 'Âm thanh đã đổi';

  @override
  String get settingsSystemSounds => 'Âm thanh hệ thống';

  @override
  String get settingsSync => 'Đồng bộ';

  @override
  String get settingsSoon => 'Sắp ra mắt';

  @override
  String get settingsFree => 'Miễn phí';

  @override
  String get settingsNow => 'Hiện tại';

  @override
  String get settingsPrice => '\$5/tháng';

  @override
  String get settingsPhone => 'Trên điện thoại';

  @override
  String get settingsMac => 'Trên máy Mac';

  @override
  String get settingsSyncInfo =>
      'Khi bạn mở Denoti, ứng dụng tự động nhận các thay đổi ngay cả khi thiết bị kia đang ngoại tuyến.';

  @override
  String get protectTitle => 'Bảo vệ ứng dụng';

  @override
  String get protectEnabled => 'Nhật ký được bảo vệ';

  @override
  String get protectDisabled => 'Truy cập không cần mật khẩu';

  @override
  String get protectIntro =>
      'Tạo mật khẩu để chỉ bạn mới có thể mở nhật ký trên thiết bị này.';

  @override
  String get protectLocal => 'Mật khẩu chỉ có hiệu lực trên thiết bị này.';

  @override
  String get protectUnlocking => 'Mở khóa';

  @override
  String get protectAppPassword => 'Mật khẩu ứng dụng';

  @override
  String get protectPassword => 'Mật khẩu';

  @override
  String get protectCreate => 'Tạo mật khẩu';

  @override
  String get protectChange => 'Đổi mật khẩu';

  @override
  String get protectDisable => 'Tắt bảo vệ';

  @override
  String get protectDisableHint =>
      'Khi tắt bảo vệ, bạn có thể mở nhật ký mà không cần mật khẩu.';

  @override
  String get protectBioHint => 'Thay cho việc nhập mật khẩu';

  @override
  String get protectBioUnavailable =>
      'Không thể dùng sinh trắc học. Hãy nhập mật khẩu.';

  @override
  String get protectBioReason => 'Xác minh danh tính để mở nhật ký Denoti.';

  @override
  String get protectConfirm => 'Xác minh danh tính';

  @override
  String get protectAuto => 'Tự động khóa';

  @override
  String get protectWhen => 'Khóa nhật ký khi nào sau khi rời ứng dụng?';

  @override
  String get protectNow => 'Ngay lập tức';

  @override
  String get protectOne => 'Sau 1 phút';

  @override
  String get protectFive => 'Sau 5 phút';

  @override
  String get protectLock => 'Khóa ngay';

  @override
  String get protectNew => 'Mật khẩu mới';

  @override
  String get protectHeading => 'Mật khẩu nhật ký';

  @override
  String get protectCurrent => 'Mật khẩu hiện tại';

  @override
  String get protectRepeat => 'Nhập lại mật khẩu';

  @override
  String get protectMinimum => 'Ít nhất 8 ký tự';

  @override
  String get protectMatches => 'Mật khẩu trùng khớp';

  @override
  String get protectMismatch => 'Mật khẩu không khớp';

  @override
  String get protectSave => 'Lưu mật khẩu';

  @override
  String get protectSaved => 'Đã lưu mật khẩu';

  @override
  String get protectChanged => 'Đã đổi mật khẩu';

  @override
  String get protectNext => 'Nhập mật khẩu mới vào lần đăng nhập sau.';

  @override
  String get protectCheck => 'Thử khóa nhật ký';

  @override
  String get protectCheckHint => 'Khóa nhật ký ngay để xem màn hình đăng nhập.';

  @override
  String get protectLocked => 'Nhật ký đã khóa';

  @override
  String get protectEnter => 'Nhập mật khẩu ứng dụng.';

  @override
  String get protectOpen => 'Mở nhật ký';

  @override
  String get protectInvalid => 'Sai mật khẩu. Hãy thử lại.';

  @override
  String get protectWait =>
      'Bạn đã thử quá nhiều lần. Hãy chờ vài phút hoặc khôi phục quyền truy cập.';

  @override
  String get protectForgot => 'Quên mật khẩu?';

  @override
  String get protectRecover => 'Khôi phục quyền truy cập';

  @override
  String get protectRecoveryHint =>
      'Bạn có thể đặt lại mật khẩu qua bước xác minh của hệ thống. Bất kỳ ai biết mật mã hoặc mật khẩu thiết bị đều có thể làm vậy.';

  @override
  String get protectRecoveryReason =>
      'Xác minh danh tính để đặt lại mật khẩu Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Không thể xác minh danh tính. Hãy kiểm tra cài đặt bảo mật của thiết bị.';

  @override
  String get protectError =>
      'Không thể kiểm tra trạng thái bảo vệ. Hãy thử lại.';

  @override
  String get protectShow => 'Hiện mật khẩu';

  @override
  String get protectHide => 'Ẩn mật khẩu';

  @override
  String get protectBiometrics => 'Sinh trắc học';

  @override
  String protectBiometricLogin(String method) {
    return 'Đăng nhập bằng $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Nhập mật khẩu ứng dụng hoặc dùng $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Lần đăng nhập sau, hãy nhập mật khẩu mới hoặc dùng $method.';
  }

  @override
  String get myDay => 'Ngày của tôi';

  @override
  String get today => 'Hôm nay';

  @override
  String get yesterday => 'Hôm qua';

  @override
  String get moodTitle => 'Hôm nay bạn thế nào?';

  @override
  String get mood1 => 'Rất tệ';

  @override
  String get mood2 => 'Tệ';

  @override
  String get mood3 => 'Bình thường';

  @override
  String get mood4 => 'Tốt';

  @override
  String get mood5 => 'Tuyệt vời';

  @override
  String get note => 'Ghi chú của tôi';

  @override
  String get noteHint => 'Điều gì khiến bạn nhớ nhất hôm nay?';

  @override
  String get save => 'Lưu';

  @override
  String get saveError => 'Không thể lưu. Vui lòng thử lại.';

  @override
  String get readError =>
      'Không thể đọc nhật ký. Dữ liệu vẫn còn trên thiết bị này.';

  @override
  String get retry => 'Thử lại';

  @override
  String get themeTitle => 'Chủ đề';

  @override
  String get themeLocalOnly => 'Chỉ dùng giao diện trên thiết bị này';

  @override
  String get themeLocalHint =>
      'Tắt để khôi phục giao diện mới nhất của tài khoản.';

  @override
  String get themeSharedHint =>
      'Giao diện đang được dùng chung. Bật để giữ giao diện hiện tại trên thiết bị này.';

  @override
  String get themeOrbit => 'Quỹ đạo';

  @override
  String get themePorcelain => 'Sứ trắng';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Ráng chiều';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Tiêu chuẩn';

  @override
  String get themeHoliday => 'Ngày lễ';

  @override
  String themeBase(String name) {
    return 'Chủ đề chính · $name';
  }

  @override
  String themeActive(String name) {
    return 'Hiện tại · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'Chủ đề “$name” sẽ trở lại vào $date';
  }

  @override
  String themeUntil(String date) {
    return 'Đến hết $date';
  }

  @override
  String get holidayEnabled => 'Đổi chủ đề vào ngày lễ';

  @override
  String get holidayHint => 'Từ 7 ngày trước đến 7 ngày sau ngày lễ';

  @override
  String get holidayCalendar => 'Lịch ngày lễ';

  @override
  String get holidayAutomatic => 'Tự động';

  @override
  String get holidayInternational => 'Ngày lễ quốc tế';

  @override
  String holidayDeviceRegion(String name) {
    return 'Khu vực của thiết bị · $name';
  }

  @override
  String get holidayLanguageHint => 'Ngôn ngữ ứng dụng sẽ không thay đổi';

  @override
  String get holidayRegionSearch => 'Quốc gia hoặc khu vực';

  @override
  String get holidayRegions => 'Quốc gia và khu vực';

  @override
  String get holidayNow => 'Hiện tại';

  @override
  String get holidayUpNext => 'Chủ đề tiếp theo';

  @override
  String holidayFrom(String date, String name) {
    return 'Từ $date — $name';
  }

  @override
  String get holidayPreview => 'Xem trước';

  @override
  String get holidayPreviewAction => 'Xem trước chủ đề';

  @override
  String get holidayPreviewTitle => 'Xem trước chủ đề';

  @override
  String get holidayBrowse => 'Tất cả ngày lễ';

  @override
  String get holidayCatalog => 'Chủ đề ngày lễ';

  @override
  String get holidayPreviewHint => 'Xem trước không làm đổi chủ đề chính';

  @override
  String get holidaySearch => 'Tên ngày lễ';

  @override
  String get holidayEndPreview => 'Kết thúc xem trước';

  @override
  String get holidayDisable => 'Tắt chủ đề ngày lễ';

  @override
  String get holidayEmpty => 'Chưa có chủ đề ngày lễ';

  @override
  String get holidayEmptyHint =>
      'Khi có chủ đề đầu tiên, bạn có thể bật tính năng tự động đổi chủ đề tại đây.';

  @override
  String get holidayBackToStandard => 'Quay lại chủ đề tiêu chuẩn';

  @override
  String get holidayNoResults => 'Không có kết quả';

  @override
  String get holidayNoUpcoming => 'Chưa có lịch đổi chủ đề';

  @override
  String get holidayLocalHint => 'Chủ đề và lịch được lưu trên thiết bị này';

  @override
  String get holidaySharedHint =>
      'Chủ đề và lịch ngày lễ được đồng bộ hóa giữa các thiết bị tương thích';

  @override
  String get holidayNewYear => 'Tết Dương lịch';

  @override
  String get holidayChristmas => 'Giáng sinh';

  @override
  String get holidayEaster => 'Lễ Phục sinh';

  @override
  String get holidayValentinesDay => 'Ngày lễ tình nhân';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Ngày Quốc tế Lao động';

  @override
  String get holidayPolandConstitution => 'Ngày Hiến pháp Ba Lan';

  @override
  String get holidayVyshyvanka => 'Ngày áo thêu truyền thống Ukraina';

  @override
  String get holidayUkraineConstitution => 'Ngày Hiến pháp Ukraina';

  @override
  String get holidayUkraineIndependence => 'Ngày Độc lập của Ukraina';

  @override
  String get holidaySaintNicholas => 'Ngày Thánh Nicôla';

  @override
  String get holidaySpringFestival => 'Tết Trung Quốc';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết Nguyên đán';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Lễ Eid al-Fitr';

  @override
  String get holidayEidAlAdha => 'Lễ Eid al-Adha';

  @override
  String get holidayDiwali => 'Lễ Diwali';

  @override
  String get holidayHoli => 'Lễ Holi';

  @override
  String get holidayThanksgiving => 'Lễ Tạ ơn';

  @override
  String get holidayCanadaDay => 'Quốc khánh Canada';

  @override
  String get holidayUsIndependence => 'Ngày Độc lập Hoa Kỳ';

  @override
  String get holidayQuebecNationalDay => 'Ngày Quốc khánh Québec';

  @override
  String get holidayBastilleDay => 'Quốc khánh Pháp';

  @override
  String get holidayKingsDay => 'Ngày Nhà vua';

  @override
  String get holidayBelgiumNationalDay => 'Quốc khánh Bỉ';

  @override
  String get holidayGermanUnity => 'Ngày Thống nhất Đức';

  @override
  String get holidayPolandIndependence => 'Ngày Độc lập Ba Lan';

  @override
  String get holidayItalyRepublic => 'Ngày Cộng hòa Ý';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Lễ Ba Vua';

  @override
  String get holidaySpainNationalDay => 'Quốc khánh Tây Ban Nha';

  @override
  String get holidayPortugalFreedom => 'Ngày Tự do';

  @override
  String get holidayPortugalDay => 'Ngày Bồ Đào Nha';

  @override
  String get holidayBrazilCarnival => 'Lễ hội Carnival Brazil';

  @override
  String get holidayBrazilIndependence => 'Ngày Độc lập Brazil';

  @override
  String get holidayMexicoIndependence => 'Ngày Độc lập Mexico';

  @override
  String get holidayDayOfTheDead => 'Ngày của người chết';

  @override
  String get holidayLanternFestival => 'Tết Nguyên tiêu';

  @override
  String get holidayDragonBoat => 'Tết Đoan Ngọ';

  @override
  String get holidayMidAutumn => 'Tết Trung thu (Trung Quốc)';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Ngày Cây xanh';

  @override
  String get holidayChildrensDay => 'Ngày Trẻ em';

  @override
  String get holidayMarineDay => 'Ngày Biển';

  @override
  String get holidayMountainDay => 'Ngày Núi';

  @override
  String get holidayHangulDay => 'Ngày chữ Hangeul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Ngày Quốc khánh Việt Nam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Ngày Cộng hòa Ấn Độ';

  @override
  String get holidayIndiaIndependence => 'Ngày Độc lập Ấn Độ';

  @override
  String get holidayDurgaPuja => 'Lễ hội Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Tết Bengal';

  @override
  String get holidayNyepi => 'Lễ Nyepi';

  @override
  String get holidayWaisak => 'Lễ Phật đản';

  @override
  String get holidayIndonesiaIndependence => 'Ngày Độc lập Indonesia';

  @override
  String get holidayBangladeshIndependence => 'Ngày Độc lập Bangladesh';

  @override
  String get holidayUaeUnion => 'Ngày Liên bang UAE';

  @override
  String get holidayShamElNessim => 'Lễ Sham El-Nessim';

  @override
  String get holidayTurkeyChildren => 'Ngày Chủ quyền Quốc gia và Thiếu nhi';

  @override
  String get holidayTurkeyRepublic => 'Ngày Cộng hòa Thổ Nhĩ Kỳ';

  @override
  String get holidaySaintDavid => 'Ngày Thánh David';

  @override
  String get holidaySaintGeorge => 'Ngày Thánh George';

  @override
  String get holidayWomensDay => 'Ngày Quốc tế Phụ nữ';

  @override
  String get holidaySaintPatrick => 'Ngày Thánh Patrick';

  @override
  String get holidayAprilFools => 'Ngày Cá tháng Tư';

  @override
  String get holidayInternationalCatDay => 'Ngày Quốc tế Mèo';

  @override
  String get holidayInternationalDogDay => 'Ngày Quốc tế Chó';

  @override
  String get holidayWorldTourismDay => 'Ngày Du lịch thế giới';

  @override
  String get holidayInternationalCoffeeDay => 'Ngày Quốc tế Cà phê';

  @override
  String get holidayInternationalMusicDay => 'Ngày Quốc tế Âm nhạc';

  @override
  String get holidayWorldSmileDay => 'Ngày Nụ cười thế giới';

  @override
  String get holidayWorldAnimalDay => 'Ngày Động vật thế giới';

  @override
  String get holidayWorldKindnessDay => 'Ngày Tử tế Thế giới';

  @override
  String get holidayInternationalMensDay => 'Ngày Quốc tế Nam giới';

  @override
  String get holidayInternationalHappinessDay => 'Ngày Quốc tế Hạnh phúc';

  @override
  String get holidayWorldHealthDay => 'Ngày Sức khỏe Thế giới';

  @override
  String get holidayEarthDay => 'Ngày Trái Đất';

  @override
  String get holidayWorldBookDay => 'Ngày Sách Thế giới';

  @override
  String get holidayMothersDay => 'Ngày của Mẹ';

  @override
  String get holidayInternationalFamilyDay => 'Ngày Quốc tế Gia đình';

  @override
  String get holidayWorldOceansDay => 'Ngày Đại dương Thế giới';

  @override
  String get holidayFathersDay => 'Ngày của Cha';

  @override
  String get holidayInternationalYogaDay => 'Ngày Quốc tế Yoga';

  @override
  String get holidayInternationalFriendshipDay => 'Ngày Quốc tế Hữu nghị';

  @override
  String get holidayInternationalPeaceDay => 'Ngày Quốc tế Hòa bình';

  @override
  String get holidayWorldMentalHealthDay => 'Ngày Sức khỏe Tâm thần Thế giới';

  @override
  String get holidayWorldChildrensDay => 'Ngày Trẻ em Thế giới';

  @override
  String get holidayWorldMeditationDay => 'Ngày Thiền Thế giới';

  @override
  String get holidayUkraineUnity => 'Ngày Thống nhất Ukraina';

  @override
  String get holidayUkraineTrinity => 'Lễ Chúa Thánh Thần Hiện Xuống';

  @override
  String get holidayIvanKupala => 'Lễ hội Ivan Kupala';

  @override
  String get holidayUkraineStatehood => 'Ngày Nhà nước Ukraina';

  @override
  String get holidayUkraineFlag => 'Ngày Quốc kỳ Ukraina';

  @override
  String get holidayUkraineDefenders => 'Ngày những người bảo vệ Ukraina';

  @override
  String get holidayUkraineArmedForces => 'Ngày Lực lượng Vũ trang Ukraina';

  @override
  String get holidayBirthday => 'Sinh nhật';

  @override
  String get holidayBirthdaySet => 'Đặt ngày';

  @override
  String get holidayBirthdayHint =>
      'Chỉ lưu ngày và tháng. Chủ đề chỉ xuất hiện trên thiết bị này vào ngày sinh nhật của bạn.';

  @override
  String get holidayBirthdayRemove => 'Xóa ngày';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get systemLanguage => 'Ngôn ngữ hệ thống';

  @override
  String get languageSyncHint =>
      'Ngôn ngữ được đồng bộ qua tài khoản của bạn. Khi chọn “Ngôn ngữ hệ thống”, mỗi thiết bị dùng ngôn ngữ riêng.';

  @override
  String get searchLanguage => 'Tìm ngôn ngữ';

  @override
  String get noResults => 'Không tìm thấy ngôn ngữ';

  @override
  String get preferences => 'Tùy chọn';

  @override
  String get localOnly => 'Chỉ trên thiết bị này';

  @override
  String get monthEmpty => 'Tháng này chưa có trang nhật ký nào';

  @override
  String get weekEmpty => 'Thêm trang nhật ký đầu tiên để xem thống kê.';

  @override
  String get entries => 'Số trang nhật ký';

  @override
  String get lastWeek => '7 ngày qua';

  @override
  String get averageMood => 'Tâm trạng trung bình';

  @override
  String get mood => 'Tâm trạng';

  @override
  String get notes => 'Ghi chú';

  @override
  String get noEntry => 'Chưa có nhật ký cho ngày này';

  @override
  String get editDay => 'Mở trong mục Ngày';

  @override
  String get statsAllTime => 'Toàn bộ';

  @override
  String get statsCustomDates => 'Ngày tùy chọn';

  @override
  String get statsEmptyRange => 'Không có dữ liệu cho các ngày này';

  @override
  String get statsCompare => 'So sánh với kỳ trước';

  @override
  String get statsReset => 'Đặt lại';

  @override
  String get statsAreas => 'Lĩnh vực';

  @override
  String get statsMyAi => 'AI của tôi';

  @override
  String get statsCards => 'Tùy chỉnh chỉ số';

  @override
  String get statsByArea => 'Chỉ số theo lĩnh vực';

  @override
  String get statsCompletedDaily => 'Hoàn thành mỗi ngày';

  @override
  String get statsRemaining => 'Còn lại';

  @override
  String get statsMultiHint =>
      'Chạm tên để chọn một hoặc đánh dấu nhiều lĩnh vực.';

  @override
  String get statsSeparate => 'Thời gian tập trung và hẹn giờ được tính riêng.';

  @override
  String get statsLow => 'Tối thiểu';

  @override
  String get statsHigh => 'Tối đa';

  @override
  String get statsDaily => 'Theo ngày';

  @override
  String get statsSavedTimers => 'Thời gian đã lưu trên bộ đếm';

  @override
  String get statsTimerHint =>
      'Khi hoàn thành công việc, bộ đếm giờ sẽ tạm dừng và thời gian đã ghi vẫn được giữ lại.';

  @override
  String get statsShortGoals => 'Mục tiêu';

  @override
  String get statsShortFocus => 'Tập trung';

  @override
  String get statsShortMeetings => 'Cuộc họp';

  @override
  String get statsAiIntro =>
      'Chọn khoảng thời gian, lĩnh vực và chỉ số. Xem trước báo cáo, rồi sao chép báo cáo kèm câu lệnh và dán vào cuộc trò chuyện với AI của bạn.';

  @override
  String get statsAiPrompt =>
      'Đây là báo cáo từ nhật ký Denoti của tôi. Hãy trả lời bằng tiếng Việt và chỉ dùng dữ liệu được cung cấp. Nếu tôi có gửi kèm câu hỏi, hãy trả lời câu hỏi đó trước. Nêu các quy luật, so sánh các giai đoạn nếu có thể và đề xuất hai bước thực tế tiếp theo. Chỉ rõ chỗ nào thiếu dữ liệu và đừng coi giá trị bị thiếu là số 0.';

  @override
  String get statsAiNoteCount => 'Số ghi chú';

  @override
  String get statsAiDaysWithData => 'Chỉ những ngày có dữ liệu';

  @override
  String get statsAiWeeklyGoals => 'Mục tiêu hằng tuần';

  @override
  String get statsAiSummary => 'Tóm tắt';

  @override
  String get statsAiMetrics => 'Đưa vào báo cáo';

  @override
  String get statsAiQuestion => 'Câu hỏi cho AI';

  @override
  String get statsAiTemplates => 'Câu hỏi mẫu';

  @override
  String get statsAiPatterns => 'Tìm quy luật';

  @override
  String get statsAiCompare => 'So sánh các giai đoạn';

  @override
  String get statsAiPlan => 'Đề xuất kế hoạch';

  @override
  String get statsAiNoQuestion => 'Không có câu hỏi';

  @override
  String get statsAiExcluded => 'Không đưa vào báo cáo';

  @override
  String get statsAiPrivate =>
      'Nội dung nhật ký và ghi chú, tệp đính kèm, tên nhiệm vụ và lĩnh vực tự tạo, mục theo dõi riêng tư, dữ liệu Apple Health, thời gian sử dụng màn hình và sự kiện lịch. Với “Mối quan hệ”, báo cáo chỉ bao gồm các đánh giá bằng biểu tượng trái tim.';

  @override
  String get statsAiOpen => 'Xem trước báo cáo';

  @override
  String get statsAiPreview => 'Xem trước';

  @override
  String get statsAiMissing => '—  Không có giá trị cho ngày này';

  @override
  String get statsAiSelect => 'Chọn ít nhất một chỉ số';

  @override
  String get statsAiNoData => 'Không có dữ liệu để báo cáo';

  @override
  String get statsAiCopied => 'Đã sao chép báo cáo';

  @override
  String get statsAiFailed => 'Không thể chia sẻ báo cáo. Hãy thử cách khác.';

  @override
  String get statsOverview => 'Tổng quan';

  @override
  String get calendarAll => 'Tất cả các mục';

  @override
  String get calendarDots => 'Chấm';

  @override
  String get calendarScores => 'Điểm';

  @override
  String get calendarFaces => 'Biểu cảm';

  @override
  String get calendarFilter => 'Mục';

  @override
  String get calendarFilterHint => 'Hiển thị gì dưới mỗi ngày?';

  @override
  String get calendarMood => 'Tâm trạng trong ngày';

  @override
  String get calendarUnrated => 'Chưa chấm điểm';

  @override
  String get calendarAreaEmpty => 'Ngày này chưa có ghi chép cho mục này';

  @override
  String get calendarDotsHint => 'Dấu chấm đánh dấu ngày có ghi chép.';

  @override
  String get calendarHeartHint => 'Trái tim cho biết đánh giá của ngày đó.';

  @override
  String get calendarAreaScore => 'Điểm của mục';

  @override
  String get calendarDayDetails => 'Nhật ký trong ngày';

  @override
  String get previousMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String get dataInfo => 'Nhật ký của bạn';

  @override
  String get recentEntries => 'Nhật ký gần đây';

  @override
  String get back => 'Quay lại';

  @override
  String get noMood => 'Chưa ghi tâm trạng';

  @override
  String get editLanguage => 'Đổi ngôn ngữ';

  @override
  String get migrationWarning =>
      'Không thể nhập một số trang nhật ký cũ. Bản gốc vẫn còn trên thiết bị này.';

  @override
  String get done => 'Xong';

  @override
  String get areas => 'Các mặt cuộc sống';

  @override
  String get manageAreas => 'Quản lý các mục';

  @override
  String get manage => 'Quản lý';

  @override
  String get addArea => 'Thêm mục';

  @override
  String get editArea => 'Sửa mục';

  @override
  String get areaName => 'Tên';

  @override
  String get areaExample => 'Ví dụ như đọc sách';

  @override
  String get areaScale => 'Thang đánh giá';

  @override
  String get faces => 'Biểu cảm';

  @override
  String get points => 'Điểm 1–5';

  @override
  String get hearts => 'Trái tim';

  @override
  String get heartLow => 'Khó khăn';

  @override
  String get heartHigh => 'Bên nhau';

  @override
  String get scaleHint =>
      'Thang này sẽ áp dụng cho các đánh giá mới. Các đánh giá trước đây vẫn giữ nguyên thang cũ.';

  @override
  String get metricName => 'Trường số bổ sung';

  @override
  String get metricExample => 'Ví dụ như số trang';

  @override
  String get unit => 'Đơn vị';

  @override
  String get showInJournal => 'Hiện trong nhật ký';

  @override
  String get saveArea => 'Lưu mục';

  @override
  String get emptyName => 'Nhập tên';

  @override
  String get duplicateName => 'Tên này đã được sử dụng';

  @override
  String get hidden => 'Đã ẩn';

  @override
  String get moveUp => 'Chuyển lên';

  @override
  String get moveDown => 'Chuyển xuống';

  @override
  String get work => 'Công việc';

  @override
  String get sport => 'Tập luyện';

  @override
  String get love => 'Mối quan hệ';

  @override
  String get sleep => 'Giấc ngủ';

  @override
  String get duration => 'Thời lượng';

  @override
  String get minutes => 'phút';

  @override
  String get hours => 'giờ';

  @override
  String get walk => 'Đi dạo';

  @override
  String get draft => 'Bản nháp';

  @override
  String get savedState => 'Đã lưu';

  @override
  String get dayEdit => 'Chỉnh sửa';

  @override
  String get dayDiscard => 'Bỏ thay đổi';

  @override
  String get dayDiscardTitle => 'Bỏ bản nháp?';

  @override
  String get dayDiscardHint =>
      'Các thay đổi chưa lưu của ngày này sẽ mất. Bạn vẫn giữ được mục nhật ký đã lưu.';

  @override
  String get dayDelete => 'Xóa mục nhật ký';

  @override
  String dayDeleteTitle(String date) {
    return 'Xóa mục nhật ký ngày $date?';
  }

  @override
  String get dayDeleteHint =>
      'Tâm trạng, nội dung nhật ký, điểm đánh giá và nhận xét từng mặt cùng bản nháp của ngày này sẽ bị xóa. Các ghi chú đã liên kết và lịch sử theo dõi vẫn được giữ lại. Bạn không thể hoàn tác thao tác này.';

  @override
  String get dayDeleted => 'Đã xóa mục nhật ký';

  @override
  String get dayDraftError => 'Không thể lưu bản nháp trên thiết bị.';

  @override
  String get dayInvalidFields =>
      'Kiểm tra giá trị trong các trường của từng mục';

  @override
  String get dayDeleteError => 'Không thể xóa mục nhật ký. Hãy thử lại.';

  @override
  String get dayActions => 'Thao tác với mục nhật ký';

  @override
  String get dayReadOnly => 'Chỉ xem';

  @override
  String get dayOlderDrafts => 'Bản nháp trước đây';

  @override
  String get dayReadOnlyHint =>
      'Bạn chỉ có thể chỉnh sửa nhật ký hôm nay và năm ngày trước đó.';

  @override
  String get dayGoalAdd => 'Thêm mục tiêu';

  @override
  String get dayGoalHint => 'Ví dụ, đi bộ ba lần mỗi tuần.';

  @override
  String get dayGoalWalk => 'Đi bộ nhiều hơn';

  @override
  String get dayGoalWork => 'Ghi chú về công việc';

  @override
  String get dayGoalFrequency => 'Số ngày mỗi tuần';

  @override
  String get dayGoalMinutes => 'Thời gian tối thiểu mỗi lần đi bộ';

  @override
  String get dayGoalSave => 'Lưu mục tiêu';

  @override
  String get dayGoalEdit => 'Chỉnh sửa mục tiêu';

  @override
  String get dayGoalRemove => 'Xóa mục tiêu';

  @override
  String get dayGoalRule => 'Chỉ tính những mục nhật ký đã lưu của tuần này.';

  @override
  String get dayGoalError => 'Không thể cập nhật mục tiêu. Hãy thử lại.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count trên $target';
  }

  @override
  String get dayGoalWeek => 'Mục tiêu tuần';

  @override
  String get areaNote => 'Ghi chú';

  @override
  String get invalidNumber => 'Nhập số nguyên';

  @override
  String get manageHint =>
      'Chạm vào một mục để chỉnh sửa. Kéo tay nắm để thay đổi thứ tự.';

  @override
  String get removeArea => 'Xóa mục';

  @override
  String get removeAreaHint =>
      'Các ghi chép cũ vẫn được giữ lại. Bạn có thể khôi phục mục này qua “Thêm mục”.';

  @override
  String get removeCycleHint => 'Lời nhắc về chu kỳ kinh nguyệt cũng sẽ tắt.';

  @override
  String get removeLoveHint => 'Bộ đếm emoji sẽ tắt.';

  @override
  String get dragArea => 'Kéo để đổi thứ tự';

  @override
  String get areaTemplates => 'Mục có sẵn';

  @override
  String get restoreArea => 'Khôi phục mục';

  @override
  String get customArea => 'Mục tùy chỉnh';

  @override
  String get removedAreas => 'Mục đã xóa';

  @override
  String get activeArea => 'Đã thêm';

  @override
  String get enableArea => 'Thêm vào nhật ký';

  @override
  String get privateTrackers => 'Công cụ theo dõi';

  @override
  String get privacyHint =>
      'Khi bật đồng bộ, các thiết bị đã xác minh sẽ chia sẻ cài đặt và giá trị hằng ngày của bộ đếm. Dữ liệu chu kỳ vẫn ở trên thiết bị này.';

  @override
  String get emojiCounter => 'Bộ đếm';

  @override
  String get counterHint =>
      'Hiển thị trong mục Mối quan hệ. Hãy chọn biểu tượng chỉ mình bạn hiểu.';

  @override
  String get counterStats => 'Lịch sử bộ đếm';

  @override
  String get counterUp => 'Tăng một';

  @override
  String get counterDown => 'Giảm một';

  @override
  String get activeDays => 'Số ngày hoạt động';

  @override
  String get totalCount => 'Tổng';

  @override
  String get week => 'Tuần';

  @override
  String get month => 'Tháng';

  @override
  String get year => 'Năm';

  @override
  String get withEvents => 'Ngày có sự kiện';

  @override
  String get withoutEvents => 'Các ngày khác đã ghi';

  @override
  String get noEvents => 'Không có sự kiện nào được lưu trong khoảng này';

  @override
  String get cycle => 'Chu kỳ kinh nguyệt';

  @override
  String get cycleDay => 'Ngày trong chu kỳ';

  @override
  String get periodDay => 'Ngày hành kinh';

  @override
  String get estimatedStart => 'Dự kiến bắt đầu kỳ tiếp theo';

  @override
  String get estimateHint =>
      'Ngày dự kiến chỉ mang tính tham khảo. Không dùng để tránh thai.';

  @override
  String get periodStart => 'Bắt đầu kỳ kinh';

  @override
  String get periodEnd => 'Kết thúc kỳ kinh';

  @override
  String get periodHistory => 'Lịch kinh nguyệt';

  @override
  String get periodOverlap =>
      'Kiểm tra lại ngày. Các kỳ kinh không được trùng ngày hoặc bắt đầu trong tương lai.';

  @override
  String get flow => 'Lượng kinh';

  @override
  String get lightFlow => 'Ít';

  @override
  String get mediumFlow => 'Vừa';

  @override
  String get heavyFlow => 'Nhiều';

  @override
  String get feeling => 'Bạn cảm thấy thế nào?';

  @override
  String get symptoms => 'Triệu chứng';

  @override
  String get pain => 'Đau';

  @override
  String get tired => 'Mệt mỏi';

  @override
  String get bloating => 'Đầy hơi';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get cancel => 'Hủy';

  @override
  String get cycleDayHint =>
      'Chi tiết được lưu tự động cùng nhật ký trong ngày.';

  @override
  String get addPeriod => 'Thêm kỳ kinh';

  @override
  String get editPeriod => 'Sửa ngày';

  @override
  String get startDate => 'Ngày bắt đầu';

  @override
  String get endDate => 'Ngày cuối cùng';

  @override
  String get ongoing => 'Đang diễn ra';

  @override
  String get removePeriod => 'Xóa ngày';

  @override
  String get removePeriodHint =>
      'Chỉ xóa ngày tháng. Thông tin hằng ngày vẫn được giữ lại.';

  @override
  String get noPeriods => 'Thêm ngày của kỳ kinh gần nhất để bắt đầu theo dõi.';

  @override
  String get cycleLength => 'Độ dài chu kỳ';

  @override
  String get periodLength => 'Số ngày hành kinh';

  @override
  String get daysUnit => 'ngày';

  @override
  String get optional => 'Không bắt buộc';

  @override
  String get cycleHint =>
      'Nếu biết, hãy nhập số ngày thông thường. Sau ba chu kỳ đầy đủ, ngày dự kiến sẽ được tính theo lịch sử gần đây.';

  @override
  String get reminder => 'Lời nhắc riêng tư';

  @override
  String get reminderHint =>
      'Nhắc vào ngày dự kiến bắt đầu, không kèm thông tin cá nhân.';

  @override
  String get reminderBody => 'Hãy dành chút thời gian cho bản thân.';

  @override
  String get reminderError =>
      'Không thể đặt lời nhắc. Hãy kiểm tra quyền gửi thông báo.';

  @override
  String get reminderTime => 'Giờ nhắc';

  @override
  String get lengthError =>
      'Nhập số ngày dưới dạng số nguyên. Kỳ kinh không thể kéo dài hơn chu kỳ.';

  @override
  String get cycleDetails => 'Ghi chép hằng ngày';

  @override
  String get areaIconTitle => 'Biểu tượng mục';

  @override
  String get areaQuestionLabel => 'Câu hỏi gợi ý viết ghi chú';

  @override
  String get areaQuestionHint => 'Điều gì khiến bạn nhớ nhất?';

  @override
  String get areaWorkPrompt => 'Hôm nay có việc gì suôn sẻ?';

  @override
  String get areaSportPrompt => 'Buổi tập của bạn thế nào?';

  @override
  String get areaLovePrompt => 'Hôm nay điều gì khiến chúng ta gần nhau hơn?';

  @override
  String get areaSleepPrompt => 'Bạn ngủ thế nào?';

  @override
  String get areaPreviewTitle => 'Xem trước thẻ nhật ký';

  @override
  String get areaCreate => 'Tạo mục';

  @override
  String get areaCreated => 'Đã thêm mục';

  @override
  String get areaFieldsTitle => 'Trường thông tin hằng ngày';

  @override
  String get areaAddField => 'Thêm trường';

  @override
  String get areaEditField => 'Chỉnh sửa trường';

  @override
  String get areaRemoveField => 'Xóa trường';

  @override
  String get areaRemoveFieldHint =>
      'Trường này sẽ không còn xuất hiện trong các mục nhật ký mới. Các câu trả lời trước đây vẫn được giữ lại.';

  @override
  String get areaFieldName => 'Tên trường';

  @override
  String get areaFieldDuplicate => 'Đã có trường trùng tên';

  @override
  String get areaFieldKind => 'Kiểu trả lời';

  @override
  String get areaFieldNumber => 'Số';

  @override
  String get areaFieldText => 'Văn bản';

  @override
  String get areaFieldYesNo => 'Có hoặc không';

  @override
  String get areaYes => 'Có';

  @override
  String get areaNo => 'Không';

  @override
  String get areaFocus => 'Thời gian tập trung';

  @override
  String get areaMeetings => 'Số cuộc họp';

  @override
  String get areaDistance => 'Quãng đường';

  @override
  String get areaTogether => 'Thời gian bên nhau';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Mở rộng ghi chú';

  @override
  String get areaApplyNote => 'Quay lại nhật ký trong ngày';

  @override
  String get areaDecimalHint =>
      'Nhập một số từ 0 đến 999999 với tối đa ba chữ số sau dấu phẩy.';

  @override
  String get areaNoteLimit => 'Tối đa 2.000 ký tự';

  @override
  String get areaPreviousField => 'Trường từ mục nhật ký trước';

  @override
  String get areaAnswerHint => 'Câu trả lời của bạn';

  @override
  String get areaFieldSample => 'Xem trước nhật ký';

  @override
  String get areaFieldOptional => 'Tất cả các trường đều không bắt buộc.';

  @override
  String get areaFieldAdded => 'Đã thêm trường';

  @override
  String get areaGood => 'Tốt';

  @override
  String get cycleNoEstimate =>
      'Để xem dự đoán, hãy nhập ngày bắt đầu kỳ kinh và độ dài chu kỳ thông thường hoặc ghi lại ngày bắt đầu của bốn kỳ kinh.';

  @override
  String get cycleMissed =>
      'Đã qua ngày dự kiến. Hãy thêm những ngày còn thiếu để cập nhật dự đoán.';

  @override
  String get cycleOpen => 'Khi kỳ kinh kết thúc, hãy ghi lại ngày cuối cùng.';

  @override
  String get privateOnly =>
      'Lưu tách biệt với nhật ký. Các mục khác của ngày đó sẽ không thay đổi.';

  @override
  String get editCheckIn => 'Sửa chi tiết trong ngày';

  @override
  String get privateDraft =>
      'Bao gồm cả những thay đổi bạn chưa lưu cho ngày này.';

  @override
  String get privateNoData => 'Không có dấu nào vào ngày này';

  @override
  String get editCounter => 'Sửa số lần';

  @override
  String get privateCounterHint =>
      'Chọn ngày để thêm hoặc sửa số lần. Đặt số lần về 0 để xóa dấu.';

  @override
  String get privateRestore =>
      'Bật lại tính năng theo dõi để xem lịch sử. Lời nhắc vẫn tắt cho đến khi bạn bật lại.';

  @override
  String get privateCounterHidden =>
      'Hiển thị mục Mối quan hệ để xem bộ đếm trong Ngày của tôi.';

  @override
  String get voiceTitle => 'Ghi chú thoại';

  @override
  String get voiceStart => 'Bắt đầu ghi âm';

  @override
  String get voiceRecording => 'Đang ghi âm';

  @override
  String get voicePaused => 'Đã tạm dừng ghi âm';

  @override
  String get voiceResume => 'Tiếp tục ghi âm';

  @override
  String get voicePause => 'Tạm dừng ghi âm';

  @override
  String get voiceFinish => 'Kết thúc ghi âm';

  @override
  String get voicePlay => 'Nghe bản ghi';

  @override
  String get voicePausePlay => 'Tạm dừng phát';

  @override
  String get voiceRedo => 'Ghi âm lại';

  @override
  String get voiceHint =>
      'Đồng bộ âm thanh cần được cho phép riêng. Bạn cũng có thể thêm văn bản vào mục nhật ký.';

  @override
  String get voicePermission =>
      'Để ghi chú bằng giọng nói, hãy cho phép Denoti dùng micrô trong phần cài đặt thiết bị.';

  @override
  String get voiceInterrupted =>
      'Quá trình ghi âm bị gián đoạn. Hãy kiểm tra âm thanh trước khi tiếp tục.';

  @override
  String get voiceTooShort => 'Bản ghi quá ngắn. Vui lòng thử lại.';

  @override
  String get voiceLimit => 'Đã đạt giới hạn ghi âm 10 phút.';

  @override
  String get voiceUnavailable =>
      'Micrô không khả dụng. Hãy kiểm tra thiết bị đầu vào.';

  @override
  String get voiceError => 'Âm thanh không khả dụng. Vui lòng thử lại.';

  @override
  String get voiceDraftSaved => 'Đã lưu bản ghi âm vào bản nháp của ngày này';

  @override
  String get mediaNoSpace =>
      'Không đủ dung lượng lưu trữ. Hãy giải phóng dung lượng rồi thử lại.';

  @override
  String get mediaAttach => 'Đính kèm vào nhật ký';

  @override
  String get mediaDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get mediaDiscardHint =>
      'Các thay đổi chưa lưu đối với tệp đính kèm này sẽ mất. Mục nhật ký vẫn giữ nguyên.';

  @override
  String get mediaDiscard => 'Bỏ thay đổi';

  @override
  String get inkTitle => 'Ghi chú viết tay';

  @override
  String get inkPen => 'Bút';

  @override
  String get inkEraser => 'Tẩy';

  @override
  String get inkUndo => 'Hoàn tác';

  @override
  String get inkRedo => 'Làm lại';

  @override
  String get inkClear => 'Xóa hết nét vẽ';

  @override
  String get inkPreview => 'Xem trước';

  @override
  String get inkEdit => 'Sửa hình vẽ';

  @override
  String get inkHint =>
      'Viết bằng bút cảm ứng, ngón tay hoặc chuột. Ghi chú được lưu dưới dạng hình vẽ.';

  @override
  String get inkError => 'Không thể mở hình vẽ.';

  @override
  String get inkColor => 'Màu bút';

  @override
  String get inkSize => 'Độ dày nét';

  @override
  String get inkLimit =>
      'Đã đạt giới hạn nét vẽ. Hãy hoàn tác nét vừa vẽ hoặc xóa hết các nét.';

  @override
  String get mediaVoice => 'Giọng nói';

  @override
  String get mediaInk => 'Viết tay';

  @override
  String get mediaRemove => 'Xóa tệp đính kèm';

  @override
  String get mediaRemoveHint => 'Các ghi chú khác vẫn được giữ lại.';

  @override
  String get mediaOpenError => 'Không thể mở tệp đính kèm. Vui lòng thử lại.';

  @override
  String get mediaMicUsage =>
      'Denoti cần dùng micrô để ghi âm và đính kèm ghi chú thoại vào nhật ký hằng ngày. Đồng bộ âm thanh cần được cho phép riêng.';

  @override
  String get voicePlaying => 'Đang phát';

  @override
  String get journalPromptTitle => 'Lời nhắc viết nhật ký';

  @override
  String get journalPromptQuestion =>
      'Bạn muốn được nhắc viết nhật ký lúc nào?';

  @override
  String get journalPromptBody =>
      'Hôm nay của bạn thế nào? Đến lúc ghi lại vài dòng rồi.';

  @override
  String get journalMorning => 'Buổi sáng';

  @override
  String get journalNoon => 'Buổi trưa';

  @override
  String get journalEvening => 'Buổi tối';

  @override
  String get journalCustomTime => 'Giờ tùy chọn';

  @override
  String get journalWeekdays => 'Ngày trong tuần';

  @override
  String get journalChooseDay => 'Chọn ít nhất một ngày trong tuần.';

  @override
  String get journalSkipSaved => 'Không nhắc lại sau khi lưu nhật ký hôm nay';

  @override
  String get journalSameTime =>
      'Nếu trùng giờ, bạn sẽ chỉ nhận được một thông báo.';

  @override
  String get journalCustomHint =>
      'Bạn có thể chọn giờ riêng cùng với các giờ nhắc khác.';

  @override
  String get journalChooseTime => 'Chọn giờ và phút.';

  @override
  String get journalPermissionHint =>
      'Để nhận lời nhắc, hãy cho phép Denoti gửi thông báo.';

  @override
  String get journalTimeHint => 'Bạn có thể chọn nhiều giờ.';

  @override
  String get journalChooseSlot => 'Chọn giờ nhắc.';

  @override
  String get journalSavedToday => 'Nhật ký hôm nay đã được lưu.';

  @override
  String get journalOtherReminders => 'Lời nhắc khác';

  @override
  String get goalsTitle => 'Mục tiêu của tôi';

  @override
  String get goalNew => 'Mục tiêu mới';

  @override
  String get goalCreate => 'Tạo mục tiêu';

  @override
  String get goalName => 'Tên mục tiêu';

  @override
  String get goalArea => 'Mục';

  @override
  String get goalRuleTitle => 'Cách tính một ngày';

  @override
  String get goalNoteRule =>
      'Viết ghi chú trong mục đã chọn. Mỗi ngày chỉ tính một lần.';

  @override
  String get goalWalkRule =>
      'Trong mục “Tập luyện”, chọn “Đi dạo” và nhập thời lượng.';

  @override
  String get goalNoteDays => 'Ngày có ghi chú';

  @override
  String get goalWalkFrom => 'Đi bộ từ';

  @override
  String get goalPrefs => 'Bạn thích gì?';

  @override
  String get goalPark => 'Công viên';

  @override
  String get goalMusic => 'Âm nhạc';

  @override
  String get goalFriends => 'Bạn bè';

  @override
  String get goalPrefsHint => 'Gợi ý sẽ dựa trên sở thích của bạn.';

  @override
  String get goalRemindDays => 'Ngày nhắc';

  @override
  String get goalRemindHint => 'Mọi ngày trong tuần đều được tính vào tiến độ.';

  @override
  String get goalAlertBody =>
      'Đến lúc tiến thêm một bước tới mục tiêu của bạn.';

  @override
  String get goalEnd => 'Kết thúc mục tiêu';

  @override
  String get goalEndHint =>
      'Bạn sẽ không còn nhận lời nhắc. Tiến độ tuần này và các tuần trước vẫn được lưu trong lịch sử.';

  @override
  String get goalEnded => 'Đã kết thúc mục tiêu';

  @override
  String get goalAdded => 'Đã thêm mục tiêu';

  @override
  String get goalThisWeek => 'Tuần này';

  @override
  String get goalLastWeek => 'Tuần trước';

  @override
  String get goalEmpty => 'Chưa có mục tiêu nào đang theo dõi';

  @override
  String get goalEmptyHint =>
      'Chọn một mục và số ngày mỗi tuần bạn muốn dành cho mục đó.';

  @override
  String get goalNoAreas =>
      'Để tạo mục tiêu, hãy thêm hoặc bật một mục trong Cài đặt.';

  @override
  String get goalIdea => 'Ý tưởng cho mục tiêu mới';

  @override
  String get goalWorkHint => 'Ghi lại những việc bạn đã làm được hôm nay.';

  @override
  String get goalParkHint => 'Đi dạo trên lối đi quen thuộc trong công viên.';

  @override
  String get goalMusicHint => 'Bật bản nhạc yêu thích khi đi dạo.';

  @override
  String get goalFriendsHint => 'Rủ bạn bè cùng đi dạo.';

  @override
  String get goalCounted => 'Các bản ghi được tính';

  @override
  String get goalNoEntries => 'Chưa có bản ghi nào được tính';

  @override
  String get goalReward => 'Phần thưởng của bạn';

  @override
  String get goalRewardItems => 'Chủ đề “Bình minh” và âm thanh “Sóng biển”';

  @override
  String get goalRewardHint =>
      'Đã lưu phần thưởng khi bạn đạt mục tiêu. Bạn sẽ có thể chọn giao diện sau.';

  @override
  String get goalArchived => 'Bạn chỉ có thể xem các tuần trước.';

  @override
  String get goalHistoryEmpty => 'Tuần trước không có mục tiêu nào';

  @override
  String get goalInactive => 'Mục đã ẩn. Lời nhắc tạm dừng.';

  @override
  String get goalProgressTitle => 'Tiến độ mục tiêu';

  @override
  String get goalOpenEntry => 'Mở bản ghi';

  @override
  String get goalCountedToday => 'Đã tính cho hôm nay';

  @override
  String get calendarFirstTitle => 'Các trang nhật ký sẽ hiện ở đây';

  @override
  String get calendarFirstHint =>
      'Viết trang nhật ký đầu tiên để sau này bạn có thể tìm lại theo ngày.';

  @override
  String get calendarFirstAction => 'Viết trang nhật ký đầu tiên';

  @override
  String get calendarNoMatches =>
      'Tháng này không có trang nhật ký nào cho mục đã chọn.';

  @override
  String get calendarClearFilter => 'Hiện tất cả các mục';

  @override
  String get calendarToday => 'Về hôm nay';

  @override
  String get archiveWeek => 'Thống kê tuần';

  @override
  String get archiveWeekEmpty => 'Tuần này không có trang nhật ký nào.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Số ngày đã chấm điểm · $count trên $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Bạn đã chấm 4 hoặc 5 điểm cho $count trong số $total ngày.';
  }

  @override
  String get statsViewEntries => 'Xem tất cả các trang nhật ký';

  @override
  String get statsBestMonth => 'Tháng tốt nhất';

  @override
  String get statsStreak => 'Chuỗi viết nhật ký dài nhất (ngày)';

  @override
  String get statsUnrated => 'Trang nhật ký chưa chấm điểm';

  @override
  String get statsRatings => 'Số lượt chấm điểm';

  @override
  String get statsPrevious => 'Giai đoạn trước';

  @override
  String get statsNext => 'Giai đoạn tiếp theo';

  @override
  String get statsCurrent => 'Giai đoạn hiện tại';

  @override
  String get statsPeriod => 'Khoảng thời gian tổng hợp';

  @override
  String statsThrough(String date) {
    return 'Đến hết $date';
  }

  @override
  String get statsYearEmpty => 'Không có trang nhật ký nào trong năm này';

  @override
  String get statsSample => 'Ví dụ · Tổng quan tuần';

  @override
  String get statsStart => 'Điều gì giúp tâm trạng bạn tốt hơn?';

  @override
  String get statsHint =>
      'Chấm điểm mỗi ngày và ghi lại những việc bạn đã làm. Sau vài ngày, bạn sẽ thấy khi nào mình cảm thấy tốt hơn.';

  @override
  String get statsChange => 'So với các ngày tương ứng của tuần trước';

  @override
  String get statsInsight => 'Điểm nổi bật trong tuần';

  @override
  String statsPeak(String score) {
    return 'Điểm tâm trạng cao nhất · $score trên 5';
  }

  @override
  String get statsNoRatings => 'Chấm điểm tâm trạng để xem điểm trung bình.';

  @override
  String get statsFieldSummary => 'Trường thông tin bổ sung';

  @override
  String get statsAverage => 'Trung bình';

  @override
  String get statsWalks => 'Số lần đi dạo';

  @override
  String get statsWalkTime => 'Tổng thời gian đi dạo';

  @override
  String get statsTimedWalks => 'Số lần đi dạo có ghi thời lượng';

  @override
  String get statsScaleNote =>
      'Chỉ so sánh các điểm trên cùng một thang đánh giá.';

  @override
  String get statsNoAreaScore =>
      'Mục này chưa có điểm trong khoảng thời gian này.';

  @override
  String get statsRelated => 'Các trang nhật ký liên quan';

  @override
  String get statsWalkMood => 'Đi dạo và tâm trạng';

  @override
  String get statsWithWalk => 'Có đánh dấu đi dạo';

  @override
  String get statsNoWalkMark => 'Không đánh dấu đi dạo';

  @override
  String get statsWalkMissing =>
      'Để so sánh, hãy chấm điểm tâm trạng cả vào những ngày có và không đánh dấu đi dạo.';

  @override
  String get statsWalkCaution =>
      'Một tuần là quá ngắn để đưa ra kết luận. Có thể bạn cũng đi dạo vào những ngày không đánh dấu.';

  @override
  String get statsLocalTip =>
      'Dựa trên nhật ký của bạn · Xử lý trên thiết bị này';

  @override
  String statsWalkIdea(String minutes) {
    return 'Bạn thử đi dạo $minutes phút nhé? Sau đó, hãy chấm điểm tâm trạng của mình.';
  }

  @override
  String get statsWalkPlan => 'Xem kế hoạch đi dạo';

  @override
  String get statsCreateWalk => 'Lên kế hoạch đi dạo';

  @override
  String get statsEnableSport => 'Bật mục “Tập luyện” để lên kế hoạch đi dạo.';

  @override
  String get statsWalkDiff => 'Chênh lệch điểm tâm trạng trung bình';

  @override
  String get statsRatedDays => 'Số ngày đã chấm điểm';

  @override
  String get statsWalkDays => 'Số ngày có đánh dấu đi dạo';

  @override
  String get statsLowest => 'Điểm tâm trạng thấp nhất';

  @override
  String get planWhenAlert => 'Nhắc khi nào?';

  @override
  String get planAlertPast => 'Đã qua giờ nhắc.';

  @override
  String get planAlertMissing =>
      'Do đồng hồ được chỉnh nhanh hơn vào ngày đó nên không có thời điểm này.';

  @override
  String get planAlertNone => 'Việc này không có thông báo nào sắp tới.';

  @override
  String get planAlertSkip => 'Lưu mà không đặt thông báo?';

  @override
  String get planAlertLater =>
      'Chỉ những lời nhắc chưa đến giờ mới được lên lịch.';

  @override
  String get planAlertFull =>
      'Hàng đợi thông báo đã đầy. Hãy mở Denoti khi gần đến ngày thực hiện việc này để cập nhật lịch.';

  @override
  String get planSaved => 'Đã lưu việc cần làm';

  @override
  String get planAlertScheduled => 'Đã lên lịch thông báo';

  @override
  String get planAlertNotSet => 'Chưa lên lịch thông báo';

  @override
  String planMinutesBefore(String minutes) {
    return 'Trước $minutes phút';
  }

  @override
  String get planHourBefore => 'Trước 1 giờ';

  @override
  String get repeatReminderMonth =>
      'Nếu tháng nào không có ngày đã chọn, bạn sẽ nhận lời nhắc vào ngày cuối tháng đó. Các lần sau vẫn theo lịch ban đầu.';

  @override
  String get repeatAlarmMonth =>
      'Nếu tháng nào không có ngày đã chọn, báo thức sẽ reo vào ngày cuối tháng đó. Các lần sau vẫn theo lịch ban đầu.';

  @override
  String get repeatTaskCount =>
      'Mỗi việc đã lên lịch được tính một lần, kể cả khi bạn bỏ qua.';

  @override
  String get repeatReminderCount =>
      'Mỗi giờ nhắc được tính riêng. Tạm dừng không kéo dài lịch nhắc.';

  @override
  String get repeatAlarmCount =>
      'Mỗi lần báo thức đã lên lịch được tính một lần. Báo lại không làm tăng số lần lặp.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return '$times lần mỗi ngày · Tổng cộng $days ngày';
  }

  @override
  String get repeatLastAlert => 'Thông báo cuối cùng';

  @override
  String get repeatLastAlarm => 'Báo thức cuối cùng';

  @override
  String get soundRemoveFailed => 'Không thể xóa âm thanh. Hãy thử lại.';

  @override
  String get soundFromArea => 'Âm báo của mục';

  @override
  String get soundFromGroup => 'Âm báo của nhóm';

  @override
  String get soundForReminder => 'Lời nhắc này';

  @override
  String get scheduleStartHint => 'Lịch bắt đầu từ ngày đã chọn.';

  @override
  String get scheduleEndTitle => 'Ngày kết thúc';

  @override
  String get scheduleEndHint => 'Lịch bao gồm cả ngày đã chọn.';

  @override
  String get scheduleChooseEnd => 'Chọn ngày';

  @override
  String scheduleTaskAt(String time) {
    return 'Việc cần làm lúc $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Chọn ngày bắt đầu trùng với hoặc trước ngày cuối cùng.';

  @override
  String get notesAllTab => 'Tất cả';

  @override
  String get notesFolders => 'Thư mục';

  @override
  String get notesFolder => 'Thư mục';

  @override
  String get notesFolderName => 'Tên thư mục';

  @override
  String get notesUnfiled => 'Chưa xếp';

  @override
  String get notesMyFolders => 'Thư mục của tôi';

  @override
  String get notesByDate => 'Theo ngày';

  @override
  String get notesNewFolder => 'Thư mục mới';

  @override
  String get notesEditFolder => 'Chỉnh sửa thư mục';

  @override
  String get notesFolderColor => 'Màu thư mục';

  @override
  String get notesMoveFolder => 'Di chuyển thư mục';

  @override
  String get notesMove => 'Chuyển vào thư mục';

  @override
  String get notesDeleteFolder => 'Xóa thư mục?';

  @override
  String get notesDeleteFolderHint =>
      'Ghi chú sẽ chuyển vào Chưa xếp. Thư mục con sẽ chuyển lên một cấp.';

  @override
  String get notesSorting => 'Sắp xếp';

  @override
  String get notesSortName => 'Theo tên';

  @override
  String get notesSortChanged => 'Lần sửa cuối';

  @override
  String get notesSortNew => 'Mới nhất trước';

  @override
  String get notesSortOld => 'Cũ nhất trước';

  @override
  String get notesSortManual => 'Tùy chỉnh';

  @override
  String get notesFolderSearch => 'Tìm thư mục';

  @override
  String get notesEmptyFolder => 'Thư mục trống';

  @override
  String get notesSubfolders => 'Thư mục con';

  @override
  String get notesLinkDay => 'Liên kết ngày';

  @override
  String get notesCreate => 'Tạo ghi chú';

  @override
  String get notesEmptyTitle => 'Ghi lại ý nghĩ đầu tiên';

  @override
  String get notesEmptyBody => 'Bắt đầu với vài từ.';

  @override
  String get notesSearch => 'Tìm trong ghi chú';

  @override
  String get notesPinned => 'Đã ghim';

  @override
  String get notesRecent => 'Gần đây';

  @override
  String get notesResults => 'Kết quả tìm kiếm';

  @override
  String get notesNoResults => 'Không tìm thấy ghi chú';

  @override
  String get notesClearSearch => 'Xóa nội dung tìm kiếm';

  @override
  String get notesTitle => 'Tiêu đề';

  @override
  String get notesBody => 'Viết điều bạn đang nghĩ…';

  @override
  String get notesSaving => 'Đang lưu…';

  @override
  String get notesSaveError =>
      'Không thể lưu ghi chú. Nội dung vẫn còn trong trình soạn thảo.';

  @override
  String get notesPin => 'Ghim ghi chú';

  @override
  String get notesUnpin => 'Bỏ ghim ghi chú';

  @override
  String get notesDelete => 'Xóa ghi chú';

  @override
  String get notesDeleteTitle => 'Xóa ghi chú này?';

  @override
  String get notesDeleteBody =>
      'Ghi chú và các liên kết của ghi chú sẽ bị xóa. Nhật ký và việc cần làm vẫn được giữ nguyên.';

  @override
  String get notesActionError => 'Không thể cập nhật ghi chú. Hãy thử lại.';

  @override
  String get notesEmptyError => 'Thêm tiêu đề hoặc nội dung để lưu ghi chú.';

  @override
  String get notesEdit => 'Sửa ghi chú';

  @override
  String get noteLink => 'Liên kết';

  @override
  String get noteLinkTitle => 'Liên kết ghi chú';

  @override
  String get noteLinkHint => 'Bạn có thể thêm nhiều liên kết.';

  @override
  String get noteUnlink => 'Hủy liên kết';

  @override
  String get noteLinkTask => 'Chọn việc cần làm';

  @override
  String get noteLinkArea => 'Chọn lĩnh vực';

  @override
  String get noteLinkDay => 'Chọn ngày';

  @override
  String get noteLinkSeries => 'Cả chuỗi';

  @override
  String get noteLinkOnce => 'Chỉ lần này';

  @override
  String get noteLinkDayHint =>
      'Liên kết với một ngày sẽ không làm thay đổi điểm hoặc số liệu thống kê của ngày đó.';

  @override
  String get noteLinkNoResults => 'Không có kết quả';

  @override
  String get notesForDay => 'Ghi chú trong ngày';

  @override
  String get notesAll => 'Tất cả ghi chú';

  @override
  String get notesLinkExisting => 'Liên kết ghi chú có sẵn';

  @override
  String get notesNoneForDay => 'Chưa có ghi chú nào cho ngày này';

  @override
  String get notesLinkEmpty => 'Không có ghi chú nào khác để liên kết';

  @override
  String get notesUnlinkDayHint =>
      'Ghi chú vẫn có trong danh sách. Các liên kết khác vẫn được giữ nguyên.';

  @override
  String get notesForDayFilter => 'Ngày này';

  @override
  String get notesForArea => 'Ghi chú theo mục';

  @override
  String get notesAllInArea => 'Tất cả trong mục';

  @override
  String notesOnDate(String date) {
    return 'Ngày $date';
  }

  @override
  String get notesNoneForArea => 'Mục này chưa có ghi chú nào';

  @override
  String get notesNoneForAreaDay =>
      'Mục này không có ghi chú nào cho ngày đã chọn';

  @override
  String get notesUnlinkAreaHint =>
      'Ghi chú và các liên kết khác vẫn được giữ lại.';

  @override
  String get notesInactiveArea =>
      'Mục này đã bị ẩn hoặc xóa. Hãy khôi phục mục trong “Ngày của tôi” để liên kết ghi chú.';

  @override
  String get notesCreateHere => 'Tạo tại đây';

  @override
  String get notesNoActiveAreas =>
      'Thêm mục trong phần “Ngày” để liên kết ghi chú.';

  @override
  String get notesLinkAreaDay =>
      'Ghi chú sẽ được liên kết với cả mục này và ngày đã chọn.';

  @override
  String get notesForTask => 'Ghi chú cho việc cần làm';

  @override
  String get notesThisOccurrence => 'Lần này';

  @override
  String get notesNoneForTask => 'Việc này chưa có ghi chú nào';

  @override
  String get notesNoneForOccurrence => 'Chưa có ghi chú nào cho lần này';

  @override
  String get notesNoneForSeries => 'Chưa có ghi chú nào cho cả chuỗi';

  @override
  String get notesUnlinkTaskHint =>
      'Ghi chú và các liên kết khác vẫn được giữ lại.';

  @override
  String get notesUnlinkSeriesHint =>
      'Ghi chú sẽ không còn dùng chung cho cả chuỗi. Các liên kết với từng lần lặp riêng vẫn được giữ lại.';

  @override
  String get notesAttachSeriesHint =>
      'Ghi chú sẽ có sẵn mỗi lần việc này lặp lại.';

  @override
  String get notesAttachOccurrenceHint =>
      'Ghi chú sẽ chỉ được liên kết với lần này.';

  @override
  String get notesTaskUnavailable => 'Lần lặp này không còn khả dụng.';

  @override
  String get notesTaskCalendarHint => 'Chọn ngày đã lên lịch cho việc này.';

  @override
  String get notesTextMode => 'Văn bản';

  @override
  String get notesReadMode => 'Đọc';

  @override
  String get notesFormatting => 'Định dạng';

  @override
  String get notesPlain => 'Không định dạng';

  @override
  String get notesHeading => 'Tiêu đề';

  @override
  String get notesBold => 'In đậm';

  @override
  String get notesItalic => 'In nghiêng';

  @override
  String get notesBullets => 'Danh sách dấu đầu dòng';

  @override
  String get notesNumbered => 'Danh sách đánh số';

  @override
  String get notesChecklist => 'Danh sách kiểm tra';

  @override
  String get notesQuote => 'Trích dẫn';

  @override
  String get notesCode => 'Mã';

  @override
  String get notesStrike => 'Gạch ngang';

  @override
  String get notesLargerText => 'Phóng to chữ';

  @override
  String get notesNormalText => 'Cỡ chữ thông thường';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done trên $total';
  }

  @override
  String get notesUndo => 'Hoàn tác';

  @override
  String get notesRedo => 'Làm lại';

  @override
  String get notesImportFile => 'Nhập .md';

  @override
  String get notesExportFile => 'Lưu dạng .md';

  @override
  String get notesFilePreview => 'Chỉ đọc';

  @override
  String get notesFileCopyHint =>
      'Denoti sẽ thêm một bản sao. Tệp gốc vẫn được giữ nguyên.';

  @override
  String get notesFileAdd => 'Thêm vào ghi chú';

  @override
  String get notesFileInvalid =>
      'Chọn tệp văn bản .md hoặc .markdown có mã hóa UTF-8.';

  @override
  String get notesFileTooLarge => 'Chọn tệp có dung lượng tối đa 2 MB.';

  @override
  String get notesFileEmpty => 'Tệp không có văn bản.';

  @override
  String get notesFileReadError => 'Không thể đọc tệp.';

  @override
  String get notesFileChooseAnother => 'Chọn tệp khác';

  @override
  String get notesFileWriteError =>
      'Không thể lưu tệp. Hãy chọn vị trí khác hoặc thử lại.';

  @override
  String get notesFileSaved => 'Đã lưu tệp';

  @override
  String get notesFileExportTitle => 'Lưu thành tệp';

  @override
  String get notesFileExportHint =>
      'Tệp sẽ chỉ chứa tiêu đề và nội dung văn bản. Các liên kết vẫn nằm trong Denoti. Mật khẩu ứng dụng sẽ không bảo vệ tệp này.';

  @override
  String get notesFileBack => 'Quay lại ghi chú';

  @override
  String get notesFileName => 'Tên tệp';

  @override
  String get notesFileDuplicate =>
      'Ghi chú này đã có. Nếu tiếp tục, một bản sao khác sẽ được tạo.';

  @override
  String get notesFileUnsupported => 'Thiết bị này không hỗ trợ chọn tệp.';

  @override
  String get hideKeyboard => 'Ẩn bàn phím';

  @override
  String get localDevice => 'Nhật ký chỉ lưu trên thiết bị này';

  @override
  String get settingsDevice => 'Trên thiết bị này';

  @override
  String get storagePrivacy =>
      'Nhật ký được lưu trên thiết bị này. Khi bạn đồng ý, Denoti đồng bộ các thay đổi giữa những thiết bị đã xác minh bằng mã hóa đầu cuối. Máy chủ xóa các thay đổi sau khi có xác nhận đã lưu hoặc chậm nhất sau 30 ngày.';

  @override
  String get welcomeTasksDetail => 'Việc cần làm một lần và việc lặp lại.';

  @override
  String get subtaskList => 'Việc phụ';

  @override
  String get subtaskAdd => 'Thêm việc phụ';

  @override
  String get subtaskEdit => 'Chỉnh sửa việc phụ';

  @override
  String get subtaskDetails => 'Mô tả';

  @override
  String get subtaskClose => 'Hoàn thành việc phụ';

  @override
  String get subtaskRemoved => 'Đã hoàn thành việc phụ';

  @override
  String get areaCloseToday => 'Đánh dấu hoàn thành cho ngày này';

  @override
  String get areaReopenToday => 'Bỏ dấu hoàn thành';

  @override
  String get areaClosedToday => 'Đã hoàn thành lĩnh vực cho ngày này';

  @override
  String get areaUndo => 'Hoàn tác';

  @override
  String get timerNotifications => 'Thông báo hẹn giờ';

  @override
  String get timerLockScreen => 'Hiển thị trên Màn hình khóa';

  @override
  String get timerLockDenied =>
      'Cho phép Hoạt động trực tiếp của Denoti trong Cài đặt trên iPhone.';

  @override
  String get timerLockFailed =>
      'Không thể hiển thị bộ hẹn giờ trên Màn hình khóa.';

  @override
  String get timerNextTask => 'Tiếp theo';

  @override
  String get timerPause => 'Tạm dừng';

  @override
  String get timerResume => 'Tiếp tục';

  @override
  String get timerEndedBody => 'Đã hết giờ. Kiểm tra bộ hẹn giờ trong Denoti.';

  @override
  String get buildLabel => 'Bản dựng';

  @override
  String get workTimer => 'Bộ hẹn giờ';

  @override
  String get workEndTime => 'Giờ kết thúc';

  @override
  String get workTimerReset => 'Đặt lại bộ hẹn giờ';

  @override
  String get workTimerResetHint =>
      'Bộ hẹn giờ và thời gian đã tích lũy sẽ được đặt lại về 0.';

  @override
  String get workTimerExpired => 'Đã hết giờ';

  @override
  String get workTimerAlert => 'Thông báo khi hết giờ';

  @override
  String get workTimerRunning => 'Đang chạy';

  @override
  String get subtaskClearConfirm =>
      'Hoàn thành công việc này và giữ lại các công việc con?';

  @override
  String get workScheduleConfirm =>
      'Thay đổi lịch sẽ xóa một số lần lặp cùng với bộ hẹn giờ và việc phụ tương ứng. Lưu thay đổi?';

  @override
  String get healthIntegrations => 'Tích hợp';

  @override
  String get healthAutoImport => 'Tự động thêm vào nhật ký';

  @override
  String get healthAutoHint =>
      'Thời lượng ngủ cùng loại hình và thời lượng của từng buổi tập sẽ tự động cập nhật, kể cả cho những ngày trước. Khi bật đồng bộ hóa, thông tin này được gửi đến các thiết bị đáng tin cậy của bạn.';

  @override
  String get healthAutoRemove =>
      'Xóa số liệu tổng hợp tự động của các danh mục đã tắt khỏi nhật ký và các thiết bị đã đồng bộ hóa? Các mục nhập thủ công sẽ được giữ lại.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Buổi tập';

  @override
  String get healthHint =>
      'Xem trước dữ liệu đã chọn trên iPhone này. Denoti sẽ không lưu dữ liệu vào nhật ký của bạn hoặc gửi đến máy chủ.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Trong ứng dụng Sức khỏe, mở hồ sơ → Ứng dụng và dịch vụ → Connect. Cho phép Connect ghi dữ liệu giấc ngủ và buổi tập. Giữ Garmin Connect mở khi đồng bộ đồng hồ. Trong Denoti, cho phép đọc dữ liệu bạn chọn.';

  @override
  String get healthSourceReview =>
      'Quay lại Denoti. Bản xem trước đang mở sẽ tự động cập nhật. Nếu hai nguồn hiển thị cùng một buổi tập, chỉ thêm buổi tập đó một lần.';

  @override
  String get healthSources => 'Nguồn dữ liệu';

  @override
  String get healthSourceSetup => 'Cách kết nối ứng dụng';

  @override
  String get healthStravaGuide =>
      'Trong Strava, mở Bạn → Cài đặt → Quản lý ứng dụng và thiết bị → Health. Chạm vào “+” → “Connect”, cho phép ghi dữ liệu buổi tập rồi bật “Send to Health”.';

  @override
  String get healthPolarGuide =>
      'Trong Polar Flow, mở Thêm → Cài đặt chung rồi bật Apple Health. Cho phép ghi dữ liệu giấc ngủ và buổi tập. Nếu không thấy dữ liệu, hãy chạm vào “Đồng bộ hóa ngay”.';

  @override
  String get healthOuraGuide =>
      'Trong menu Oura, mở Cài đặt → Chia sẻ dữ liệu → Apple Health rồi bật “Connect to Health”. Cho phép ghi dữ liệu buổi tập và giấc ngủ, bao gồm các giai đoạn ngủ. Gen3 và các mẫu mới hơn cần có gói thành viên Oura còn hiệu lực.';

  @override
  String get healthSleepStages => 'Các giai đoạn ngủ';

  @override
  String get healthSleepCore => 'Ngủ nông';

  @override
  String get healthSleepDeep => 'Ngủ sâu';

  @override
  String get healthSleepREM => 'Ngủ REM';

  @override
  String get healthSleepUnspecified => 'Chưa rõ giai đoạn';

  @override
  String get healthAllSources => 'Tất cả các nguồn';

  @override
  String get healthWorkoutDuplicate =>
      'Nhiều nguồn có thể đã ghi lại cùng một buổi tập. Hãy chọn bản ghi bạn muốn thêm.';

  @override
  String get healthRead => 'Yêu cầu quyền truy cập và xem trước';

  @override
  String get healthUnavailable =>
      'Apple Health không khả dụng trên thiết bị này.';

  @override
  String get healthEmpty => 'Không có bản ghi nào để hiển thị';

  @override
  String get healthHelp =>
      'Kiểm tra quyền truy cập của Denoti trong Sức khỏe → Hồ sơ → Ứng dụng. Bạn vẫn có thể nhập dữ liệu thủ công.';

  @override
  String get healthError => 'Không đọc được dữ liệu. Hãy thử lại.';

  @override
  String get healthCancelled => 'Đã hủy yêu cầu.';

  @override
  String get healthSleepWindow =>
      'Giấc ngủ ban đêm được tính vào ngày bạn thức dậy. Bạn có thể thêm giấc ngủ ngắn riêng.';

  @override
  String get healthOverlap =>
      'Các buổi tập trùng thời gian không được tính vào tổng thời lượng.';

  @override
  String get healthWalking => 'Đi bộ';

  @override
  String get healthRunning => 'Chạy bộ';

  @override
  String get healthCycling => 'Đạp xe';

  @override
  String get healthSwimming => 'Bơi lội';

  @override
  String get healthOtherWorkout => 'Bài tập khác';

  @override
  String get healthTotal => 'Tổng cộng';

  @override
  String get healthPreview => 'Xem trước';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Tập sức mạnh';

  @override
  String get healthHiking => 'Đi bộ đường dài';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Tập ngắt quãng cường độ cao';

  @override
  String get healthElliptical => 'Máy tập elip';

  @override
  String get healthRowing => 'Chèo thuyền';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Thêm vào ngày';

  @override
  String get healthSkip => 'Bỏ qua';

  @override
  String get healthAdded => 'Đã thêm vào ngày';

  @override
  String get healthSkipped => 'Đã bỏ qua';

  @override
  String get healthKeep => 'Giữ mục nhập thủ công';

  @override
  String get healthSeparate => 'Tính riêng';

  @override
  String get healthConflict => 'Đã tính rồi?';

  @override
  String get healthConflictHint =>
      'Nếu đây là buổi tập khác, hãy tính riêng. Mục bạn đã nhập và bộ hẹn giờ sẽ không thay đổi.';

  @override
  String get healthManual => 'Mục nhập thủ công';

  @override
  String get healthReplace => 'Thay thế buổi tập trùng giờ?';

  @override
  String get healthReplaceHint => 'Chỉ buổi tập đã chọn được tính vào tổng.';

  @override
  String get healthShowSport => 'Hiển thị “Tập thể dục” trong “Ngày của tôi”';

  @override
  String get healthClear => 'Xóa lựa chọn buổi tập';

  @override
  String get healthClearHint =>
      'Xóa tất cả lựa chọn đã lưu cho nhật ký này trên iPhone này? Dữ liệu trong ứng dụng Sức khỏe và các mục nhập thủ công sẽ không thay đổi.';

  @override
  String get healthMissing =>
      'Một số buổi tập đã xác nhận không còn khả dụng. Hãy kiểm tra các bản ghi và quyền truy cập trong ứng dụng Sức khỏe.';

  @override
  String get healthClearDay => 'Xóa lựa chọn của ngày này';

  @override
  String get healthClearDayHint =>
      'Xóa lựa chọn buổi tập của ngày này trên iPhone này? Các mục nhập thủ công và dữ liệu trong ứng dụng Sức khỏe sẽ không thay đổi.';

  @override
  String get healthWorkoutHint =>
      'Trên iPhone này, chỉ các buổi tập đã xác nhận mới xuất hiện trong “Tập thể dục”. Dữ liệu sức khỏe của bạn không bao giờ được gửi đến máy chủ.';

  @override
  String get healthFrom => 'Từ ứng dụng Sức khỏe của Apple';

  @override
  String get healthReview => 'Xem lại các buổi tập';

  @override
  String get healthNight => 'Giấc ngủ ban đêm';

  @override
  String get healthNap => 'Giấc ngủ ngắn';

  @override
  String get healthReviewSleep => 'Xem lại giấc ngủ';

  @override
  String get healthSleepHint =>
      'Trên iPhone này, mục “Giấc ngủ” chỉ hiển thị các bản ghi đã xác nhận. Dữ liệu được lưu trên thiết bị này.';

  @override
  String get healthSleepManual =>
      'Bạn đã có mục nhập thủ công. Bạn có thể giữ lại mục này hoặc hiển thị riêng giấc ngủ từ Apple Health. Thời gian sẽ không bị tính hai lần.';

  @override
  String get healthSleepSeparate => 'Hiển thị riêng';

  @override
  String get healthSleepOverlap =>
      'Chọn một nguồn cho mỗi khoảng thời gian ngủ.';

  @override
  String get healthSleepReplace =>
      'Thay nguồn đã chọn cho khoảng thời gian ngủ này?';

  @override
  String get healthShowSleep => 'Hiển thị “Giấc ngủ” trong “Ngày của tôi”';

  @override
  String get healthSleepMissing =>
      'Một số bản ghi giấc ngủ không còn khả dụng. Hãy kiểm tra các bản ghi và quyền truy cập trong ứng dụng Sức khỏe.';

  @override
  String get healthClearSleep => 'Xóa lựa chọn giấc ngủ';

  @override
  String get healthClearSleepDay => 'Xóa lựa chọn giấc ngủ của ngày này';

  @override
  String get healthClearSleepHint =>
      'Xóa lựa chọn giấc ngủ của nhật ký này trên iPhone này? Các mục nhập thủ công và dữ liệu trong ứng dụng Sức khỏe sẽ không thay đổi.';

  @override
  String get healthClearSleepDayHint =>
      'Xóa lựa chọn giấc ngủ của ngày này? Các mục nhập thủ công và dữ liệu trong ứng dụng Sức khỏe sẽ không thay đổi.';

  @override
  String get healthAsNap => 'Đánh dấu là giấc ngủ ngắn';

  @override
  String get healthAsNight => 'Đánh dấu là giấc ngủ ban đêm';
}
