// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class StringsZh extends Strings {
  StringsZh([String locale = 'zh']) : super(locale);

  @override
  String get welcomeTitle => '是什么让你\n过得更开心？';

  @override
  String get welcomeJournal => '心情与笔记';

  @override
  String get welcomeJournalDetail => '分别为工作、运动和人际关系打分。';

  @override
  String get welcomePlans => '重复计划';

  @override
  String get welcomePlansDetail => '设置任务、提醒和闹钟。';

  @override
  String get welcomeStats => '统计与日历';

  @override
  String get welcomeStatsDetail => '看看哪些日子心情更好。';

  @override
  String get localPhone => '日记只保存在手机上';

  @override
  String get localMac => '日记只保存在 Mac 上';

  @override
  String get localDetail => '免费使用，无需注册。';

  @override
  String get sync => '跨设备同步';

  @override
  String get syncDetail => '即将推出 · 每月 \$5';

  @override
  String get syncPrivacy => '服务器会将加密的更改保留至送达，最长 30 天。';

  @override
  String get syncOnlineOnly => '两台设备必须同时在线。在另一台设备确认收到更改之前，更改会保留在做出更改的设备上。';

  @override
  String get syncConsentRequired => '启用延迟投递需要你重新同意。';

  @override
  String get syncQueueConsent => '启用延迟投递';

  @override
  String get syncQueueTerms =>
      '打开 Denoti 时，即使另一台设备离线，也会自动接收更改。同步采用端到端加密。关闭同步会停止收发。接收设备确认保存后，服务器就会删除已收到的更改，最长保留 30 天。';

  @override
  String get authTitle => '账户';

  @override
  String get authLocal => '本地模式';

  @override
  String get authLocalInfo =>
      '登录后，Denoti 会在同一账号的设备之间自动同步双方都选中的类别，包括历史记录、修改和删除操作。启用相应类别后，还会同步计数器的每日计数以及任务与“人际关系”的关联。';

  @override
  String get authUnavailable => '此版本尚未配置登录功能。';

  @override
  String get authSignIn => '无需 Denoti 密码即可登录';

  @override
  String get authEnter => '登录 Denoti';

  @override
  String authContinueWith(String provider) {
    return '使用 $provider 登录';
  }

  @override
  String get authConnected => '已登录';

  @override
  String get authMethods => '登录方式';

  @override
  String get authCode => '一次性验证码';

  @override
  String get authCodeHint => '从浏览器中的 Denoti 页面复制 12 位验证码，并在 2 分钟内粘贴到这里。';

  @override
  String get authCodeInvalid => '此验证码无效或已过期。请重新登录。';

  @override
  String get authLink => '添加登录方式';

  @override
  String get authConfirmLink => '要将此登录方式添加到当前个人资料吗？请仅使用你自己的账户。';

  @override
  String get authConflict => '此登录方式已关联其他个人资料，或已添加到当前个人资料。';

  @override
  String get authError => '登录失败，请重试。';

  @override
  String get authSignOut => '退出登录';

  @override
  String get authSessionEnded => '会话已结束，请重新登录。';

  @override
  String get authSignOutError => '无法结束服务器上的会话。请检查网络连接后重试。';

  @override
  String get trustTitle => '受信任的设备';

  @override
  String get trustStart => '重新连接';

  @override
  String get trustHere => '此设备';

  @override
  String get trustReady => '已信任';

  @override
  String get trustRefresh => '刷新列表';

  @override
  String get trustRevoke => '撤销访问权限';

  @override
  String get trustRevokeHint => '该设备将退出登录，本地记录将保留。如需重新连接，请在该设备上重新登录。';

  @override
  String get trustReset => '更换设备密钥';

  @override
  String get trustResetHint => '当前密钥将被删除，会话将结束。请重新登录以创建新密钥。';

  @override
  String get trustDelete => '删除个人资料';

  @override
  String get trustDeleteHint => '你的个人资料、登录方式和所有设备上的会话都将被永久删除。本地日记内容将保留。';

  @override
  String get trustError => '无法确认访问权限。请刷新列表后重试。';

  @override
  String get trustUnlock => '允许访问钥匙串';

  @override
  String get trustUnlockHint =>
      '要恢复登录，请允许 Denoti 读取 macOS 钥匙串中保存的会话。请仅在系统对话框中输入密码。';

  @override
  String get syncAwaitingPair => '在另一台设备上登录同一账号，即可自动开始同步。';

  @override
  String get syncUpdateDevice => '请在另一台设备上更新并打开 Denoti。';

  @override
  String get trustVaultError => '安全存储不可用。请解锁设备后重试。';

  @override
  String get trustSignOutHint => '退出登录会删除此设备的密钥。本地日记内容将保留。';

  @override
  String get syncConflicts => '有冲突的更改';

  @override
  String get syncConflictHint => '选择要保留的版本。其他字段将保持不变。';

  @override
  String get syncNoConflicts => '所有冲突均已解决。';

  @override
  String get syncQueue => '等待送达';

  @override
  String get syncToSend => '等待发送';

  @override
  String get syncOnServer => '已在服务器上';

  @override
  String get syncNeedsChoice => '需要选择';

  @override
  String get syncCompare => '比较版本';

  @override
  String get syncDecideLater => '稍后决定';

  @override
  String get syncOtherDevice => '其他设备';

  @override
  String get syncMergeManually => '手动合并';

  @override
  String get syncKeepBoth => '保留两个版本';

  @override
  String get syncPreview => '预览';

  @override
  String get syncOriginal => '原件';

  @override
  String get syncCopy => '副本';

  @override
  String get syncLinks => '关联';

  @override
  String get syncNoLinks => '无关联';

  @override
  String get syncChoose => '保留此版本';

  @override
  String get syncRemoved => '删除记录';

  @override
  String get syncKeep => '保留记录';

  @override
  String get syncCleared => '清空字段';

  @override
  String get syncLocalVersion => '在此设备上';

  @override
  String get syncStale => '记录已更改。请重新查看各个版本。';

  @override
  String get syncAreaName => '分类名称';

  @override
  String get syncAreaIcon => '分类图标';

  @override
  String get syncAreaQuestion => '分类问题';

  @override
  String get syncCounterValue => '每日计数';

  @override
  String get syncRelationshipLink => '任务与“人际关系”的关联';

  @override
  String get syncEntry => '记录';

  @override
  String get syncQueueHint =>
      '在所有接收设备确认保存之前，更改会保留在此设备的队列中。开启延迟投递后，服务器会将加密的更改保留最多 30 天。';

  @override
  String get syncStart => '开启同步';

  @override
  String get syncScope =>
      '已验证的设备只会同步双方都启用的类别，包括已保存的历史记录、新增记录、修改和删除操作。根据你的选择，还可能同步计数器的设置、每日计数以及任务与“人际关系”的关联。';

  @override
  String get syncCategories => '同步类别';

  @override
  String get syncCategoriesHint =>
      '此选择仅适用于本设备。只有两台设备都启用的类别才会同步已保存的历史记录、新增记录、修改和删除操作。关闭某个类别时，依赖它的类别也会关闭。本地数据会保留。附件同步需单独开启。';

  @override
  String syncRequires(String categories) {
    return '请先启用$categories';
  }

  @override
  String get syncCatDay => '每日心情和文字';

  @override
  String get syncCatAreas => '领域、字段及顺序';

  @override
  String get syncCatEntries => '领域记录和评分';

  @override
  String get syncCatPlans => '任务、重复设置和子任务';

  @override
  String get syncCatNotes => '随记和关联';

  @override
  String get syncCatTimers => '计时器';

  @override
  String get syncCatGoals => '目标和奖励';

  @override
  String get syncCatReminders => '提醒和预警';

  @override
  String get syncCatAlarms => '闹钟';

  @override
  String get syncCatCounter => '计数器和每日计数';

  @override
  String get syncCatRelationships => '任务与“人际关系”的关联';

  @override
  String get syncCatRules => '应用使用时间限额规则';

  @override
  String get syncCatPreferences => '语言、主题和统计卡片';

  @override
  String get syncAttachments => '语音笔记和绘画';

  @override
  String get syncAttachmentsHint => '请在两台兼容设备上分别开启。';

  @override
  String get syncAttachmentsConsent =>
      '已验证的设备将同步所有已保存日记中的语音笔记和绘画，包括过去的记录、修改和删除。草稿和超过 5 MiB 的文件仅保留在此设备上。关闭此选项不会删除已保存的副本。';

  @override
  String get syncAttachmentsLarge => '超过 5 MiB 的本地文件';

  @override
  String get syncAttachmentKeep => '保留附件';

  @override
  String get syncExcluded =>
      '“人际关系”领域的笔记和其他记录、生理周期数据、草稿、健康数据和安全设置仅保留在此设备上。语音笔记和绘画需要单独授权。';

  @override
  String get syncWaiting => '等待同步';

  @override
  String get syncSending => '正在发送更改…';

  @override
  String get syncOnline => '已连接';

  @override
  String get syncRetrying => '将自动重试';

  @override
  String get syncLastExchange => '上次同步成功时间';

  @override
  String get syncNever => '尚未同步';

  @override
  String get syncQueued => '其中已存到服务器';

  @override
  String get syncExpires => '最近到期时间';

  @override
  String get syncNoPackets => '队列为空';

  @override
  String get syncRecovering => '正在重新核对';

  @override
  String get syncFailed => '同步失败';

  @override
  String get syncConnectionError => '请检查网络连接，并确认服务器是否可用。';

  @override
  String get syncLocalError => '无法在此设备上准备更改。';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncServerMissing => '此版本尚未配置同步服务器。';

  @override
  String get syncNeedsPeer => '正在等待其他设备';

  @override
  String get syncWaitingDelivery => '正在等待送达确认';

  @override
  String get syncReconcileHint => '保留期已过。Denoti 将重新发送最新的更改。';

  @override
  String get supportTitle => '帮助与支持';

  @override
  String get supportWrite => '联系我们';

  @override
  String get supportIntro => 'Denoti 团队会在 Telegram 私密聊天中收到你的消息。';

  @override
  String get supportTopic => '主题';

  @override
  String get supportBug => '错误';

  @override
  String get supportIdea => '建议';

  @override
  String get supportQuestion => '提问';

  @override
  String get supportMessage => '消息';

  @override
  String get supportHint => '发生了什么？哪些地方可以改进？';

  @override
  String get supportContact => '回复联系方式';

  @override
  String get supportContactHint => '电子邮箱或 @username';

  @override
  String get supportNoContact => '未提供联系方式时，我们无法回复。';

  @override
  String get supportInvalidContact =>
      '请输入有效的邮箱地址或 Telegram 用户名（格式为 @username）。';

  @override
  String get supportDevice => '附上平台和应用版本';

  @override
  String get supportPrivacyTitle => '发送内容';

  @override
  String get supportScreenshotAdd => '添加截图';

  @override
  String get supportScreenshot => '截图';

  @override
  String get supportScreenshotPreview => '查看截图';

  @override
  String get supportScreenshotRemove => '移除截图';

  @override
  String get supportScreenshotError => '无法打开这张图片，请选择其他图片。';

  @override
  String supportScreenshotLimit(int limit) {
    return '附带截图的消息最多可输入 $limit 个字符。请缩短内容或移除截图。';
  }

  @override
  String get supportPrivacy => '仅附上你选择的截图。请遮住密码和访问码。日记内容和错误日志不会自动添加。';

  @override
  String get supportSend => '发送';

  @override
  String get supportSending => '正在发送…';

  @override
  String get supportSent => '消息已送达';

  @override
  String get supportThanks => '感谢你帮助我们改进 Denoti！';

  @override
  String get supportNew => '新建反馈';

  @override
  String get supportOffline => '网络未连接';

  @override
  String get supportDraftSaved => '草稿已保存在此设备上。';

  @override
  String get supportDraftError => '无法将草稿保存在此设备上。';

  @override
  String get supportUnknown => '等待确认';

  @override
  String get supportUnknownDetail => '暂时无法确认消息是否已送达。请先查看状态，避免重复发送。';

  @override
  String get supportCheck => '查看状态';

  @override
  String get supportLimited => '请求过多，请在一分钟后重试。';

  @override
  String get supportDailyLimit => '此网络在 24 小时内最多可发送 5 条请求。请稍后再试。';

  @override
  String get supportUnavailable => '发送失败，请稍后重试。';

  @override
  String get supportInvalid => '请检查消息内容和联系方式。';

  @override
  String get supportRetry => '重新发送';

  @override
  String get supportNumber => '反馈编号';

  @override
  String get supportReply => '我们将通过你提供的联系方式回复。';

  @override
  String get supportTeam => 'Denoti 团队';

  @override
  String get supportExplain => '描述遇到的问题或分享想法，无需订阅。';

  @override
  String get supportRequired => '必填';

  @override
  String get supportSyncTitle => '如果看不到更改';

  @override
  String get supportSyncOnline => '将两台设备都连上互联网，并分别打开 Denoti。';

  @override
  String get supportSyncAccount => '确保两台设备选择了同一个 Denoti 个人资料。';

  @override
  String get supportSyncTrust => '确认两台设备均为受信任设备，并已开启所需数据的同步。';

  @override
  String get supportMine => '我的反馈';

  @override
  String get supportNotProvided => '未填写';

  @override
  String get supportCheckInfo => '查看状态不会创建新的反馈。';

  @override
  String get supportChecking => '正在查看…';

  @override
  String get analyticsTitle => '技术分析';

  @override
  String get analyticsLocal => 'Denoti 在此设备上计算日记统计数据。';

  @override
  String get analyticsReport =>
      '经你同意，Denoti 同步服务器仅接收应用版本、平台和同步结果类别。报告不含日记内容或标识符。';

  @override
  String get analyticsRetention => '服务器仅在内存中保留汇总计数，每天 00:00 UTC 清零。';

  @override
  String get analyticsToggle => '发送技术报告';

  @override
  String get analyticsChoice => '你可以随时在此关闭报告。同步功能仍可正常使用。';

  @override
  String get analyticsUnavailable => '此版本未配置同步服务器，不会发送报告。';

  @override
  String get planColor => '任务颜色';

  @override
  String get colorAuto => '自动';

  @override
  String get colorAccent => '强调色';

  @override
  String get colorLavender => '薰衣草紫';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorMint => '薄荷绿';

  @override
  String get colorGold => '金色';

  @override
  String get colorPink => '粉色';

  @override
  String get backupTitle => '加密备份';

  @override
  String get backupAutomatic => '自动备份';

  @override
  String get backupAutomaticHint => '上次更改 5 分钟后，Denoti 会在此设备上单独保存一份备份。';

  @override
  String get backupAutomaticUnlock => '创建或验证手动备份，以便 Denoti 将密钥存入此设备的钥匙串。';

  @override
  String get backupAutomaticActive => '解锁或重启应用后，备份会自动恢复。';

  @override
  String get backupAutomaticKeyError => '无法访问钥匙串中的备份密钥。请重新验证手动备份。';

  @override
  String get backupAutomaticKeyRemovalError => '自动备份已关闭。请解锁钥匙串以移除已保存的密钥。';

  @override
  String get backupAutomaticKeyPending => '正在检查钥匙串…';

  @override
  String get backupAutomaticFailed => '无法更新自动备份。';

  @override
  String get backupAutomaticExport => '保存自动备份…';

  @override
  String get backupAutomaticLatest => '此设备上次备份时间';

  @override
  String get backupFolderLatest => '上次保存到文件夹的时间';

  @override
  String get backupTimeUnknown => '暂无数据';

  @override
  String get backupFolder => '额外备份文件夹';

  @override
  String get backupFolderHint =>
      'Denoti 会在你选择的本地或 iCloud 云盘文件夹中保留此设备最近的 7 份加密备份。';

  @override
  String get backupFolderChoose => '选择文件夹…';

  @override
  String get backupFolderChange => '更改文件夹…';

  @override
  String get backupFolderRemove => '停止使用此文件夹';

  @override
  String get backupFolderError => '无法使用此文件夹。请检查访问权限或选择其他文件夹。';

  @override
  String get backupFolderWriteError => '本地副本已安全保存。无法保存额外副本。';

  @override
  String get backupFolderLocal => '仅在此设备上';

  @override
  String get backupAutomaticReadError => '无法加载此设置。';

  @override
  String get backupAutomaticError => '无法保存设置。请重试。';

  @override
  String get backupIntro => '备份包含日记内容、语音笔记和绘画。无需登录即可创建和验证备份。';

  @override
  String get backupPasswordHint =>
      '请为备份单独设置一个至少包含 12 个字符的密码，并妥善保管。Denoti 无法帮你找回密码。';

  @override
  String get backupCreate => '创建并验证';

  @override
  String get backupReplace => '替换备份';

  @override
  String get backupReplacePrompt => '新备份验证成功后，要替换之前的备份吗？';

  @override
  String get backupVerify => '验证能否恢复';

  @override
  String get backupSuccess => '已确认可以恢复，日记内容未改动。';

  @override
  String get backupCreateError => '无法创建并验证备份。请检查可用空间后重试。';

  @override
  String get backupVerifyError => '请检查密码。备份可能已损坏或无法访问。';

  @override
  String get backupReadError => '无法检查是否已有备份。';

  @override
  String get backupTooLarge => '日记过大，无法在这台设备上创建备份。';

  @override
  String get backupExport => '保存文件…';

  @override
  String get backupExportHint => '文件将包含创建备份时的数据。打开文件需要该备份的密码。';

  @override
  String get backupExportSuccess => '已保存加密文件。';

  @override
  String get backupExportError => '无法保存文件。请检查可用空间或选择其他文件夹。';

  @override
  String get backupExportStale => '本地备份已更改或不可用。请刷新后重试。';

  @override
  String get backupImport => '从文件恢复…';

  @override
  String get backupImportHint => '输入所选备份的密码即可验证备份，日记内容不会改变。';

  @override
  String get backupImportCheck => '验证文件';

  @override
  String get backupImportPreview => '预览';

  @override
  String get backupImportDate => '文件修改日期';

  @override
  String get backupImportAttachments => '附件';

  @override
  String get backupImportWarning => '恢复后，备份中的数据将替换当前日记。备份中未包含的更改将会丢失。';

  @override
  String get backupImportReadError => '无法打开文件。请选择可访问的 .denoti 格式备份。';

  @override
  String get backupImportIncompatible => '此版本的 Denoti 不支持该备份的格式或数据结构。';

  @override
  String get backupImportTooLarge => '文件超过了备份大小上限。';

  @override
  String get backupRestore => '恢复日记…';

  @override
  String get backupRestoreConfirm => '替换日记';

  @override
  String get backupRestoreHint => '请再次输入此备份的密码以确认替换。此设备将关闭同步。如果发生错误，当前数据将会保留。';

  @override
  String get backupRestoreProgress => '正在恢复日记…';

  @override
  String get backupRestoreSuccess => '日记已恢复。此设备已关闭同步。';

  @override
  String get backupRestoreError => '无法恢复日记。当前数据已保留。';

  @override
  String get backupRestorePasswordError => '备份密码不正确。请重试。';

  @override
  String get backupRestoreWarning =>
      '尚未发送的更改将从队列中移除。恢复的日记内容只会保存在此设备上，直到你重新开启同步。';

  @override
  String get backupRestoreAlarms => '恢复的闹钟将暂停。';

  @override
  String get start => '开始';

  @override
  String get storage => '数据存储';

  @override
  String get close => '关闭';

  @override
  String get macFree => '保存在 Mac 上 · 免费';

  @override
  String get phoneFree => '保存在手机上 · 免费';

  @override
  String get offline => '离线也能写日记，内容保存在这台设备上。';

  @override
  String get comingPrice => '即将推出 · 每月 \$5';

  @override
  String get planDetails => '只有跨设备同步日记时才需要订阅。';

  @override
  String get goJournal => '打开日记';

  @override
  String get day => '日记';

  @override
  String get calendar => '日历';

  @override
  String get plans => '计划';

  @override
  String get tasks => '任务';

  @override
  String get reminders => '提醒';

  @override
  String get alarms => '闹钟';

  @override
  String get alarm => '闹钟';

  @override
  String get alarmAdd => '添加闹钟';

  @override
  String get alarmNew => '新建闹钟';

  @override
  String get alarmEdit => '编辑闹钟';

  @override
  String get alarmDelete => '删除闹钟';

  @override
  String get alarmRemoveHint => '删除此闹钟后，稍后提醒也将取消。';

  @override
  String get alarmName => '闹钟名称';

  @override
  String get alarmWake => '起床';

  @override
  String get alarmNext => '下次响铃';

  @override
  String get alarmEmpty => '还没有闹钟';

  @override
  String get alarmNoNext => '暂无响铃计划';

  @override
  String get alarmSnooze => '10 分钟后再响';

  @override
  String get alarmStop => '停止';

  @override
  String get alarmSnoozed => '已推迟';

  @override
  String get alarmRinging => '时间到了';

  @override
  String get alarmTest => '试听铃声';

  @override
  String get alarmPermission => '允许闹钟';

  @override
  String get alarmDenied => '系统设置中的闹钟权限已关闭。计划已保存。';

  @override
  String get alarmFallback => '此设备仅支持普通提醒。提示音取决于通知和专注模式的设置。';

  @override
  String get alarmLimit => '部分闹钟无法安排。请关闭不需要的闹钟或缩短重复周期。';

  @override
  String get alarmPast => '请选择未来的时间或更改重复设置。';

  @override
  String get alarmDevice => '闹钟响铃设备';

  @override
  String get alarmDeviceHint => '在所选设备上打开 Denoti，接收日程并允许闹钟响铃。';

  @override
  String get alarmSignal => '响铃时间';

  @override
  String get alarmEnabled => '已开启';

  @override
  String get alarmDisabled => '已关闭';

  @override
  String get alarmUnavailable => '无法设置闹钟。请检查权限后重试。';

  @override
  String get alarmHorizon => '对于复杂的时间表，Denoti 会预先安排最近几次响铃。请定期打开应用以安排后续响铃。';

  @override
  String get alarmUsage => 'Denoti 使用闹钟在你选择的时间提醒你，即使屏幕已锁定也能响铃。';

  @override
  String get alarmPreview => '预览';

  @override
  String get alarmCancelSnooze => '取消稍后提醒';

  @override
  String get alarmCheck => '预览闹钟';

  @override
  String get alarmMacNotice => 'Mac 通过通知提醒你。提示音取决于通知和专注模式的设置。Mac 睡眠时可能不会响铃。';

  @override
  String get alarmHaptics => '振动';

  @override
  String get alarmHapticsSystem => '由 iOS 控制';

  @override
  String get alarmTrial => '测试闹钟';

  @override
  String get alarmTrialAction => '设置测试闹钟';

  @override
  String get alarmTrialHint => '保存后将设置一个实际响铃的一次性闹钟。即使在静音模式下也可能响铃。';

  @override
  String get alarmTrialFallback => '保存后将安排一次测试通知。';

  @override
  String get alarmSoundFallback => '此声音不可用，将改用系统声音。';

  @override
  String get newReminder => '新建提醒';

  @override
  String get editReminder => '编辑提醒';

  @override
  String get addReminder => '添加提醒';

  @override
  String get createReminder => '创建提醒';

  @override
  String get deleteReminder => '删除提醒';

  @override
  String get deleteReminderHint => '此提醒及其所有待发送的通知都将被删除。';

  @override
  String get reminderText => '提醒内容';

  @override
  String get reminderPlaceholder => '例如，给花浇水';

  @override
  String get reminderTimes => '通知时间';

  @override
  String get reminderTimeHint => '每天最多三次，每次通知单独计数。';

  @override
  String get addTime => '添加时间';

  @override
  String get removeTime => '移除时间';

  @override
  String get duplicateTime => '已选择此时间';

  @override
  String get noReminderTimes => '所有通知时间都已过，请更改时间或日期。';

  @override
  String get activeReminders => '已启用';

  @override
  String get taskReminders => '任务提醒';

  @override
  String get noReminders => '暂无提醒';

  @override
  String get noRemindersHint => '选择要接收通知的日期和时间。';

  @override
  String get pauseReminder => '暂停';

  @override
  String get resumeReminder => '恢复';

  @override
  String get paused => '已暂停';

  @override
  String get active => '已启用';

  @override
  String get ended => '已结束';

  @override
  String get nextAlert => '下次通知';

  @override
  String get alertSound => '声音';

  @override
  String get alertSounds => '通知声音';

  @override
  String get alerts => '通知';

  @override
  String get alertOff => '不通知';

  @override
  String get alertAtStart => '开始时';

  @override
  String get alertBefore => '开始前';

  @override
  String get alertDenied => '通知已关闭，请在系统设置中允许通知。';

  @override
  String get alertFailed => '无法更新通知，请重试。';

  @override
  String get enableAlerts => '启用通知';

  @override
  String get alertEnabled => '已允许通知';

  @override
  String get alertHorizon => 'Denoti 会预先安排最近的 60 条通知。打开应用即可更新计划。';

  @override
  String get soundSystem => '系统声音';

  @override
  String get soundSilent => '静音';

  @override
  String get soundInherit => '默认';

  @override
  String get soundDew => '水滴';

  @override
  String get soundOrbit => '轻柔音符';

  @override
  String get soundChime => '风铃';

  @override
  String get soundTide => '潮汐';

  @override
  String get soundAdd => '导入声音';

  @override
  String get soundBuiltIn => '内置声音';

  @override
  String get soundCustom => '我的声音';

  @override
  String get soundPreview => '试听';

  @override
  String get soundRemove => '删除声音';

  @override
  String get soundRemoveHint => '使用此声音的项目将恢复为默认设置。';

  @override
  String get soundInvalid => '无法打开此声音，请选择其他音频文件。';

  @override
  String get soundLimit => '请选择时长不足 30 秒的音频文件。';

  @override
  String get soundGroups => '通知类型';

  @override
  String get soundAreaHint => '分类声音优先于分组声音。你也可以为单条提醒单独设置声音。';

  @override
  String get soundImportHint => '音频时长须少于 30 秒，文件会保存在此设备上。';

  @override
  String get reminderLabel => '提醒';

  @override
  String get planAdd => '添加任务';

  @override
  String get planNew => '新任务';

  @override
  String get planCreate => '创建任务';

  @override
  String get planNameHint => '例如，去河边散步';

  @override
  String get planEdit => '编辑任务';

  @override
  String get planRemove => '删除任务';

  @override
  String get planRemoveConfirm => '删除这项任务？';

  @override
  String get planOnlyThis => '仅本次';

  @override
  String get planFollowing => '本次及以后';

  @override
  String get planOnce => '仅一次';

  @override
  String get planDaily => '每天';

  @override
  String get planWeekly => '指定星期几';

  @override
  String get planWeekdays => '周一至周五';

  @override
  String get planRepeat => '重复';

  @override
  String get planChooseDays => '请在一周中至少选择一天';

  @override
  String get planNoArea => '未分类';

  @override
  String get planDate => '日期';

  @override
  String get planTime => '时间';

  @override
  String get planPending => '已安排';

  @override
  String get planCompleted => '已完成';

  @override
  String get planEmpty => '这一天没有任务';

  @override
  String get planNext => '下次重复';

  @override
  String get planPrevWeek => '上一周';

  @override
  String get planNextWeek => '下一周';

  @override
  String get planError => '无法保存更改，请重试。';

  @override
  String get planUndo => '标记为未完成';

  @override
  String get planCheck => '标记为已完成';

  @override
  String get planAllDone => '所有任务已完成';

  @override
  String get planOnceHint => '这项任务完成后不会再重复。';

  @override
  String get planDailyHint => '这项任务每天都会出现。';

  @override
  String get planScope => '要更改哪些任务？';

  @override
  String get planSeriesHint => '之前的任务保持不变。';

  @override
  String get repeatNone => '不重复';

  @override
  String get repeatWeekends => '周末';

  @override
  String get repeatWeekly => '每周';

  @override
  String get repeatMonthly => '每月';

  @override
  String get repeatYearly => '每年';

  @override
  String get repeatCustom => '自定义计划';

  @override
  String get repeatCustomHint => '设置间隔、星期或每月的日期';

  @override
  String get repeatApply => '应用';

  @override
  String get repeatEnd => '结束条件';

  @override
  String get repeatNever => '永不';

  @override
  String get repeatUnlimited => '无结束日期';

  @override
  String get repeatUntil => '指定日期';

  @override
  String get repeatCount => '指定次数';

  @override
  String get repeatCountHint => '每次重复单独计数。';

  @override
  String get repeatInclusive => '包含当天';

  @override
  String get repeatEndTitle => '何时结束重复？';

  @override
  String get repeatDays => '天';

  @override
  String get repeatWeeks => '周';

  @override
  String get repeatMonths => '月';

  @override
  String get repeatYears => '年';

  @override
  String get repeatDayUnit => '天';

  @override
  String get repeatWeekUnit => '周';

  @override
  String get repeatMonthUnit => '个月';

  @override
  String get repeatYearUnit => '年';

  @override
  String get repeatEvery => '重复间隔';

  @override
  String get repeatOnDays => '星期';

  @override
  String get repeatByDate => '按日期';

  @override
  String get repeatByWeekday => '按星期';

  @override
  String get repeatOrdinal => '每月第几周';

  @override
  String get repeatFirst => '第一';

  @override
  String get repeatSecond => '第二';

  @override
  String get repeatThird => '第三';

  @override
  String get repeatFourth => '第四';

  @override
  String get repeatLast => '最后一个';

  @override
  String get repeatDayOfMonth => '每月的日期';

  @override
  String get repeatSchedule => '计划';

  @override
  String get repeatNoDates => '没有符合此计划的日期。请修改重复规则或结束日期。';

  @override
  String get repeatMonday => '每周从星期一开始。';

  @override
  String get repeatUpcoming => '接下来的日期';

  @override
  String get repeatShortMonth => '如果当月没有所选日期，任务将安排在当月最后一天。之后仍按原定日期重复。';

  @override
  String repeatEveryDays(String value) {
    return '每 $value 天';
  }

  @override
  String repeatEveryWeeks(String value) {
    return '每 $value 周';
  }

  @override
  String repeatEveryMonths(String value) {
    return '每 $value 个月';
  }

  @override
  String repeatEveryYears(String value) {
    return '每 $value 年';
  }

  @override
  String repeatOnDate(String value) {
    return '$value 日';
  }

  @override
  String repeatUpTo(String value) {
    return '截至 $value（含当天）';
  }

  @override
  String repeatAfter(String value) {
    return '重复 $value 次后结束';
  }

  @override
  String get stats => '统计';

  @override
  String get apps => '应用';

  @override
  String get usageDevices => '按设备';

  @override
  String get usagePhone => '手机';

  @override
  String get usageComputer => '电脑';

  @override
  String get usageSum => '所有设备的总使用时长';

  @override
  String get usageSumHint => '同时使用多台设备时，使用时长会分别累计。各设备的限额单独生效。';

  @override
  String get usageShare => '共享每日总时长';

  @override
  String get usageShareHint => '仅共享每日总时长和设备类型，不包含 App 名称。关闭共享后，下次同步时将移除这些汇总数据。';

  @override
  String get usageManual => '输入当日总时长';

  @override
  String get usageManualSource => '手动输入';

  @override
  String get usageAppleHint =>
      'Apple 仅在系统报告中显示屏幕使用时间。如需在电脑上查看 iPhone 使用时长，请手动输入当日总时长。';

  @override
  String get usageWaiting => '请在两台设备上都开启每日总时长共享。';

  @override
  String get usageNoSource => '此设备未发送该时段的数据。';

  @override
  String get usageUpdated => '已更新';

  @override
  String get usageInvalid => '请输入 0 到 24 小时之间的时长。';

  @override
  String get usageNotConnected => '如需共享，请在两台设备上都开启 Denoti 同步。';

  @override
  String get usageUpgrade => '服务器和两台设备都需要支持总时长共享。';

  @override
  String get usagePartial => '仅统计有数据的日期。';

  @override
  String get usageClear => '移除当日总时长';

  @override
  String get usageDeviceLocal => '此设备';

  @override
  String get usageAutomatic => '自动';

  @override
  String get usageOff => '已关闭使用时间记录';

  @override
  String get appTimeTitle => '应用使用时间';

  @override
  String get appTimeEmpty => '此时段暂无数据';

  @override
  String get appTimeUnavailable => '此版本不支持自动记录。';

  @override
  String get appTimePermission => '允许记录使用时间吗？';

  @override
  String get appTimeConsent => '请允许 Denoti 访问“屏幕使用时间”。你可以在系统设置中撤销此权限。';

  @override
  String get appTimeAndroidConsent =>
      '请在 Android 设置中允许 Denoti 访问使用情况统计信息。各 App 的数据仅保存在此设备上。只有经你同意，才会共享每日总时长。';

  @override
  String get appTimeAndroidSettings => '打开设置';

  @override
  String get appTimeAndroidAlerts => '你仍可使用该应用。Android 可能会延迟发送通知。';

  @override
  String get appTimeAndroidTask => '报告会统计使用该应用的全部时间。任务计时器独立运行。';

  @override
  String get appTimeAllow => '允许访问';

  @override
  String get appTimeDenied => '“屏幕使用时间”的访问权限已关闭。请检查系统设置。';

  @override
  String get appTimeCheck => '检查访问权限';

  @override
  String get appTimeAppleGuide =>
      '在“设置”中打开“屏幕使用时间”，开启“App 与网站活动”。即使关闭 Denoti，系统也会记录使用时间。';

  @override
  String get appTimePrivacy => 'Denoti 不会读取屏幕内容。';

  @override
  String get appTimeTracking => '使用时间记录';

  @override
  String get appTimeTrackingHint =>
      '开启后，Denoti 会在运行期间记录当前活跃 App 的使用时间。各 App 的数据仅保存在此设备上。只有经你同意，才会共享每日总时长。';

  @override
  String get appTimeDesktopHint =>
      'Denoti 运行时会记录当前活跃 App 的使用时间。各 App 的数据仅保存在此设备上。只有经你同意，才会共享每日总时长。';

  @override
  String get appTimeWayland =>
      '在此 Wayland 会话中，Denoti 无法识别当前活跃的 App。你可以使用任务计时器或切换到 X11 会话。';

  @override
  String get appTimeIdle => '连续 5 分钟无操作后，计时会暂停。';

  @override
  String get appTimeWaiting => '请使用其他 App 几秒钟，然后回到这里。';

  @override
  String get appTimeError => '无法更新使用时间记录。请重试。';

  @override
  String get appTimeManual => '如需手动记录时间，请在任务中启动计时器。';

  @override
  String get appTimeTasks => '前往任务';

  @override
  String get appTimeLink => '关联日记';

  @override
  String get appTimeByArea => '按领域';

  @override
  String get appTimeUnlinked => '未关联';

  @override
  String get appTimeAutomatic => '应用的全部使用时间都计入所选领域。';

  @override
  String get appTimeDuringTask => '仅统计所选任务或其子任务的计时器运行期间的应用使用时间。计时器本身不受影响。';

  @override
  String get appTimeSelectApps => '选择应用';

  @override
  String get appTimeFilterHint =>
      '请逐个选择应用，跳过类别和网站。报告会单独显示这些应用的总使用时间，与计时器记录的时间分开。';

  @override
  String get appTimeNoTask => '无任务';

  @override
  String get appTimeLinkError => '无法更改关联。请重试。';

  @override
  String get appTimeAllApps => '所有应用';

  @override
  String get appRules => '共享规则';

  @override
  String get appRuleName => '规则名称';

  @override
  String get appRuleCreate => '创建共享规则';

  @override
  String get appRuleUse => '应用规则';

  @override
  String get appRulesHint =>
      '规则名称、时间限额、提醒和日记关联会在已验证的设备间同步。请在每台设备上单独选择 App。使用时间和屏蔽设置仅保存在各自的设备上。';

  @override
  String get appRuleStop => '取消关联 App';

  @override
  String get appRuleStopHint => '当前设置将保留在此设备上。';

  @override
  String get appRuleDelete => '要从所有设备删除这条规则吗？';

  @override
  String get appRulePending => '查看更改';

  @override
  String get appRulesUpdate => '如需共享规则，请更新两台设备和服务器上的 Denoti。';

  @override
  String get appRulesOffline => '请开启日记同步以共享规则。';

  @override
  String get appRulePrivate => '此关联无法与其他设备共享。';

  @override
  String get appLimits => '使用时间限额';

  @override
  String get appLimit => '使用时间限额';

  @override
  String get appLimitAdd => '添加限额';

  @override
  String get appLimitRemove => '删除限额';

  @override
  String get appLimitDaily => '每天';

  @override
  String get appLimitWeekly => '每周';

  @override
  String get appLimitMonthly => '每月';

  @override
  String get appLimitCustom => '自定时段';

  @override
  String get appLimitGoal => '时段目标';

  @override
  String get appLimitLeft => '剩余时间';

  @override
  String get appLimitReached => '已达限额';

  @override
  String get appLimitOver => '超出时间';

  @override
  String get appLimitUpcoming => '尚未开始';

  @override
  String get appLimitEnded => '时段已结束';

  @override
  String get appLimitUsed => '已用时间';

  @override
  String get appLimitHint => '限额会显示所选时段内的应用使用时间。达到限额后，仍可继续使用应用。';

  @override
  String get appLimitSelect => '请只选择一个应用，跳过类别和网站。';

  @override
  String get appLimitError => '无法更新限额，请重试。';

  @override
  String get appLimitMax => '上限';

  @override
  String get appLimitAtEnd => '达到限额时';

  @override
  String get appLimitNotifyHint => '时间用完时会收到通知。你也可以选择提前接收提醒。';

  @override
  String appLimitWarning(int minutes) {
    return '距离达到限额还有$minutes分钟。';
  }

  @override
  String get appLimitRestrict => '限制访问';

  @override
  String get appLimitRestricted => '访问受限';

  @override
  String appLimitRestore(String date) {
    return '你可以在$date零点后重新使用此 App。';
  }

  @override
  String get appLimitRestrictHint => '时间用完后，“屏幕使用时间”会阻止你访问此 App。';

  @override
  String get appLimitAlertsOnly => '仅通知';

  @override
  String get appLimitRestrictError => '无法设置限制。请检查“屏幕使用时间”的访问权限，然后重试。';

  @override
  String get appLimitGoalHint => '对于超过7天的时段，此设备仅显示使用时间，不会发送通知或阻止你使用此 App。';

  @override
  String get appLimitMonitorError => '无法为此限额启用通知。请尝试关闭其他限额或更改时段。';

  @override
  String get settings => '设置';

  @override
  String get settingsJournal => '我的日记';

  @override
  String get settingsData => '我的数据';

  @override
  String get settingsOffline => '可离线使用';

  @override
  String get settingsOn => '已开启';

  @override
  String get settingsOff => '已关闭';

  @override
  String get settingsVisibleAreas => '日记中显示';

  @override
  String get settingsCustomSounds => '已更改的声音';

  @override
  String get settingsSystemSounds => '系统声音';

  @override
  String get settingsSync => '同步';

  @override
  String get settingsSoon => '即将推出';

  @override
  String get settingsFree => '免费';

  @override
  String get settingsNow => '当前';

  @override
  String get settingsPrice => '每月 \$5';

  @override
  String get settingsPhone => '保存在手机上';

  @override
  String get settingsMac => '保存在 Mac 上';

  @override
  String get settingsSyncInfo => '打开 Denoti 时，即使另一台设备离线，也会自动接收更改。';

  @override
  String get protectTitle => '应用保护';

  @override
  String get protectEnabled => '日记已受保护';

  @override
  String get protectDisabled => '无需密码即可访问';

  @override
  String get protectIntro => '设置密码，让这台设备上的日记只有你能打开。';

  @override
  String get protectLocal => '密码仅在这台设备上有效。';

  @override
  String get protectUnlocking => '解锁方式';

  @override
  String get protectAppPassword => '应用密码';

  @override
  String get protectPassword => '密码';

  @override
  String get protectCreate => '设置密码';

  @override
  String get protectChange => '更改密码';

  @override
  String get protectDisable => '关闭保护';

  @override
  String get protectDisableHint => '关闭后，无需密码即可打开日记。';

  @override
  String get protectBioHint => '无需输入密码';

  @override
  String get protectBioUnavailable => '生物识别不可用，请使用密码。';

  @override
  String get protectBioReason => '请验证身份以访问 Denoti 日记。';

  @override
  String get protectConfirm => '验证身份';

  @override
  String get protectAuto => '自动锁定';

  @override
  String get protectWhen => '离开应用后，多久自动锁定？';

  @override
  String get protectNow => '立即';

  @override
  String get protectOne => '1 分钟后';

  @override
  String get protectFive => '5 分钟后';

  @override
  String get protectLock => '立即锁定';

  @override
  String get protectNew => '新密码';

  @override
  String get protectHeading => '日记密码';

  @override
  String get protectCurrent => '当前密码';

  @override
  String get protectRepeat => '再次输入密码';

  @override
  String get protectMinimum => '至少 8 个字符';

  @override
  String get protectMatches => '两次输入的密码一致';

  @override
  String get protectMismatch => '两次输入的密码不一致';

  @override
  String get protectSave => '保存密码';

  @override
  String get protectSaved => '密码已保存';

  @override
  String get protectChanged => '密码已更改';

  @override
  String get protectNext => '下次打开日记时，请输入新密码。';

  @override
  String get protectCheck => '测试锁定';

  @override
  String get protectCheckHint => '现在锁定日记，即可查看解锁界面。';

  @override
  String get protectLocked => '日记已锁定';

  @override
  String get protectEnter => '请输入应用密码。';

  @override
  String get protectOpen => '打开日记';

  @override
  String get protectInvalid => '密码错误，请重试。';

  @override
  String get protectWait => '尝试次数过多，请稍等几分钟或恢复访问权限。';

  @override
  String get protectForgot => '忘记密码？';

  @override
  String get protectRecover => '恢复访问权限';

  @override
  String get protectRecoveryHint => '可通过系统身份验证重设密码。任何知道设备解锁码或密码的人都可以重设。';

  @override
  String get protectRecoveryReason => '请验证身份以重设 Denoti 密码。';

  @override
  String get protectRecoveryFailed => '无法验证身份，请检查设备的安全设置。';

  @override
  String get protectError => '无法检查保护状态，请重试。';

  @override
  String get protectShow => '显示密码';

  @override
  String get protectHide => '隐藏密码';

  @override
  String get protectBiometrics => '生物识别';

  @override
  String protectBiometricLogin(String method) {
    return '使用 $method 解锁';
  }

  @override
  String protectEnterBio(String method) {
    return '请输入应用密码或使用 $method。';
  }

  @override
  String protectNextBio(String method) {
    return '下次打开日记时，请输入新密码或使用 $method。';
  }

  @override
  String get myDay => '我的一天';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get moodTitle => '今天过得怎么样？';

  @override
  String get mood1 => '很糟';

  @override
  String get mood2 => '不好';

  @override
  String get mood3 => '一般';

  @override
  String get mood4 => '不错';

  @override
  String get mood5 => '非常好';

  @override
  String get note => '我的随记';

  @override
  String get noteHint => '今天有什么事让你印象深刻？';

  @override
  String get save => '保存';

  @override
  String get saveError => '保存失败，请重试。';

  @override
  String get readError => '无法读取日记。数据仍保存在这台设备上。';

  @override
  String get retry => '重试';

  @override
  String get themeTitle => '主题';

  @override
  String get themeLocalOnly => '主题仅用于此设备';

  @override
  String get themeLocalHint => '关闭后将恢复账号的最新主题。';

  @override
  String get themeSharedHint => '当前主题在设备间同步。开启后，此设备会保留当前主题。';

  @override
  String get themeOrbit => '轨道';

  @override
  String get themePorcelain => '白瓷';

  @override
  String get themeShchedryk => '谢德里克';

  @override
  String get themeAfterglow => '余晖';

  @override
  String get themeMatcha => '抹茶';

  @override
  String get themeStandard => '常规';

  @override
  String get themeHoliday => '节日';

  @override
  String themeBase(String name) {
    return '基础主题 · $name';
  }

  @override
  String themeActive(String name) {
    return '当前 · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date恢复为“$name”';
  }

  @override
  String themeUntil(String date) {
    return '截至$date（含当天）';
  }

  @override
  String get holidayEnabled => '节日期间更换主题';

  @override
  String get holidayHint => '从节日前 7 天到节日后 7 天';

  @override
  String get holidayCalendar => '节日日历';

  @override
  String get holidayAutomatic => '自动';

  @override
  String get holidayInternational => '国际节日';

  @override
  String holidayDeviceRegion(String name) {
    return '设备地区 · $name';
  }

  @override
  String get holidayLanguageHint => '不会更改应用语言';

  @override
  String get holidayRegionSearch => '国家或地区';

  @override
  String get holidayRegions => '国家和地区';

  @override
  String get holidayNow => '当前';

  @override
  String get holidayUpNext => '下个主题';

  @override
  String holidayFrom(String date, String name) {
    return '$date起 — $name';
  }

  @override
  String get holidayPreview => '预览';

  @override
  String get holidayPreviewAction => '预览主题';

  @override
  String get holidayPreviewTitle => '主题预览';

  @override
  String get holidayBrowse => '所有节日';

  @override
  String get holidayCatalog => '节日主题';

  @override
  String get holidayPreviewHint => '预览不会更改基础主题';

  @override
  String get holidaySearch => '节日名称';

  @override
  String get holidayEndPreview => '结束预览';

  @override
  String get holidayDisable => '关闭节日主题';

  @override
  String get holidayEmpty => '暂无节日主题';

  @override
  String get holidayEmptyHint => '首批主题上线后，即可在这里开启自动切换。';

  @override
  String get holidayBackToStandard => '返回常规主题';

  @override
  String get holidayNoResults => '无匹配结果';

  @override
  String get holidayNoUpcoming => '暂无切换计划';

  @override
  String get holidayLocalHint => '主题和日历已保存在此设备上';

  @override
  String get holidaySharedHint => '主题和节假日日历会在兼容设备之间同步';

  @override
  String get holidayNewYear => '元旦';

  @override
  String get holidayChristmas => '圣诞节';

  @override
  String get holidayEaster => '复活节';

  @override
  String get holidayValentinesDay => '情人节';

  @override
  String get holidayHalloween => '万圣节';

  @override
  String get holidayLabourDay => '劳动节';

  @override
  String get holidayPolandConstitution => '波兰宪法日';

  @override
  String get holidayVyshyvanka => '乌克兰刺绣衬衫日';

  @override
  String get holidayUkraineConstitution => '乌克兰宪法日';

  @override
  String get holidayUkraineIndependence => '乌克兰独立日';

  @override
  String get holidaySaintNicholas => '圣尼古拉日';

  @override
  String get holidaySpringFestival => '春节';

  @override
  String get holidaySeollal => '韩国春节';

  @override
  String get holidayTet => '越南春节';

  @override
  String get holidaySongkran => '泰国泼水节';

  @override
  String get holidayEidAlFitr => '开斋节';

  @override
  String get holidayEidAlAdha => '古尔邦节';

  @override
  String get holidayDiwali => '排灯节';

  @override
  String get holidayHoli => '洒红节';

  @override
  String get holidayThanksgiving => '感恩节';

  @override
  String get holidayCanadaDay => '加拿大国庆日';

  @override
  String get holidayUsIndependence => '美国独立日';

  @override
  String get holidayQuebecNationalDay => '魁北克省庆日';

  @override
  String get holidayBastilleDay => '法国国庆日';

  @override
  String get holidayKingsDay => '国王节';

  @override
  String get holidayBelgiumNationalDay => '比利时国庆日';

  @override
  String get holidayGermanUnity => '德国统一日';

  @override
  String get holidayPolandIndependence => '波兰独立日';

  @override
  String get holidayItalyRepublic => '意大利共和国日';

  @override
  String get holidayFerragosto => '意大利八月节';

  @override
  String get holidayThreeKings => '三王节';

  @override
  String get holidaySpainNationalDay => '西班牙国庆日';

  @override
  String get holidayPortugalFreedom => '自由日';

  @override
  String get holidayPortugalDay => '葡萄牙日';

  @override
  String get holidayBrazilCarnival => '巴西狂欢节';

  @override
  String get holidayBrazilIndependence => '巴西独立日';

  @override
  String get holidayMexicoIndependence => '墨西哥独立日';

  @override
  String get holidayDayOfTheDead => '亡灵节';

  @override
  String get holidayLanternFestival => '元宵节';

  @override
  String get holidayDragonBoat => '端午节';

  @override
  String get holidayMidAutumn => '中秋节';

  @override
  String get holidayChuseok => '韩国秋夕';

  @override
  String get holidayGreeneryDay => '绿之日';

  @override
  String get holidayChildrensDay => '儿童节';

  @override
  String get holidayMarineDay => '海之日';

  @override
  String get holidayMountainDay => '山之日';

  @override
  String get holidayHangulDay => '韩文日';

  @override
  String get holidayTetTrungThu => '越南中秋节';

  @override
  String get holidayVietnamIndependence => '越南国庆日';

  @override
  String get holidayLoyKrathong => '水灯节';

  @override
  String get holidayIndiaRepublic => '印度共和国日';

  @override
  String get holidayIndiaIndependence => '印度独立日';

  @override
  String get holidayDurgaPuja => '杜尔迦女神节';

  @override
  String get holidayBengaliNewYear => '孟加拉新年';

  @override
  String get holidayNyepi => '巴厘岛静居日';

  @override
  String get holidayWaisak => '卫塞节';

  @override
  String get holidayIndonesiaIndependence => '印度尼西亚独立日';

  @override
  String get holidayBangladeshIndependence => '孟加拉国独立日';

  @override
  String get holidayUaeUnion => '阿联酋联邦成立日';

  @override
  String get holidayShamElNessim => '闻风节';

  @override
  String get holidayTurkeyChildren => '国家主权和儿童节';

  @override
  String get holidayTurkeyRepublic => '土耳其共和国日';

  @override
  String get holidaySaintDavid => '圣大卫日';

  @override
  String get holidaySaintGeorge => '圣乔治日';

  @override
  String get holidayWomensDay => '国际妇女节';

  @override
  String get holidaySaintPatrick => '圣帕特里克节';

  @override
  String get holidayAprilFools => '愚人节';

  @override
  String get holidayInternationalCatDay => '国际猫日';

  @override
  String get holidayInternationalDogDay => '国际狗狗日';

  @override
  String get holidayWorldTourismDay => '世界旅游日';

  @override
  String get holidayInternationalCoffeeDay => '国际咖啡日';

  @override
  String get holidayInternationalMusicDay => '国际音乐日';

  @override
  String get holidayWorldSmileDay => '世界微笑日';

  @override
  String get holidayWorldAnimalDay => '世界动物日';

  @override
  String get holidayWorldKindnessDay => '世界善意日';

  @override
  String get holidayInternationalMensDay => '国际男性节';

  @override
  String get holidayInternationalHappinessDay => '国际幸福日';

  @override
  String get holidayWorldHealthDay => '世界卫生日';

  @override
  String get holidayEarthDay => '地球日';

  @override
  String get holidayWorldBookDay => '世界读书日';

  @override
  String get holidayMothersDay => '母亲节';

  @override
  String get holidayInternationalFamilyDay => '国际家庭日';

  @override
  String get holidayWorldOceansDay => '世界海洋日';

  @override
  String get holidayFathersDay => '父亲节';

  @override
  String get holidayInternationalYogaDay => '国际瑜伽日';

  @override
  String get holidayInternationalFriendshipDay => '国际友谊日';

  @override
  String get holidayInternationalPeaceDay => '国际和平日';

  @override
  String get holidayWorldMentalHealthDay => '世界精神卫生日';

  @override
  String get holidayWorldChildrensDay => '世界儿童日';

  @override
  String get holidayWorldMeditationDay => '世界冥想日';

  @override
  String get holidayUkraineUnity => '乌克兰统一日';

  @override
  String get holidayUkraineTrinity => '圣灵降临节';

  @override
  String get holidayIvanKupala => '伊万·库帕拉节';

  @override
  String get holidayUkraineStatehood => '乌克兰国家日';

  @override
  String get holidayUkraineFlag => '乌克兰国旗日';

  @override
  String get holidayUkraineDefenders => '乌克兰保卫者日';

  @override
  String get holidayUkraineArmedForces => '乌克兰武装部队日';

  @override
  String get holidayBirthday => '生日';

  @override
  String get holidayBirthdaySet => '设置日期';

  @override
  String get holidayBirthdayHint => '只保存月和日。此设备仅在你生日当天显示该主题。';

  @override
  String get holidayBirthdayRemove => '移除日期';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '跟随系统';

  @override
  String get languageSyncHint => '语言设置会在账号内同步。选择“跟随系统”后，每台设备将使用各自的系统语言。';

  @override
  String get searchLanguage => '搜索语言';

  @override
  String get noResults => '未找到匹配的语言';

  @override
  String get preferences => '偏好设置';

  @override
  String get localOnly => '仅保存在这台设备上';

  @override
  String get monthEmpty => '本月还没有日记';

  @override
  String get weekEmpty => '写下第一篇日记后即可查看统计。';

  @override
  String get entries => '日记篇数';

  @override
  String get lastWeek => '最近 7 天';

  @override
  String get averageMood => '平均心情';

  @override
  String get mood => '心情';

  @override
  String get notes => '随记';

  @override
  String get noEntry => '这一天没有日记';

  @override
  String get editDay => '在“日记”中打开';

  @override
  String get statsAllTime => '全部时间';

  @override
  String get statsCustomDates => '自选日期';

  @override
  String get statsEmptyRange => '这些日期没有数据';

  @override
  String get statsCompare => '与上一时段比较';

  @override
  String get statsReset => '重置';

  @override
  String get statsAreas => '领域';

  @override
  String get statsMyAi => '我的 AI';

  @override
  String get statsCards => '自定义指标';

  @override
  String get statsByArea => '各领域指标';

  @override
  String get statsCompletedDaily => '每日完成';

  @override
  String get statsRemaining => '剩余';

  @override
  String get statsMultiHint => '轻触名称选择一个领域，或勾选多个领域。';

  @override
  String get statsSeparate => '专注时间与计时器时间分开统计。';

  @override
  String get statsLow => '最小值';

  @override
  String get statsHigh => '最大值';

  @override
  String get statsDaily => '按天';

  @override
  String get statsSavedTimers => '已保存的计时器时长';

  @override
  String get statsTimerHint => '完成任务后，计时器会暂停，已记录的时间会保留。';

  @override
  String get statsShortGoals => '目标';

  @override
  String get statsShortFocus => '专注';

  @override
  String get statsShortMeetings => '会议';

  @override
  String get statsAiIntro => '选择时段、领域和指标。预览报告后，将报告连同提示词一起复制，粘贴到你与 AI 的对话中。';

  @override
  String get statsAiPrompt =>
      '这份报告来自我的 Denoti 日记。请用中文回答，只依据报告中的数据进行分析。如果我附了问题，请先回答。请指出数据中的规律，尽可能比较不同时段，并给出两条切实可行的后续建议。请说明哪些数据缺失，不要把缺失值当成零。';

  @override
  String get statsAiNoteCount => '随记数量';

  @override
  String get statsAiDaysWithData => '仅限有数据的日期';

  @override
  String get statsAiWeeklyGoals => '每周目标';

  @override
  String get statsAiSummary => '汇总';

  @override
  String get statsAiMetrics => '报告内容';

  @override
  String get statsAiQuestion => '向 AI 提问';

  @override
  String get statsAiTemplates => '问题模板';

  @override
  String get statsAiPatterns => '找出规律';

  @override
  String get statsAiCompare => '比较两个时段';

  @override
  String get statsAiPlan => '推荐一个计划';

  @override
  String get statsAiNoQuestion => '不提问';

  @override
  String get statsAiExcluded => '报告不包含';

  @override
  String get statsAiPrivate =>
      '日记和随记正文、附件、任务名称、自定义领域名称、私密跟踪记录、Apple 健康数据、屏幕使用时间和日历日程。“人际关系”仅包含爱心评分。';

  @override
  String get statsAiOpen => '预览报告';

  @override
  String get statsAiPreview => '预览';

  @override
  String get statsAiMissing => '—  当天没有数值';

  @override
  String get statsAiSelect => '请至少选择一项指标';

  @override
  String get statsAiNoData => '没有可用于报告的数据';

  @override
  String get statsAiCopied => '已复制报告';

  @override
  String get statsAiFailed => '无法分享报告，请尝试其他方式。';

  @override
  String get statsOverview => '概览';

  @override
  String get calendarAll => '全部分类';

  @override
  String get calendarDots => '圆点';

  @override
  String get calendarScores => '评分';

  @override
  String get calendarFaces => '表情';

  @override
  String get calendarFilter => '分类';

  @override
  String get calendarFilterHint => '在日期下方显示什么？';

  @override
  String get calendarMood => '当天心情';

  @override
  String get calendarUnrated => '未评分';

  @override
  String get calendarAreaEmpty => '这一天该分类下没有记录';

  @override
  String get calendarDotsHint => '圆点表示当天有记录。';

  @override
  String get calendarHeartHint => '爱心表示当天的评分。';

  @override
  String get calendarAreaScore => '分类评分';

  @override
  String get calendarDayDetails => '当天日记';

  @override
  String get previousMonth => '上个月';

  @override
  String get nextMonth => '下个月';

  @override
  String get dataInfo => '你的日记';

  @override
  String get recentEntries => '最近的日记';

  @override
  String get back => '返回';

  @override
  String get noMood => '未记录心情';

  @override
  String get editLanguage => '切换语言';

  @override
  String get migrationWarning => '部分旧日记导入失败。原始记录仍保存在这台设备上。';

  @override
  String get done => '完成';

  @override
  String get areas => '生活各方面';

  @override
  String get manageAreas => '管理分类';

  @override
  String get manage => '管理';

  @override
  String get addArea => '添加分类';

  @override
  String get editArea => '编辑分类';

  @override
  String get areaName => '名称';

  @override
  String get areaExample => '如阅读';

  @override
  String get areaScale => '评分方式';

  @override
  String get faces => '表情';

  @override
  String get points => '1–5 分';

  @override
  String get hearts => '爱心';

  @override
  String get heartLow => '有些难熬';

  @override
  String get heartHigh => '在一起';

  @override
  String get scaleHint => '新评分将使用这种方式，已有的评分保持不变。';

  @override
  String get metricName => '附加数值项';

  @override
  String get metricExample => '如页数';

  @override
  String get unit => '单位';

  @override
  String get showInJournal => '在日记中显示';

  @override
  String get saveArea => '保存分类';

  @override
  String get emptyName => '请输入名称';

  @override
  String get duplicateName => '已有同名分类';

  @override
  String get hidden => '已隐藏';

  @override
  String get moveUp => '上移';

  @override
  String get moveDown => '下移';

  @override
  String get work => '工作';

  @override
  String get sport => '运动';

  @override
  String get love => '人际关系';

  @override
  String get sleep => '睡眠';

  @override
  String get duration => '时长';

  @override
  String get minutes => '分钟';

  @override
  String get hours => '小时';

  @override
  String get walk => '散步';

  @override
  String get draft => '草稿';

  @override
  String get savedState => '已保存';

  @override
  String get dayEdit => '编辑';

  @override
  String get dayDiscard => '放弃更改';

  @override
  String get dayDiscardTitle => '放弃草稿？';

  @override
  String get dayDiscardHint => '当天未保存的更改将丢失，已保存的日记会保留。';

  @override
  String get dayDelete => '删除日记';

  @override
  String dayDeleteTitle(String date) {
    return '要删除$date的日记吗？';
  }

  @override
  String get dayDeleteHint =>
      '当天的心情、日记正文、各方面的评分和评论以及草稿都会被删除。已关联的随记和追踪记录会保留。此操作无法撤销。';

  @override
  String get dayDeleted => '已删除日记';

  @override
  String get dayDraftError => '无法将草稿保存到此设备。';

  @override
  String get dayInvalidFields => '请检查各分类字段中的值';

  @override
  String get dayDeleteError => '无法删除日记，请重试。';

  @override
  String get dayActions => '日记操作';

  @override
  String get dayReadOnly => '仅供查看';

  @override
  String get dayOlderDrafts => '以前的草稿';

  @override
  String get dayReadOnlyHint => '只能编辑今天和前五天的日记。';

  @override
  String get dayGoalAdd => '添加目标';

  @override
  String get dayGoalHint => '例如，每周散步三次。';

  @override
  String get dayGoalWalk => '多散步';

  @override
  String get dayGoalWork => '工作随记';

  @override
  String get dayGoalFrequency => '每周天数';

  @override
  String get dayGoalMinutes => '每次散步的最短时间';

  @override
  String get dayGoalSave => '保存目标';

  @override
  String get dayGoalEdit => '编辑目标';

  @override
  String get dayGoalRemove => '删除目标';

  @override
  String get dayGoalRule => '只统计本周已保存的日记。';

  @override
  String get dayGoalError => '无法更新目标，请重试。';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => '本周目标';

  @override
  String get areaNote => '随记';

  @override
  String get invalidNumber => '请输入整数';

  @override
  String get manageHint => '轻点分类即可编辑。拖动手柄可调整顺序。';

  @override
  String get removeArea => '移除分类';

  @override
  String get removeAreaHint => '之前的记录会保留。你可以通过“添加分类”恢复此分类。';

  @override
  String get removeCycleHint => '月经周期提醒也会关闭。';

  @override
  String get removeLoveHint => '表情计数器将关闭。';

  @override
  String get dragArea => '拖动以调整顺序';

  @override
  String get areaTemplates => '内置分类';

  @override
  String get restoreArea => '恢复分类';

  @override
  String get customArea => '自定义分类';

  @override
  String get removedAreas => '已移除的分类';

  @override
  String get activeArea => '已添加';

  @override
  String get enableArea => '添加到日记';

  @override
  String get privateTrackers => '追踪器';

  @override
  String get privacyHint => '开启同步后，计数器设置和每日计数会在已验证的设备间同步。生理周期数据仅保留在此设备上。';

  @override
  String get emojiCounter => '计数器';

  @override
  String get counterHint => '显示在“人际关系”中。请选择一个只有自己知道含义的表情。';

  @override
  String get counterStats => '计数历史';

  @override
  String get counterUp => '加一';

  @override
  String get counterDown => '减一';

  @override
  String get activeDays => '活跃天数';

  @override
  String get totalCount => '总计';

  @override
  String get week => '周';

  @override
  String get month => '月';

  @override
  String get year => '年';

  @override
  String get withEvents => '有事件的日子';

  @override
  String get withoutEvents => '其他有记录的日子';

  @override
  String get noEvents => '这段时间没有保存的事件';

  @override
  String get cycle => '月经周期';

  @override
  String get cycleDay => '周期日';

  @override
  String get periodDay => '经期日';

  @override
  String get estimatedStart => '预计下次开始日期';

  @override
  String get estimateHint => '日期仅供参考，请勿用于避孕。';

  @override
  String get periodStart => '月经开始';

  @override
  String get periodEnd => '月经结束';

  @override
  String get periodHistory => '经期日历';

  @override
  String get periodOverlap => '请核对日期。经期不能重叠，开始日期不能晚于今天。';

  @override
  String get flow => '经量';

  @override
  String get lightFlow => '少';

  @override
  String get mediumFlow => '中等';

  @override
  String get heavyFlow => '多';

  @override
  String get feeling => '身体感受';

  @override
  String get symptoms => '症状';

  @override
  String get pain => '疼痛';

  @override
  String get tired => '疲劳';

  @override
  String get bloating => '腹胀';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get cycleDayHint => '这些详细信息会随当天的日记自动保存。';

  @override
  String get addPeriod => '添加经期';

  @override
  String get editPeriod => '编辑日期';

  @override
  String get startDate => '开始日期';

  @override
  String get endDate => '最后一天';

  @override
  String get ongoing => '进行中';

  @override
  String get removePeriod => '删除日期';

  @override
  String get removePeriodHint => '只会删除日期，每天的详细记录都会保留。';

  @override
  String get noPeriods => '添加上次月经的日期，开始记录。';

  @override
  String get cycleLength => '周期长度';

  @override
  String get periodLength => '经期时长';

  @override
  String get daysUnit => '天';

  @override
  String get optional => '选填';

  @override
  String get cycleHint => '如果知道平时的天数，请在此填写。记录三个完整周期后，将根据近期记录进行预测。';

  @override
  String get reminder => '私密提醒';

  @override
  String get reminderHint => '在预计开始当天提醒，不显示个人信息。';

  @override
  String get reminderBody => '给自己留一点时间。';

  @override
  String get reminderError => '无法设置提醒，请检查通知权限。';

  @override
  String get reminderTime => '提醒时间';

  @override
  String get lengthError => '天数请填写整数。经期不能长于月经周期。';

  @override
  String get cycleDetails => '每日记录';

  @override
  String get areaIconTitle => '分类图标';

  @override
  String get areaQuestionLabel => '随记提示问题';

  @override
  String get areaQuestionHint => '什么事让你印象深刻？';

  @override
  String get areaWorkPrompt => '今天有哪些事很顺利？';

  @override
  String get areaSportPrompt => '今天运动得怎么样？';

  @override
  String get areaLovePrompt => '今天是什么让我们更亲近？';

  @override
  String get areaSleepPrompt => '你睡得怎么样？';

  @override
  String get areaPreviewTitle => '日记卡片预览';

  @override
  String get areaCreate => '创建分类';

  @override
  String get areaCreated => '已添加分类';

  @override
  String get areaFieldsTitle => '每日填写项';

  @override
  String get areaAddField => '添加字段';

  @override
  String get areaEditField => '编辑字段';

  @override
  String get areaRemoveField => '移除字段';

  @override
  String get areaRemoveFieldHint => '新日记将不再显示此字段，之前填写的内容会保留。';

  @override
  String get areaFieldName => '字段名称';

  @override
  String get areaFieldDuplicate => '已存在同名字段';

  @override
  String get areaFieldKind => '回答类型';

  @override
  String get areaFieldNumber => '数字';

  @override
  String get areaFieldText => '文本';

  @override
  String get areaFieldYesNo => '是或否';

  @override
  String get areaYes => '是';

  @override
  String get areaNo => '否';

  @override
  String get areaFocus => '专注时长';

  @override
  String get areaMeetings => '会议次数';

  @override
  String get areaDistance => '距离';

  @override
  String get areaTogether => '相处时间';

  @override
  String get areaKm => '公里';

  @override
  String get areaExpandNote => '展开随记';

  @override
  String get areaApplyNote => '返回当天日记';

  @override
  String get areaDecimalHint => '请输入 0 到 999999 之间的数字，最多保留三位小数。';

  @override
  String get areaNoteLimit => '最多 2,000 个字符';

  @override
  String get areaPreviousField => '之前日记中的字段';

  @override
  String get areaAnswerHint => '你的回答';

  @override
  String get areaFieldSample => '日记预览';

  @override
  String get areaFieldOptional => '所有字段均为选填。';

  @override
  String get areaFieldAdded => '已添加字段';

  @override
  String get areaGood => '不错';

  @override
  String get cycleNoEstimate => '请输入月经开始日期和平时的周期天数，或记录四次月经开始日期，即可查看预测。';

  @override
  String get cycleMissed => '预计日期已过。请补上遗漏的日期，以更新预测。';

  @override
  String get cycleOpen => '月经结束后，请记录最后一天的日期。';

  @override
  String get privateOnly => '单独保存，不会写入日记，也不会改变当天的其他记录。';

  @override
  String get editCheckIn => '编辑当日详情';

  @override
  String get privateDraft => '已包含你在这一天尚未保存的更改。';

  @override
  String get privateNoData => '当天没有标记';

  @override
  String get editCounter => '编辑次数';

  @override
  String get privateCounterHint => '选择日期即可添加或修改次数。设为 0 可移除标记。';

  @override
  String get privateRestore => '重新开启记录功能即可查看历史记录。提醒需要单独重新开启。';

  @override
  String get privateCounterHidden => '请显示“人际关系”板块，即可在“我的一天”中查看计数器。';

  @override
  String get voiceTitle => '语音笔记';

  @override
  String get voiceStart => '开始录音';

  @override
  String get voiceRecording => '正在录音';

  @override
  String get voicePaused => '录音已暂停';

  @override
  String get voiceResume => '继续录音';

  @override
  String get voicePause => '暂停录音';

  @override
  String get voiceFinish => '结束录音';

  @override
  String get voicePlay => '试听录音';

  @override
  String get voicePausePlay => '暂停播放';

  @override
  String get voiceRedo => '重新录音';

  @override
  String get voiceHint => '同步音频需要单独授权。你还可以在日记中添加文字。';

  @override
  String get voicePermission => '请在系统设置中允许 Denoti 使用麦克风，以便录制语音笔记。';

  @override
  String get voiceInterrupted => '录音已中断。继续前请先检查录音。';

  @override
  String get voiceTooShort => '录音太短，请重试。';

  @override
  String get voiceLimit => '已达到 10 分钟的录音时长上限。';

  @override
  String get voiceUnavailable => '麦克风不可用，请检查输入设备。';

  @override
  String get voiceError => '音频不可用，请重试。';

  @override
  String get voiceDraftSaved => '录音已保存到当天的日记草稿中';

  @override
  String get mediaNoSpace => '存储空间不足，请腾出空间后重试。';

  @override
  String get mediaAttach => '附加到日记';

  @override
  String get mediaDiscardTitle => '放弃更改？';

  @override
  String get mediaDiscardHint => '此附件未保存的更改将丢失，日记内容保持不变。';

  @override
  String get mediaDiscard => '放弃更改';

  @override
  String get inkTitle => '手写笔记';

  @override
  String get inkPen => '画笔';

  @override
  String get inkEraser => '橡皮擦';

  @override
  String get inkUndo => '撤销';

  @override
  String get inkRedo => '重做';

  @override
  String get inkClear => '清空画布';

  @override
  String get inkPreview => '预览';

  @override
  String get inkEdit => '编辑图画';

  @override
  String get inkHint => '可用触控笔、手指或鼠标书写。笔记会保存为图画。';

  @override
  String get inkError => '无法打开图画。';

  @override
  String get inkColor => '画笔颜色';

  @override
  String get inkSize => '笔画粗细';

  @override
  String get inkLimit => '已达到绘画上限。请撤销上一笔或清空画布。';

  @override
  String get mediaVoice => '语音';

  @override
  String get mediaInk => '手写';

  @override
  String get mediaRemove => '移除附件';

  @override
  String get mediaRemoveHint => '其他笔记会保留。';

  @override
  String get mediaOpenError => '无法打开附件，请重试。';

  @override
  String get mediaMicUsage => 'Denoti 需要使用麦克风录制语音笔记并附加到当天的日记。同步音频需要单独授权。';

  @override
  String get voicePlaying => '正在播放';

  @override
  String get journalPromptTitle => '写日记提醒';

  @override
  String get journalPromptQuestion => '什么时候提醒你写日记？';

  @override
  String get journalPromptBody => '今天过得怎么样？写几句吧。';

  @override
  String get journalMorning => '早上';

  @override
  String get journalNoon => '中午';

  @override
  String get journalEvening => '晚上';

  @override
  String get journalCustomTime => '自定义时间';

  @override
  String get journalWeekdays => '每周提醒日';

  @override
  String get journalChooseDay => '请至少选择一周中的一天。';

  @override
  String get journalSkipSaved => '保存当天日记后不再提醒';

  @override
  String get journalSameTime => '如果提醒时间相同，只会收到一条通知。';

  @override
  String get journalCustomHint => '自定义时间可与其他提醒时间一起使用。';

  @override
  String get journalChooseTime => '请选择小时和分钟。';

  @override
  String get journalPermissionHint => '要接收提醒，请允许 Denoti 发送通知。';

  @override
  String get journalTimeHint => '可以选择多个时间。';

  @override
  String get journalChooseSlot => '请选择提醒时间。';

  @override
  String get journalSavedToday => '今天的日记已保存。';

  @override
  String get journalOtherReminders => '其他提醒';

  @override
  String get goalsTitle => '我的目标';

  @override
  String get goalNew => '新目标';

  @override
  String get goalCreate => '创建目标';

  @override
  String get goalName => '目标名称';

  @override
  String get goalArea => '分类';

  @override
  String get goalRuleTitle => '如何计入天数';

  @override
  String get goalNoteRule => '在所选分类下写随记，每天只计一次。';

  @override
  String get goalWalkRule => '在“运动”分类下勾选“散步”，并填写时长。';

  @override
  String get goalNoteDays => '写随记的天数';

  @override
  String get goalWalkFrom => '最短散步时长';

  @override
  String get goalPrefs => '你喜欢什么？';

  @override
  String get goalPark => '公园';

  @override
  String get goalMusic => '音乐';

  @override
  String get goalFriends => '朋友';

  @override
  String get goalPrefsHint => '我们会根据你的喜好提供建议。';

  @override
  String get goalRemindDays => '提醒日';

  @override
  String get goalRemindHint => '一周内的每一天都可以计入进度。';

  @override
  String get goalAlertBody => '该向目标迈进一步了。';

  @override
  String get goalEnd => '结束目标';

  @override
  String get goalEndHint => '提醒将停止。本周及以往各周的进度会保留在历史记录中。';

  @override
  String get goalEnded => '目标已结束';

  @override
  String get goalAdded => '目标已添加';

  @override
  String get goalThisWeek => '本周';

  @override
  String get goalLastWeek => '上周';

  @override
  String get goalEmpty => '暂无进行中的目标';

  @override
  String get goalEmptyHint => '选择一个分类，再决定每周想为它留出几天。';

  @override
  String get goalNoAreas => '请先在设置中添加或启用一个分类，再创建目标。';

  @override
  String get goalIdea => '新目标灵感';

  @override
  String get goalWorkHint => '写下今天完成的事。';

  @override
  String get goalParkHint => '沿着公园里熟悉的小路走一走。';

  @override
  String get goalMusicHint => '散步时听听喜欢的音乐。';

  @override
  String get goalFriendsHint => '约朋友一起散步。';

  @override
  String get goalCounted => '已计入的记录';

  @override
  String get goalNoEntries => '暂无已计入的记录';

  @override
  String get goalReward => '你的奖励';

  @override
  String get goalRewardItems => '“黎明”主题和“海浪”提示音';

  @override
  String get goalRewardHint => '达成目标的奖励已保存，稍后将开放外观选择功能。';

  @override
  String get goalArchived => '过去几周的记录仅供查看。';

  @override
  String get goalHistoryEmpty => '上周没有目标';

  @override
  String get goalInactive => '分类已隐藏，提醒已暂停。';

  @override
  String get goalProgressTitle => '目标进度';

  @override
  String get goalOpenEntry => '打开记录';

  @override
  String get goalCountedToday => '今天已计入';

  @override
  String get calendarFirstTitle => '你的日记会显示在这里';

  @override
  String get calendarFirstHint => '写下第一篇日记，以后就能按日期查找。';

  @override
  String get calendarFirstAction => '写第一篇日记';

  @override
  String get calendarNoMatches => '所选分类在这个月没有日记。';

  @override
  String get calendarClearFilter => '显示全部分类';

  @override
  String get calendarToday => '回到今天';

  @override
  String get archiveWeek => '每周统计';

  @override
  String get archiveWeekEmpty => '这一周没有日记。';

  @override
  String statsRatedOf(String count, String total) {
    return '已评分天数 · $count / $total 天';
  }

  @override
  String statsHighDays(String count, String total) {
    return '在已评分的 $total 天中，有 $count 天你打了 4 分或 5 分。';
  }

  @override
  String get statsViewEntries => '查看全部日记';

  @override
  String get statsBestMonth => '心情最好的月份';

  @override
  String get statsStreak => '最长连续记录天数';

  @override
  String get statsUnrated => '未评分的日记';

  @override
  String get statsRatings => '评分次数';

  @override
  String get statsPrevious => '上一时段';

  @override
  String get statsNext => '下一时段';

  @override
  String get statsCurrent => '当前时段';

  @override
  String get statsPeriod => '概览时段';

  @override
  String statsThrough(String date) {
    return '截至$date';
  }

  @override
  String get statsYearEmpty => '这一年没有日记';

  @override
  String get statsSample => '示例 · 每周概览';

  @override
  String get statsStart => '什么能让你的心情变好？';

  @override
  String get statsHint => '给每一天打分，记下做了什么。几天后，你就能看出自己什么时候心情更好。';

  @override
  String get statsChange => '与前一周的对应日期相比';

  @override
  String get statsInsight => '本周回顾';

  @override
  String statsPeak(String score) {
    return '心情最高分 · $score 分，满分 5 分';
  }

  @override
  String get statsNoRatings => '给心情打分后，即可查看平均分。';

  @override
  String get statsFieldSummary => '附加填写项';

  @override
  String get statsAverage => '平均值';

  @override
  String get statsWalks => '散步次数';

  @override
  String get statsWalkTime => '散步总时长';

  @override
  String get statsTimedWalks => '已记录时长的散步次数';

  @override
  String get statsScaleNote => '仅比较采用相同评分方式的分数。';

  @override
  String get statsNoAreaScore => '这段时间内，该分类暂无评分。';

  @override
  String get statsRelated => '相关日记';

  @override
  String get statsWalkMood => '散步与心情';

  @override
  String get statsWithWalk => '已勾选散步';

  @override
  String get statsNoWalkMark => '未勾选散步';

  @override
  String get statsWalkMissing => '要进行比较，请在勾选和未勾选散步的日子里都给心情打分。';

  @override
  String get statsWalkCaution => '一周的记录还不足以下结论。没勾选散步的日子，你也可能出去散过步。';

  @override
  String get statsLocalTip => '根据你的日记 · 在本设备上生成';

  @override
  String statsWalkIdea(String minutes) {
    return '要不要散步 $minutes 分钟？回来后给心情打个分吧。';
  }

  @override
  String get statsWalkPlan => '查看散步计划';

  @override
  String get statsCreateWalk => '安排散步';

  @override
  String get statsEnableSport => '开启“运动”分类后即可安排散步。';

  @override
  String get statsWalkDiff => '平均心情分数之差';

  @override
  String get statsRatedDays => '已评分天数';

  @override
  String get statsWalkDays => '勾选散步的天数';

  @override
  String get statsLowest => '最低心情评分';

  @override
  String get planWhenAlert => '提醒时间';

  @override
  String get planAlertPast => '提醒时间已过。';

  @override
  String get planAlertMissing => '当天时钟拨快，会跳过这个时间。';

  @override
  String get planAlertNone => '这项任务没有后续通知。';

  @override
  String get planAlertSkip => '不设通知，直接保存？';

  @override
  String get planAlertLater => '只会安排未来的提醒。';

  @override
  String get planAlertFull => '通知队列已满。请在任务日期临近时打开 Denoti 更新通知计划。';

  @override
  String get planSaved => '任务已保存';

  @override
  String get planAlertScheduled => '已安排通知';

  @override
  String get planAlertNotSet => '未安排通知';

  @override
  String planMinutesBefore(String minutes) {
    return '提前$minutes分钟';
  }

  @override
  String get planHourBefore => '提前1小时';

  @override
  String get repeatReminderMonth => '如果当月没有所选日期，将在当月最后一天提醒你。之后仍按原计划提醒。';

  @override
  String get repeatAlarmMonth => '如果当月没有所选日期，闹钟将在当月最后一天响起。之后仍按原计划响起。';

  @override
  String get repeatTaskCount => '每项已安排的任务计一次，即使跳过也会计入。';

  @override
  String get repeatReminderCount => '每个提醒时间单独计数。暂停提醒不会延长计划。';

  @override
  String get repeatAlarmCount => '每次预定的闹钟响铃计一次。稍后再响不会增加重复次数。';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return '每天 $times 次 · 共 $days 天';
  }

  @override
  String get repeatLastAlert => '最后一次通知';

  @override
  String get repeatLastAlarm => '最后一次闹钟';

  @override
  String get soundRemoveFailed => '无法删除声音，请重试。';

  @override
  String get soundFromArea => '分类声音';

  @override
  String get soundFromGroup => '分组声音';

  @override
  String get soundForReminder => '此提醒';

  @override
  String get scheduleStartHint => '计划从所选日期开始。';

  @override
  String get scheduleEndTitle => '结束日期';

  @override
  String get scheduleEndHint => '计划包含所选日期当天。';

  @override
  String get scheduleChooseEnd => '选择日期';

  @override
  String scheduleTaskAt(String time) {
    return '$time 的任务';
  }

  @override
  String get scheduleStartInvalid => '请选择不晚于最后一天的开始日期。';

  @override
  String get notesAllTab => '全部';

  @override
  String get notesFolders => '文件夹';

  @override
  String get notesFolder => '文件夹';

  @override
  String get notesFolderName => '文件夹名称';

  @override
  String get notesUnfiled => '未归档';

  @override
  String get notesMyFolders => '我的文件夹';

  @override
  String get notesByDate => '按日期';

  @override
  String get notesNewFolder => '新建文件夹';

  @override
  String get notesEditFolder => '编辑文件夹';

  @override
  String get notesFolderColor => '文件夹颜色';

  @override
  String get notesMoveFolder => '移动文件夹';

  @override
  String get notesMove => '移至文件夹';

  @override
  String get notesDeleteFolder => '删除文件夹？';

  @override
  String get notesDeleteFolderHint => '笔记将移至“未归档”，子文件夹将上移一级。';

  @override
  String get notesSorting => '排序方式';

  @override
  String get notesSortName => '按名称';

  @override
  String get notesSortChanged => '最近修改';

  @override
  String get notesSortNew => '最新优先';

  @override
  String get notesSortOld => '最早优先';

  @override
  String get notesSortManual => '自定义顺序';

  @override
  String get notesFolderSearch => '搜索文件夹';

  @override
  String get notesEmptyFolder => '空文件夹';

  @override
  String get notesSubfolders => '子文件夹';

  @override
  String get notesLinkDay => '关联日期';

  @override
  String get notesCreate => '新建随记';

  @override
  String get notesEmptyTitle => '记下第一个想法';

  @override
  String get notesEmptyBody => '先写下几句话。';

  @override
  String get notesSearch => '搜索随记';

  @override
  String get notesPinned => '已置顶';

  @override
  String get notesRecent => '最近';

  @override
  String get notesResults => '搜索结果';

  @override
  String get notesNoResults => '未找到随记';

  @override
  String get notesClearSearch => '清空搜索';

  @override
  String get notesTitle => '标题';

  @override
  String get notesBody => '写下你的想法…';

  @override
  String get notesSaving => '正在保存…';

  @override
  String get notesSaveError => '无法保存随记。输入的内容仍在编辑器中。';

  @override
  String get notesPin => '置顶随记';

  @override
  String get notesUnpin => '取消置顶';

  @override
  String get notesDelete => '删除随记';

  @override
  String get notesDeleteTitle => '删除这条随记吗？';

  @override
  String get notesDeleteBody => '这条随记及其关联将被删除。日记和任务不会受到影响。';

  @override
  String get notesActionError => '无法更新随记，请重试。';

  @override
  String get notesEmptyError => '请输入标题或正文以保存随记。';

  @override
  String get notesEdit => '编辑随记';

  @override
  String get noteLink => '关联';

  @override
  String get noteLinkTitle => '关联随记';

  @override
  String get noteLinkHint => '可以添加多个关联。';

  @override
  String get noteUnlink => '取消关联';

  @override
  String get noteLinkTask => '选择任务';

  @override
  String get noteLinkArea => '选择领域';

  @override
  String get noteLinkDay => '选择日期';

  @override
  String get noteLinkSeries => '整个系列';

  @override
  String get noteLinkOnce => '仅本次';

  @override
  String get noteLinkDayHint => '关联日期不会改变当天的评分或统计数据。';

  @override
  String get noteLinkNoResults => '无匹配结果';

  @override
  String get notesForDay => '当天随记';

  @override
  String get notesAll => '全部随记';

  @override
  String get notesLinkExisting => '关联已有随记';

  @override
  String get notesNoneForDay => '当天还没有随记';

  @override
  String get notesLinkEmpty => '没有其他可关联的随记';

  @override
  String get notesUnlinkDayHint => '这条随记会保留在列表中，其他关联也会保留。';

  @override
  String get notesForDayFilter => '当天';

  @override
  String get notesForArea => '分类随记';

  @override
  String get notesAllInArea => '分类下全部随记';

  @override
  String notesOnDate(String date) {
    return '$date的随记';
  }

  @override
  String get notesNoneForArea => '此分类下还没有随记';

  @override
  String get notesNoneForAreaDay => '此分类在所选日期没有随记';

  @override
  String get notesUnlinkAreaHint => '随记和其他关联都会保留。';

  @override
  String get notesInactiveArea => '此分类已隐藏或删除。请将其恢复到“我的一天”，以便关联随记。';

  @override
  String get notesCreateHere => '在此创建';

  @override
  String get notesNoActiveAreas => '请先在“日记”中添加分类，再关联随记。';

  @override
  String get notesLinkAreaDay => '这条随记将同时关联到此分类和所选日期。';

  @override
  String get notesForTask => '任务随记';

  @override
  String get notesThisOccurrence => '本次';

  @override
  String get notesNoneForTask => '此任务还没有随记';

  @override
  String get notesNoneForOccurrence => '本次任务还没有随记';

  @override
  String get notesNoneForSeries => '还没有关联到整个系列的随记';

  @override
  String get notesUnlinkTaskHint => '随记和其他关联都会保留。';

  @override
  String get notesUnlinkSeriesHint => '这条随记将不再适用于整个系列。与单次任务的关联仍会保留。';

  @override
  String get notesAttachSeriesHint => '每次重复此任务时都可以查看这条随记。';

  @override
  String get notesAttachOccurrenceHint => '这条随记将仅关联到本次任务。';

  @override
  String get notesTaskUnavailable => '本次任务已不可用。';

  @override
  String get notesTaskCalendarHint => '请选择已安排此任务的日期。';

  @override
  String get notesTextMode => '文本';

  @override
  String get notesReadMode => '阅读';

  @override
  String get notesFormatting => '格式';

  @override
  String get notesPlain => '纯文本';

  @override
  String get notesHeading => '标题';

  @override
  String get notesBold => '加粗';

  @override
  String get notesItalic => '斜体';

  @override
  String get notesBullets => '项目符号列表';

  @override
  String get notesNumbered => '编号列表';

  @override
  String get notesChecklist => '清单';

  @override
  String get notesQuote => '引用';

  @override
  String get notesCode => '代码';

  @override
  String get notesStrike => '删除线';

  @override
  String get notesLargerText => '放大文字';

  @override
  String get notesNormalText => '正常字号';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => '撤销';

  @override
  String get notesRedo => '重做';

  @override
  String get notesImportFile => '导入 .md';

  @override
  String get notesExportFile => '保存为 .md';

  @override
  String get notesFilePreview => '只读';

  @override
  String get notesFileCopyHint => 'Denoti 将添加一份副本，原文件保持不变。';

  @override
  String get notesFileAdd => '添加到随记';

  @override
  String get notesFileInvalid => '请选择采用 UTF-8 编码的 .md 或 .markdown 文本文件。';

  @override
  String get notesFileTooLarge => '请选择不超过 2 MB 的文件。';

  @override
  String get notesFileEmpty => '文件中没有文字。';

  @override
  String get notesFileReadError => '无法读取文件。';

  @override
  String get notesFileChooseAnother => '选择其他文件';

  @override
  String get notesFileWriteError => '无法保存文件。请选择其他位置或重试。';

  @override
  String get notesFileSaved => '文件已保存';

  @override
  String get notesFileExportTitle => '保存为文件';

  @override
  String get notesFileExportHint => '文件仅包含标题和正文。关联信息将保留在 Denoti 中。应用密码无法保护此文件。';

  @override
  String get notesFileBack => '返回随记';

  @override
  String get notesFileName => '文件名';

  @override
  String get notesFileDuplicate => '这条随记已存在。继续操作将再创建一份副本。';

  @override
  String get notesFileUnsupported => '此设备不支持选择文件。';

  @override
  String get hideKeyboard => '隐藏键盘';

  @override
  String get localDevice => '日记只保存在这台设备上';

  @override
  String get settingsDevice => '保存在这台设备上';

  @override
  String get storagePrivacy =>
      '日记保存在此设备上。经你同意，Denoti 会在已验证的设备间使用端到端加密同步更改。服务器会在收到保存确认后删除更改，最长保留 30 天。';

  @override
  String get welcomeTasksDetail => '设置一次性任务和重复任务。';

  @override
  String get subtaskList => '子任务';

  @override
  String get subtaskAdd => '添加子任务';

  @override
  String get subtaskEdit => '编辑子任务';

  @override
  String get subtaskDetails => '描述';

  @override
  String get subtaskClose => '完成子任务';

  @override
  String get subtaskRemoved => '子任务已完成';

  @override
  String get areaCloseToday => '标记为当天已完成';

  @override
  String get areaReopenToday => '取消完成标记';

  @override
  String get areaClosedToday => '已将此方面标记为当天完成';

  @override
  String get areaUndo => '撤销';

  @override
  String get timerNotifications => '计时器通知';

  @override
  String get timerLockScreen => '在锁定屏幕上显示';

  @override
  String get timerLockDenied => '请在 iPhone 设置中允许 Denoti 使用“实时活动”。';

  @override
  String get timerLockFailed => '无法在锁定屏幕上显示计时器。';

  @override
  String get timerNextTask => '下一项';

  @override
  String get timerPause => '暂停';

  @override
  String get timerResume => '继续';

  @override
  String get timerEndedBody => '时间到了。请在 Denoti 中查看计时器。';

  @override
  String get buildLabel => '构建号';

  @override
  String get workTimer => '计时器';

  @override
  String get workEndTime => '结束时间';

  @override
  String get workTimerReset => '重置计时器';

  @override
  String get workTimerResetHint => '计时器和累计时长将被重置。';

  @override
  String get workTimerExpired => '时间到了';

  @override
  String get workTimerAlert => '结束时通知我';

  @override
  String get workTimerRunning => '计时中';

  @override
  String get subtaskClearConfirm => '完成此任务并保留子任务吗？';

  @override
  String get workScheduleConfirm => '更改日程将删除部分重复项及其计时器和子任务。要保存更改吗？';

  @override
  String get healthIntegrations => '应用集成';

  @override
  String get healthAutoImport => '自动添加到日记';

  @override
  String get healthAutoHint =>
      '睡眠时长以及每次锻炼的类型和时长都会自动更新，包括之前几天的数据。开启同步后，这些信息会发送到你的受信任设备。';

  @override
  String get healthAutoRemove => '要从日记和已同步的设备中移除已关闭类别的自动汇总数据吗？手动记录会保留。';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => '体能训练';

  @override
  String get healthHint =>
      '在此 iPhone 上预览所选数据。Denoti 不会将数据保存到你的日记中，也不会将其发送到服务器。';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      '在“健康”App 中，打开个人资料 → App 与服务 → Connect，允许写入睡眠和训练数据。同步手表时，请保持 Garmin Connect 打开。在 Denoti 中，允许读取你选择的数据。';

  @override
  String get healthSourceReview =>
      '返回 Denoti，已打开的预览会自动更新。如果两个来源都记录了同一次训练，只添加一次即可。';

  @override
  String get healthSources => '数据来源';

  @override
  String get healthSourceSetup => '如何连接 App';

  @override
  String get healthStravaGuide =>
      '在 Strava 中，打开“你”→“设置”→“管理 App 和设备”→“Health”。轻点“+”→“Connect”，允许写入训练数据，然后打开“Send to Health”。';

  @override
  String get healthPolarGuide =>
      '在 Polar Flow 中，打开“更多”→“通用设置”，然后开启 Apple Health。允许写入睡眠和训练数据。如果没有显示数据，请轻点“立即同步”。';

  @override
  String get healthOuraGuide =>
      '在 Oura 菜单中，打开“设置”→“数据共享”→“Apple Health”，然后开启“Connect to Health”。允许写入训练数据和包含睡眠阶段的睡眠数据。Gen3 及更新型号需要有效的 Oura 会员资格。';

  @override
  String get healthSleepStages => '睡眠阶段';

  @override
  String get healthSleepCore => '浅睡';

  @override
  String get healthSleepDeep => '深睡';

  @override
  String get healthSleepREM => '快速眼动睡眠';

  @override
  String get healthSleepUnspecified => '未指定阶段';

  @override
  String get healthAllSources => '所有来源';

  @override
  String get healthWorkoutDuplicate => '不同来源可能记录了同一次训练。请选择要添加的记录。';

  @override
  String get healthRead => '请求访问并预览';

  @override
  String get healthUnavailable => '此设备无法使用 Apple 健康。';

  @override
  String get healthEmpty => '没有可用记录';

  @override
  String get healthHelp => '请在健康 → 个人资料 → App 中检查 Denoti 的访问权限。你仍可手动输入数据。';

  @override
  String get healthError => '无法读取数据，请重试。';

  @override
  String get healthCancelled => '请求已取消。';

  @override
  String get healthSleepWindow => '夜间睡眠按醒来的日期记录。午睡可单独添加。';

  @override
  String get healthOverlap => '时间重叠的体能训练不计入总时长。';

  @override
  String get healthWalking => '步行';

  @override
  String get healthRunning => '跑步';

  @override
  String get healthCycling => '骑行';

  @override
  String get healthSwimming => '游泳';

  @override
  String get healthOtherWorkout => '其他体能训练';

  @override
  String get healthTotal => '总计';

  @override
  String get healthPreview => '预览';

  @override
  String get healthKm => '公里';

  @override
  String get healthStrength => '力量训练';

  @override
  String get healthHiking => '徒步';

  @override
  String get healthYoga => '瑜伽';

  @override
  String get healthHiit => '高强度间歇训练';

  @override
  String get healthElliptical => '椭圆机';

  @override
  String get healthRowing => '划船';

  @override
  String get healthPilates => '普拉提';

  @override
  String get healthAdd => '添加到当天';

  @override
  String get healthSkip => '跳过';

  @override
  String get healthAdded => '已添加到当天';

  @override
  String get healthSkipped => '已跳过';

  @override
  String get healthKeep => '保留手动记录';

  @override
  String get healthSeparate => '单独计入';

  @override
  String get healthConflict => '已计入？';

  @override
  String get healthConflictHint => '如果这是另一次训练，请单独计入。你的记录和计时器将保持不变。';

  @override
  String get healthManual => '手动记录';

  @override
  String get healthReplace => '替换时间重叠的训练？';

  @override
  String get healthReplaceHint => '只有所选训练会计入总数。';

  @override
  String get healthShowSport => '在“我的一天”中显示“运动”';

  @override
  String get healthClear => '清除训练选择';

  @override
  String get healthClearHint =>
      '要清除此 iPhone 上为这本日记保存的所有选择吗？“健康”中的记录和手动记录将保持不变。';

  @override
  String get healthMissing => '部分已确认的训练不可用。请在“健康”中检查记录和访问权限。';

  @override
  String get healthClearDay => '清除当天的选择';

  @override
  String get healthClearDayHint => '要清除此 iPhone 上当天的训练选择吗？手动记录和“健康”中的数据将保持不变。';

  @override
  String get healthWorkoutHint => '此 iPhone 上的“运动”中只会显示已确认的训练。你的健康数据绝不会发送到服务器。';

  @override
  String get healthFrom => '来自 Apple“健康”';

  @override
  String get healthReview => '查看训练';

  @override
  String get healthNight => '夜间睡眠';

  @override
  String get healthNap => '午睡';

  @override
  String get healthReviewSleep => '查看睡眠';

  @override
  String get healthSleepHint => '此 iPhone 的“睡眠”中只显示已确认的记录。数据仅保存在此设备上。';

  @override
  String get healthSleepManual => '已有手动记录。你可以保留它，也可以单独显示“健康”中的睡眠记录。睡眠时长不会重复计算。';

  @override
  String get healthSleepSeparate => '单独显示';

  @override
  String get healthSleepOverlap => '每段睡眠请选择一个数据来源。';

  @override
  String get healthSleepReplace => '要更换这段睡眠的数据来源吗？';

  @override
  String get healthShowSleep => '在“我的一天”中显示“睡眠”';

  @override
  String get healthSleepMissing => '部分睡眠记录不可用。请在“健康”中检查记录和访问权限。';

  @override
  String get healthClearSleep => '清除睡眠选择';

  @override
  String get healthClearSleepDay => '清除当天的睡眠选择';

  @override
  String get healthClearSleepHint =>
      '要清除此 iPhone 上这本日记的睡眠选择吗？手动记录和“健康”中的数据将保持不变。';

  @override
  String get healthClearSleepDayHint => '要清除当天的睡眠选择吗？手动记录和“健康”中的数据将保持不变。';

  @override
  String get healthAsNap => '标记为午睡';

  @override
  String get healthAsNight => '标记为夜间睡眠';
}
