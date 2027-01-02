// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class StringsKo extends Strings {
  StringsKo([String locale = 'ko']) : super(locale);

  @override
  String get welcomeTitle => '무엇이 내 하루를\n더 좋게 만들까요?';

  @override
  String get welcomeJournal => '기분과 메모';

  @override
  String get welcomeJournalDetail => '일, 운동, 인간관계를 각각 평가해 보세요.';

  @override
  String get welcomePlans => '반복 일정';

  @override
  String get welcomePlansDetail => '할 일, 미리 알림, 알람을 설정하세요.';

  @override
  String get welcomeStats => '통계와 달력';

  @override
  String get welcomeStatsDetail => '기분이 더 좋았던 날을 확인하세요.';

  @override
  String get localPhone => '일기는 휴대폰에만 저장돼요';

  @override
  String get localMac => '일기는 Mac에만 저장돼요';

  @override
  String get localDetail => '가입 없이 무료로 이용하세요.';

  @override
  String get sync => '기기 간 동기화';

  @override
  String get syncDetail => '출시 예정 · 월 \$5';

  @override
  String get syncPrivacy => '서버는 암호화된 변경 사항을 전달할 때까지 최대 30일간 보관합니다.';

  @override
  String get syncOnlineOnly =>
      '두 기기가 동시에 온라인 상태여야 해요. 상대 기기에서 수신을 확인할 때까지 변경 사항은 수정한 기기에 남아 있어요.';

  @override
  String get syncConsentRequired => '나중에 변경 사항을 받으려면 다시 동의해 주세요.';

  @override
  String get syncQueueConsent => '지연 전송 켜기';

  @override
  String get syncQueueTerms =>
      '다른 기기가 오프라인이어도 Denoti를 열면 변경 사항을 자동으로 받습니다. 동기화에는 종단 간 암호화가 사용됩니다. 동기화를 끄면 전송과 수신이 중단됩니다. 서버는 이미 받은 변경 사항을 수신 기기에서 저장을 확인하는 즉시 또는 늦어도 30일 후에 삭제합니다.';

  @override
  String get authTitle => '계정';

  @override
  String get authLocal => '로컬 모드';

  @override
  String get authLocalInfo =>
      '로그인하면 같은 계정의 두 기기에서 모두 선택한 카테고리의 기록과 수정 및 삭제 사항이 자동으로 동기화됩니다. 해당 카테고리를 켜면 카운터의 날짜별 값과 작업을 ‘인간관계’에 연결한 정보도 동기화됩니다.';

  @override
  String get authUnavailable => '이 버전에는 아직 로그인이 설정되어 있지 않아요.';

  @override
  String get authSignIn => 'Denoti 비밀번호 없이 로그인';

  @override
  String get authEnter => 'Denoti에 로그인';

  @override
  String authContinueWith(String provider) {
    return '$provider 계정으로 로그인';
  }

  @override
  String get authConnected => '로그인됨';

  @override
  String get authMethods => '로그인 방법';

  @override
  String get authCode => '일회용 코드';

  @override
  String get authCodeHint =>
      '브라우저의 Denoti 페이지에서 12자리 코드를 복사해 2분 안에 여기에 붙여넣으세요.';

  @override
  String get authCodeInvalid => '코드가 올바르지 않거나 만료됐어요. 다시 로그인하세요.';

  @override
  String get authLink => '로그인 방법 추가';

  @override
  String get authConfirmLink => '현재 프로필에 이 로그인 방법을 추가할까요? 본인 계정만 사용하세요.';

  @override
  String get authConflict => '이미 다른 프로필에 연결되었거나 현재 프로필에 추가된 로그인 방법이에요.';

  @override
  String get authError => '로그인하지 못했어요. 다시 시도하세요.';

  @override
  String get authSignOut => '로그아웃';

  @override
  String get authSessionEnded => '세션이 종료되었어요. 다시 로그인하세요.';

  @override
  String get authSignOutError => '서버에서 세션을 종료하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get trustTitle => '신뢰할 수 있는 기기';

  @override
  String get trustStart => '다시 연결';

  @override
  String get trustHere => '이 기기';

  @override
  String get trustReady => '신뢰하는 기기';

  @override
  String get trustRefresh => '목록 새로 고침';

  @override
  String get trustRevoke => '접근 권한 취소';

  @override
  String get trustRevokeHint =>
      '해당 기기에서 로그아웃됩니다. 로컬 기록은 유지됩니다. 다시 연결하려면 해당 기기에서 다시 로그인하세요.';

  @override
  String get trustReset => '기기 키 변경';

  @override
  String get trustResetHint => '현재 키가 삭제되고 세션이 종료돼요. 새 키를 만들려면 다시 로그인하세요.';

  @override
  String get trustDelete => '프로필 삭제';

  @override
  String get trustDeleteHint =>
      '프로필과 로그인 방법, 모든 기기의 세션이 영구적으로 삭제돼요. 기기에 저장된 일기는 그대로 유지돼요.';

  @override
  String get trustError => '접근 권한을 확인하지 못했어요. 목록을 새로 고친 후 다시 시도하세요.';

  @override
  String get trustUnlock => '키체인 접근 허용';

  @override
  String get trustUnlockHint =>
      '로그인 상태를 복원하려면 Denoti가 macOS 키체인에 저장된 세션을 읽도록 허용하세요. 암호는 시스템 대화상자에서만 입력하세요.';

  @override
  String get syncAwaitingPair => '다른 기기에서 같은 계정으로 로그인하면 동기화가 자동으로 시작됩니다.';

  @override
  String get syncUpdateDevice => '다른 기기에서 Denoti를 업데이트하고 실행하세요.';

  @override
  String get trustVaultError => '보안 저장소를 사용할 수 없어요. 기기 잠금을 해제하고 다시 시도하세요.';

  @override
  String get trustSignOutHint => '로그아웃하면 이 기기의 키가 삭제돼요. 기기에 저장된 일기는 그대로 유지돼요.';

  @override
  String get syncConflicts => '서로 충돌하는 변경 사항';

  @override
  String get syncConflictHint => '유지할 버전을 선택하세요. 다른 항목은 바뀌지 않아요.';

  @override
  String get syncNoConflicts => '모든 충돌이 해결됐어요.';

  @override
  String get syncQueue => '전송 대기 중';

  @override
  String get syncToSend => '전송 대기 중';

  @override
  String get syncOnServer => '서버에 있음';

  @override
  String get syncNeedsChoice => '선택 필요';

  @override
  String get syncCompare => '버전 비교';

  @override
  String get syncDecideLater => '나중에 결정';

  @override
  String get syncOtherDevice => '다른 기기';

  @override
  String get syncMergeManually => '직접 병합';

  @override
  String get syncKeepBoth => '둘 다 유지';

  @override
  String get syncPreview => '미리보기';

  @override
  String get syncOriginal => '원본';

  @override
  String get syncCopy => '사본';

  @override
  String get syncLinks => '연결';

  @override
  String get syncNoLinks => '연결 없음';

  @override
  String get syncChoose => '이 버전 유지';

  @override
  String get syncRemoved => '기록 삭제';

  @override
  String get syncKeep => '기록 유지';

  @override
  String get syncCleared => '입력란 비우기';

  @override
  String get syncLocalVersion => '이 기기에서';

  @override
  String get syncStale => '기록이 변경됐어요. 각 버전을 다시 확인하세요.';

  @override
  String get syncAreaName => '영역 이름';

  @override
  String get syncAreaIcon => '영역 아이콘';

  @override
  String get syncAreaQuestion => '영역 질문';

  @override
  String get syncCounterValue => '날짜별 카운터 값';

  @override
  String get syncRelationshipLink => '작업과 ‘인간관계’ 연결';

  @override
  String get syncEntry => '기록';

  @override
  String get syncQueueHint =>
      '모든 수신 기기가 저장을 확인할 때까지 변경 사항이 이 기기의 대기열에 남습니다. 지연 전송이 켜져 있으면 서버는 암호화된 변경 사항을 최대 30일간 보관합니다.';

  @override
  String get syncStart => '동기화 켜기';

  @override
  String get syncScope =>
      '인증된 두 기기에서 모두 켠 카테고리의 기존 기록과 새 기록, 수정 및 삭제 사항만 동기화됩니다. 선택에 따라 카운터 설정과 날짜별 값, 작업과 ‘인간관계’의 연결 정보도 포함됩니다.';

  @override
  String get syncCategories => '동기화할 카테고리';

  @override
  String get syncCategoriesHint =>
      '이 선택은 이 기기에만 적용됩니다. 두 기기에서 모두 켠 카테고리의 기존 기록과 새 기록, 수정 및 삭제 사항만 동기화됩니다. 카테고리를 끄면 해당 카테고리가 필요한 다른 카테고리도 함께 꺼집니다. 기기의 데이터는 그대로 유지됩니다. 첨부 파일 동기화는 별도로 켜세요.';

  @override
  String syncRequires(String categories) {
    return '먼저 ‘$categories’ 항목을 켜세요';
  }

  @override
  String get syncCatDay => '오늘의 기분과 글';

  @override
  String get syncCatAreas => '영역, 입력 항목 및 순서';

  @override
  String get syncCatEntries => '영역별 기록과 평가';

  @override
  String get syncCatPlans => '작업, 반복 및 하위 작업';

  @override
  String get syncCatNotes => '메모와 연결 정보';

  @override
  String get syncCatTimers => '타이머';

  @override
  String get syncCatGoals => '목표와 보상';

  @override
  String get syncCatReminders => '미리 알림과 사전 알림';

  @override
  String get syncCatAlarms => '알람';

  @override
  String get syncCatCounter => '카운터와 날짜별 값';

  @override
  String get syncCatRelationships => '작업과 ‘인간관계’ 연결';

  @override
  String get syncCatRules => '앱 사용 시간 제한 규칙';

  @override
  String get syncCatPreferences => '언어, 테마 및 통계 카드';

  @override
  String get syncAttachments => '음성 메모와 그림';

  @override
  String get syncAttachmentsHint => '호환되는 두 기기에서 각각 켜 주세요.';

  @override
  String get syncAttachmentsConsent =>
      '인증한 기기 간에 이전 기록을 포함해 저장된 모든 날짜의 음성 메모와 그림을 동기화해요. 수정과 삭제도 반영돼요. 초안과 5 MiB를 초과하는 파일은 이 기기에만 남아요. 동기화를 꺼도 저장된 사본은 유지돼요.';

  @override
  String get syncAttachmentsLarge => '5 MiB를 초과하는 로컬 파일';

  @override
  String get syncAttachmentKeep => '첨부 파일 유지';

  @override
  String get syncExcluded =>
      '‘인간관계’ 영역의 메모와 기타 기록, 생리 주기 데이터, 초안, 건강 데이터와 보안 설정은 이 기기에만 남아요. 음성 메모와 그림은 별도 동의가 필요해요.';

  @override
  String get syncWaiting => '동기화 대기 중';

  @override
  String get syncSending => '변경 사항 전송 중…';

  @override
  String get syncOnline => '연결됨';

  @override
  String get syncRetrying => '자동으로 다시 시도합니다';

  @override
  String get syncLastExchange => '마지막 동기화 성공 시각';

  @override
  String get syncNever => '아직 동기화한 적 없음';

  @override
  String get syncQueued => '이 중 서버에 있는 항목';

  @override
  String get syncExpires => '가장 가까운 보관 기한';

  @override
  String get syncNoPackets => '대기열이 비어 있음';

  @override
  String get syncRecovering => '다시 대조하는 중';

  @override
  String get syncFailed => '동기화 실패';

  @override
  String get syncConnectionError => '인터넷 연결과 서버 상태를 확인하세요.';

  @override
  String get syncLocalError => '이 기기에서 변경 사항을 준비할 수 없습니다.';

  @override
  String get syncNow => '지금 동기화';

  @override
  String get syncServerMissing => '이 빌드에는 동기화 서버가 설정되어 있지 않습니다.';

  @override
  String get syncNeedsPeer => '다른 기기 대기 중';

  @override
  String get syncWaitingDelivery => '수신 확인 대기 중';

  @override
  String get syncReconcileHint => '보관 기간이 지났습니다. Denoti가 최신 변경 사항을 다시 전송합니다.';

  @override
  String get supportTitle => '고객 지원';

  @override
  String get supportWrite => '문의하기';

  @override
  String get supportIntro => 'Denoti 팀이 비공개 Telegram 채팅으로 문의를 받아요.';

  @override
  String get supportTopic => '유형';

  @override
  String get supportBug => '오류';

  @override
  String get supportIdea => '아이디어';

  @override
  String get supportQuestion => '질문';

  @override
  String get supportMessage => '메시지';

  @override
  String get supportHint => '어떤 문제가 있었나요? 개선할 점도 알려 주세요.';

  @override
  String get supportContact => '답변받을 연락처';

  @override
  String get supportContactHint => '이메일 또는 @username';

  @override
  String get supportNoContact => '연락처가 없으면 답변을 드릴 수 없어요.';

  @override
  String get supportInvalidContact =>
      '유효한 이메일 주소나 @username 형식의 Telegram 사용자 이름을 입력하세요.';

  @override
  String get supportDevice => '플랫폼 및 앱 버전 포함';

  @override
  String get supportPrivacyTitle => '전송되는 정보';

  @override
  String get supportScreenshotAdd => '스크린샷 추가';

  @override
  String get supportScreenshot => '스크린샷';

  @override
  String get supportScreenshotPreview => '스크린샷 보기';

  @override
  String get supportScreenshotRemove => '스크린샷 삭제';

  @override
  String get supportScreenshotError => '이미지를 열 수 없어요. 다른 이미지를 선택해 주세요.';

  @override
  String supportScreenshotLimit(int limit) {
    return '스크린샷을 첨부하면 최대 $limit자까지 보낼 수 있어요. 글을 줄이거나 스크린샷을 삭제해 주세요.';
  }

  @override
  String get supportPrivacy =>
      '직접 선택한 스크린샷만 첨부돼요. 비밀번호와 접근 코드를 가려 주세요. 일기와 오류 로그는 자동으로 추가되지 않아요.';

  @override
  String get supportSend => '보내기';

  @override
  String get supportSending => '보내는 중…';

  @override
  String get supportSent => '문의가 전달됐어요';

  @override
  String get supportThanks => 'Denoti 개선에 도움을 주셔서 감사합니다!';

  @override
  String get supportNew => '새 문의';

  @override
  String get supportOffline => '네트워크 연결 없음';

  @override
  String get supportDraftSaved => '이 기기에 초안을 저장했어요.';

  @override
  String get supportDraftError => '이 기기에 초안을 저장하지 못했어요.';

  @override
  String get supportUnknown => '확인 대기 중';

  @override
  String get supportUnknownDetail =>
      '아직 문의가 전달됐는지 확인되지 않았어요. 중복 전송을 방지하려면 상태를 확인하세요.';

  @override
  String get supportCheck => '상태 확인';

  @override
  String get supportLimited => '요청이 너무 많아요. 1분 후 다시 시도하세요.';

  @override
  String get supportDailyLimit =>
      '이 네트워크에서는 24시간 동안 문의를 최대 5건까지 보낼 수 있어요. 나중에 다시 시도해 주세요.';

  @override
  String get supportUnavailable => '전송하지 못했어요. 나중에 다시 시도하세요.';

  @override
  String get supportInvalid => '메시지와 연락처를 확인하세요.';

  @override
  String get supportRetry => '다시 보내기';

  @override
  String get supportNumber => '문의 번호';

  @override
  String get supportReply => '알려 주신 연락처로 답변드릴게요.';

  @override
  String get supportTeam => 'Denoti 팀';

  @override
  String get supportExplain => '문제나 아이디어를 알려 주세요. 구독 없이도 문의할 수 있어요.';

  @override
  String get supportRequired => '필수';

  @override
  String get supportSyncTitle => '변경 사항이 보이지 않는다면';

  @override
  String get supportSyncOnline => '두 기기를 모두 인터넷에 연결하고 각 기기에서 Denoti를 여세요.';

  @override
  String get supportSyncAccount => '두 기기에서 같은 Denoti 프로필을 사용 중인지 확인하세요.';

  @override
  String get supportSyncTrust =>
      '두 기기가 모두 신뢰하는 기기로 등록되어 있고 필요한 데이터의 동기화가 켜져 있는지 확인하세요.';

  @override
  String get supportMine => '내 문의';

  @override
  String get supportNotProvided => '미입력';

  @override
  String get supportCheckInfo => '상태를 확인해도 새 문의가 생성되지 않아요.';

  @override
  String get supportChecking => '확인 중…';

  @override
  String get analyticsTitle => '기술 분석';

  @override
  String get analyticsLocal => 'Denoti는 이 기기에서 일기 통계를 계산합니다.';

  @override
  String get analyticsReport =>
      '동의하면 Denoti 동기화 서버에 앱 버전, 플랫폼, 동기화 결과 유형만 전송됩니다. 보고서에 일기 내용이나 식별자는 포함되지 않습니다.';

  @override
  String get analyticsRetention =>
      '서버는 메모리에 집계된 건수만 보관하며 매일 00:00 UTC에 초기화합니다.';

  @override
  String get analyticsToggle => '기술 보고서 보내기';

  @override
  String get analyticsChoice => '언제든지 여기에서 보고서를 끌 수 있습니다. 동기화는 계속 작동합니다.';

  @override
  String get analyticsUnavailable => '이 버전에는 동기화 서버가 설정되지 않아 보고서를 보내지 않습니다.';

  @override
  String get planColor => '작업 색상';

  @override
  String get colorAuto => '자동';

  @override
  String get colorAccent => '강조색';

  @override
  String get colorLavender => '라벤더';

  @override
  String get colorBlue => '파란색';

  @override
  String get colorMint => '민트';

  @override
  String get colorGold => '금색';

  @override
  String get colorPink => '분홍색';

  @override
  String get backupTitle => '암호화된 백업';

  @override
  String get backupAutomatic => '자동 백업';

  @override
  String get backupAutomaticHint =>
      '마지막으로 변경한 지 5분 후에 Denoti가 이 기기에 별도의 백업을 저장해요.';

  @override
  String get backupAutomaticUnlock =>
      '수동 백업을 만들거나 확인하면 Denoti가 이 기기의 키체인에 키를 저장해요.';

  @override
  String get backupAutomaticActive => '앱 잠금을 해제하거나 앱을 다시 시작하면 백업이 자동으로 재개돼요.';

  @override
  String get backupAutomaticKeyError =>
      '키체인의 백업 키에 접근할 수 없어요. 수동 백업을 다시 확인해 주세요.';

  @override
  String get backupAutomaticKeyRemovalError =>
      '자동 백업이 꺼져 있습니다. 저장된 키를 삭제하려면 키체인 잠금을 해제하세요.';

  @override
  String get backupAutomaticKeyPending => '키체인 확인 중…';

  @override
  String get backupAutomaticFailed => '자동 백업을 업데이트하지 못했어요.';

  @override
  String get backupAutomaticExport => '자동 백업 저장…';

  @override
  String get backupAutomaticLatest => '이 기기의 마지막 백업';

  @override
  String get backupFolderLatest => '폴더에 마지막으로 저장한 시간';

  @override
  String get backupTimeUnknown => '아직 데이터가 없습니다';

  @override
  String get backupFolder => '추가 백업 폴더';

  @override
  String get backupFolderHint =>
      '이 기기나 iCloud Drive에서 선택한 폴더에 이 기기의 암호화된 백업을 최근 7개까지 보관합니다.';

  @override
  String get backupFolderChoose => '폴더 선택…';

  @override
  String get backupFolderChange => '폴더 변경…';

  @override
  String get backupFolderRemove => '이 폴더 사용 중지';

  @override
  String get backupFolderError => '이 폴더를 사용할 수 없습니다. 권한을 확인하거나 다른 폴더를 선택하세요.';

  @override
  String get backupFolderWriteError => '로컬 사본은 안전합니다. 추가 사본을 저장하지 못했습니다.';

  @override
  String get backupFolderLocal => '이 기기에만';

  @override
  String get backupAutomaticReadError => '설정을 불러오지 못했어요.';

  @override
  String get backupAutomaticError => '설정을 저장하지 못했어요. 다시 시도하세요.';

  @override
  String get backupIntro =>
      '백업에는 일기, 음성 메모와 그림이 포함돼요. 로그인하지 않고도 백업을 만들고 확인할 수 있어요.';

  @override
  String get backupPasswordHint =>
      '12자 이상의 별도 비밀번호를 사용하세요. Denoti에서 비밀번호를 복구할 수 없으니 안전한 곳에 보관하세요.';

  @override
  String get backupCreate => '생성 및 확인';

  @override
  String get backupReplace => '백업 교체';

  @override
  String get backupReplacePrompt => '새 백업을 정상적으로 확인한 뒤 기존 백업을 교체할까요?';

  @override
  String get backupVerify => '복원 가능 여부 확인';

  @override
  String get backupSuccess => '복원할 수 있음을 확인했어요. 일기 내용은 변경되지 않았어요.';

  @override
  String get backupCreateError => '백업을 만들고 확인하지 못했어요. 남은 저장 공간을 확인하고 다시 시도하세요.';

  @override
  String get backupVerifyError => '비밀번호를 확인하세요. 백업이 손상되었거나 사용할 수 없는 상태일 수 있어요.';

  @override
  String get backupReadError => '백업이 있는지 확인하지 못했어요.';

  @override
  String get backupTooLarge => '일기 용량이 너무 커서 이 기기에 백업을 만들 수 없어요.';

  @override
  String get backupExport => '파일 저장…';

  @override
  String get backupExportHint =>
      '파일에는 백업을 만들 당시의 데이터가 저장돼요. 파일을 열려면 해당 백업의 비밀번호가 필요해요.';

  @override
  String get backupExportSuccess => '암호화된 파일을 저장했어요.';

  @override
  String get backupExportError => '파일을 저장할 수 없어요. 여유 공간을 확인하거나 다른 폴더를 선택하세요.';

  @override
  String get backupExportStale =>
      '이 기기의 백업이 변경되었거나 사용할 수 없어요. 새로고침하고 다시 시도하세요.';

  @override
  String get backupImport => '파일에서 복원…';

  @override
  String get backupImportHint =>
      '선택한 백업의 비밀번호를 입력하세요. 일기 내용을 변경하지 않고 백업을 확인할 수 있어요.';

  @override
  String get backupImportCheck => '파일 확인';

  @override
  String get backupImportPreview => '미리보기';

  @override
  String get backupImportDate => '파일 수정일';

  @override
  String get backupImportAttachments => '첨부 파일';

  @override
  String get backupImportWarning =>
      '복원하면 현재 일기가 백업의 데이터로 대체돼요. 백업에 포함되지 않은 변경 사항은 모두 사라져요.';

  @override
  String get backupImportReadError =>
      '파일을 열 수 없어요. 접근할 수 있는 .denoti 형식의 백업을 선택하세요.';

  @override
  String get backupImportIncompatible =>
      '이 버전의 Denoti에서는 이 백업의 형식 또는 데이터 구조를 지원하지 않아요.';

  @override
  String get backupImportTooLarge => '파일이 백업의 최대 허용 크기를 초과했어요.';

  @override
  String get backupRestore => '일기 복원…';

  @override
  String get backupRestoreConfirm => '일기 교체';

  @override
  String get backupRestoreHint =>
      '일기 교체를 확인하려면 이 백업의 비밀번호를 다시 입력하세요. 이 기기에서 동기화가 꺼져요. 오류가 발생해도 현재 데이터는 유지돼요.';

  @override
  String get backupRestoreProgress => '일기 복원 중…';

  @override
  String get backupRestoreSuccess => '일기를 복원했어요. 이 기기에서 동기화가 꺼졌어요.';

  @override
  String get backupRestoreError => '일기를 복원하지 못했어요. 현재 데이터는 그대로 유지돼요.';

  @override
  String get backupRestorePasswordError => '백업 비밀번호가 올바르지 않아요. 다시 시도하세요.';

  @override
  String get backupRestoreWarning =>
      '아직 보내지 않은 변경 사항은 전송 대기열에서 삭제돼요. 동기화를 다시 켤 때까지 복원한 일기는 이 기기에만 남아요.';

  @override
  String get backupRestoreAlarms => '복원된 알람은 일시 정지돼요.';

  @override
  String get start => '시작하기';

  @override
  String get storage => '데이터 저장';

  @override
  String get close => '닫기';

  @override
  String get macFree => 'Mac에 저장 · 무료';

  @override
  String get phoneFree => '휴대폰에 저장 · 무료';

  @override
  String get offline => '오프라인에서도 쓸 수 있어요. 일기는 이 기기에 저장돼요.';

  @override
  String get comingPrice => '출시 예정 · 월 \$5';

  @override
  String get planDetails => '여러 기기에서 일기를 동기화할 때만 구독이 필요해요.';

  @override
  String get goJournal => '일기 열기';

  @override
  String get day => '하루';

  @override
  String get calendar => '달력';

  @override
  String get plans => '계획';

  @override
  String get tasks => '할 일';

  @override
  String get reminders => '미리 알림';

  @override
  String get alarms => '알람';

  @override
  String get alarm => '알람';

  @override
  String get alarmAdd => '알람 추가';

  @override
  String get alarmNew => '새 알람';

  @override
  String get alarmEdit => '알람 편집';

  @override
  String get alarmDelete => '알람 삭제';

  @override
  String get alarmRemoveHint => '이 알람을 삭제하면 미뤄 둔 알람도 취소돼요.';

  @override
  String get alarmName => '알람 이름';

  @override
  String get alarmWake => '기상';

  @override
  String get alarmNext => '다음 알람';

  @override
  String get alarmEmpty => '아직 알람이 없어요';

  @override
  String get alarmNoNext => '예정된 알람이 없어요';

  @override
  String get alarmSnooze => '10분 후 다시 알림';

  @override
  String get alarmStop => '정지';

  @override
  String get alarmSnoozed => '다시 알림 대기 중';

  @override
  String get alarmRinging => '시간이 됐어요';

  @override
  String get alarmTest => '소리 미리 듣기';

  @override
  String get alarmPermission => '알람 허용';

  @override
  String get alarmDenied => '시스템 설정에서 알람이 꺼져 있어요. 일정은 저장됐어요.';

  @override
  String get alarmFallback =>
      '이 기기에서는 일반 미리 알림만 사용할 수 있어요. 알림 소리는 알림 및 집중 모드 설정에 따라 달라져요.';

  @override
  String get alarmLimit => '일부 알람을 예약하지 못했어요. 사용하지 않는 알람을 끄거나 예약 기간을 줄여 주세요.';

  @override
  String get alarmPast => '현재보다 늦은 시간을 선택하거나 반복 설정을 변경해 주세요.';

  @override
  String get alarmDevice => '알람이 울릴 기기';

  @override
  String get alarmDeviceHint => '선택한 기기에서 Denoti를 열어 일정을 받고 알람을 허용하세요.';

  @override
  String get alarmSignal => '알람 시간';

  @override
  String get alarmEnabled => '켜짐';

  @override
  String get alarmDisabled => '꺼짐';

  @override
  String get alarmUnavailable => '알람을 설정하지 못했어요. 권한을 확인하고 다시 시도해 주세요.';

  @override
  String get alarmHorizon =>
      '복잡한 일정의 경우 Denoti는 가까운 알람부터 미리 예약해요. 다음 알람을 예약하려면 주기적으로 앱을 열어 주세요.';

  @override
  String get alarmUsage => 'Denoti는 화면이 잠겨 있어도 설정한 시간에 알람을 울려요.';

  @override
  String get alarmPreview => '미리 보기';

  @override
  String get alarmCancelSnooze => '다시 알림 취소';

  @override
  String get alarmCheck => '알람 미리 보기';

  @override
  String get alarmMacNotice =>
      'Mac에서는 알림을 사용해요. 소리는 알림 및 집중 모드 설정에 따라 달라져요. Mac이 잠자기 상태일 때는 소리가 나지 않을 수 있어요.';

  @override
  String get alarmHaptics => '진동';

  @override
  String get alarmHapticsSystem => 'iOS 설정에 따름';

  @override
  String get alarmTrial => '테스트 알람';

  @override
  String get alarmTrialAction => '테스트 알람 예약';

  @override
  String get alarmTrialHint => '저장하면 실제 알람이 한 번 예약돼요. 무음 모드에서도 울릴 수 있어요.';

  @override
  String get alarmTrialFallback => '저장하면 테스트 알림이 한 번 예약돼요.';

  @override
  String get alarmSoundFallback => '이 소리를 사용할 수 없어 대신 시스템 알림음이 울려요.';

  @override
  String get newReminder => '새 미리 알림';

  @override
  String get editReminder => '미리 알림 편집';

  @override
  String get addReminder => '미리 알림 추가';

  @override
  String get createReminder => '미리 알림 만들기';

  @override
  String get deleteReminder => '미리 알림 삭제';

  @override
  String get deleteReminderHint => '이 미리 알림과 앞으로 예정된 관련 알림이 모두 삭제돼요.';

  @override
  String get reminderText => '미리 알림 내용';

  @override
  String get reminderPlaceholder => '예를 들어 화분에 물 주기';

  @override
  String get reminderTimes => '알림 시간';

  @override
  String get reminderTimeHint => '하루 최대 3번까지 설정할 수 있어요. 알림이 울릴 때마다 1회로 계산해요.';

  @override
  String get addTime => '시간 추가';

  @override
  String get removeTime => '시간 삭제';

  @override
  String get duplicateTime => '이미 선택한 시간이에요';

  @override
  String get noReminderTimes => '모든 알림 시간이 지났어요. 시간이나 날짜를 바꿔 주세요.';

  @override
  String get activeReminders => '활성';

  @override
  String get taskReminders => '할 일 미리 알림';

  @override
  String get noReminders => '아직 미리 알림이 없어요';

  @override
  String get noRemindersHint => '알림을 받고 싶은 날짜와 시간을 선택해 주세요.';

  @override
  String get pauseReminder => '일시 정지';

  @override
  String get resumeReminder => '재개';

  @override
  String get paused => '일시 정지됨';

  @override
  String get active => '활성';

  @override
  String get ended => '종료됨';

  @override
  String get nextAlert => '다음 알림';

  @override
  String get alertSound => '소리';

  @override
  String get alertSounds => '알림음';

  @override
  String get alerts => '알림';

  @override
  String get alertOff => '알림 없음';

  @override
  String get alertAtStart => '시작할 때';

  @override
  String get alertBefore => '시작 전';

  @override
  String get alertDenied => '알림이 꺼져 있어요. 시스템 설정에서 알림을 허용해 주세요.';

  @override
  String get alertFailed => '알림을 업데이트하지 못했어요. 다시 시도해 주세요.';

  @override
  String get enableAlerts => '알림 켜기';

  @override
  String get alertEnabled => '알림 허용됨';

  @override
  String get alertHorizon =>
      'Denoti는 곧 다가올 알림을 최대 60개까지 예약해요. 앱을 열면 일정이 업데이트돼요.';

  @override
  String get soundSystem => '시스템 알림음';

  @override
  String get soundSilent => '무음';

  @override
  String get soundInherit => '기본값';

  @override
  String get soundDew => '물방울';

  @override
  String get soundOrbit => '부드러운 선율';

  @override
  String get soundChime => '종소리';

  @override
  String get soundTide => '밀물';

  @override
  String get soundAdd => '소리 가져오기';

  @override
  String get soundBuiltIn => '기본 제공 소리';

  @override
  String get soundCustom => '내 소리';

  @override
  String get soundPreview => '미리 듣기';

  @override
  String get soundRemove => '소리 삭제';

  @override
  String get soundRemoveHint => '이 소리를 사용하는 항목은 기본 설정으로 돌아가요.';

  @override
  String get soundInvalid => '소리를 열 수 없어요. 다른 오디오 파일을 선택해 주세요.';

  @override
  String get soundLimit => '30초 미만의 오디오 파일을 선택해 주세요.';

  @override
  String get soundGroups => '알림 유형';

  @override
  String get soundAreaHint =>
      '영역별 알림음이 그룹 알림음보다 우선해요. 미리 알림마다 소리를 따로 선택할 수도 있어요.';

  @override
  String get soundImportHint => '오디오는 30초 미만이어야 해요. 파일은 이 기기에 저장돼요.';

  @override
  String get reminderLabel => '미리 알림';

  @override
  String get planAdd => '할 일 추가';

  @override
  String get planNew => '새 할 일';

  @override
  String get planCreate => '할 일 만들기';

  @override
  String get planNameHint => '예를 들어 강변 산책하기';

  @override
  String get planEdit => '할 일 편집';

  @override
  String get planRemove => '할 일 삭제';

  @override
  String get planRemoveConfirm => '이 할 일을 삭제할까요?';

  @override
  String get planOnlyThis => '이번만';

  @override
  String get planFollowing => '이번과 이후 모두';

  @override
  String get planOnce => '한 번만';

  @override
  String get planDaily => '매일';

  @override
  String get planWeekly => '요일 선택';

  @override
  String get planWeekdays => '평일';

  @override
  String get planRepeat => '반복';

  @override
  String get planChooseDays => '요일을 하나 이상 선택해 주세요';

  @override
  String get planNoArea => '영역 없음';

  @override
  String get planDate => '날짜';

  @override
  String get planTime => '시간';

  @override
  String get planPending => '예정';

  @override
  String get planCompleted => '완료';

  @override
  String get planEmpty => '이날은 할 일이 없어요';

  @override
  String get planNext => '다음 반복일';

  @override
  String get planPrevWeek => '이전 주';

  @override
  String get planNextWeek => '다음 주';

  @override
  String get planError => '변경 사항을 저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get planUndo => '완료 취소';

  @override
  String get planCheck => '완료로 표시';

  @override
  String get planAllDone => '할 일을 모두 마쳤어요';

  @override
  String get planOnceHint => '완료하면 이 할 일은 반복되지 않아요.';

  @override
  String get planDailyHint => '이 할 일은 매일 표시돼요.';

  @override
  String get planScope => '어디까지 변경할까요?';

  @override
  String get planSeriesHint => '이전 날짜의 할 일은 그대로 유지돼요.';

  @override
  String get repeatNone => '반복 안 함';

  @override
  String get repeatWeekends => '주말';

  @override
  String get repeatWeekly => '매주';

  @override
  String get repeatMonthly => '매월';

  @override
  String get repeatYearly => '매년';

  @override
  String get repeatCustom => '사용자 지정 일정';

  @override
  String get repeatCustomHint => '반복 간격, 요일 또는 날짜 선택';

  @override
  String get repeatApply => '적용';

  @override
  String get repeatEnd => '종료 조건';

  @override
  String get repeatNever => '없음';

  @override
  String get repeatUnlimited => '종료일 없음';

  @override
  String get repeatUntil => '날짜 지정';

  @override
  String get repeatCount => '횟수 지정';

  @override
  String get repeatCountHint => '반복할 때마다 한 번씩 계산해요.';

  @override
  String get repeatInclusive => '이 날짜 포함';

  @override
  String get repeatEndTitle => '언제 반복을 종료할까요?';

  @override
  String get repeatDays => '일';

  @override
  String get repeatWeeks => '주';

  @override
  String get repeatMonths => '개월';

  @override
  String get repeatYears => '년';

  @override
  String get repeatDayUnit => '일';

  @override
  String get repeatWeekUnit => '주';

  @override
  String get repeatMonthUnit => '개월';

  @override
  String get repeatYearUnit => '년';

  @override
  String get repeatEvery => '반복 간격';

  @override
  String get repeatOnDays => '요일';

  @override
  String get repeatByDate => '날짜로 지정';

  @override
  String get repeatByWeekday => '요일로 지정';

  @override
  String get repeatOrdinal => '몇 번째 주';

  @override
  String get repeatFirst => '첫 번째';

  @override
  String get repeatSecond => '두 번째';

  @override
  String get repeatThird => '세 번째';

  @override
  String get repeatFourth => '네 번째';

  @override
  String get repeatLast => '마지막';

  @override
  String get repeatDayOfMonth => '매월 반복할 날';

  @override
  String get repeatSchedule => '일정';

  @override
  String get repeatNoDates => '이 일정에 맞는 날짜가 없어요. 반복 규칙이나 종료일을 변경해 주세요.';

  @override
  String get repeatMonday => '한 주는 월요일에 시작해요.';

  @override
  String get repeatUpcoming => '다가오는 일정';

  @override
  String get repeatShortMonth =>
      '선택한 날짜가 없는 달에는 말일에 할 일이 예정돼요. 이후에도 처음 선택한 날짜를 기준으로 반복해요.';

  @override
  String repeatEveryDays(String value) {
    return '$value일마다';
  }

  @override
  String repeatEveryWeeks(String value) {
    return '$value주마다';
  }

  @override
  String repeatEveryMonths(String value) {
    return '$value개월마다';
  }

  @override
  String repeatEveryYears(String value) {
    return '$value년마다';
  }

  @override
  String repeatOnDate(String value) {
    return '$value일';
  }

  @override
  String repeatUpTo(String value) {
    return '$value까지(당일 포함)';
  }

  @override
  String repeatAfter(String value) {
    return '$value회 후 종료';
  }

  @override
  String get stats => '통계';

  @override
  String get apps => '앱';

  @override
  String get usageDevices => '기기별';

  @override
  String get usagePhone => '휴대폰';

  @override
  String get usageComputer => '컴퓨터';

  @override
  String get usageSum => '모든 기기의 총 사용 시간';

  @override
  String get usageSumHint =>
      '여러 기기를 동시에 사용하면 각 기기의 시간이 따로 합산돼요. 제한은 기기별로 적용돼요.';

  @override
  String get usageShare => '하루 총 사용 시간 공유';

  @override
  String get usageShareHint =>
      '하루 총 사용 시간과 기기 종류만 공유하고 앱 이름은 공유하지 않아요. 공유를 끄면 다음 동기화 때 합계가 삭제돼요.';

  @override
  String get usageManual => '하루 총 사용 시간 입력';

  @override
  String get usageManualSource => '직접 입력';

  @override
  String get usageAppleHint =>
      'Apple은 시스템 리포트에서만 스크린 타임을 보여 줘요. 컴퓨터에서 iPhone 사용 시간을 보려면 하루 총 사용 시간을 직접 입력하세요.';

  @override
  String get usageWaiting => '두 기기에서 모두 하루 총 사용 시간 공유를 켜세요.';

  @override
  String get usageNoSource => '이 기기에서 해당 기간의 데이터를 보내지 않았어요.';

  @override
  String get usageUpdated => '업데이트됨';

  @override
  String get usageInvalid => '0시간에서 24시간 사이로 입력하세요.';

  @override
  String get usageNotConnected => '공유하려면 두 기기에서 모두 Denoti 동기화를 켜세요.';

  @override
  String get usageUpgrade => '서버와 두 기기가 모두 총 사용 시간 공유를 지원해야 해요.';

  @override
  String get usagePartial => '데이터가 있는 날만 포함돼요.';

  @override
  String get usageClear => '하루 총 사용 시간 삭제';

  @override
  String get usageDeviceLocal => '이 기기';

  @override
  String get usageAutomatic => '자동';

  @override
  String get usageOff => '시간 기록이 꺼져 있어요';

  @override
  String get appTimeTitle => '앱 사용 시간';

  @override
  String get appTimeEmpty => '이 기간의 데이터가 아직 없어요';

  @override
  String get appTimeUnavailable => '이 버전에서는 자동 기록을 사용할 수 없어요.';

  @override
  String get appTimePermission => '사용 시간 기록을 허용할까요?';

  @override
  String get appTimeConsent =>
      'Denoti가 스크린 타임에 접근하도록 허용해 주세요. 시스템 설정에서 권한을 취소할 수 있어요.';

  @override
  String get appTimeAndroidConsent =>
      'Android 설정에서 Denoti가 사용 통계에 접근하도록 허용해 주세요. 앱별 데이터는 이 기기에만 저장돼요. 하루 총 사용 시간은 동의한 경우에만 공유돼요.';

  @override
  String get appTimeAndroidSettings => '설정 열기';

  @override
  String get appTimeAndroidAlerts =>
      '앱을 계속 사용할 수 있어요. Android 알림은 늦게 도착할 수 있어요.';

  @override
  String get appTimeAndroidTask =>
      '보고서에는 앱을 사용한 시간이 모두 포함돼요. 할 일 타이머는 별도로 작동해요.';

  @override
  String get appTimeAllow => '접근 허용';

  @override
  String get appTimeDenied => '스크린 타임 접근이 꺼져 있어요. 시스템 설정을 확인해 주세요.';

  @override
  String get appTimeCheck => '접근 권한 확인';

  @override
  String get appTimeAppleGuide =>
      '설정에서 스크린 타임을 열고 앱 및 웹 사이트 활동을 켜세요. Denoti를 닫아도 시스템에서 사용 시간을 기록합니다.';

  @override
  String get appTimePrivacy => 'Denoti는 화면의 내용을 읽지 않아요.';

  @override
  String get appTimeTracking => '사용 시간 기록';

  @override
  String get appTimeTrackingHint =>
      '이 기능을 켜면 Denoti가 실행되는 동안 현재 사용 중인 앱의 사용 시간을 기록해요. 앱별 데이터는 이 기기에만 저장돼요. 하루 총 사용 시간은 동의한 경우에만 공유돼요.';

  @override
  String get appTimeDesktopHint =>
      'Denoti가 실행되는 동안 현재 사용 중인 앱의 사용 시간을 기록해요. 앱별 데이터는 이 기기에만 저장돼요. 하루 총 사용 시간은 동의한 경우에만 공유돼요.';

  @override
  String get appTimeWayland =>
      '이 Wayland 세션에서는 Denoti가 현재 사용 중인 앱을 확인할 수 없어요. 할 일 타이머를 사용하거나 X11 세션으로 전환할 수 있어요.';

  @override
  String get appTimeIdle => '5분 동안 활동이 없으면 기록이 일시 중지돼요.';

  @override
  String get appTimeWaiting => '다른 앱을 몇 초간 사용한 뒤 여기로 돌아오세요.';

  @override
  String get appTimeError => '사용 시간 기록을 업데이트하지 못했어요. 다시 시도해 주세요.';

  @override
  String get appTimeManual => '직접 시간을 기록하려면 할 일에서 타이머를 시작하세요.';

  @override
  String get appTimeTasks => '할 일로 이동';

  @override
  String get appTimeLink => '일기와 연결';

  @override
  String get appTimeByArea => '영역별';

  @override
  String get appTimeUnlinked => '연결 안 됨';

  @override
  String get appTimeAutomatic => '앱 사용 시간 전체가 선택한 영역에 포함돼요.';

  @override
  String get appTimeDuringTask =>
      '선택한 할 일이나 그 하위 할 일의 타이머가 작동하는 동안 앱을 사용한 시간만 집계해요. 타이머에는 영향을 주지 않아요.';

  @override
  String get appTimeSelectApps => '앱 선택';

  @override
  String get appTimeFilterHint =>
      '카테고리나 웹사이트는 제외하고 앱을 개별적으로 선택해 주세요. 보고서에서는 앱의 전체 사용 시간을 타이머 기록과 별도로 보여 줘요.';

  @override
  String get appTimeNoTask => '할 일 없음';

  @override
  String get appTimeLinkError => '연결을 변경하지 못했어요. 다시 시도해 주세요.';

  @override
  String get appTimeAllApps => '모든 앱';

  @override
  String get appRules => '공유 규칙';

  @override
  String get appRuleName => '규칙 이름';

  @override
  String get appRuleCreate => '공유 규칙 만들기';

  @override
  String get appRuleUse => '규칙 적용';

  @override
  String get appRulesHint =>
      '인증된 기기 간에 규칙 이름, 시간 제한, 알림, 일기 연결 정보가 동기화돼요. 앱은 기기마다 따로 선택해 주세요. 사용 시간과 차단 설정은 각 기기에만 저장돼요.';

  @override
  String get appRuleStop => '앱 연결 해제';

  @override
  String get appRuleStopHint => '현재 설정은 이 기기에 그대로 남아요.';

  @override
  String get appRuleDelete => '모든 기기에서 이 규칙을 삭제할까요?';

  @override
  String get appRulePending => '변경 사항 확인';

  @override
  String get appRulesUpdate => '규칙을 공유하려면 두 기기와 서버에서 Denoti를 업데이트해 주세요.';

  @override
  String get appRulesOffline => '규칙을 공유하려면 일기 동기화를 켜 주세요.';

  @override
  String get appRulePrivate => '이 연결 정보는 다른 기기와 공유할 수 없어요.';

  @override
  String get appLimits => '시간 제한';

  @override
  String get appLimit => '시간 제한';

  @override
  String get appLimitAdd => '제한 추가';

  @override
  String get appLimitRemove => '제한 삭제';

  @override
  String get appLimitDaily => '하루';

  @override
  String get appLimitWeekly => '일주일';

  @override
  String get appLimitMonthly => '한 달';

  @override
  String get appLimitCustom => '기간 직접 설정';

  @override
  String get appLimitGoal => '기간별 목표';

  @override
  String get appLimitLeft => '남은 시간';

  @override
  String get appLimitReached => '제한 시간 도달';

  @override
  String get appLimitOver => '초과 시간';

  @override
  String get appLimitUpcoming => '시작 전';

  @override
  String get appLimitEnded => '기간 종료';

  @override
  String get appLimitUsed => '사용 시간';

  @override
  String get appLimitHint =>
      '선택한 기간에 앱을 사용한 시간이 표시돼요. 제한 시간에 도달해도 앱을 계속 사용할 수 있어요.';

  @override
  String get appLimitSelect => '카테고리나 웹사이트는 제외하고 앱 하나만 선택해 주세요.';

  @override
  String get appLimitError => '시간 제한을 업데이트하지 못했어요. 다시 시도해 주세요.';

  @override
  String get appLimitMax => '최대';

  @override
  String get appLimitAtEnd => '제한 시간에 도달할 때';

  @override
  String get appLimitNotifyHint => '시간이 다 되면 알려드려요. 미리 알림을 받을 수도 있어요.';

  @override
  String appLimitWarning(int minutes) {
    return '제한 시간까지 $minutes분 남았어요.';
  }

  @override
  String get appLimitRestrict => '접근 제한';

  @override
  String get appLimitRestricted => '접근 제한 중';

  @override
  String appLimitRestore(String date) {
    return '$date 0시부터 앱을 다시 사용할 수 있어요.';
  }

  @override
  String get appLimitRestrictHint => '시간이 다 되면 스크린 타임이 이 앱에 대한 접근을 차단해요.';

  @override
  String get appLimitAlertsOnly => '알림만 받기';

  @override
  String get appLimitRestrictError =>
      '접근 제한을 설정하지 못했어요. 스크린 타임 접근 권한을 확인하고 다시 시도해 주세요.';

  @override
  String get appLimitGoalHint =>
      '기간이 7일을 넘으면 이 기기에서는 사용 시간만 확인할 수 있어요. 알림을 보내거나 앱을 차단하지 않아요.';

  @override
  String get appLimitMonitorError =>
      '이 시간 제한의 알림을 켤 수 없어요. 다른 시간 제한을 끄거나 기간을 변경해 보세요.';

  @override
  String get settings => '설정';

  @override
  String get settingsJournal => '내 일기';

  @override
  String get settingsData => '내 데이터';

  @override
  String get settingsOffline => '오프라인 사용 가능';

  @override
  String get settingsOn => '켜짐';

  @override
  String get settingsOff => '꺼짐';

  @override
  String get settingsVisibleAreas => '일기에 표시';

  @override
  String get settingsCustomSounds => '변경한 소리';

  @override
  String get settingsSystemSounds => '시스템 소리';

  @override
  String get settingsSync => '동기화';

  @override
  String get settingsSoon => '출시 예정';

  @override
  String get settingsFree => '무료';

  @override
  String get settingsNow => '현재';

  @override
  String get settingsPrice => '월 \$5';

  @override
  String get settingsPhone => '휴대폰에 저장';

  @override
  String get settingsMac => 'Mac에 저장';

  @override
  String get settingsSyncInfo => '다른 기기가 오프라인이어도 Denoti를 열면 변경 사항을 자동으로 받습니다.';

  @override
  String get protectTitle => '앱 보호';

  @override
  String get protectEnabled => '일기가 보호되고 있어요';

  @override
  String get protectDisabled => '비밀번호 없이 열기';

  @override
  String get protectIntro => '이 기기에서 나만 일기를 열 수 있도록 비밀번호를 설정하세요.';

  @override
  String get protectLocal => '비밀번호는 이 기기에서만 사용돼요.';

  @override
  String get protectUnlocking => '잠금 해제';

  @override
  String get protectAppPassword => '앱 비밀번호';

  @override
  String get protectPassword => '비밀번호';

  @override
  String get protectCreate => '비밀번호 설정';

  @override
  String get protectChange => '비밀번호 변경';

  @override
  String get protectDisable => '보호 끄기';

  @override
  String get protectDisableHint => '보호를 끄면 비밀번호 없이 일기를 열 수 있어요.';

  @override
  String get protectBioHint => '비밀번호 입력 대신 사용';

  @override
  String get protectBioUnavailable => '생체 인증을 사용할 수 없어요. 비밀번호를 입력하세요.';

  @override
  String get protectBioReason => 'Denoti 일기를 열려면 본인 인증을 해 주세요.';

  @override
  String get protectConfirm => '본인 인증';

  @override
  String get protectAuto => '자동 잠금';

  @override
  String get protectWhen => '앱에서 나간 후 언제 잠글까요?';

  @override
  String get protectNow => '즉시';

  @override
  String get protectOne => '1분 후';

  @override
  String get protectFive => '5분 후';

  @override
  String get protectLock => '지금 잠그기';

  @override
  String get protectNew => '새 비밀번호';

  @override
  String get protectHeading => '일기 비밀번호';

  @override
  String get protectCurrent => '현재 비밀번호';

  @override
  String get protectRepeat => '비밀번호 다시 입력';

  @override
  String get protectMinimum => '8자 이상';

  @override
  String get protectMatches => '비밀번호가 일치해요';

  @override
  String get protectMismatch => '비밀번호가 일치하지 않아요';

  @override
  String get protectSave => '비밀번호 저장';

  @override
  String get protectSaved => '비밀번호를 저장했어요';

  @override
  String get protectChanged => '비밀번호를 변경했어요';

  @override
  String get protectNext => '다음에 일기를 열 때 새 비밀번호를 입력하세요.';

  @override
  String get protectCheck => '잠금 테스트';

  @override
  String get protectCheckHint => '지금 일기를 잠그면 잠금 해제 화면을 확인할 수 있어요.';

  @override
  String get protectLocked => '일기가 잠겨 있어요';

  @override
  String get protectEnter => '앱 비밀번호를 입력하세요.';

  @override
  String get protectOpen => '일기 열기';

  @override
  String get protectInvalid => '비밀번호가 틀렸어요. 다시 시도하세요.';

  @override
  String get protectWait => '시도 횟수를 초과했어요. 몇 분 기다리거나 접근 권한을 복구하세요.';

  @override
  String get protectForgot => '비밀번호를 잊으셨나요?';

  @override
  String get protectRecover => '접근 권한 복구';

  @override
  String get protectRecoveryHint =>
      '시스템에서 본인 인증을 하면 비밀번호를 재설정할 수 있어요. 기기 암호나 비밀번호를 아는 사람은 누구나 재설정할 수 있어요.';

  @override
  String get protectRecoveryReason => 'Denoti 비밀번호를 재설정하려면 본인 인증을 해 주세요.';

  @override
  String get protectRecoveryFailed => '본인 인증에 실패했어요. 기기의 보안 설정을 확인하세요.';

  @override
  String get protectError => '보호 상태를 확인할 수 없어요. 다시 시도하세요.';

  @override
  String get protectShow => '비밀번호 표시';

  @override
  String get protectHide => '비밀번호 가리기';

  @override
  String get protectBiometrics => '생체 인증';

  @override
  String protectBiometricLogin(String method) {
    return '$method로 잠금 해제';
  }

  @override
  String protectEnterBio(String method) {
    return '앱 비밀번호를 입력하거나 $method를 사용하세요.';
  }

  @override
  String protectNextBio(String method) {
    return '다음에 일기를 열 때 새 비밀번호를 입력하거나 $method를 사용하세요.';
  }

  @override
  String get myDay => '나의 하루';

  @override
  String get today => '오늘';

  @override
  String get yesterday => '어제';

  @override
  String get moodTitle => '오늘 하루 어땠나요?';

  @override
  String get mood1 => '매우 나쁨';

  @override
  String get mood2 => '나쁨';

  @override
  String get mood3 => '보통';

  @override
  String get mood4 => '좋음';

  @override
  String get mood5 => '아주 좋음';

  @override
  String get note => '나의 메모';

  @override
  String get noteHint => '오늘 어떤 일이 기억에 남나요?';

  @override
  String get save => '저장';

  @override
  String get saveError => '저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get readError => '일기를 불러오지 못했어요. 기록은 이 기기에 그대로 남아 있어요.';

  @override
  String get retry => '다시 시도';

  @override
  String get themeTitle => '테마';

  @override
  String get themeLocalOnly => '이 기기에서만 테마 사용';

  @override
  String get themeLocalHint => '끄면 계정의 최신 테마로 돌아가요.';

  @override
  String get themeSharedHint => '지금은 테마가 공유돼요. 켜면 이 기기에 현재 테마가 유지돼요.';

  @override
  String get themeOrbit => '궤도';

  @override
  String get themePorcelain => '백자';

  @override
  String get themeShchedryk => '셰드리크';

  @override
  String get themeAfterglow => '잔광';

  @override
  String get themeMatcha => '말차';

  @override
  String get themeStandard => '기본';

  @override
  String get themeHoliday => '기념일';

  @override
  String themeBase(String name) {
    return '기본 테마 · $name';
  }

  @override
  String themeActive(String name) {
    return '현재 · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date부터 ‘$name’ 테마로 돌아가요';
  }

  @override
  String themeUntil(String date) {
    return '$date까지';
  }

  @override
  String get holidayEnabled => '기념일에 테마 변경';

  @override
  String get holidayHint => '기념일 7일 전부터 7일 후까지';

  @override
  String get holidayCalendar => '기념일 달력';

  @override
  String get holidayAutomatic => '자동';

  @override
  String get holidayInternational => '국제 기념일';

  @override
  String holidayDeviceRegion(String name) {
    return '기기 지역 · $name';
  }

  @override
  String get holidayLanguageHint => '앱 언어는 바뀌지 않아요';

  @override
  String get holidayRegionSearch => '국가 또는 지역';

  @override
  String get holidayRegions => '국가 및 지역';

  @override
  String get holidayNow => '현재';

  @override
  String get holidayUpNext => '다음 테마';

  @override
  String holidayFrom(String date, String name) {
    return '$date부터 — $name';
  }

  @override
  String get holidayPreview => '미리 보기';

  @override
  String get holidayPreviewAction => '테마 미리 보기';

  @override
  String get holidayPreviewTitle => '테마 미리 보기';

  @override
  String get holidayBrowse => '모든 기념일';

  @override
  String get holidayCatalog => '기념일 테마';

  @override
  String get holidayPreviewHint => '미리 봐도 기본 테마는 바뀌지 않아요';

  @override
  String get holidaySearch => '기념일 이름';

  @override
  String get holidayEndPreview => '미리 보기 종료';

  @override
  String get holidayDisable => '기념일 테마 끄기';

  @override
  String get holidayEmpty => '아직 기념일 테마가 없어요';

  @override
  String get holidayEmptyHint => '첫 번째 테마가 추가되면 여기서 자동 전환을 켤 수 있어요.';

  @override
  String get holidayBackToStandard => '기본 테마로 돌아가기';

  @override
  String get holidayNoResults => '검색 결과가 없어요';

  @override
  String get holidayNoUpcoming => '예정된 변경이 없어요';

  @override
  String get holidayLocalHint => '테마와 달력은 이 기기에 저장돼요';

  @override
  String get holidaySharedHint => '호환되는 기기 간에 테마와 공휴일 캘린더가 동기화됩니다';

  @override
  String get holidayNewYear => '새해';

  @override
  String get holidayChristmas => '크리스마스';

  @override
  String get holidayEaster => '부활절';

  @override
  String get holidayValentinesDay => '밸런타인데이';

  @override
  String get holidayHalloween => '핼러윈';

  @override
  String get holidayLabourDay => '노동절';

  @override
  String get holidayPolandConstitution => '폴란드 제헌절';

  @override
  String get holidayVyshyvanka => '우크라이나 자수 셔츠의 날';

  @override
  String get holidayUkraineConstitution => '우크라이나 제헌절';

  @override
  String get holidayUkraineIndependence => '우크라이나 독립기념일';

  @override
  String get holidaySaintNicholas => '성 니콜라스의 날';

  @override
  String get holidaySpringFestival => '춘절';

  @override
  String get holidaySeollal => '설날';

  @override
  String get holidayTet => '뗏';

  @override
  String get holidaySongkran => '송끄란';

  @override
  String get holidayEidAlFitr => '이드 알피트르';

  @override
  String get holidayEidAlAdha => '이드 알아드하';

  @override
  String get holidayDiwali => '디왈리';

  @override
  String get holidayHoli => '홀리';

  @override
  String get holidayThanksgiving => '추수감사절';

  @override
  String get holidayCanadaDay => '캐나다의 날';

  @override
  String get holidayUsIndependence => '미국 독립기념일';

  @override
  String get holidayQuebecNationalDay => '퀘벡 국경일';

  @override
  String get holidayBastilleDay => '프랑스 혁명 기념일';

  @override
  String get holidayKingsDay => '국왕의 날';

  @override
  String get holidayBelgiumNationalDay => '벨기에 국경일';

  @override
  String get holidayGermanUnity => '독일 통일의 날';

  @override
  String get holidayPolandIndependence => '폴란드 독립기념일';

  @override
  String get holidayItalyRepublic => '이탈리아 공화국 기념일';

  @override
  String get holidayFerragosto => '페라고스토';

  @override
  String get holidayThreeKings => '동방박사의 날';

  @override
  String get holidaySpainNationalDay => '스페인 국경일';

  @override
  String get holidayPortugalFreedom => '자유의 날';

  @override
  String get holidayPortugalDay => '포르투갈의 날';

  @override
  String get holidayBrazilCarnival => '브라질 카니발';

  @override
  String get holidayBrazilIndependence => '브라질 독립기념일';

  @override
  String get holidayMexicoIndependence => '멕시코 독립기념일';

  @override
  String get holidayDayOfTheDead => '죽은 자의 날';

  @override
  String get holidayLanternFestival => '원소절';

  @override
  String get holidayDragonBoat => '단오절';

  @override
  String get holidayMidAutumn => '중추절';

  @override
  String get holidayChuseok => '추석';

  @override
  String get holidayGreeneryDay => '녹색의 날';

  @override
  String get holidayChildrensDay => '어린이날';

  @override
  String get holidayMarineDay => '바다의 날';

  @override
  String get holidayMountainDay => '산의 날';

  @override
  String get holidayHangulDay => '한글날';

  @override
  String get holidayTetTrungThu => '베트남 중추절';

  @override
  String get holidayVietnamIndependence => '베트남 독립기념일';

  @override
  String get holidayLoyKrathong => '러이끄라통';

  @override
  String get holidayIndiaRepublic => '인도 공화국의 날';

  @override
  String get holidayIndiaIndependence => '인도 독립기념일';

  @override
  String get holidayDurgaPuja => '두르가 푸자';

  @override
  String get holidayBengaliNewYear => '벵골 설날';

  @override
  String get holidayNyepi => '녜삐';

  @override
  String get holidayWaisak => '베삭';

  @override
  String get holidayIndonesiaIndependence => '인도네시아 독립기념일';

  @override
  String get holidayBangladeshIndependence => '방글라데시 독립기념일';

  @override
  String get holidayUaeUnion => '아랍에미리트 연방 수립일';

  @override
  String get holidayShamElNessim => '샴 엘네심';

  @override
  String get holidayTurkeyChildren => '국가 주권과 어린이의 날';

  @override
  String get holidayTurkeyRepublic => '튀르키예 공화국의 날';

  @override
  String get holidaySaintDavid => '성 데이비드의 날';

  @override
  String get holidaySaintGeorge => '성 조지의 날';

  @override
  String get holidayWomensDay => '세계 여성의 날';

  @override
  String get holidaySaintPatrick => '성 패트릭의 날';

  @override
  String get holidayAprilFools => '만우절';

  @override
  String get holidayInternationalCatDay => '세계 고양이의 날';

  @override
  String get holidayInternationalDogDay => '세계 개의 날';

  @override
  String get holidayWorldTourismDay => '세계 관광의 날';

  @override
  String get holidayInternationalCoffeeDay => '세계 커피의 날';

  @override
  String get holidayInternationalMusicDay => '세계 음악의 날';

  @override
  String get holidayWorldSmileDay => '세계 미소의 날';

  @override
  String get holidayWorldAnimalDay => '세계 동물의 날';

  @override
  String get holidayWorldKindnessDay => '세계 친절의 날';

  @override
  String get holidayInternationalMensDay => '세계 남성의 날';

  @override
  String get holidayInternationalHappinessDay => '세계 행복의 날';

  @override
  String get holidayWorldHealthDay => '세계 보건의 날';

  @override
  String get holidayEarthDay => '지구의 날';

  @override
  String get holidayWorldBookDay => '세계 책의 날';

  @override
  String get holidayMothersDay => '어머니의 날';

  @override
  String get holidayInternationalFamilyDay => '세계 가정의 날';

  @override
  String get holidayWorldOceansDay => '세계 해양의 날';

  @override
  String get holidayFathersDay => '아버지의 날';

  @override
  String get holidayInternationalYogaDay => '세계 요가의 날';

  @override
  String get holidayInternationalFriendshipDay => '국제 우정의 날';

  @override
  String get holidayInternationalPeaceDay => '세계 평화의 날';

  @override
  String get holidayWorldMentalHealthDay => '세계 정신건강의 날';

  @override
  String get holidayWorldChildrensDay => '세계 어린이의 날';

  @override
  String get holidayWorldMeditationDay => '세계 명상의 날';

  @override
  String get holidayUkraineUnity => '우크라이나 통일의 날';

  @override
  String get holidayUkraineTrinity => '성령 강림절';

  @override
  String get holidayIvanKupala => '이반 쿠팔라 축제';

  @override
  String get holidayUkraineStatehood => '우크라이나 국가의 날';

  @override
  String get holidayUkraineFlag => '우크라이나 국기의 날';

  @override
  String get holidayUkraineDefenders => '우크라이나 수호자의 날';

  @override
  String get holidayUkraineArmedForces => '우크라이나 국군의 날';

  @override
  String get holidayBirthday => '생일';

  @override
  String get holidayBirthdaySet => '날짜 설정';

  @override
  String get holidayBirthdayHint => '월과 일만 저장됩니다. 이 기기에서 생일 당일에만 테마가 표시됩니다.';

  @override
  String get holidayBirthdayRemove => '날짜 삭제';

  @override
  String get language => '언어';

  @override
  String get systemLanguage => '시스템 언어';

  @override
  String get languageSyncHint =>
      '언어 설정은 계정에 동기화돼요. ‘시스템 언어’를 선택하면 기기마다 해당 기기의 언어를 사용해요.';

  @override
  String get searchLanguage => '언어 검색';

  @override
  String get noResults => '일치하는 언어가 없어요';

  @override
  String get preferences => '환경 설정';

  @override
  String get localOnly => '이 기기에만 저장';

  @override
  String get monthEmpty => '이번 달에 쓴 일기가 없어요';

  @override
  String get weekEmpty => '첫 일기를 쓰면 통계를 볼 수 있어요.';

  @override
  String get entries => '기록 수';

  @override
  String get lastWeek => '최근 7일';

  @override
  String get averageMood => '평균 기분';

  @override
  String get mood => '기분';

  @override
  String get notes => '메모';

  @override
  String get noEntry => '이날은 기록이 없어요';

  @override
  String get editDay => '‘하루’에서 열기';

  @override
  String get statsAllTime => '전체 기간';

  @override
  String get statsCustomDates => '날짜 지정';

  @override
  String get statsEmptyRange => '해당 기간에 데이터가 없습니다';

  @override
  String get statsCompare => '이전 기간과 비교';

  @override
  String get statsReset => '초기화';

  @override
  String get statsAreas => '영역';

  @override
  String get statsMyAi => '내 AI';

  @override
  String get statsCards => '지표 설정';

  @override
  String get statsByArea => '영역별 지표';

  @override
  String get statsCompletedDaily => '일별 완료';

  @override
  String get statsRemaining => '남음';

  @override
  String get statsMultiHint => '한 영역은 이름을 누르고 여러 영역은 체크하세요.';

  @override
  String get statsSeparate => '집중 시간과 타이머 시간은 따로 계산합니다.';

  @override
  String get statsLow => '최소';

  @override
  String get statsHigh => '최대';

  @override
  String get statsDaily => '일별';

  @override
  String get statsSavedTimers => '저장된 타이머 시간';

  @override
  String get statsTimerHint => '할 일을 완료하면 타이머가 일시 정지되고 기록한 시간은 유지됩니다.';

  @override
  String get statsShortGoals => '목표';

  @override
  String get statsShortFocus => '집중';

  @override
  String get statsShortMeetings => '회의';

  @override
  String get statsAiIntro =>
      '기간, 영역, 지표를 선택하세요. 보고서를 미리 확인한 다음 프롬프트와 함께 복사해 AI 채팅에 붙여넣으세요.';

  @override
  String get statsAiPrompt =>
      '제 Denoti 일기를 바탕으로 만든 보고서입니다. 여기에 나온 데이터만 사용해 한국어로 답해주세요. 질문이 있다면 먼저 답해주세요. 반복되는 패턴을 짚어 주고, 가능하면 기간별로 비교한 뒤 다음에 실천할 수 있는 방법 두 가지를 제안해주세요. 데이터가 부족한 부분을 밝히고 누락된 값은 0으로 간주하지 마세요.';

  @override
  String get statsAiNoteCount => '메모 수';

  @override
  String get statsAiDaysWithData => '데이터가 있는 날만';

  @override
  String get statsAiWeeklyGoals => '주간 목표';

  @override
  String get statsAiSummary => '요약';

  @override
  String get statsAiMetrics => '보고서에 포함할 항목';

  @override
  String get statsAiQuestion => 'AI에게 할 질문';

  @override
  String get statsAiTemplates => '질문 템플릿';

  @override
  String get statsAiPatterns => '패턴을 찾아 줘';

  @override
  String get statsAiCompare => '기간을 비교해 줘';

  @override
  String get statsAiPlan => '계획을 제안해 줘';

  @override
  String get statsAiNoQuestion => '질문 없음';

  @override
  String get statsAiExcluded => '보고서에서 제외되는 항목';

  @override
  String get statsAiPrivate =>
      '일기와 메모 본문, 첨부 파일, 할 일 및 사용자 지정 영역 이름, 비공개 트래커, Apple 건강 데이터, 스크린 타임, 캘린더 일정. ‘인간관계’에서는 하트로 표시한 평가만 포함됩니다.';

  @override
  String get statsAiOpen => '보고서 미리 보기';

  @override
  String get statsAiPreview => '미리 보기';

  @override
  String get statsAiMissing => '—  이 날짜에 값이 없음';

  @override
  String get statsAiSelect => '지표를 하나 이상 선택하세요';

  @override
  String get statsAiNoData => '보고서에 넣을 데이터가 없습니다';

  @override
  String get statsAiCopied => '보고서를 복사했습니다';

  @override
  String get statsAiFailed => '보고서를 공유할 수 없습니다. 다른 방법을 시도하세요.';

  @override
  String get statsOverview => '요약';

  @override
  String get calendarAll => '모든 영역';

  @override
  String get calendarDots => '점';

  @override
  String get calendarScores => '점수';

  @override
  String get calendarFaces => '표정';

  @override
  String get calendarFilter => '영역';

  @override
  String get calendarFilterHint => '날짜 아래에 무엇을 표시할까요?';

  @override
  String get calendarMood => '하루 기분';

  @override
  String get calendarUnrated => '평가 없음';

  @override
  String get calendarAreaEmpty => '이날은 이 영역에 기록이 없어요';

  @override
  String get calendarDotsHint => '기록이 있는 날은 점으로 표시돼요.';

  @override
  String get calendarHeartHint => '하트는 그날의 평가를 나타내요.';

  @override
  String get calendarAreaScore => '영역별 평가';

  @override
  String get calendarDayDetails => '하루 기록';

  @override
  String get previousMonth => '이전 달';

  @override
  String get nextMonth => '다음 달';

  @override
  String get dataInfo => '내 일기';

  @override
  String get recentEntries => '최근 일기';

  @override
  String get back => '뒤로';

  @override
  String get noMood => '기분을 기록하지 않았어요';

  @override
  String get editLanguage => '언어 변경';

  @override
  String get migrationWarning => '이전 일기 중 일부를 가져오지 못했어요. 원본은 이 기기에 그대로 남아 있어요.';

  @override
  String get done => '완료';

  @override
  String get areas => '일상의 영역';

  @override
  String get manageAreas => '영역 관리';

  @override
  String get manage => '관리';

  @override
  String get addArea => '영역 추가';

  @override
  String get editArea => '영역 편집';

  @override
  String get areaName => '이름';

  @override
  String get areaExample => '예를 들어 독서';

  @override
  String get areaScale => '평가 방식';

  @override
  String get faces => '표정';

  @override
  String get points => '1~5점';

  @override
  String get hearts => '하트';

  @override
  String get heartLow => '힘들었어요';

  @override
  String get heartHigh => '함께했어요';

  @override
  String get scaleHint => '새 평가부터 이 방식을 사용해요. 이전 평가는 원래 방식 그대로 남아요.';

  @override
  String get metricName => '추가 숫자 항목';

  @override
  String get metricExample => '예를 들어 페이지 수';

  @override
  String get unit => '단위';

  @override
  String get showInJournal => '일기에 표시';

  @override
  String get saveArea => '영역 저장';

  @override
  String get emptyName => '이름을 입력해 주세요';

  @override
  String get duplicateName => '이미 사용 중인 이름이에요';

  @override
  String get hidden => '숨김';

  @override
  String get moveUp => '위로 이동';

  @override
  String get moveDown => '아래로 이동';

  @override
  String get work => '일';

  @override
  String get sport => '운동';

  @override
  String get love => '인간관계';

  @override
  String get sleep => '수면';

  @override
  String get duration => '시간';

  @override
  String get minutes => '분';

  @override
  String get hours => '시간';

  @override
  String get walk => '산책';

  @override
  String get draft => '초안';

  @override
  String get savedState => '저장됨';

  @override
  String get dayEdit => '수정';

  @override
  String get dayDiscard => '변경 사항 취소';

  @override
  String get dayDiscardTitle => '임시 저장본을 삭제할까요?';

  @override
  String get dayDiscardHint => '이날 저장하지 않은 변경 사항은 사라져요. 저장한 일기는 그대로 남아요.';

  @override
  String get dayDelete => '일기 삭제';

  @override
  String dayDeleteTitle(String date) {
    return '$date 일기를 삭제할까요?';
  }

  @override
  String get dayDeleteHint =>
      '이날의 기분, 일기 내용, 영역별 평가와 의견, 임시 저장본이 삭제돼요. 연결된 메모와 트래커 기록은 그대로 남아요. 이 작업은 되돌릴 수 없어요.';

  @override
  String get dayDeleted => '일기를 삭제했어요';

  @override
  String get dayDraftError => '이 기기에 임시 저장하지 못했어요.';

  @override
  String get dayInvalidFields => '영역별 입력란의 값을 확인해 주세요';

  @override
  String get dayDeleteError => '일기를 삭제하지 못했어요. 다시 시도하세요.';

  @override
  String get dayActions => '일기 관리';

  @override
  String get dayReadOnly => '보기 전용';

  @override
  String get dayOlderDrafts => '이전 임시 저장본';

  @override
  String get dayReadOnlyHint => '오늘과 지난 5일간의 일기만 수정할 수 있어요.';

  @override
  String get dayGoalAdd => '목표 추가';

  @override
  String get dayGoalHint => '예를 들어 일주일에 세 번 산책해 보세요.';

  @override
  String get dayGoalWalk => '더 많이 걷기';

  @override
  String get dayGoalWork => '업무 메모';

  @override
  String get dayGoalFrequency => '주당 일수';

  @override
  String get dayGoalMinutes => '산책 한 번당 최소 시간';

  @override
  String get dayGoalSave => '목표 저장';

  @override
  String get dayGoalEdit => '목표 수정';

  @override
  String get dayGoalRemove => '목표 삭제';

  @override
  String get dayGoalRule => '이번 주 일기 중 저장한 기록만 반영해요.';

  @override
  String get dayGoalError => '목표를 업데이트하지 못했어요. 다시 시도하세요.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => '이번 주 목표';

  @override
  String get areaNote => '메모';

  @override
  String get invalidNumber => '정수를 입력해 주세요';

  @override
  String get manageHint => '영역을 눌러 편집하세요. 손잡이를 드래그하면 순서를 바꿀 수 있어요.';

  @override
  String get removeArea => '영역 삭제';

  @override
  String get removeAreaHint => '이전 기록은 그대로 남아요. ‘영역 추가’에서 이 영역을 복원할 수 있어요.';

  @override
  String get removeCycleHint => '생리 주기 알림도 꺼져요.';

  @override
  String get removeLoveHint => '이모지 카운터가 꺼져요.';

  @override
  String get dragArea => '드래그하여 순서 변경';

  @override
  String get areaTemplates => '기본 영역';

  @override
  String get restoreArea => '영역 복원';

  @override
  String get customArea => '나만의 영역';

  @override
  String get removedAreas => '삭제한 영역';

  @override
  String get activeArea => '이미 추가됨';

  @override
  String get enableArea => '일기에 추가';

  @override
  String get privateTrackers => '트래커';

  @override
  String get privacyHint =>
      '동기화를 켜면 인증된 기기 간에 카운터 설정과 날짜별 값이 동기화돼요. 생리 주기 데이터는 이 기기에만 남아요.';

  @override
  String get emojiCounter => '카운터';

  @override
  String get counterHint => '‘인간관계’에 표시돼요. 나만 의미를 아는 이모지를 골라 보세요.';

  @override
  String get counterStats => '카운터 기록';

  @override
  String get counterUp => '1 더하기';

  @override
  String get counterDown => '1 빼기';

  @override
  String get activeDays => '기록한 날 수';

  @override
  String get totalCount => '합계';

  @override
  String get week => '주';

  @override
  String get month => '월';

  @override
  String get year => '년';

  @override
  String get withEvents => '횟수를 기록한 날';

  @override
  String get withoutEvents => '기록이 있는 다른 날';

  @override
  String get noEvents => '이 기간에 저장된 이벤트가 없어요';

  @override
  String get cycle => '생리 주기';

  @override
  String get cycleDay => '주기 일차';

  @override
  String get periodDay => '생리 일차';

  @override
  String get estimatedStart => '다음 생리 시작 예정일';

  @override
  String get estimateHint => '예상일은 참고용이에요. 피임 목적으로 사용하지 마세요.';

  @override
  String get periodStart => '생리 시작';

  @override
  String get periodEnd => '생리 종료';

  @override
  String get periodHistory => '생리 달력';

  @override
  String get periodOverlap => '날짜를 확인해 주세요. 생리 기간이 겹치거나 시작일이 오늘보다 늦을 수 없어요.';

  @override
  String get flow => '생리량';

  @override
  String get lightFlow => '적음';

  @override
  String get mediumFlow => '보통';

  @override
  String get heavyFlow => '많음';

  @override
  String get feeling => '몸 상태';

  @override
  String get symptoms => '증상';

  @override
  String get pain => '통증';

  @override
  String get tired => '피로';

  @override
  String get bloating => '복부 팽만';

  @override
  String get confirm => '확인';

  @override
  String get cancel => '취소';

  @override
  String get cycleDayHint => '세부 정보는 그날의 일기와 함께 자동으로 저장돼요.';

  @override
  String get addPeriod => '생리 추가';

  @override
  String get editPeriod => '날짜 수정';

  @override
  String get startDate => '시작일';

  @override
  String get endDate => '마지막 날';

  @override
  String get ongoing => '진행 중';

  @override
  String get removePeriod => '날짜 삭제';

  @override
  String get removePeriodHint => '날짜만 삭제돼요. 일별 기록은 그대로 남아요.';

  @override
  String get noPeriods => '지난 생리 날짜를 추가해 기록을 시작하세요.';

  @override
  String get cycleLength => '주기 길이';

  @override
  String get periodLength => '생리 기간';

  @override
  String get daysUnit => '일';

  @override
  String get optional => '선택 사항';

  @override
  String get cycleHint =>
      '평소 기간을 안다면 일수로 입력해 주세요. 세 번의 주기가 끝나면 최근 기록을 바탕으로 예상일을 계산해요.';

  @override
  String get reminder => '비공개 알림';

  @override
  String get reminderHint => '시작 예정일에 개인 정보 없이 알려 드려요.';

  @override
  String get reminderBody => '잠시 나를 위한 시간을 가져 보세요.';

  @override
  String get reminderError => '알림을 설정하지 못했어요. 알림 권한을 확인해 주세요.';

  @override
  String get reminderTime => '알림 시간';

  @override
  String get lengthError => '일수는 정수로 입력해 주세요. 생리 기간은 주기보다 길 수 없어요.';

  @override
  String get cycleDetails => '매일의 몸 상태';

  @override
  String get areaIconTitle => '영역 아이콘';

  @override
  String get areaQuestionLabel => '메모 작성용 질문';

  @override
  String get areaQuestionHint => '어떤 일이 기억에 남나요?';

  @override
  String get areaWorkPrompt => '오늘 잘된 일은 무엇인가요?';

  @override
  String get areaSportPrompt => '오늘 운동은 어땠나요?';

  @override
  String get areaLovePrompt => '오늘 어떤 일로 우리가 더 가까워졌나요?';

  @override
  String get areaSleepPrompt => '잠은 잘 잤나요?';

  @override
  String get areaPreviewTitle => '일기 카드 미리 보기';

  @override
  String get areaCreate => '영역 만들기';

  @override
  String get areaCreated => '영역을 추가했어요';

  @override
  String get areaFieldsTitle => '매일 입력할 항목';

  @override
  String get areaAddField => '항목 추가';

  @override
  String get areaEditField => '항목 수정';

  @override
  String get areaRemoveField => '항목 삭제';

  @override
  String get areaRemoveFieldHint => '새 일기에는 이 항목이 표시되지 않아요. 이전 답변은 그대로 남아요.';

  @override
  String get areaFieldName => '항목 이름';

  @override
  String get areaFieldDuplicate => '같은 이름의 항목이 이미 있어요';

  @override
  String get areaFieldKind => '답변 유형';

  @override
  String get areaFieldNumber => '숫자';

  @override
  String get areaFieldText => '텍스트';

  @override
  String get areaFieldYesNo => '예 또는 아니요';

  @override
  String get areaYes => '예';

  @override
  String get areaNo => '아니요';

  @override
  String get areaFocus => '집중 시간';

  @override
  String get areaMeetings => '회의 횟수';

  @override
  String get areaDistance => '거리';

  @override
  String get areaTogether => '함께한 시간';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => '메모 펼치기';

  @override
  String get areaApplyNote => '해당 날짜의 일기로 돌아가기';

  @override
  String get areaDecimalHint => '0부터 999999 사이의 숫자를 소수점 아래 세 자리까지 입력해 주세요.';

  @override
  String get areaNoteLimit => '최대 2,000자';

  @override
  String get areaPreviousField => '이전 일기의 항목';

  @override
  String get areaAnswerHint => '내 답변';

  @override
  String get areaFieldSample => '일기 미리 보기';

  @override
  String get areaFieldOptional => '모든 항목은 선택 사항이에요.';

  @override
  String get areaFieldAdded => '항목을 추가했어요';

  @override
  String get areaGood => '좋음';

  @override
  String get cycleNoEstimate =>
      '예상일을 확인하려면 생리 시작일과 평소 주기를 입력하거나 생리 시작일을 네 번 기록해 주세요.';

  @override
  String get cycleMissed => '예상일이 지났어요. 빠진 날짜를 추가하면 예상일이 업데이트돼요.';

  @override
  String get cycleOpen => '생리가 끝나면 마지막 날을 입력해 주세요.';

  @override
  String get privateOnly => '일기와 별도로 저장돼요. 그날의 다른 기록은 바뀌지 않아요.';

  @override
  String get editCheckIn => '해당 날짜의 세부 정보 수정';

  @override
  String get privateDraft => '이 날짜에 아직 저장하지 않은 변경 사항도 포함돼요.';

  @override
  String get privateNoData => '이 날짜에는 표시가 없어요';

  @override
  String get editCounter => '횟수 수정';

  @override
  String get privateCounterHint =>
      '날짜를 선택해 횟수를 추가하거나 수정하세요. 횟수를 0으로 설정하면 표시가 사라져요.';

  @override
  String get privateRestore => '기록 기능을 다시 켜면 내역을 볼 수 있어요. 알림은 따로 다시 켜야 해요.';

  @override
  String get privateCounterHidden => '‘나의 하루’에서 카운터를 보려면 ‘인간관계’ 영역을 표시해 주세요.';

  @override
  String get voiceTitle => '음성 메모';

  @override
  String get voiceStart => '녹음 시작';

  @override
  String get voiceRecording => '녹음 중';

  @override
  String get voicePaused => '녹음 일시 정지됨';

  @override
  String get voiceResume => '녹음 계속하기';

  @override
  String get voicePause => '녹음 일시 정지';

  @override
  String get voiceFinish => '녹음 종료';

  @override
  String get voicePlay => '녹음 듣기';

  @override
  String get voicePausePlay => '재생 일시 정지';

  @override
  String get voiceRedo => '다시 녹음';

  @override
  String get voiceHint => '오디오 동기화에는 별도 동의가 필요해요. 일기에 글도 추가할 수 있어요.';

  @override
  String get voicePermission => '음성 메모를 녹음하려면 기기 설정에서 Denoti의 마이크 사용을 허용해 주세요.';

  @override
  String get voiceInterrupted => '녹음이 중단됐어요. 계속하기 전에 녹음을 확인해 주세요.';

  @override
  String get voiceTooShort => '녹음이 너무 짧아요. 다시 시도해 주세요.';

  @override
  String get voiceLimit => '최대 녹음 시간인 10분에 도달했어요.';

  @override
  String get voiceUnavailable => '마이크를 사용할 수 없어요. 입력 기기를 확인해 주세요.';

  @override
  String get voiceError => '오디오를 사용할 수 없어요. 다시 시도해 주세요.';

  @override
  String get voiceDraftSaved => '해당 날짜의 일기 초안에 음성 녹음을 저장했어요';

  @override
  String get mediaNoSpace => '저장 공간이 부족해요. 공간을 확보한 후 다시 시도해 주세요.';

  @override
  String get mediaAttach => '일기에 첨부';

  @override
  String get mediaDiscardTitle => '변경 사항을 취소할까요?';

  @override
  String get mediaDiscardHint => '이 첨부 파일에서 저장하지 않은 변경 사항은 사라져요. 일기는 그대로 남아요.';

  @override
  String get mediaDiscard => '변경 사항 취소';

  @override
  String get inkTitle => '손글씨 메모';

  @override
  String get inkPen => '펜';

  @override
  String get inkEraser => '지우개';

  @override
  String get inkUndo => '실행 취소';

  @override
  String get inkRedo => '다시 실행';

  @override
  String get inkClear => '모두 지우기';

  @override
  String get inkPreview => '미리 보기';

  @override
  String get inkEdit => '그림 편집';

  @override
  String get inkHint => '펜, 손가락 또는 마우스로 써 보세요. 메모는 그림으로 저장돼요.';

  @override
  String get inkError => '그림을 열 수 없어요.';

  @override
  String get inkColor => '펜 색상';

  @override
  String get inkSize => '선 두께';

  @override
  String get inkLimit => '더 이상 그릴 수 없어요. 마지막 획을 취소하거나 모두 지워 주세요.';

  @override
  String get mediaVoice => '음성';

  @override
  String get mediaInk => '손글씨';

  @override
  String get mediaRemove => '첨부 파일 삭제';

  @override
  String get mediaRemoveHint => '다른 메모는 그대로 남아요.';

  @override
  String get mediaOpenError => '첨부 파일을 열 수 없어요. 다시 시도해 주세요.';

  @override
  String get mediaMicUsage =>
      '일기에 첨부할 음성 메모를 녹음하려면 마이크가 필요해요. 오디오 동기화에는 별도 동의가 필요해요.';

  @override
  String get voicePlaying => '재생 중';

  @override
  String get journalPromptTitle => '일기 쓰기 알림';

  @override
  String get journalPromptQuestion => '언제 일기를 쓰도록 알려 드릴까요?';

  @override
  String get journalPromptBody => '오늘 하루는 어땠나요? 짧게 기록해 보세요.';

  @override
  String get journalMorning => '아침';

  @override
  String get journalNoon => '점심';

  @override
  String get journalEvening => '저녁';

  @override
  String get journalCustomTime => '직접 설정';

  @override
  String get journalWeekdays => '요일';

  @override
  String get journalChooseDay => '요일을 하나 이상 선택해 주세요.';

  @override
  String get journalSkipSaved => '일기 저장 후 그날은 알림 끄기';

  @override
  String get journalSameTime => '시간이 겹치면 알림이 한 번만 와요.';

  @override
  String get journalCustomHint => '직접 설정한 시간과 다른 알림 시간을 함께 사용할 수 있어요.';

  @override
  String get journalChooseTime => '시와 분을 선택해 주세요.';

  @override
  String get journalPermissionHint => '미리 알림을 받으려면 Denoti의 알림을 허용해 주세요.';

  @override
  String get journalTimeHint => '여러 시간을 선택할 수 있어요.';

  @override
  String get journalChooseSlot => '알림을 받을 시간을 선택해 주세요.';

  @override
  String get journalSavedToday => '오늘 일기는 이미 저장했어요.';

  @override
  String get journalOtherReminders => '기타 미리 알림';

  @override
  String get goalsTitle => '내 목표';

  @override
  String get goalNew => '새 목표';

  @override
  String get goalCreate => '목표 만들기';

  @override
  String get goalName => '목표 이름';

  @override
  String get goalArea => '영역';

  @override
  String get goalRuleTitle => '하루가 인정되는 조건';

  @override
  String get goalNoteRule => '선택한 영역에 메모를 작성하세요. 하루에 한 번만 인정돼요.';

  @override
  String get goalWalkRule => '‘운동’ 영역에서 ‘산책’을 선택하고 시간을 입력하세요.';

  @override
  String get goalNoteDays => '메모를 쓴 날';

  @override
  String get goalWalkFrom => '최소 산책 시간';

  @override
  String get goalPrefs => '무엇을 좋아하세요?';

  @override
  String get goalPark => '공원';

  @override
  String get goalMusic => '음악';

  @override
  String get goalFriends => '친구';

  @override
  String get goalPrefsHint => '취향에 맞춰 도움말을 보여 드려요.';

  @override
  String get goalRemindDays => '미리 알림 요일';

  @override
  String get goalRemindHint => '요일에 관계없이 매일 진행 상황에 반영돼요.';

  @override
  String get goalAlertBody => '목표를 향해 한 걸음 더 나아갈 시간이에요.';

  @override
  String get goalEnd => '목표 종료';

  @override
  String get goalEndHint => '미리 알림이 중지돼요. 이번 주와 지난주까지의 진행 상황은 기록에 남아요.';

  @override
  String get goalEnded => '목표를 종료했어요';

  @override
  String get goalAdded => '목표를 추가했어요';

  @override
  String get goalThisWeek => '이번 주';

  @override
  String get goalLastWeek => '지난주';

  @override
  String get goalEmpty => '진행 중인 목표가 없어요';

  @override
  String get goalEmptyHint => '영역을 고르고 일주일에 며칠을 투자할지 정해 보세요.';

  @override
  String get goalNoAreas => '목표를 만들려면 설정에서 영역을 추가하거나 켜 주세요.';

  @override
  String get goalIdea => '새 목표 아이디어';

  @override
  String get goalWorkHint => '오늘 해낸 일을 적어 보세요.';

  @override
  String get goalParkHint => '공원에서 익숙한 길을 걸어 보세요.';

  @override
  String get goalMusicHint => '좋아하는 음악을 들으며 산책해 보세요.';

  @override
  String get goalFriendsHint => '친구에게 함께 산책하자고 해 보세요.';

  @override
  String get goalCounted => '인정된 기록';

  @override
  String get goalNoEntries => '아직 인정된 기록이 없어요';

  @override
  String get goalReward => '내 보상';

  @override
  String get goalRewardItems => '‘새벽’ 테마와 ‘파도’ 소리';

  @override
  String get goalRewardHint => '목표 달성 보상을 저장했어요. 화면 꾸미기 기능은 추후 제공될 예정이에요.';

  @override
  String get goalArchived => '이전 주의 기록은 보기만 할 수 있어요.';

  @override
  String get goalHistoryEmpty => '지난주에는 목표가 없었어요';

  @override
  String get goalInactive => '영역이 숨겨져 있어 미리 알림을 일시 중지했어요.';

  @override
  String get goalProgressTitle => '목표 진행 상황';

  @override
  String get goalOpenEntry => '기록 열기';

  @override
  String get goalCountedToday => '오늘은 이미 인정됐어요';

  @override
  String get calendarFirstTitle => '여기에 기록이 표시돼요';

  @override
  String get calendarFirstHint => '첫 기록을 남겨 보세요. 나중에 날짜로 찾을 수 있어요.';

  @override
  String get calendarFirstAction => '첫 기록 쓰기';

  @override
  String get calendarNoMatches => '이 달에는 선택한 영역의 기록이 없어요.';

  @override
  String get calendarClearFilter => '모든 영역 보기';

  @override
  String get calendarToday => '오늘로 이동';

  @override
  String get archiveWeek => '주간 통계';

  @override
  String get archiveWeekEmpty => '이 주에는 기록이 없어요.';

  @override
  String statsRatedOf(String count, String total) {
    return '평가한 날 · $total일 중 $count일';
  }

  @override
  String statsHighDays(String count, String total) {
    return '$total일 중 $count일에 4점이나 5점을 줬어요.';
  }

  @override
  String get statsViewEntries => '모든 기록 보기';

  @override
  String get statsBestMonth => '기분이 가장 좋았던 달';

  @override
  String get statsStreak => '최장 연속 기록(일)';

  @override
  String get statsUnrated => '점수가 없는 기록';

  @override
  String get statsRatings => '평가 수';

  @override
  String get statsPrevious => '이전 기간';

  @override
  String get statsNext => '다음 기간';

  @override
  String get statsCurrent => '현재 기간';

  @override
  String get statsPeriod => '요약 기간';

  @override
  String statsThrough(String date) {
    return '$date까지';
  }

  @override
  String get statsYearEmpty => '이 해에는 기록이 없어요';

  @override
  String get statsSample => '예시 · 주간 요약';

  @override
  String get statsStart => '어떨 때 기분이 좋아지나요?';

  @override
  String get statsHint =>
      '하루에 점수를 매기고 무엇을 했는지 적어 보세요. 며칠이 지나면 언제 기분이 더 좋았는지 알 수 있어요.';

  @override
  String get statsChange => '이전 주 같은 요일과 비교';

  @override
  String get statsInsight => '한눈에 보는 이번 주';

  @override
  String statsPeak(String score) {
    return '가장 좋은 기분 · 5점 만점에 $score점';
  }

  @override
  String get statsNoRatings => '기분에 점수를 매기면 평균을 볼 수 있어요.';

  @override
  String get statsFieldSummary => '추가 항목';

  @override
  String get statsAverage => '평균';

  @override
  String get statsWalks => '산책 횟수';

  @override
  String get statsWalkTime => '총 산책 시간';

  @override
  String get statsTimedWalks => '시간을 기록한 산책 횟수';

  @override
  String get statsScaleNote => '같은 방식으로 매긴 점수만 비교해요.';

  @override
  String get statsNoAreaScore => '이 기간에는 이 영역에 매긴 점수가 없어요.';

  @override
  String get statsRelated => '관련 일기';

  @override
  String get statsWalkMood => '산책과 기분';

  @override
  String get statsWithWalk => '산책 표시 있음';

  @override
  String get statsNoWalkMark => '산책 표시 없음';

  @override
  String get statsWalkMissing =>
      '비교하려면 산책을 표시한 날과 표시하지 않은 날 모두 기분에 점수를 매겨 주세요.';

  @override
  String get statsWalkCaution =>
      '일주일만으로는 결론을 내리기 어려워요. 표시하지 않은 날에도 산책했을 수 있어요.';

  @override
  String get statsLocalTip => '내 기록을 바탕으로 이 기기에서 만든 제안';

  @override
  String statsWalkIdea(String minutes) {
    return '$minutes분 동안 산책해 보는 건 어때요? 다녀온 뒤 기분에 점수를 매겨 보세요.';
  }

  @override
  String get statsWalkPlan => '산책 계획 보기';

  @override
  String get statsCreateWalk => '산책 계획 세우기';

  @override
  String get statsEnableSport => '산책 계획을 세우려면 ‘운동’ 영역을 켜 주세요.';

  @override
  String get statsWalkDiff => '평균 기분 점수 차이';

  @override
  String get statsRatedDays => '점수를 매긴 날';

  @override
  String get statsWalkDays => '산책을 표시한 날';

  @override
  String get statsLowest => '가장 낮은 기분 점수';

  @override
  String get planWhenAlert => '알림을 받을 시간';

  @override
  String get planAlertPast => '알림 시간이 지났어요.';

  @override
  String get planAlertMissing => '이날은 시계를 앞으로 돌리기 때문에 이 시각이 건너뛰어져요.';

  @override
  String get planAlertNone => '이 할 일에 예정된 알림이 없어요.';

  @override
  String get planAlertSkip => '알림 없이 저장할까요?';

  @override
  String get planAlertLater => '아직 시간이 지나지 않은 알림만 예약돼요.';

  @override
  String get planAlertFull =>
      '알림 예약 개수가 한도에 도달했어요. 할 일 날짜가 가까워지면 Denoti를 열어 일정을 업데이트해 주세요.';

  @override
  String get planSaved => '할 일을 저장했어요';

  @override
  String get planAlertScheduled => '알림을 예약했어요';

  @override
  String get planAlertNotSet => '알림이 예약되지 않았어요';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes분 전';
  }

  @override
  String get planHourBefore => '1시간 전';

  @override
  String get repeatReminderMonth =>
      '선택한 날짜가 없는 달에는 말일에 미리 알림을 보내요. 이후에는 원래 일정을 따라요.';

  @override
  String get repeatAlarmMonth => '선택한 날짜가 없는 달에는 말일에 알람이 울려요. 이후에는 원래 일정을 따라요.';

  @override
  String get repeatTaskCount => '예정된 할 일은 건너뛰어도 한 번으로 계산해요.';

  @override
  String get repeatReminderCount =>
      '미리 알림은 설정한 시간마다 한 번씩 계산해요. 일시 정지해도 일정은 늘어나지 않아요.';

  @override
  String get repeatAlarmCount =>
      '예정된 알람은 한 번씩 계산해요. 다시 알림을 사용해도 반복 횟수는 늘어나지 않아요.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return '하루 $times회 · 총 $days일';
  }

  @override
  String get repeatLastAlert => '마지막 알림';

  @override
  String get repeatLastAlarm => '마지막 알람';

  @override
  String get soundRemoveFailed => '소리를 삭제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get soundFromArea => '영역별 알림음';

  @override
  String get soundFromGroup => '그룹 알림음';

  @override
  String get soundForReminder => '이 미리 알림';

  @override
  String get scheduleStartHint => '선택한 날부터 일정을 시작해요.';

  @override
  String get scheduleEndTitle => '종료일';

  @override
  String get scheduleEndHint => '이날도 일정에 포함돼요.';

  @override
  String get scheduleChooseEnd => '날짜 선택';

  @override
  String scheduleTaskAt(String time) {
    return '$time에 할 일';
  }

  @override
  String get scheduleStartInvalid => '시작일은 마지막 날과 같거나 그보다 빠른 날짜로 선택해 주세요.';

  @override
  String get notesAllTab => '전체';

  @override
  String get notesFolders => '폴더';

  @override
  String get notesFolder => '폴더';

  @override
  String get notesFolderName => '폴더 이름';

  @override
  String get notesUnfiled => '미분류';

  @override
  String get notesMyFolders => '내 폴더';

  @override
  String get notesByDate => '날짜별';

  @override
  String get notesNewFolder => '새 폴더';

  @override
  String get notesEditFolder => '폴더 편집';

  @override
  String get notesFolderColor => '폴더 색상';

  @override
  String get notesMoveFolder => '폴더 이동';

  @override
  String get notesMove => '폴더로 이동';

  @override
  String get notesDeleteFolder => '폴더를 삭제할까요?';

  @override
  String get notesDeleteFolderHint => '메모는 미분류로 이동하고 하위 폴더는 한 단계 위로 이동합니다.';

  @override
  String get notesSorting => '정렬 방식';

  @override
  String get notesSortName => '이름순';

  @override
  String get notesSortChanged => '최근 수정순';

  @override
  String get notesSortNew => '최신순';

  @override
  String get notesSortOld => '오래된 순';

  @override
  String get notesSortManual => '사용자 지정 순서';

  @override
  String get notesFolderSearch => '폴더 검색';

  @override
  String get notesEmptyFolder => '빈 폴더';

  @override
  String get notesSubfolders => '하위 폴더';

  @override
  String get notesLinkDay => '날짜 연결';

  @override
  String get notesCreate => '메모 작성';

  @override
  String get notesEmptyTitle => '처음 떠오른 생각을 적어 보세요';

  @override
  String get notesEmptyBody => '몇 단어로 시작해 보세요.';

  @override
  String get notesSearch => '메모 검색';

  @override
  String get notesPinned => '고정된 메모';

  @override
  String get notesRecent => '최근 메모';

  @override
  String get notesResults => '검색 결과';

  @override
  String get notesNoResults => '메모를 찾을 수 없어요';

  @override
  String get notesClearSearch => '검색어 지우기';

  @override
  String get notesTitle => '제목';

  @override
  String get notesBody => '떠오른 생각을 적어 보세요…';

  @override
  String get notesSaving => '저장 중…';

  @override
  String get notesSaveError => '메모를 저장하지 못했어요. 작성한 내용은 편집 화면에 남아 있어요.';

  @override
  String get notesPin => '메모 고정';

  @override
  String get notesUnpin => '메모 고정 해제';

  @override
  String get notesDelete => '메모 삭제';

  @override
  String get notesDeleteTitle => '이 메모를 삭제할까요?';

  @override
  String get notesDeleteBody => '메모와 연결 정보가 삭제돼요. 일기와 할 일은 그대로 남아요.';

  @override
  String get notesActionError => '메모를 업데이트하지 못했어요. 다시 시도해 주세요.';

  @override
  String get notesEmptyError => '메모를 저장하려면 제목이나 내용을 입력해 주세요.';

  @override
  String get notesEdit => '메모 편집';

  @override
  String get noteLink => '연결';

  @override
  String get noteLinkTitle => '메모 연결';

  @override
  String get noteLinkHint => '여러 항목을 연결할 수 있어요.';

  @override
  String get noteUnlink => '연결 해제';

  @override
  String get noteLinkTask => '할 일 선택';

  @override
  String get noteLinkArea => '영역 선택';

  @override
  String get noteLinkDay => '날짜 선택';

  @override
  String get noteLinkSeries => '모든 반복 일정';

  @override
  String get noteLinkOnce => '이번만';

  @override
  String get noteLinkDayHint => '날짜를 연결해도 그날의 평가와 통계는 바뀌지 않아요.';

  @override
  String get noteLinkNoResults => '검색 결과가 없어요';

  @override
  String get notesForDay => '선택한 날의 메모';

  @override
  String get notesAll => '모든 메모';

  @override
  String get notesLinkExisting => '기존 메모 연결';

  @override
  String get notesNoneForDay => '아직 이날의 메모가 없어요';

  @override
  String get notesLinkEmpty => '연결할 다른 메모가 없어요';

  @override
  String get notesUnlinkDayHint => '메모는 목록에 남고 다른 연결도 유지돼요.';

  @override
  String get notesForDayFilter => '선택한 날';

  @override
  String get notesForArea => '영역별 메모';

  @override
  String get notesAllInArea => '영역 전체';

  @override
  String notesOnDate(String date) {
    return '$date 메모';
  }

  @override
  String get notesNoneForArea => '이 영역에 아직 메모가 없어요';

  @override
  String get notesNoneForAreaDay => '선택한 날에 이 영역의 메모가 없어요';

  @override
  String get notesUnlinkAreaHint => '메모와 다른 연결은 그대로 유지돼요.';

  @override
  String get notesInactiveArea =>
      '이 영역은 숨겨졌거나 삭제됐어요. 메모를 연결하려면 ‘나의 하루’로 복원하세요.';

  @override
  String get notesCreateHere => '여기에 만들기';

  @override
  String get notesNoActiveAreas => '메모를 연결하려면 ‘하루’에서 영역을 추가하세요.';

  @override
  String get notesLinkAreaDay => '메모가 이 영역과 선택한 날에 모두 연결돼요.';

  @override
  String get notesForTask => '할 일 메모';

  @override
  String get notesThisOccurrence => '이번 일정';

  @override
  String get notesNoneForTask => '이 할 일에 아직 메모가 없어요';

  @override
  String get notesNoneForOccurrence => '이번 일정에 아직 메모가 없어요';

  @override
  String get notesNoneForSeries => '모든 반복 일정에 연결된 메모가 아직 없어요';

  @override
  String get notesUnlinkTaskHint => '메모와 다른 연결은 그대로 유지돼요.';

  @override
  String get notesUnlinkSeriesHint =>
      '메모가 더 이상 모든 반복 일정에 공통으로 표시되지 않아요. 개별 일정과의 연결은 유지돼요.';

  @override
  String get notesAttachSeriesHint => '이 할 일이 반복될 때마다 메모를 확인할 수 있어요.';

  @override
  String get notesAttachOccurrenceHint => '메모가 이번 일정에만 연결돼요.';

  @override
  String get notesTaskUnavailable => '이번 일정은 더 이상 사용할 수 없어요.';

  @override
  String get notesTaskCalendarHint => '할 일이 예정된 날을 선택하세요.';

  @override
  String get notesTextMode => '텍스트';

  @override
  String get notesReadMode => '읽기';

  @override
  String get notesFormatting => '서식';

  @override
  String get notesPlain => '서식 없음';

  @override
  String get notesHeading => '제목';

  @override
  String get notesBold => '굵게';

  @override
  String get notesItalic => '기울임꼴';

  @override
  String get notesBullets => '글머리 기호 목록';

  @override
  String get notesNumbered => '번호 매기기 목록';

  @override
  String get notesChecklist => '체크리스트';

  @override
  String get notesQuote => '인용문';

  @override
  String get notesCode => '코드';

  @override
  String get notesStrike => '취소선';

  @override
  String get notesLargerText => '글자 키우기';

  @override
  String get notesNormalText => '기본 글자 크기';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => '실행 취소';

  @override
  String get notesRedo => '다시 실행';

  @override
  String get notesImportFile => '.md 가져오기';

  @override
  String get notesExportFile => '.md로 저장';

  @override
  String get notesFilePreview => '읽기 전용';

  @override
  String get notesFileCopyHint => 'Denoti에 사본을 추가해요. 원본 파일은 그대로 유지돼요.';

  @override
  String get notesFileAdd => '메모에 추가';

  @override
  String get notesFileInvalid => 'UTF-8로 인코딩된 .md 또는 .markdown 텍스트 파일을 선택하세요.';

  @override
  String get notesFileTooLarge => '2MB 이하의 파일을 선택하세요.';

  @override
  String get notesFileEmpty => '파일에 텍스트가 없어요.';

  @override
  String get notesFileReadError => '파일을 읽을 수 없어요.';

  @override
  String get notesFileChooseAnother => '다른 파일 선택';

  @override
  String get notesFileWriteError => '파일을 저장할 수 없어요. 다른 위치를 선택하거나 다시 시도하세요.';

  @override
  String get notesFileSaved => '파일을 저장했어요';

  @override
  String get notesFileExportTitle => '파일로 저장';

  @override
  String get notesFileExportHint =>
      '파일에는 제목과 본문만 포함돼요. 연결 정보는 Denoti에 남아요. 앱 비밀번호로는 이 파일을 보호할 수 없어요.';

  @override
  String get notesFileBack => '메모로 돌아가기';

  @override
  String get notesFileName => '파일 이름';

  @override
  String get notesFileDuplicate => '이미 같은 메모가 있어요. 계속하면 사본이 하나 더 생겨요.';

  @override
  String get notesFileUnsupported => '이 기기에서는 파일을 선택할 수 없어요.';

  @override
  String get hideKeyboard => '키보드 숨기기';

  @override
  String get localDevice => '일기는 이 기기에만 저장돼요';

  @override
  String get settingsDevice => '이 기기에 저장';

  @override
  String get storagePrivacy =>
      '기록은 이 기기에 저장됩니다. 동의하면 Denoti가 종단 간 암호화를 사용하여 인증된 기기 간에 변경 사항을 동기화합니다. 서버는 저장이 확인되는 즉시 또는 늦어도 30일 후에 변경 사항을 삭제합니다.';

  @override
  String get welcomeTasksDetail => '한 번만 할 일과 반복할 일을 설정하세요.';

  @override
  String get subtaskList => '하위 할 일';

  @override
  String get subtaskAdd => '하위 할 일 추가';

  @override
  String get subtaskEdit => '하위 할 일 수정';

  @override
  String get subtaskDetails => '설명';

  @override
  String get subtaskClose => '하위 할 일 완료';

  @override
  String get subtaskRemoved => '하위 할 일을 완료했어요';

  @override
  String get areaCloseToday => '이 날짜의 영역을 완료로 표시';

  @override
  String get areaReopenToday => '완료 표시 해제';

  @override
  String get areaClosedToday => '이 날짜의 영역을 완료로 표시했어요';

  @override
  String get areaUndo => '실행 취소';

  @override
  String get timerNotifications => '타이머 알림';

  @override
  String get timerLockScreen => '잠금 화면에 표시';

  @override
  String get timerLockDenied => 'iPhone 설정에서 Denoti의 실시간 현황을 허용해 주세요.';

  @override
  String get timerLockFailed => '잠금 화면에 타이머를 표시할 수 없어요.';

  @override
  String get timerNextTask => '다음';

  @override
  String get timerPause => '일시 정지';

  @override
  String get timerResume => '재개';

  @override
  String get timerEndedBody => '시간이 다 됐어요. Denoti에서 타이머를 확인하세요.';

  @override
  String get buildLabel => '빌드';

  @override
  String get workTimer => '타이머';

  @override
  String get workEndTime => '종료 시간';

  @override
  String get workTimerReset => '타이머 초기화';

  @override
  String get workTimerResetHint => '타이머와 누적 시간이 초기화돼요.';

  @override
  String get workTimerExpired => '시간이 다 됐어요';

  @override
  String get workTimerAlert => '종료 시 알림 받기';

  @override
  String get workTimerRunning => '진행 중';

  @override
  String get subtaskClearConfirm => '하위 할 일을 유지하고 이 할 일을 완료할까요?';

  @override
  String get workScheduleConfirm =>
      '일정을 변경하면 일부 반복 일정과 해당 타이머 및 하위 할 일이 삭제돼요. 변경 사항을 저장할까요?';

  @override
  String get healthIntegrations => '연동';

  @override
  String get healthAutoImport => '일기에 자동으로 추가';

  @override
  String get healthAutoHint =>
      '이전 날짜를 포함해 수면 시간과 각 운동의 종류 및 시간이 자동으로 업데이트됩니다. 동기화를 켜면 이 정보가 신뢰하는 기기로 전송됩니다.';

  @override
  String get healthAutoRemove =>
      '해제한 카테고리의 자동 집계 결과를 일기와 동기화된 기기에서 삭제할까요? 직접 입력한 기록은 유지됩니다.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => '운동';

  @override
  String get healthHint =>
      '이 iPhone에서 선택한 데이터를 미리 봅니다. Denoti는 이 데이터를 일기에 저장하거나 서버로 전송하지 않습니다.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      '건강 앱에서 프로필 → 앱 및 서비스 → Connect를 열고 수면 및 운동 데이터 쓰기를 허용하세요. Garmin Connect를 열어 둔 채 시계를 동기화하세요. Denoti에서 선택한 데이터 읽기를 허용하세요.';

  @override
  String get healthSourceReview =>
      'Denoti로 돌아오면 열어 둔 미리보기가 자동으로 업데이트됩니다. 두 출처에 같은 운동이 표시되면 한 번만 추가하세요.';

  @override
  String get healthSources => '데이터 출처';

  @override
  String get healthSourceSetup => '앱 연결 방법';

  @override
  String get healthStravaGuide =>
      'Strava에서 나 → 설정 → 앱 및 기기 관리 → Health로 이동하세요. ‘+’ → ‘Connect’를 누르고 운동 데이터 쓰기를 허용한 다음 ‘Send to Health’를 켜세요.';

  @override
  String get healthPolarGuide =>
      'Polar Flow에서 더 보기 → 일반 설정으로 이동해 Apple Health를 켜세요. 수면 및 운동 데이터 쓰기를 허용하세요. 데이터가 표시되지 않으면 ‘지금 동기화’를 누르세요.';

  @override
  String get healthOuraGuide =>
      'Oura 메뉴에서 설정 → 데이터 공유 → Apple Health로 이동해 ‘Connect to Health’를 켜세요. 수면 단계가 포함된 수면 데이터와 운동 데이터 쓰기를 허용하세요. Gen3 이상은 활성 Oura 멤버십이 필요합니다.';

  @override
  String get healthSleepStages => '수면 단계';

  @override
  String get healthSleepCore => '얕은 수면';

  @override
  String get healthSleepDeep => '깊은 수면';

  @override
  String get healthSleepREM => '렘수면';

  @override
  String get healthSleepUnspecified => '단계 미지정';

  @override
  String get healthAllSources => '모든 출처';

  @override
  String get healthWorkoutDuplicate =>
      '여러 출처에서 같은 운동을 기록했을 수 있습니다. 추가할 기록을 선택하세요.';

  @override
  String get healthRead => '접근 권한 요청 및 미리보기';

  @override
  String get healthUnavailable => '이 기기에서는 Apple 건강 앱을 사용할 수 없습니다.';

  @override
  String get healthEmpty => '표시할 기록이 없습니다';

  @override
  String get healthHelp =>
      '건강 → 프로필 → 앱에서 Denoti의 접근 권한을 확인하세요. 직접 입력할 수도 있습니다.';

  @override
  String get healthError => '데이터를 읽지 못했습니다. 다시 시도하세요.';

  @override
  String get healthCancelled => '요청이 취소되었습니다.';

  @override
  String get healthSleepWindow => '야간 수면은 잠에서 깬 날짜에 기록됩니다. 낮잠은 따로 추가할 수 있습니다.';

  @override
  String get healthOverlap => '시간이 겹치는 운동은 합계에서 제외됩니다.';

  @override
  String get healthWalking => '걷기';

  @override
  String get healthRunning => '달리기';

  @override
  String get healthCycling => '사이클링';

  @override
  String get healthSwimming => '수영';

  @override
  String get healthOtherWorkout => '기타 운동';

  @override
  String get healthTotal => '합계';

  @override
  String get healthPreview => '미리보기';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => '근력 운동';

  @override
  String get healthHiking => '하이킹';

  @override
  String get healthYoga => '요가';

  @override
  String get healthHiit => '고강도 인터벌 트레이닝';

  @override
  String get healthElliptical => '일립티컬';

  @override
  String get healthRowing => '조정';

  @override
  String get healthPilates => '필라테스';

  @override
  String get healthAdd => '이날에 추가';

  @override
  String get healthSkip => '건너뛰기';

  @override
  String get healthAdded => '이날에 추가됨';

  @override
  String get healthSkipped => '건너뜀';

  @override
  String get healthKeep => '직접 입력한 기록 유지';

  @override
  String get healthSeparate => '별도로 합산';

  @override
  String get healthConflict => '이미 합산된 운동인가요?';

  @override
  String get healthConflictHint => '다른 운동이라면 별도로 합산하세요. 기존 기록과 타이머는 그대로 유지됩니다.';

  @override
  String get healthManual => '직접 입력한 기록';

  @override
  String get healthReplace => '시간이 겹치는 운동을 대체할까요?';

  @override
  String get healthReplaceHint => '선택한 운동만 합계에 포함됩니다.';

  @override
  String get healthShowSport => '‘나의 하루’에 ‘운동’ 표시';

  @override
  String get healthClear => '운동 선택 내역 지우기';

  @override
  String get healthClearHint =>
      '이 iPhone에 저장된 이 일지의 선택 내역을 모두 지울까요? 건강 앱 기록과 직접 입력한 기록은 그대로 유지됩니다.';

  @override
  String get healthMissing =>
      '확인한 운동 중 일부를 불러올 수 없습니다. 건강 앱에서 기록과 접근 권한을 확인하세요.';

  @override
  String get healthClearDay => '이날의 선택 내역 지우기';

  @override
  String get healthClearDayHint =>
      '이 iPhone에서 이날의 운동 선택 내역을 지울까요? 직접 입력한 기록과 건강 앱 데이터는 그대로 유지됩니다.';

  @override
  String get healthWorkoutHint =>
      '이 iPhone의 ‘운동’에는 확인한 운동만 표시됩니다. 건강 데이터는 서버로 전송되지 않습니다.';

  @override
  String get healthFrom => 'Apple 건강 앱에서 가져옴';

  @override
  String get healthReview => '운동 검토';

  @override
  String get healthNight => '야간 수면';

  @override
  String get healthNap => '낮잠';

  @override
  String get healthReviewSleep => '수면 기록 검토';

  @override
  String get healthSleepHint =>
      '이 iPhone의 ‘수면’에는 확인한 기록만 표시됩니다. 데이터는 이 기기에만 저장됩니다.';

  @override
  String get healthSleepManual =>
      '직접 입력한 기록이 있습니다. 이 기록을 유지하거나 건강 앱의 수면 기록을 따로 표시할 수 있습니다. 시간은 중복으로 합산되지 않습니다.';

  @override
  String get healthSleepSeparate => '따로 표시';

  @override
  String get healthSleepOverlap => '수면 구간마다 출처를 하나만 선택하세요.';

  @override
  String get healthSleepReplace => '이 수면 구간에 선택한 출처를 변경할까요?';

  @override
  String get healthShowSleep => '‘나의 하루’에 ‘수면’ 표시';

  @override
  String get healthSleepMissing =>
      '일부 수면 기록을 불러올 수 없습니다. 건강 앱에서 기록과 접근 권한을 확인하세요.';

  @override
  String get healthClearSleep => '수면 선택 내역 지우기';

  @override
  String get healthClearSleepDay => '이날의 수면 선택 내역 지우기';

  @override
  String get healthClearSleepHint =>
      '이 iPhone에서 이 일지의 수면 선택 내역을 지울까요? 직접 입력한 기록과 건강 앱 데이터는 그대로 유지됩니다.';

  @override
  String get healthClearSleepDayHint =>
      '이날의 수면 선택 내역을 지울까요? 직접 입력한 기록과 건강 앱 데이터는 그대로 유지됩니다.';

  @override
  String get healthAsNap => '낮잠으로 표시';

  @override
  String get healthAsNight => '야간 수면으로 표시';
}
