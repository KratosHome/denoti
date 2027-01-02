// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class StringsJa extends Strings {
  StringsJa([String locale = 'ja']) : super(locale);

  @override
  String get welcomeTitle => 'どんなときに\nいい一日になる？';

  @override
  String get welcomeJournal => '気分とメモ';

  @override
  String get welcomeJournalDetail => '仕事・運動・人間関係を個別に評価。';

  @override
  String get welcomePlans => '繰り返しの予定';

  @override
  String get welcomePlansDetail => 'タスク、リマインダー、アラーム。';

  @override
  String get welcomeStats => '統計とカレンダー';

  @override
  String get welcomeStatsDetail => '気分がよかった日を振り返ろう。';

  @override
  String get localPhone => '日記はスマホにのみ保存';

  @override
  String get localMac => '日記はMacにのみ保存';

  @override
  String get localDetail => '登録不要で無料。';

  @override
  String get sync => 'デバイス間で同期';

  @override
  String get syncDetail => '近日公開 · 月額\$5';

  @override
  String get syncPrivacy => '暗号化された変更は配信まで最長30日間サーバーに保存されます。';

  @override
  String get syncOnlineOnly =>
      '両方のデバイスが同時にオンラインになっている必要があります。受信が確認されるまで、変更内容は編集したデバイスに残ります。';

  @override
  String get syncConsentRequired => '遅延配信を利用するには、再度同意が必要です。';

  @override
  String get syncQueueConsent => '遅延配信を有効にする';

  @override
  String get syncQueueTerms =>
      '他のデバイスがオフラインでも、Denotiを開くと変更を自動で受信します。同期にはエンドツーエンド暗号化を使用します。同期をオフにすると送受信が停止します。サーバーは受信済みの変更を、受信側のデバイスでの保存が確認された時点、または30日後のいずれか早い方で削除します。';

  @override
  String get authTitle => 'アカウント';

  @override
  String get authLocal => 'ローカルモード';

  @override
  String get authLocalInfo =>
      'サインインすると、同じアカウントの両方の端末で選んだカテゴリの履歴、編集、削除が自動的に同期されます。該当するカテゴリをオンにすると、カウンターの日ごとの値や、タスクと「人間関係」の関連付けも同期されます。';

  @override
  String get authUnavailable => 'このバージョンでは、ログイン機能はまだ設定されていません。';

  @override
  String get authSignIn => 'Denoti のパスワードなしでログイン';

  @override
  String get authEnter => 'Denoti にログイン';

  @override
  String authContinueWith(String provider) {
    return '$provider でログイン';
  }

  @override
  String get authConnected => 'ログイン済み';

  @override
  String get authMethods => 'ログイン方法';

  @override
  String get authCode => 'ワンタイムコード';

  @override
  String get authCodeHint =>
      'ブラウザの Denoti ページから 12 文字のコードをコピーし、2 分以内にここに貼り付けてください。';

  @override
  String get authCodeInvalid => 'コードが無効か、有効期限が切れています。もう一度ログインしてください。';

  @override
  String get authLink => 'ログイン方法を追加';

  @override
  String get authConfirmLink =>
      'このログイン方法を現在のプロフィールに追加しますか？ご自身のアカウントのみを使用してください。';

  @override
  String get authConflict => 'このログイン方法は別のプロフィールにリンクされているか、すでに追加されています。';

  @override
  String get authError => 'ログインできませんでした。もう一度お試しください。';

  @override
  String get authSignOut => 'ログアウト';

  @override
  String get authSessionEnded => 'セッションが終了しました。もう一度ログインしてください。';

  @override
  String get authSignOutError => 'サーバー上のセッションを終了できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get trustTitle => '信頼できるデバイス';

  @override
  String get trustStart => '再接続';

  @override
  String get trustHere => 'このデバイス';

  @override
  String get trustReady => '信頼済み';

  @override
  String get trustRefresh => 'リストを更新';

  @override
  String get trustRevoke => 'アクセスを取り消す';

  @override
  String get trustRevokeHint =>
      'この端末からサインアウトします。端末内の記録は残ります。再接続するには、その端末でもう一度サインインしてください。';

  @override
  String get trustReset => 'デバイスの鍵を変更';

  @override
  String get trustResetHint =>
      '現在の鍵が削除され、セッションが終了します。新しい鍵を作成するには、もう一度ログインしてください。';

  @override
  String get trustDelete => 'プロフィールを削除';

  @override
  String get trustDeleteHint =>
      'プロフィール、ログイン方法、すべてのデバイスのセッションが完全に削除されます。端末に保存された日記は残ります。';

  @override
  String get trustError => 'アクセスを確認できませんでした。リストを更新して、もう一度お試しください。';

  @override
  String get trustUnlock => 'キーチェーンへのアクセスを許可';

  @override
  String get trustUnlockHint =>
      'ログインを復元するには、macOSのキーチェーンに保存されたセッションをDenotiが読み取ることを許可してください。パスワードはシステムのダイアログにのみ入力してください。';

  @override
  String get syncAwaitingPair => '別の端末で同じアカウントにサインインすると、自動的に同期が始まります。';

  @override
  String get syncUpdateDevice => 'もう一方の端末でDenotiをアップデートして開いてください。';

  @override
  String get trustVaultError => '安全なストレージを利用できません。デバイスのロックを解除して、もう一度お試しください。';

  @override
  String get trustSignOutHint => 'ログアウトすると、このデバイスの鍵が削除されます。端末に保存された日記は残ります。';

  @override
  String get syncConflicts => '競合する変更';

  @override
  String get syncConflictHint => '残すバージョンを選択してください。他の欄は変更されません。';

  @override
  String get syncNoConflicts => 'すべての競合が解消されました。';

  @override
  String get syncQueue => '配信待ち';

  @override
  String get syncToSend => '送信待ち';

  @override
  String get syncOnServer => 'サーバー上';

  @override
  String get syncNeedsChoice => '選択が必要';

  @override
  String get syncCompare => 'バージョンを比較';

  @override
  String get syncDecideLater => '後で決める';

  @override
  String get syncOtherDevice => '別のデバイス';

  @override
  String get syncMergeManually => '手動で統合';

  @override
  String get syncKeepBoth => '両方を残す';

  @override
  String get syncPreview => 'プレビュー';

  @override
  String get syncOriginal => 'オリジナル';

  @override
  String get syncCopy => 'コピー';

  @override
  String get syncLinks => 'リンク';

  @override
  String get syncNoLinks => 'リンクなし';

  @override
  String get syncChoose => 'このバージョンを残す';

  @override
  String get syncRemoved => '記録を削除';

  @override
  String get syncKeep => '記録を残す';

  @override
  String get syncCleared => '入力欄を空にする';

  @override
  String get syncLocalVersion => 'このデバイス上';

  @override
  String get syncStale => '記録が変更されました。各バージョンをもう一度確認してください。';

  @override
  String get syncAreaName => '項目名';

  @override
  String get syncAreaIcon => '項目のアイコン';

  @override
  String get syncAreaQuestion => '項目の質問';

  @override
  String get syncCounterValue => '日ごとのカウント';

  @override
  String get syncRelationshipLink => 'タスクと「人間関係」の関連付け';

  @override
  String get syncEntry => '記録';

  @override
  String get syncQueueHint =>
      'すべての受信先で保存が確認されるまで、変更はこのデバイスの送信待ちリストに残ります。遅延配信が有効な場合、サーバーでは暗号化した変更を最長30日間保存します。';

  @override
  String get syncStart => '同期を有効にする';

  @override
  String get syncScope =>
      '確認済みの両方の端末でオンにしたカテゴリに限り、保存済みの履歴、新しい記録、編集、削除が同期されます。選択に応じて、カウンターの設定と日ごとの値、タスクと「人間関係」の関連付けも同期されます。';

  @override
  String get syncCategories => '同期するカテゴリ';

  @override
  String get syncCategoriesHint =>
      'この選択はこの端末にのみ適用されます。両方の端末でオンにしたカテゴリだけが同期されます。保存済みの履歴、新しい記録、編集、削除も対象です。カテゴリをオフにすると、それに依存するカテゴリもオフになります。端末のデータは残ります。添付ファイルの同期は別途オンにしてください。';

  @override
  String syncRequires(String categories) {
    return '先に「$categories」をオンにしてください';
  }

  @override
  String get syncCatDay => 'その日の気分と文章';

  @override
  String get syncCatAreas => '分野、入力欄、並び順';

  @override
  String get syncCatEntries => '分野ごとの記録と評価';

  @override
  String get syncCatPlans => 'タスク、繰り返し、サブタスク';

  @override
  String get syncCatNotes => 'メモと関連付け';

  @override
  String get syncCatTimers => 'タイマー';

  @override
  String get syncCatGoals => '目標とごほうび';

  @override
  String get syncCatReminders => 'リマインダーと事前通知';

  @override
  String get syncCatAlarms => 'アラーム';

  @override
  String get syncCatCounter => 'カウンターと日ごとの値';

  @override
  String get syncCatRelationships => 'タスクと「人間関係」の関連付け';

  @override
  String get syncCatRules => 'アプリの使用時間の制限ルール';

  @override
  String get syncCatPreferences => '言語、テーマ、統計カード';

  @override
  String get syncAttachments => '音声メモと手描きの絵';

  @override
  String get syncAttachmentsHint => '対応する両方のデバイスで個別にオンにしてください。';

  @override
  String get syncAttachmentsConsent =>
      '確認済みのデバイス間で、過去の分を含む保存済みのすべての日記の音声メモと手描きの絵を同期します。変更や削除も反映されます。下書きと 5 MiB を超えるファイルはこのデバイスに残ります。オフにしても保存済みのコピーは削除されません。';

  @override
  String get syncAttachmentsLarge => '5 MiB を超えるローカルファイル';

  @override
  String get syncAttachmentKeep => '添付ファイルを残す';

  @override
  String get syncExcluded =>
      '「人間関係」のメモやその他の記録、月経周期のデータ、下書き、健康データ、セキュリティ設定はこのデバイスにのみ保存されます。音声メモと手描きの絵には別途同意が必要です。';

  @override
  String get syncWaiting => '同期待ち';

  @override
  String get syncSending => '変更を送信中…';

  @override
  String get syncOnline => '接続済み';

  @override
  String get syncRetrying => '自動的に再試行します';

  @override
  String get syncLastExchange => '前回の同期成功日時';

  @override
  String get syncNever => 'まだ同期していません';

  @override
  String get syncQueued => 'うちサーバー上の件数';

  @override
  String get syncExpires => '直近の保存期限';

  @override
  String get syncNoPackets => '待機中の変更はありません';

  @override
  String get syncRecovering => '再照合中';

  @override
  String get syncFailed => '同期できませんでした';

  @override
  String get syncConnectionError => 'インターネット接続とサーバーの稼働状況を確認してください。';

  @override
  String get syncLocalError => 'このデバイスで変更を準備できませんでした。';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncServerMissing => 'このビルドでは同期サーバーが設定されていません。';

  @override
  String get syncNeedsPeer => '別の端末を待っています';

  @override
  String get syncWaitingDelivery => '配信確認待ち';

  @override
  String get syncReconcileHint => '保存期限が切れました。Denoti が最新の変更を再送します。';

  @override
  String get supportTitle => 'サポート';

  @override
  String get supportWrite => 'お問い合わせ';

  @override
  String get supportIntro => 'お問い合わせは Telegram の非公開チャットで Denoti チームが受け取ります。';

  @override
  String get supportTopic => '種類';

  @override
  String get supportBug => '不具合';

  @override
  String get supportIdea => 'アイデア';

  @override
  String get supportQuestion => '質問';

  @override
  String get supportMessage => 'メッセージ';

  @override
  String get supportHint => '何が起きましたか？改善のご提案もお聞かせください。';

  @override
  String get supportContact => '返信先';

  @override
  String get supportContactHint => 'メールアドレスまたは @username';

  @override
  String get supportNoContact => '返信が必要な場合は連絡先を入力してください。';

  @override
  String get supportInvalidContact =>
      '有効なメールアドレスか、Telegram のユーザー名を @username 形式で入力してください。';

  @override
  String get supportDevice => 'プラットフォームとアプリのバージョンを含める';

  @override
  String get supportPrivacyTitle => '送信内容';

  @override
  String get supportScreenshotAdd => 'スクリーンショットを追加';

  @override
  String get supportScreenshot => 'スクリーンショット';

  @override
  String get supportScreenshotPreview => 'スクリーンショットを表示';

  @override
  String get supportScreenshotRemove => 'スクリーンショットを削除';

  @override
  String get supportScreenshotError => '画像を開けません。別の画像を選んでください。';

  @override
  String supportScreenshotLimit(int limit) {
    return 'スクリーンショット付きのメッセージは$limit文字までです。文章を短くするか、画像を削除してください。';
  }

  @override
  String get supportPrivacy =>
      '選択したスクリーンショットのみが添付されます。パスワードやアクセスコードは隠してください。日記の内容やエラーログは自動で追加されません。';

  @override
  String get supportSend => '送信';

  @override
  String get supportSending => '送信中…';

  @override
  String get supportSent => 'お問い合わせが届きました';

  @override
  String get supportThanks => 'Denoti の改善にご協力いただきありがとうございます！';

  @override
  String get supportNew => '新しいお問い合わせ';

  @override
  String get supportOffline => 'オフライン';

  @override
  String get supportDraftSaved => '下書きをこの端末に保存しました。';

  @override
  String get supportDraftError => 'この端末に下書きを保存できませんでした。';

  @override
  String get supportUnknown => '受信確認待ち';

  @override
  String get supportUnknownDetail =>
      'お問い合わせが届いたかまだ確認できていません。二重送信を防ぐため、状況を確認してください。';

  @override
  String get supportCheck => '状況を確認';

  @override
  String get supportLimited => '送信回数が多すぎます。1分後にもう一度お試しください。';

  @override
  String get supportDailyLimit =>
      'このネットワークからのお問い合わせは24時間に5件までです。時間をおいてもう一度お試しください。';

  @override
  String get supportUnavailable => '送信できませんでした。後でもう一度お試しください。';

  @override
  String get supportInvalid => 'メッセージと返信先を確認してください。';

  @override
  String get supportRetry => '再送信';

  @override
  String get supportNumber => 'お問い合わせ番号';

  @override
  String get supportReply => 'ご指定の連絡先に返信します。';

  @override
  String get supportTeam => 'Denoti チーム';

  @override
  String get supportExplain => '問題やアイデアをお聞かせください。サブスクリプションは不要です。';

  @override
  String get supportRequired => '必須';

  @override
  String get supportSyncTitle => '変更が反映されない場合';

  @override
  String get supportSyncOnline => '両方の端末をインターネットに接続し、それぞれで Denoti を開いてください。';

  @override
  String get supportSyncAccount => '両方の端末で同じ Denoti プロフィールが選択されているか確認してください。';

  @override
  String get supportSyncTrust => '両方の端末が信頼済みで、必要なデータの同期がオンになっているか確認してください。';

  @override
  String get supportMine => '自分の問い合わせ';

  @override
  String get supportNotProvided => '未入力';

  @override
  String get supportCheckInfo => '状況を確認しても新しい問い合わせは作成されません。';

  @override
  String get supportChecking => '確認中…';

  @override
  String get analyticsTitle => '技術データの分析';

  @override
  String get analyticsLocal => 'Denoti はこの端末で日記の統計を計算します。';

  @override
  String get analyticsReport =>
      '同意すると、Denoti の同期サーバーにアプリのバージョン、プラットフォーム、同期結果の区分だけが送られます。レポートには日記の内容や識別子は含まれません。';

  @override
  String get analyticsRetention =>
      'サーバーは集計した件数だけをメモリに保持し、毎日 00:00 UTC にリセットします。';

  @override
  String get analyticsToggle => '技術レポートを送信';

  @override
  String get analyticsChoice => 'レポートはここでいつでもオフにできます。同期は引き続き利用できます。';

  @override
  String get analyticsUnavailable => 'このバージョンでは同期サーバーが設定されていないため、レポートは送信されません。';

  @override
  String get planColor => 'タスクの色';

  @override
  String get colorAuto => '自動';

  @override
  String get colorAccent => 'アクセント';

  @override
  String get colorLavender => 'ラベンダー';

  @override
  String get colorBlue => 'ブルー';

  @override
  String get colorMint => 'ミント';

  @override
  String get colorGold => 'ゴールド';

  @override
  String get colorPink => 'ピンク';

  @override
  String get backupTitle => '暗号化されたバックアップ';

  @override
  String get backupAutomatic => '自動バックアップ';

  @override
  String get backupAutomaticHint =>
      '最後の変更から5分後に、Denoti がこのデバイスに別のバックアップを保存します。';

  @override
  String get backupAutomaticUnlock =>
      '手動バックアップを作成または検証すると、Denoti がこのデバイスのキーチェーンに鍵を保存します。';

  @override
  String get backupAutomaticActive => 'アプリのロックを解除するか再起動すると、バックアップが自動的に再開します。';

  @override
  String get backupAutomaticKeyError =>
      'キーチェーンのバックアップ用の鍵にアクセスできません。手動バックアップをもう一度検証してください。';

  @override
  String get backupAutomaticKeyRemovalError =>
      '自動バックアップはオフです。保存したキーを削除するには、キーチェーンのロックを解除してください。';

  @override
  String get backupAutomaticKeyPending => 'キーチェーンを確認中…';

  @override
  String get backupAutomaticFailed => '自動バックアップを更新できませんでした。';

  @override
  String get backupAutomaticExport => '自動バックアップを保存…';

  @override
  String get backupAutomaticLatest => 'このデバイスの前回のバックアップ';

  @override
  String get backupFolderLatest => 'フォルダへの最終保存';

  @override
  String get backupTimeUnknown => 'まだデータがありません';

  @override
  String get backupFolder => '追加のバックアップフォルダ';

  @override
  String get backupFolderHint =>
      'このデバイスまたはiCloud Driveで選んだフォルダに、このデバイスの暗号化されたバックアップを最新の7件まで保存します。';

  @override
  String get backupFolderChoose => 'フォルダを選択…';

  @override
  String get backupFolderChange => 'フォルダを変更…';

  @override
  String get backupFolderRemove => 'このフォルダの使用を停止';

  @override
  String get backupFolderError => 'このフォルダは使えません。アクセス権を確認するか、別のフォルダを選んでください。';

  @override
  String get backupFolderWriteError => 'ローカルコピーは保存済みです。追加のコピーを保存できませんでした。';

  @override
  String get backupFolderLocal => 'このデバイスのみ';

  @override
  String get backupAutomaticReadError => '設定を読み込めませんでした。';

  @override
  String get backupAutomaticError => '設定を保存できませんでした。もう一度お試しください。';

  @override
  String get backupIntro => 'バックアップには日記の記録、音声メモ、手描きの絵が含まれます。ログインせずに作成・検証できます。';

  @override
  String get backupPasswordHint =>
      'バックアップ専用のパスワードを12文字以上で設定し、安全な場所に保管してください。Denoti ではパスワードを復元できません。';

  @override
  String get backupCreate => '作成して検証';

  @override
  String get backupReplace => 'バックアップを置き換える';

  @override
  String get backupReplacePrompt => '新しいバックアップの検証が成功したら、以前のバックアップを置き換えますか？';

  @override
  String get backupVerify => '復元できるか確認';

  @override
  String get backupSuccess => '復元できることを確認しました。日記の内容は変更されていません。';

  @override
  String get backupCreateError =>
      'バックアップの作成と検証ができませんでした。空き容量を確認して、もう一度お試しください。';

  @override
  String get backupVerifyError =>
      'パスワードを確認してください。バックアップが破損しているか、利用できない可能性があります。';

  @override
  String get backupReadError => 'バックアップの有無を確認できませんでした。';

  @override
  String get backupTooLarge => '日記のサイズが大きすぎるため、このデバイスではバックアップを作成できません。';

  @override
  String get backupExport => 'ファイルを保存…';

  @override
  String get backupExportHint =>
      'ファイルにはバックアップ作成時点のデータが保存されます。開くには、そのバックアップのパスワードが必要です。';

  @override
  String get backupExportSuccess => '暗号化されたファイルを保存しました。';

  @override
  String get backupExportError => 'ファイルを保存できませんでした。空き容量を確認するか、別のフォルダを選んでください。';

  @override
  String get backupExportStale =>
      'このデバイスのバックアップが変更されたか、利用できません。情報を更新してもう一度お試しください。';

  @override
  String get backupImport => 'ファイルから復元…';

  @override
  String get backupImportHint =>
      '選択したバックアップのパスワードを入力してください。日記の内容を変更せずにバックアップを検証します。';

  @override
  String get backupImportCheck => 'ファイルを検証';

  @override
  String get backupImportPreview => 'プレビュー';

  @override
  String get backupImportDate => 'ファイルの更新日時';

  @override
  String get backupImportAttachments => '添付ファイル';

  @override
  String get backupImportWarning =>
      '復元すると、現在の日記はバックアップのデータに置き換わります。バックアップに含まれない変更は失われます。';

  @override
  String get backupImportReadError =>
      'ファイルを開けませんでした。アクセス可能な .denoti 形式のバックアップを選択してください。';

  @override
  String get backupImportIncompatible =>
      'このバージョンのDenotiは、このバックアップの形式またはデータ構造に対応していません。';

  @override
  String get backupImportTooLarge => 'ファイルがバックアップの最大サイズを超えています。';

  @override
  String get backupRestore => '日記を復元…';

  @override
  String get backupRestoreConfirm => '日記を置き換える';

  @override
  String get backupRestoreHint =>
      'このバックアップのパスワードをもう一度入力して、日記の置き換えを確定してください。このデバイスの同期はオフになります。エラーが発生しても現在のデータは保持されます。';

  @override
  String get backupRestoreProgress => '日記を復元中…';

  @override
  String get backupRestoreSuccess => '日記を復元しました。このデバイスの同期はオフです。';

  @override
  String get backupRestoreError => '日記を復元できませんでした。現在のデータは保持されています。';

  @override
  String get backupRestorePasswordError => 'バックアップのパスワードが違います。もう一度入力してください。';

  @override
  String get backupRestoreWarning =>
      '未送信の変更は送信待ちの一覧から削除されます。復元した記録は、同期を再びオンにするまでこのデバイスにのみ保存されます。';

  @override
  String get backupRestoreAlarms => '復元したアラームは一時停止されます。';

  @override
  String get start => 'はじめる';

  @override
  String get storage => 'データの保存';

  @override
  String get close => '閉じる';

  @override
  String get macFree => 'Macに保存 · 無料';

  @override
  String get phoneFree => 'スマホに保存 · 無料';

  @override
  String get offline => 'オフラインでも書けます。日記はこのデバイスに保存されます。';

  @override
  String get comingPrice => '近日公開 · 月額\$5';

  @override
  String get planDetails => 'サブスクリプションが必要になるのは、複数のデバイスで日記を同期するときだけです。';

  @override
  String get goJournal => '日記を開く';

  @override
  String get day => '日記';

  @override
  String get calendar => 'カレンダー';

  @override
  String get plans => '予定';

  @override
  String get tasks => 'タスク';

  @override
  String get reminders => 'リマインダー';

  @override
  String get alarms => 'アラーム';

  @override
  String get alarm => 'アラーム';

  @override
  String get alarmAdd => 'アラームを追加';

  @override
  String get alarmNew => '新規アラーム';

  @override
  String get alarmEdit => 'アラームを編集';

  @override
  String get alarmDelete => 'アラームを削除';

  @override
  String get alarmRemoveHint => 'このアラームを削除すると、スヌーズも解除されます。';

  @override
  String get alarmName => 'アラーム名';

  @override
  String get alarmWake => '起床';

  @override
  String get alarmNext => '次のアラーム';

  @override
  String get alarmEmpty => 'アラームはまだありません';

  @override
  String get alarmNoNext => '次のアラームはありません';

  @override
  String get alarmSnooze => '10分後に再通知';

  @override
  String get alarmStop => '停止';

  @override
  String get alarmSnoozed => 'スヌーズ中';

  @override
  String get alarmRinging => '時間です';

  @override
  String get alarmTest => 'サウンドを試聴';

  @override
  String get alarmPermission => 'アラームを許可';

  @override
  String get alarmDenied => 'システム設定でアラームがオフになっています。スケジュールは保存されました。';

  @override
  String get alarmFallback =>
      'このデバイスでは通常のリマインダーのみ利用できます。通知音は通知設定や集中モードによって変わります。';

  @override
  String get alarmLimit => '一部のアラームを設定できませんでした。不要なアラームをオフにするか、設定期間を短くしてください。';

  @override
  String get alarmPast => 'これからの時刻を選ぶか、繰り返し設定を変更してください。';

  @override
  String get alarmDevice => 'アラームを鳴らす端末';

  @override
  String get alarmDeviceHint => '選択した端末でDenotiを開いてスケジュールを受信し、アラームを許可してください。';

  @override
  String get alarmSignal => 'アラーム時刻';

  @override
  String get alarmEnabled => 'オン';

  @override
  String get alarmDisabled => 'オフ';

  @override
  String get alarmUnavailable => 'アラームを設定できませんでした。アクセス権を確認して、もう一度お試しください。';

  @override
  String get alarmHorizon =>
      '複雑なスケジュールでは、Denoti は直近のアラームを先に設定します。続きのアラームを設定するには、定期的にアプリを開いてください。';

  @override
  String get alarmUsage => 'Denoti は画面がロックされているときでも、設定した時刻にアラームを鳴らします。';

  @override
  String get alarmPreview => 'プレビュー';

  @override
  String get alarmCancelSnooze => 'スヌーズを解除';

  @override
  String get alarmCheck => 'アラームをプレビュー';

  @override
  String get alarmMacNotice =>
      'Macでは通知を使用します。通知音は通知設定や集中モードによって変わります。スリープ中は音が鳴らない場合があります。';

  @override
  String get alarmHaptics => 'バイブレーション';

  @override
  String get alarmHapticsSystem => 'iOSの設定に従う';

  @override
  String get alarmTrial => 'テストアラーム';

  @override
  String get alarmTrialAction => 'テストアラームを設定';

  @override
  String get alarmTrialHint => '保存すると、実際のアラームが1回だけ設定されます。消音モードでも鳴る場合があります。';

  @override
  String get alarmTrialFallback => '保存すると、テスト通知が1件予約されます。';

  @override
  String get alarmSoundFallback => 'このサウンドは使えません。代わりにシステムの通知音が鳴ります。';

  @override
  String get newReminder => '新しいリマインダー';

  @override
  String get editReminder => 'リマインダーを編集';

  @override
  String get addReminder => 'リマインダーを追加';

  @override
  String get createReminder => 'リマインダーを作成';

  @override
  String get deleteReminder => 'リマインダーを削除';

  @override
  String get deleteReminderHint => 'このリマインダーと今後の通知がすべて削除されます。';

  @override
  String get reminderText => 'リマインダーの内容';

  @override
  String get reminderPlaceholder => '例：植物に水をやる';

  @override
  String get reminderTimes => '通知時刻';

  @override
  String get reminderTimeHint => '1日3回まで。通知ごとに1回として数えます。';

  @override
  String get addTime => '時刻を追加';

  @override
  String get removeTime => '時刻を削除';

  @override
  String get duplicateTime => 'この時刻はすでに選択されています';

  @override
  String get noReminderTimes => 'すべての通知時刻が過ぎています。時刻または日付を変更してください。';

  @override
  String get activeReminders => '有効';

  @override
  String get taskReminders => 'タスクのリマインダー';

  @override
  String get noReminders => 'リマインダーはまだありません';

  @override
  String get noRemindersHint => '通知を受け取りたい日と時刻を選んでください。';

  @override
  String get pauseReminder => '一時停止';

  @override
  String get resumeReminder => '再開';

  @override
  String get paused => '一時停止中';

  @override
  String get active => '有効';

  @override
  String get ended => '終了';

  @override
  String get nextAlert => '次の通知';

  @override
  String get alertSound => 'サウンド';

  @override
  String get alertSounds => '通知音';

  @override
  String get alerts => '通知';

  @override
  String get alertOff => '通知なし';

  @override
  String get alertAtStart => '開始時';

  @override
  String get alertBefore => '開始前';

  @override
  String get alertDenied => '通知がオフになっています。システム設定で許可してください。';

  @override
  String get alertFailed => '通知を更新できませんでした。もう一度お試しください。';

  @override
  String get enableAlerts => '通知をオンにする';

  @override
  String get alertEnabled => '通知は許可されています';

  @override
  String get alertHorizon => 'Denoti は直近の通知を最大60件まで予約します。アプリを開くとスケジュールが更新されます。';

  @override
  String get soundSystem => 'システムの通知音';

  @override
  String get soundSilent => '消音';

  @override
  String get soundInherit => 'デフォルト';

  @override
  String get soundDew => 'しずく';

  @override
  String get soundOrbit => 'やさしい音色';

  @override
  String get soundChime => 'チャイム';

  @override
  String get soundTide => '潮騒';

  @override
  String get soundAdd => 'サウンドを読み込む';

  @override
  String get soundBuiltIn => '内蔵サウンド';

  @override
  String get soundCustom => 'マイサウンド';

  @override
  String get soundPreview => '試聴';

  @override
  String get soundRemove => 'サウンドを削除';

  @override
  String get soundRemoveHint => 'このサウンドを使っている項目はデフォルト設定に戻ります。';

  @override
  String get soundInvalid => 'サウンドを開けませんでした。別の音声ファイルを選んでください。';

  @override
  String get soundLimit => '30秒未満の音声ファイルを選んでください。';

  @override
  String get soundGroups => '通知の種類';

  @override
  String get soundAreaHint => '項目の通知音はグループの通知音より優先されます。リマインダーごとに個別の通知音も選べます。';

  @override
  String get soundImportHint => '30秒未満の音声に対応しています。ファイルはこのデバイスに保存されます。';

  @override
  String get reminderLabel => 'リマインダー';

  @override
  String get planAdd => 'タスクを追加';

  @override
  String get planNew => '新しいタスク';

  @override
  String get planCreate => 'タスクを作成';

  @override
  String get planNameHint => '川沿いを散歩するなど';

  @override
  String get planEdit => 'タスクを編集';

  @override
  String get planRemove => 'タスクを削除';

  @override
  String get planRemoveConfirm => 'このタスクを削除しますか？';

  @override
  String get planOnlyThis => '今回のみ';

  @override
  String get planFollowing => '今回とそれ以降';

  @override
  String get planOnce => '1回のみ';

  @override
  String get planDaily => '毎日';

  @override
  String get planWeekly => '曜日指定';

  @override
  String get planWeekdays => '平日';

  @override
  String get planRepeat => '繰り返し';

  @override
  String get planChooseDays => '曜日を1つ以上選んでください';

  @override
  String get planNoArea => '項目なし';

  @override
  String get planDate => '日付';

  @override
  String get planTime => '時刻';

  @override
  String get planPending => '予定済み';

  @override
  String get planCompleted => '完了';

  @override
  String get planEmpty => 'この日のタスクはありません';

  @override
  String get planNext => '次回の予定';

  @override
  String get planPrevWeek => '前の週';

  @override
  String get planNextWeek => '次の週';

  @override
  String get planError => '変更を保存できませんでした。もう一度お試しください。';

  @override
  String get planUndo => '未完了に戻す';

  @override
  String get planCheck => '完了にする';

  @override
  String get planAllDone => 'すべてのタスクが完了しました';

  @override
  String get planOnceHint => '完了したタスクは繰り返されません。';

  @override
  String get planDailyHint => 'このタスクは毎日表示されます。';

  @override
  String get planScope => 'どのタスクを変更しますか？';

  @override
  String get planSeriesHint => 'それより前の日のタスクは変更されません。';

  @override
  String get repeatNone => '繰り返さない';

  @override
  String get repeatWeekends => '週末';

  @override
  String get repeatWeekly => '毎週';

  @override
  String get repeatMonthly => '毎月';

  @override
  String get repeatYearly => '毎年';

  @override
  String get repeatCustom => 'カスタム設定';

  @override
  String get repeatCustomHint => '繰り返す間隔、曜日、日付を指定';

  @override
  String get repeatApply => '適用';

  @override
  String get repeatEnd => '終了条件';

  @override
  String get repeatNever => '終了しない';

  @override
  String get repeatUnlimited => '終了日なし';

  @override
  String get repeatUntil => '日付を指定';

  @override
  String get repeatCount => '回数を指定';

  @override
  String get repeatCountHint => '繰り返すたびに1回と数えます。';

  @override
  String get repeatInclusive => 'この日を含む';

  @override
  String get repeatEndTitle => 'いつ繰り返しを終了しますか？';

  @override
  String get repeatDays => '日';

  @override
  String get repeatWeeks => '週';

  @override
  String get repeatMonths => '月';

  @override
  String get repeatYears => '年';

  @override
  String get repeatDayUnit => '日';

  @override
  String get repeatWeekUnit => '週間';

  @override
  String get repeatMonthUnit => 'か月';

  @override
  String get repeatYearUnit => '年';

  @override
  String get repeatEvery => '繰り返す間隔';

  @override
  String get repeatOnDays => '曜日';

  @override
  String get repeatByDate => '日付で指定';

  @override
  String get repeatByWeekday => '曜日で指定';

  @override
  String get repeatOrdinal => '何週目';

  @override
  String get repeatFirst => '第1';

  @override
  String get repeatSecond => '第2';

  @override
  String get repeatThird => '第3';

  @override
  String get repeatFourth => '第4';

  @override
  String get repeatLast => '最終';

  @override
  String get repeatDayOfMonth => '毎月の繰り返し日';

  @override
  String get repeatSchedule => 'スケジュール';

  @override
  String get repeatNoDates => '条件に合う日付がありません。繰り返しの設定か終了日を変更してください。';

  @override
  String get repeatMonday => '週は月曜日から始まります。';

  @override
  String get repeatUpcoming => '今後の日程';

  @override
  String get repeatShortMonth =>
      '指定した日がない月は、その月の最終日にタスクが入ります。以降も元の日付を基準に繰り返します。';

  @override
  String repeatEveryDays(String value) {
    return '$value日ごと';
  }

  @override
  String repeatEveryWeeks(String value) {
    return '$value週間ごと';
  }

  @override
  String repeatEveryMonths(String value) {
    return '$valueか月ごと';
  }

  @override
  String repeatEveryYears(String value) {
    return '$value年ごと';
  }

  @override
  String repeatOnDate(String value) {
    return '$value日';
  }

  @override
  String repeatUpTo(String value) {
    return '$valueまで（当日を含む）';
  }

  @override
  String repeatAfter(String value) {
    return '$value回で終了';
  }

  @override
  String get stats => '統計';

  @override
  String get apps => 'アプリ';

  @override
  String get usageDevices => 'デバイス別';

  @override
  String get usagePhone => 'スマートフォン';

  @override
  String get usageComputer => 'コンピュータ';

  @override
  String get usageSum => '全デバイスの合計時間';

  @override
  String get usageSumHint => '同時に使った時間はデバイスごとに加算されます。制限はデバイスごとに適用されます。';

  @override
  String get usageShare => '1日の合計を共有';

  @override
  String get usageShareHint =>
      '共有するのは1日の合計時間とデバイスの種類だけです。アプリ名は共有しません。共有をオフにすると、次の同期で合計が削除されます。';

  @override
  String get usageManual => '1日の合計時間を入力';

  @override
  String get usageManualSource => '手動入力';

  @override
  String get usageAppleHint =>
      'Appleのスクリーンタイムはシステムレポートにのみ表示されます。コンピュータでiPhoneの利用時間を見るには、1日の合計を手入力してください。';

  @override
  String get usageWaiting => '両方のデバイスで1日の合計の共有をオンにしてください。';

  @override
  String get usageNoSource => 'このデバイスからこの期間のデータは届いていません。';

  @override
  String get usageUpdated => '更新日時';

  @override
  String get usageInvalid => '0〜24時間の範囲で入力してください。';

  @override
  String get usageNotConnected => '共有するには両方のデバイスでDenotiの同期をオンにしてください。';

  @override
  String get usageUpgrade => 'サーバーと両方のデバイスが合計時間の共有に対応している必要があります。';

  @override
  String get usagePartial => 'データがある日だけを集計しています。';

  @override
  String get usageClear => 'この日の合計を削除';

  @override
  String get usageDeviceLocal => 'このデバイス';

  @override
  String get usageAutomatic => '自動';

  @override
  String get usageOff => '時間の記録はオフです';

  @override
  String get appTimeTitle => 'アプリの使用時間';

  @override
  String get appTimeEmpty => 'この期間のデータはまだありません';

  @override
  String get appTimeUnavailable => 'このバージョンでは自動記録を利用できません。';

  @override
  String get appTimePermission => '使用時間の記録を許可しますか？';

  @override
  String get appTimeConsent =>
      'Denotiにスクリーンタイムへのアクセスを許可してください。許可はシステム設定で取り消せます。';

  @override
  String get appTimeAndroidConsent =>
      'Android の設定で、Denoti に使用状況へのアクセスを許可してください。アプリ別のデータはこのデバイス内にのみ保存されます。1日の合計は許可した場合のみ共有されます。';

  @override
  String get appTimeAndroidSettings => '設定を開く';

  @override
  String get appTimeAndroidAlerts => 'アプリは引き続き使用できます。Android の通知は遅れて届くことがあります。';

  @override
  String get appTimeAndroidTask =>
      'レポートにはアプリの使用時間がすべて含まれます。タスクのタイマーは独立して動作します。';

  @override
  String get appTimeAllow => 'アクセスを許可';

  @override
  String get appTimeDenied => 'スクリーンタイムへのアクセスがオフです。システム設定を確認してください。';

  @override
  String get appTimeCheck => 'アクセスを確認';

  @override
  String get appTimeAppleGuide =>
      '「設定」で「スクリーンタイム」を開き、「アプリとWebサイトのアクティビティ」をオンにしてください。Denotiを閉じていても使用時間は記録されます。';

  @override
  String get appTimePrivacy => 'Denotiは画面の内容を読み取りません。';

  @override
  String get appTimeTracking => '利用時間の記録';

  @override
  String get appTimeTrackingHint =>
      'オンにすると、Denotiの起動中にアクティブなアプリの利用時間を記録します。アプリ別のデータはこのデバイス内にのみ保存されます。1日の合計は許可した場合のみ共有されます。';

  @override
  String get appTimeDesktopHint =>
      'Denotiの起動中は、アクティブなアプリの利用時間を記録します。アプリ別のデータはこのデバイス内にのみ保存されます。1日の合計は許可した場合のみ共有されます。';

  @override
  String get appTimeWayland =>
      'このWaylandセッションでは、Denotiはアクティブなアプリを特定できません。タスクのタイマーを使うか、X11セッションに切り替えてください。';

  @override
  String get appTimeIdle => '5分間操作がないと、記録が一時停止します。';

  @override
  String get appTimeWaiting => '別のアプリを数秒間使ってから、ここに戻ってください。';

  @override
  String get appTimeError => '利用時間の記録を更新できませんでした。もう一度お試しください。';

  @override
  String get appTimeManual => '手動で記録するには、タスクのタイマーを開始してください。';

  @override
  String get appTimeTasks => 'タスクを開く';

  @override
  String get appTimeLink => '日記との関連付け';

  @override
  String get appTimeByArea => '項目別';

  @override
  String get appTimeUnlinked => '関連付けなし';

  @override
  String get appTimeAutomatic => 'アプリの利用時間はすべて選択した項目に集計されます。';

  @override
  String get appTimeDuringTask =>
      '選択したタスクまたはそのサブタスクのタイマーが動いている間にアプリを使った時間だけを集計します。タイマーには影響しません。';

  @override
  String get appTimeSelectApps => 'アプリを選択';

  @override
  String get appTimeFilterHint =>
      'カテゴリやWebサイトを含めずに、アプリを個別に選択してください。レポートでは、アプリの合計利用時間をタイマーの計測時間とは別に表示します。';

  @override
  String get appTimeNoTask => 'タスクなし';

  @override
  String get appTimeLinkError => '関連付けを変更できませんでした。もう一度お試しください。';

  @override
  String get appTimeAllApps => 'すべてのアプリ';

  @override
  String get appRules => '共有ルール';

  @override
  String get appRuleName => 'ルール名';

  @override
  String get appRuleCreate => '共有ルールを作成';

  @override
  String get appRuleUse => 'ルールを適用';

  @override
  String get appRulesHint =>
      'ルール名、制限時間、リマインダー、日記との関連付けは、確認済みのデバイス間で同期されます。アプリはデバイスごとに選んでください。使用時間とブロック設定は各デバイスにのみ保存されます。';

  @override
  String get appRuleStop => 'アプリの関連付けを解除';

  @override
  String get appRuleStopHint => '現在の設定はこのデバイスに残ります。';

  @override
  String get appRuleDelete => 'すべてのデバイスからこのルールを削除しますか？';

  @override
  String get appRulePending => '変更内容を確認';

  @override
  String get appRulesUpdate => 'ルールを共有するには、両方のデバイスとサーバーでDenotiを更新してください。';

  @override
  String get appRulesOffline => 'ルールを共有するには、日記の同期をオンにしてください。';

  @override
  String get appRulePrivate => 'この関連付けは他のデバイスと共有できません。';

  @override
  String get appLimits => '使用時間の制限';

  @override
  String get appLimit => '使用時間の制限';

  @override
  String get appLimitAdd => '制限を追加';

  @override
  String get appLimitRemove => '制限を削除';

  @override
  String get appLimitDaily => '1日ごと';

  @override
  String get appLimitWeekly => '1週間ごと';

  @override
  String get appLimitMonthly => '1か月ごと';

  @override
  String get appLimitCustom => '期間を指定';

  @override
  String get appLimitGoal => '期間の目標';

  @override
  String get appLimitLeft => '残り時間';

  @override
  String get appLimitReached => '上限に達しました';

  @override
  String get appLimitOver => '超過時間';

  @override
  String get appLimitUpcoming => '開始前';

  @override
  String get appLimitEnded => '期間終了';

  @override
  String get appLimitUsed => '使用時間';

  @override
  String get appLimitHint => '指定した期間のアプリの使用時間を表示します。上限に達してもアプリは引き続き使用できます。';

  @override
  String get appLimitSelect => 'カテゴリやWebサイトを含めずに、アプリを1つ選択してください。';

  @override
  String get appLimitError => '制限を更新できませんでした。もう一度お試しください。';

  @override
  String get appLimitMax => '上限';

  @override
  String get appLimitAtEnd => '上限に達したとき';

  @override
  String get appLimitNotifyHint => '時間切れになると通知します。事前に通知を受け取ることもできます。';

  @override
  String appLimitWarning(int minutes) {
    return '上限まであと$minutes分です。';
  }

  @override
  String get appLimitRestrict => 'アクセスを制限';

  @override
  String get appLimitRestricted => 'アクセス制限中';

  @override
  String appLimitRestore(String date) {
    return '$dateの午前0時から再び使用できます。';
  }

  @override
  String get appLimitRestrictHint => '時間切れになると、スクリーンタイムがこのアプリへのアクセスを制限します。';

  @override
  String get appLimitAlertsOnly => '通知のみ';

  @override
  String get appLimitRestrictError =>
      '制限を設定できませんでした。スクリーンタイムへのアクセス権を確認してから、もう一度お試しください。';

  @override
  String get appLimitGoalHint =>
      '7日を超える期間については、このデバイスでは使用時間の確認のみ可能です。通知やアプリのブロックは行われません。';

  @override
  String get appLimitMonitorError =>
      'この制限の通知をオンにできませんでした。別の制限をオフにするか、期間を変更してください。';

  @override
  String get settings => '設定';

  @override
  String get settingsJournal => 'マイ日記';

  @override
  String get settingsData => 'マイデータ';

  @override
  String get settingsOffline => 'オフラインで利用可能';

  @override
  String get settingsOn => 'オン';

  @override
  String get settingsOff => 'オフ';

  @override
  String get settingsVisibleAreas => '日記に表示';

  @override
  String get settingsCustomSounds => '変更した通知音';

  @override
  String get settingsSystemSounds => 'システム音';

  @override
  String get settingsSync => '同期';

  @override
  String get settingsSoon => '近日公開';

  @override
  String get settingsFree => '無料';

  @override
  String get settingsNow => '現在';

  @override
  String get settingsPrice => '月額\$5';

  @override
  String get settingsPhone => 'スマホに保存';

  @override
  String get settingsMac => 'Macに保存';

  @override
  String get settingsSyncInfo => '他のデバイスがオフラインでも、Denotiを開くと変更を自動で受信します。';

  @override
  String get protectTitle => 'アプリの保護';

  @override
  String get protectEnabled => '日記は保護されています';

  @override
  String get protectDisabled => 'パスワードなしでアクセス';

  @override
  String get protectIntro => 'このデバイスで自分だけが日記を開けるように、パスワードを設定しましょう。';

  @override
  String get protectLocal => 'パスワードはこのデバイスでのみ有効です。';

  @override
  String get protectUnlocking => 'ロック解除';

  @override
  String get protectAppPassword => 'アプリのパスワード';

  @override
  String get protectPassword => 'パスワード';

  @override
  String get protectCreate => 'パスワードを設定';

  @override
  String get protectChange => 'パスワードを変更';

  @override
  String get protectDisable => '保護をオフにする';

  @override
  String get protectDisableHint => '保護をオフにすると、パスワードなしで日記を開けるようになります。';

  @override
  String get protectBioHint => 'パスワード入力の代わりに使用';

  @override
  String get protectBioUnavailable => '生体認証は利用できません。パスワードを入力してください。';

  @override
  String get protectBioReason => 'Denotiの日記を開くために本人確認を行います。';

  @override
  String get protectConfirm => '本人確認';

  @override
  String get protectAuto => '自動ロック';

  @override
  String get protectWhen => 'アプリを離れてからロックするまでの時間';

  @override
  String get protectNow => 'すぐに';

  @override
  String get protectOne => '1分後';

  @override
  String get protectFive => '5分後';

  @override
  String get protectLock => '今すぐロック';

  @override
  String get protectNew => '新しいパスワード';

  @override
  String get protectHeading => '日記のパスワード';

  @override
  String get protectCurrent => '現在のパスワード';

  @override
  String get protectRepeat => 'パスワードを再入力';

  @override
  String get protectMinimum => '8文字以上';

  @override
  String get protectMatches => 'パスワードが一致しています';

  @override
  String get protectMismatch => 'パスワードが一致しません';

  @override
  String get protectSave => 'パスワードを保存';

  @override
  String get protectSaved => 'パスワードを保存しました';

  @override
  String get protectChanged => 'パスワードを変更しました';

  @override
  String get protectNext => '次回からは新しいパスワードを入力してください。';

  @override
  String get protectCheck => 'ロックを試す';

  @override
  String get protectCheckHint => '今すぐ日記をロックすると、ロック解除画面を確認できます。';

  @override
  String get protectLocked => '日記はロックされています';

  @override
  String get protectEnter => 'アプリのパスワードを入力してください。';

  @override
  String get protectOpen => '日記を開く';

  @override
  String get protectInvalid => 'パスワードが違います。もう一度お試しください。';

  @override
  String get protectWait => '試行回数が上限を超えました。数分待つか、アクセスを復旧してください。';

  @override
  String get protectForgot => 'パスワードをお忘れですか？';

  @override
  String get protectRecover => 'アクセスを復旧';

  @override
  String get protectRecoveryHint =>
      'システムの本人確認でパスワードをリセットできます。デバイスのパスコードまたはパスワードを知っている人なら誰でもリセットできます。';

  @override
  String get protectRecoveryReason => 'Denotiのパスワードをリセットするために本人確認を行います。';

  @override
  String get protectRecoveryFailed => '本人確認ができませんでした。デバイスのセキュリティ設定を確認してください。';

  @override
  String get protectError => '保護状態を確認できませんでした。もう一度お試しください。';

  @override
  String get protectShow => 'パスワードを表示';

  @override
  String get protectHide => 'パスワードを隠す';

  @override
  String get protectBiometrics => '生体認証';

  @override
  String protectBiometricLogin(String method) {
    return '$methodでロック解除';
  }

  @override
  String protectEnterBio(String method) {
    return 'アプリのパスワードを入力するか、$methodを使用してください。';
  }

  @override
  String protectNextBio(String method) {
    return '次回からは新しいパスワードを入力するか、$methodを使用してください。';
  }

  @override
  String get myDay => '私の一日';

  @override
  String get today => '今日';

  @override
  String get yesterday => '昨日';

  @override
  String get moodTitle => '今日はどんな一日だった？';

  @override
  String get mood1 => 'とても悪い';

  @override
  String get mood2 => '悪い';

  @override
  String get mood3 => 'ふつう';

  @override
  String get mood4 => 'いい';

  @override
  String get mood5 => '最高';

  @override
  String get note => 'メモ';

  @override
  String get noteHint => '今日、心に残ったことは？';

  @override
  String get save => '保存';

  @override
  String get saveError => '保存できませんでした。もう一度お試しください。';

  @override
  String get readError => '日記を読み込めませんでした。データはこのデバイスに残っています。';

  @override
  String get retry => '再試行';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get themeLocalOnly => 'このデバイスのみのテーマ';

  @override
  String get themeLocalHint => 'オフにするとアカウントの最新テーマに戻ります。';

  @override
  String get themeSharedHint => '現在のテーマは共有されています。オンにすると、このデバイスでは今のテーマを維持します。';

  @override
  String get themeOrbit => '軌道';

  @override
  String get themePorcelain => '磁器';

  @override
  String get themeShchedryk => 'シチェドリック';

  @override
  String get themeAfterglow => '残照';

  @override
  String get themeMatcha => '抹茶';

  @override
  String get themeStandard => '標準';

  @override
  String get themeHoliday => '祝祭日';

  @override
  String themeBase(String name) {
    return '基本テーマ · $name';
  }

  @override
  String themeActive(String name) {
    return '現在 · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$dateに「$name」に戻ります';
  }

  @override
  String themeUntil(String date) {
    return '$dateまで';
  }

  @override
  String get holidayEnabled => '祝祭日にテーマを変更';

  @override
  String get holidayHint => '祝祭日の7日前から7日後まで';

  @override
  String get holidayCalendar => '祝祭日カレンダー';

  @override
  String get holidayAutomatic => '自動';

  @override
  String get holidayInternational => '世界共通の祝祭日';

  @override
  String holidayDeviceRegion(String name) {
    return 'デバイスの地域 · $name';
  }

  @override
  String get holidayLanguageHint => 'アプリの言語は変わりません';

  @override
  String get holidayRegionSearch => '国または地域';

  @override
  String get holidayRegions => '国と地域';

  @override
  String get holidayNow => '現在';

  @override
  String get holidayUpNext => '次のテーマ';

  @override
  String holidayFrom(String date, String name) {
    return '$dateから — $name';
  }

  @override
  String get holidayPreview => 'プレビュー';

  @override
  String get holidayPreviewAction => 'テーマをプレビュー';

  @override
  String get holidayPreviewTitle => 'テーマのプレビュー';

  @override
  String get holidayBrowse => 'すべての祝祭日';

  @override
  String get holidayCatalog => '祝祭日のテーマ';

  @override
  String get holidayPreviewHint => 'プレビューしても基本テーマは変わりません';

  @override
  String get holidaySearch => '祝祭日名';

  @override
  String get holidayEndPreview => 'プレビューを終了';

  @override
  String get holidayDisable => '祝祭日のテーマをオフにする';

  @override
  String get holidayEmpty => '祝祭日のテーマはまだありません';

  @override
  String get holidayEmptyHint => '最初のテーマが追加されると、ここで自動切り替えをオンにできます。';

  @override
  String get holidayBackToStandard => '標準テーマに戻る';

  @override
  String get holidayNoResults => '該当する項目がありません';

  @override
  String get holidayNoUpcoming => '今後の変更予定はありません';

  @override
  String get holidayLocalHint => 'テーマとカレンダーはこのデバイスに保存されます';

  @override
  String get holidaySharedHint => '対応デバイス間でテーマと祝日カレンダーが同期されます';

  @override
  String get holidayNewYear => 'お正月';

  @override
  String get holidayChristmas => 'クリスマス';

  @override
  String get holidayEaster => 'イースター';

  @override
  String get holidayValentinesDay => 'バレンタインデー';

  @override
  String get holidayHalloween => 'ハロウィン';

  @override
  String get holidayLabourDay => 'メーデー';

  @override
  String get holidayPolandConstitution => 'ポーランド憲法記念日';

  @override
  String get holidayVyshyvanka => 'ウクライナ刺繍シャツの日';

  @override
  String get holidayUkraineConstitution => 'ウクライナ憲法記念日';

  @override
  String get holidayUkraineIndependence => 'ウクライナ独立記念日';

  @override
  String get holidaySaintNicholas => '聖ニコラウスの日';

  @override
  String get holidaySpringFestival => '春節';

  @override
  String get holidaySeollal => 'ソルラル';

  @override
  String get holidayTet => 'テト';

  @override
  String get holidaySongkran => 'ソンクラーン';

  @override
  String get holidayEidAlFitr => 'イード・アル＝フィトル';

  @override
  String get holidayEidAlAdha => 'イード・アル＝アドハー';

  @override
  String get holidayDiwali => 'ディワリ';

  @override
  String get holidayHoli => 'ホーリー祭';

  @override
  String get holidayThanksgiving => '感謝祭';

  @override
  String get holidayCanadaDay => 'カナダ・デー';

  @override
  String get holidayUsIndependence => 'アメリカ独立記念日';

  @override
  String get holidayQuebecNationalDay => 'ケベック州の祝日';

  @override
  String get holidayBastilleDay => 'フランス革命記念日';

  @override
  String get holidayKingsDay => '国王の日';

  @override
  String get holidayBelgiumNationalDay => 'ベルギー建国記念日';

  @override
  String get holidayGermanUnity => 'ドイツ統一の日';

  @override
  String get holidayPolandIndependence => 'ポーランド独立記念日';

  @override
  String get holidayItalyRepublic => 'イタリア共和国記念日';

  @override
  String get holidayFerragosto => 'フェラゴスト';

  @override
  String get holidayThreeKings => '東方三博士の日';

  @override
  String get holidaySpainNationalDay => 'スペイン国祭日';

  @override
  String get holidayPortugalFreedom => '自由の日';

  @override
  String get holidayPortugalDay => 'ポルトガルの日';

  @override
  String get holidayBrazilCarnival => 'ブラジルのカーニバル';

  @override
  String get holidayBrazilIndependence => 'ブラジル独立記念日';

  @override
  String get holidayMexicoIndependence => 'メキシコ独立記念日';

  @override
  String get holidayDayOfTheDead => '死者の日';

  @override
  String get holidayLanternFestival => '元宵節';

  @override
  String get holidayDragonBoat => '端午節';

  @override
  String get holidayMidAutumn => '中秋節';

  @override
  String get holidayChuseok => '秋夕（チュソク）';

  @override
  String get holidayGreeneryDay => 'みどりの日';

  @override
  String get holidayChildrensDay => 'こどもの日';

  @override
  String get holidayMarineDay => '海の日';

  @override
  String get holidayMountainDay => '山の日';

  @override
  String get holidayHangulDay => 'ハングルの日';

  @override
  String get holidayTetTrungThu => 'ベトナムの中秋節';

  @override
  String get holidayVietnamIndependence => 'ベトナム独立記念日';

  @override
  String get holidayLoyKrathong => 'ロイクラトン';

  @override
  String get holidayIndiaRepublic => 'インド共和国記念日';

  @override
  String get holidayIndiaIndependence => 'インド独立記念日';

  @override
  String get holidayDurgaPuja => 'ドゥルガー・プージャー';

  @override
  String get holidayBengaliNewYear => 'ベンガル新年';

  @override
  String get holidayNyepi => 'ニュピ';

  @override
  String get holidayWaisak => 'ウェーサーカ祭';

  @override
  String get holidayIndonesiaIndependence => 'インドネシア独立記念日';

  @override
  String get holidayBangladeshIndependence => 'バングラデシュ独立記念日';

  @override
  String get holidayUaeUnion => 'アラブ首長国連邦建国記念日';

  @override
  String get holidayShamElNessim => 'シャム・エル・ネシーム';

  @override
  String get holidayTurkeyChildren => '国民主権と子どもの日';

  @override
  String get holidayTurkeyRepublic => 'トルコ共和国記念日';

  @override
  String get holidaySaintDavid => '聖デイヴィッドの日';

  @override
  String get holidaySaintGeorge => '聖ジョージの日';

  @override
  String get holidayWomensDay => '国際女性デー';

  @override
  String get holidaySaintPatrick => '聖パトリックの日';

  @override
  String get holidayAprilFools => 'エイプリルフール';

  @override
  String get holidayInternationalCatDay => '世界猫の日';

  @override
  String get holidayInternationalDogDay => '世界犬の日';

  @override
  String get holidayWorldTourismDay => '世界観光の日';

  @override
  String get holidayInternationalCoffeeDay => '国際コーヒーの日';

  @override
  String get holidayInternationalMusicDay => '国際音楽の日';

  @override
  String get holidayWorldSmileDay => '世界スマイルデー';

  @override
  String get holidayWorldAnimalDay => '世界動物の日';

  @override
  String get holidayWorldKindnessDay => '世界親切デー';

  @override
  String get holidayInternationalMensDay => '国際男性デー';

  @override
  String get holidayInternationalHappinessDay => '国際幸福デー';

  @override
  String get holidayWorldHealthDay => '世界保健デー';

  @override
  String get holidayEarthDay => 'アースデイ';

  @override
  String get holidayWorldBookDay => '世界図書デー';

  @override
  String get holidayMothersDay => '母の日';

  @override
  String get holidayInternationalFamilyDay => '国際家族デー';

  @override
  String get holidayWorldOceansDay => '世界海洋デー';

  @override
  String get holidayFathersDay => '父の日';

  @override
  String get holidayInternationalYogaDay => '国際ヨガの日';

  @override
  String get holidayInternationalFriendshipDay => '国際フレンドシップ・デー';

  @override
  String get holidayInternationalPeaceDay => '国際平和デー';

  @override
  String get holidayWorldMentalHealthDay => '世界メンタルヘルスデー';

  @override
  String get holidayWorldChildrensDay => '世界子どもの日';

  @override
  String get holidayWorldMeditationDay => '世界瞑想デー';

  @override
  String get holidayUkraineUnity => 'ウクライナ統一の日';

  @override
  String get holidayUkraineTrinity => '聖霊降臨祭';

  @override
  String get holidayIvanKupala => 'イワン・クパーラ祭';

  @override
  String get holidayUkraineStatehood => 'ウクライナ国家の日';

  @override
  String get holidayUkraineFlag => 'ウクライナ国旗の日';

  @override
  String get holidayUkraineDefenders => 'ウクライナ防衛者の日';

  @override
  String get holidayUkraineArmedForces => 'ウクライナ軍の日';

  @override
  String get holidayBirthday => '誕生日';

  @override
  String get holidayBirthdaySet => '日付を設定';

  @override
  String get holidayBirthdayHint => '月と日のみを保存します。この端末では誕生日当日だけテーマが表示されます。';

  @override
  String get holidayBirthdayRemove => '日付を削除';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => 'システムの言語';

  @override
  String get languageSyncHint =>
      '言語設定はアカウント内で同期されます。「システムの言語」を選ぶと、各デバイスの言語が使われます。';

  @override
  String get searchLanguage => '言語を検索';

  @override
  String get noResults => '該当する言語がありません';

  @override
  String get preferences => '環境設定';

  @override
  String get localOnly => 'このデバイスのみ';

  @override
  String get monthEmpty => '今月はまだ記録がありません';

  @override
  String get weekEmpty => '最初の日記を書くと統計が表示されます。';

  @override
  String get entries => '記録数';

  @override
  String get lastWeek => '過去7日間';

  @override
  String get averageMood => '気分の平均';

  @override
  String get mood => '気分';

  @override
  String get notes => 'メモ';

  @override
  String get noEntry => 'この日の記録はありません';

  @override
  String get editDay => '「日記」で開く';

  @override
  String get statsAllTime => '全期間';

  @override
  String get statsCustomDates => '日付指定';

  @override
  String get statsEmptyRange => 'この期間のデータはありません';

  @override
  String get statsCompare => '前の期間と比較';

  @override
  String get statsReset => 'リセット';

  @override
  String get statsAreas => '分野';

  @override
  String get statsMyAi => 'マイAI';

  @override
  String get statsCards => '指標を設定';

  @override
  String get statsByArea => '分野別の指標';

  @override
  String get statsCompletedDaily => '日別の完了数';

  @override
  String get statsRemaining => '残り';

  @override
  String get statsMultiHint => '名前をタップして1つ選ぶか、複数の分野にチェックを入れます。';

  @override
  String get statsSeparate => '集中時間とタイマーの時間は別々に集計します。';

  @override
  String get statsLow => '最小';

  @override
  String get statsHigh => '最大';

  @override
  String get statsDaily => '日別';

  @override
  String get statsSavedTimers => '保存済みタイマーの時間';

  @override
  String get statsTimerHint => 'タスクを完了するとタイマーが一時停止し、計測時間は保存されます。';

  @override
  String get statsShortGoals => '目標';

  @override
  String get statsShortFocus => '集中';

  @override
  String get statsShortMeetings => '会議';

  @override
  String get statsAiIntro =>
      '期間、分野、指標を選びます。プレビューで内容を確認し、レポートをプロンプトと一緒にコピーして、AIとのチャットに貼り付けてください。';

  @override
  String get statsAiPrompt =>
      'これは私のDenotiの日記から作成したレポートです。ここにあるデータだけを使い、日本語で回答してください。質問があれば、まずそれに答えてください。傾向を示し、可能であれば期間ごとに比較して、次に実践できることを2つ提案してください。データが不足している箇所を示し、欠損値をゼロとして扱わないでください。';

  @override
  String get statsAiNoteCount => 'メモの数';

  @override
  String get statsAiDaysWithData => 'データのある日のみ';

  @override
  String get statsAiWeeklyGoals => '週間目標';

  @override
  String get statsAiSummary => '概要';

  @override
  String get statsAiMetrics => 'レポートに含める項目';

  @override
  String get statsAiQuestion => 'AI への質問';

  @override
  String get statsAiTemplates => '質問テンプレート';

  @override
  String get statsAiPatterns => '傾向を見つけて';

  @override
  String get statsAiCompare => '期間を比較して';

  @override
  String get statsAiPlan => '計画を提案して';

  @override
  String get statsAiNoQuestion => '質問なし';

  @override
  String get statsAiExcluded => 'レポートに含めない項目';

  @override
  String get statsAiPrivate =>
      '日記やメモの本文、添付ファイル、タスク名、独自の分野名、非公開トラッカー、Appleのヘルスケアデータ、スクリーンタイム、カレンダーの予定。「人間関係」からはハートによる評価のみが含まれます。';

  @override
  String get statsAiOpen => 'レポートを確認';

  @override
  String get statsAiPreview => 'プレビュー';

  @override
  String get statsAiMissing => '—  この日の値はありません';

  @override
  String get statsAiSelect => '指標を1つ以上選んでください';

  @override
  String get statsAiNoData => 'レポート用のデータがありません';

  @override
  String get statsAiCopied => 'レポートをコピーしました';

  @override
  String get statsAiFailed => 'レポートを共有できませんでした。別の方法をお試しください。';

  @override
  String get statsOverview => '概要';

  @override
  String get calendarAll => 'すべての項目';

  @override
  String get calendarDots => '点';

  @override
  String get calendarScores => '点数';

  @override
  String get calendarFaces => '顔マーク';

  @override
  String get calendarFilter => '項目';

  @override
  String get calendarFilterHint => '日付の下に何を表示しますか？';

  @override
  String get calendarMood => 'その日の気分';

  @override
  String get calendarUnrated => '評価なし';

  @override
  String get calendarAreaEmpty => 'この日のこの項目には記録がありません';

  @override
  String get calendarDotsHint => '点がある日は記録があります。';

  @override
  String get calendarHeartHint => 'ハートはその日の評価を表します。';

  @override
  String get calendarAreaScore => '項目の評価';

  @override
  String get calendarDayDetails => 'その日の記録';

  @override
  String get previousMonth => '前の月';

  @override
  String get nextMonth => '次の月';

  @override
  String get dataInfo => 'あなたの日記';

  @override
  String get recentEntries => '最近の日記';

  @override
  String get back => '戻る';

  @override
  String get noMood => '気分の記録なし';

  @override
  String get editLanguage => '言語を変更';

  @override
  String get migrationWarning => '過去の日記の一部を読み込めませんでした。元の記録はこのデバイスに残っています。';

  @override
  String get done => '完了';

  @override
  String get areas => '暮らしの記録';

  @override
  String get manageAreas => '項目を管理';

  @override
  String get manage => '管理';

  @override
  String get addArea => '項目を追加';

  @override
  String get editArea => '項目を編集';

  @override
  String get areaName => '名前';

  @override
  String get areaExample => '読書など';

  @override
  String get areaScale => '評価方法';

  @override
  String get faces => '顔マーク';

  @override
  String get points => '1〜5点';

  @override
  String get hearts => 'ハート';

  @override
  String get heartLow => 'つらい';

  @override
  String get heartHigh => '一緒にいた';

  @override
  String get scaleHint => '次の評価からこの方法を使います。これまでの評価は元の形式で残ります。';

  @override
  String get metricName => '追加の数値項目';

  @override
  String get metricExample => 'ページ数など';

  @override
  String get unit => '単位';

  @override
  String get showInJournal => '日記に表示';

  @override
  String get saveArea => '項目を保存';

  @override
  String get emptyName => '名前を入力してください';

  @override
  String get duplicateName => 'この名前はすでに使われています';

  @override
  String get hidden => '非表示';

  @override
  String get moveUp => '上に移動';

  @override
  String get moveDown => '下に移動';

  @override
  String get work => '仕事';

  @override
  String get sport => '運動';

  @override
  String get love => '人間関係';

  @override
  String get sleep => '睡眠';

  @override
  String get duration => '時間';

  @override
  String get minutes => '分';

  @override
  String get hours => '時間';

  @override
  String get walk => '散歩';

  @override
  String get draft => '下書き';

  @override
  String get savedState => '保存済み';

  @override
  String get dayEdit => '編集';

  @override
  String get dayDiscard => '変更を破棄';

  @override
  String get dayDiscardTitle => '下書きを破棄しますか？';

  @override
  String get dayDiscardHint => 'この日の未保存の変更は失われます。保存済みの日記は残ります。';

  @override
  String get dayDelete => '日記を削除';

  @override
  String dayDeleteTitle(String date) {
    return '$dateの日記を削除しますか？';
  }

  @override
  String get dayDeleteHint =>
      'この日の気分、日記の本文、項目ごとの評価とコメント、下書きが削除されます。関連付けたメモとトラッカーの履歴は残ります。この操作は取り消せません。';

  @override
  String get dayDeleted => '日記を削除しました';

  @override
  String get dayDraftError => 'このデバイスに下書きを保存できませんでした。';

  @override
  String get dayInvalidFields => '各項目の入力欄の値を確認してください';

  @override
  String get dayDeleteError => '日記を削除できませんでした。もう一度お試しください。';

  @override
  String get dayActions => '日記の操作';

  @override
  String get dayReadOnly => '閲覧のみ';

  @override
  String get dayOlderDrafts => '以前の下書き';

  @override
  String get dayReadOnlyHint => '編集できるのは今日とその前の5日間の日記です。';

  @override
  String get dayGoalAdd => '目標を追加';

  @override
  String get dayGoalHint => 'たとえば週に3回散歩する。';

  @override
  String get dayGoalWalk => 'もっと歩く';

  @override
  String get dayGoalWork => '仕事のメモ';

  @override
  String get dayGoalFrequency => '週あたりの日数';

  @override
  String get dayGoalMinutes => '1回の散歩の最低時間';

  @override
  String get dayGoalSave => '目標を保存';

  @override
  String get dayGoalEdit => '目標を編集';

  @override
  String get dayGoalRemove => '目標を削除';

  @override
  String get dayGoalRule => '今週の日記のうち、保存済みのものだけがカウントされます。';

  @override
  String get dayGoalError => '目標を更新できませんでした。もう一度お試しください。';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => '今週の目標';

  @override
  String get areaNote => 'メモ';

  @override
  String get invalidNumber => '整数を入力してください';

  @override
  String get manageHint => '項目をタップして編集できます。ハンドルをドラッグすると並べ替えられます。';

  @override
  String get removeArea => '項目を削除';

  @override
  String get removeAreaHint => 'これまでの記録は残ります。「項目を追加」からこの項目を復元できます。';

  @override
  String get removeCycleHint => '生理周期のリマインダーもオフになります。';

  @override
  String get removeLoveHint => '絵文字カウンターがオフになります。';

  @override
  String get dragArea => 'ドラッグして並べ替え';

  @override
  String get areaTemplates => '標準の項目';

  @override
  String get restoreArea => '項目を復元';

  @override
  String get customArea => 'カスタム項目';

  @override
  String get removedAreas => '削除した項目';

  @override
  String get activeArea => '追加済み';

  @override
  String get enableArea => '日記に追加';

  @override
  String get privateTrackers => 'トラッカー';

  @override
  String get privacyHint =>
      '同期をオンにすると、カウンターの設定と日ごとのカウントが確認済みのデバイス間で同期されます。月経周期のデータはこのデバイスにのみ保存されます。';

  @override
  String get emojiCounter => 'カウンター';

  @override
  String get counterHint => '「人間関係」に表示されます。自分だけが意味を知っている絵文字を選びましょう。';

  @override
  String get counterStats => 'カウンターの履歴';

  @override
  String get counterUp => '1増やす';

  @override
  String get counterDown => '1減らす';

  @override
  String get activeDays => '記録した日数';

  @override
  String get totalCount => '合計';

  @override
  String get week => '週';

  @override
  String get month => '月';

  @override
  String get year => '年';

  @override
  String get withEvents => 'カウントのある日';

  @override
  String get withoutEvents => 'その他の記録日';

  @override
  String get noEvents => 'この期間に保存されたイベントはありません';

  @override
  String get cycle => '生理周期';

  @override
  String get cycleDay => '周期開始から';

  @override
  String get periodDay => '生理開始から';

  @override
  String get estimatedStart => '次回の生理開始予定日';

  @override
  String get estimateHint => '日付は目安です。避妊には使用しないでください。';

  @override
  String get periodStart => '生理が始まった';

  @override
  String get periodEnd => '生理が終わった';

  @override
  String get periodHistory => '生理カレンダー';

  @override
  String get periodOverlap => '日付を確認してください。生理期間が重なっていたり、開始日が未来だったりすると登録できません。';

  @override
  String get flow => '経血量';

  @override
  String get lightFlow => '少ない';

  @override
  String get mediumFlow => '普通';

  @override
  String get heavyFlow => '多い';

  @override
  String get feeling => '体調';

  @override
  String get symptoms => '症状';

  @override
  String get pain => '痛み';

  @override
  String get tired => '疲れ';

  @override
  String get bloating => 'お腹の張り';

  @override
  String get confirm => '確認';

  @override
  String get cancel => 'キャンセル';

  @override
  String get cycleDayHint => '詳細はその日の日記と一緒に自動で保存されます。';

  @override
  String get addPeriod => '生理を追加';

  @override
  String get editPeriod => '日付を編集';

  @override
  String get startDate => '開始日';

  @override
  String get endDate => '最終日';

  @override
  String get ongoing => '継続中';

  @override
  String get removePeriod => '日付を削除';

  @override
  String get removePeriodHint => '日付だけが削除されます。毎日の記録は残ります。';

  @override
  String get noPeriods => '前回の生理の日付を追加して記録を始めましょう。';

  @override
  String get cycleLength => '生理周期';

  @override
  String get periodLength => '生理期間';

  @override
  String get daysUnit => '日';

  @override
  String get optional => '任意';

  @override
  String get cycleHint => '普段の日数が分かれば入力してください。3周期分の記録がそろうと、最近の履歴から予測します。';

  @override
  String get reminder => 'プライベートリマインダー';

  @override
  String get reminderHint => '開始予定日に、個人的な内容を含めずにお知らせします。';

  @override
  String get reminderBody => '自分のために少し時間を取りましょう。';

  @override
  String get reminderError => 'リマインダーを設定できませんでした。通知の許可を確認してください。';

  @override
  String get reminderTime => '通知時刻';

  @override
  String get lengthError => '日数は整数で入力してください。生理の日数は周期の日数を超えられません。';

  @override
  String get cycleDetails => '日々の体調記録';

  @override
  String get areaIconTitle => '項目のアイコン';

  @override
  String get areaQuestionLabel => 'メモのヒントになる質問';

  @override
  String get areaQuestionHint => '心に残ったことは？';

  @override
  String get areaWorkPrompt => '今日うまくいったことは？';

  @override
  String get areaSportPrompt => '今日の運動はどうだった？';

  @override
  String get areaLovePrompt => '今日、二人の距離が縮まったのはどんなとき？';

  @override
  String get areaSleepPrompt => 'よく眠れた？';

  @override
  String get areaPreviewTitle => '日記カードのプレビュー';

  @override
  String get areaCreate => '項目を作成';

  @override
  String get areaCreated => '項目を追加しました';

  @override
  String get areaFieldsTitle => '毎日の入力欄';

  @override
  String get areaAddField => '入力欄を追加';

  @override
  String get areaEditField => '入力欄を編集';

  @override
  String get areaRemoveField => '入力欄を削除';

  @override
  String get areaRemoveFieldHint => '新しい日記にはこの入力欄が表示されなくなります。これまでの回答は残ります。';

  @override
  String get areaFieldName => '入力欄の名前';

  @override
  String get areaFieldDuplicate => '同じ名前の入力欄がすでにあります';

  @override
  String get areaFieldKind => '回答の形式';

  @override
  String get areaFieldNumber => '数値';

  @override
  String get areaFieldText => 'テキスト';

  @override
  String get areaFieldYesNo => 'はい・いいえ';

  @override
  String get areaYes => 'はい';

  @override
  String get areaNo => 'いいえ';

  @override
  String get areaFocus => '集中した時間';

  @override
  String get areaMeetings => '会議の回数';

  @override
  String get areaDistance => '距離';

  @override
  String get areaTogether => '一緒に過ごした時間';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'メモを広げる';

  @override
  String get areaApplyNote => 'その日の日記に戻る';

  @override
  String get areaDecimalHint => '0〜999999の数値を小数点以下3桁までで入力してください。';

  @override
  String get areaNoteLimit => '2,000文字まで';

  @override
  String get areaPreviousField => '過去の日記の入力欄';

  @override
  String get areaAnswerHint => 'あなたの回答';

  @override
  String get areaFieldSample => '日記のプレビュー';

  @override
  String get areaFieldOptional => 'どの欄も入力は任意です。';

  @override
  String get areaFieldAdded => '入力欄を追加しました';

  @override
  String get areaGood => 'いい';

  @override
  String get cycleNoEstimate =>
      '予測するには、生理開始日と普段の周期の日数を入力するか、生理開始日を4回分記録してください。';

  @override
  String get cycleMissed => '予定日を過ぎました。記録し忘れた日付を追加すると、予測が更新されます。';

  @override
  String get cycleOpen => '生理が終わったら、最終日を入力してください。';

  @override
  String get privateOnly => '日記とは別に保存されます。その日のほかの記録は変わりません。';

  @override
  String get editCheckIn => 'その日の記録を編集';

  @override
  String get privateDraft => 'この日付の未保存の変更も含まれています。';

  @override
  String get privateNoData => 'この日にマークはありません';

  @override
  String get editCounter => '回数を編集';

  @override
  String get privateCounterHint => '日付を選んで回数を追加・変更できます。回数を0にするとマークが消えます。';

  @override
  String get privateRestore => '記録機能をオンに戻すと履歴を確認できます。リマインダーは別途オンにしてください。';

  @override
  String get privateCounterHidden => '「私の一日」にカウンターを表示するには、「人間関係」を表示してください。';

  @override
  String get voiceTitle => '音声メモ';

  @override
  String get voiceStart => '録音を開始';

  @override
  String get voiceRecording => '録音中';

  @override
  String get voicePaused => '録音を一時停止中';

  @override
  String get voiceResume => '録音を再開';

  @override
  String get voicePause => '録音を一時停止';

  @override
  String get voiceFinish => '録音を終了';

  @override
  String get voicePlay => '録音を聴く';

  @override
  String get voicePausePlay => '再生を一時停止';

  @override
  String get voiceRedo => '録り直す';

  @override
  String get voiceHint => '音声の同期には別途同意が必要です。日記には文章も追加できます。';

  @override
  String get voicePermission => '音声メモを録音するには、端末の設定でDenotiにマイクの使用を許可してください。';

  @override
  String get voiceInterrupted => '録音が中断されました。続ける前に音声を確認してください。';

  @override
  String get voiceTooShort => '録音が短すぎます。もう一度お試しください。';

  @override
  String get voiceLimit => '録音時間が上限の10分に達しました。';

  @override
  String get voiceUnavailable => 'マイクを使用できません。入力機器を確認してください。';

  @override
  String get voiceError => '音声を利用できません。もう一度お試しください。';

  @override
  String get voiceDraftSaved => '音声をこの日の日記の下書きに保存しました';

  @override
  String get mediaNoSpace => '空き容量が不足しています。空き容量を増やしてからもう一度お試しください。';

  @override
  String get mediaAttach => '日記に添付';

  @override
  String get mediaDiscardTitle => '変更を破棄しますか？';

  @override
  String get mediaDiscardHint => 'この添付ファイルの未保存の変更は失われます。日記の内容は変わりません。';

  @override
  String get mediaDiscard => '変更を破棄';

  @override
  String get inkTitle => '手書きメモ';

  @override
  String get inkPen => 'ペン';

  @override
  String get inkEraser => '消しゴム';

  @override
  String get inkUndo => '元に戻す';

  @override
  String get inkRedo => 'やり直す';

  @override
  String get inkClear => 'すべて消す';

  @override
  String get inkPreview => 'プレビュー';

  @override
  String get inkEdit => '描画を編集';

  @override
  String get inkHint => 'ペンや指、マウスで書けます。メモは画像として保存されます。';

  @override
  String get inkError => '画像を開けませんでした。';

  @override
  String get inkColor => 'ペンの色';

  @override
  String get inkSize => '線の太さ';

  @override
  String get inkLimit => '描画の上限に達しました。直前の線を取り消すか、すべて消してください。';

  @override
  String get mediaVoice => '音声';

  @override
  String get mediaInk => '手書き';

  @override
  String get mediaRemove => '添付ファイルを削除';

  @override
  String get mediaRemoveHint => '他のメモは残ります。';

  @override
  String get mediaOpenError => '添付ファイルを開けませんでした。もう一度お試しください。';

  @override
  String get mediaMicUsage => '日記に添付する音声メモの録音にマイクを使用します。音声の同期には別途同意が必要です。';

  @override
  String get voicePlaying => '再生中';

  @override
  String get journalPromptTitle => '日記のリマインダー';

  @override
  String get journalPromptQuestion => '何時に日記のリマインダーを受け取りますか？';

  @override
  String get journalPromptBody => '今日はどんな一日でしたか？ひとこと書いてみましょう。';

  @override
  String get journalMorning => '朝';

  @override
  String get journalNoon => '昼';

  @override
  String get journalEvening => '夜';

  @override
  String get journalCustomTime => '時刻を指定';

  @override
  String get journalWeekdays => '曜日';

  @override
  String get journalChooseDay => '曜日を1つ以上選んでください。';

  @override
  String get journalSkipSaved => '日記を保存したらその日は通知しない';

  @override
  String get journalSameTime => '時刻が重なった場合、通知は1回だけ届きます。';

  @override
  String get journalCustomHint => '指定した時刻と他のリマインダーを組み合わせられます。';

  @override
  String get journalChooseTime => '時と分を選んでください。';

  @override
  String get journalPermissionHint => 'リマインダーを受け取るには、Denotiの通知を許可してください。';

  @override
  String get journalTimeHint => '複数の時刻を選べます。';

  @override
  String get journalChooseSlot => '通知を受け取る時刻を選んでください。';

  @override
  String get journalSavedToday => '今日の日記はすでに保存されています。';

  @override
  String get journalOtherReminders => 'その他のリマインダー';

  @override
  String get goalsTitle => '自分の目標';

  @override
  String get goalNew => '新しい目標';

  @override
  String get goalCreate => '目標を作成';

  @override
  String get goalName => '目標名';

  @override
  String get goalArea => '項目';

  @override
  String get goalRuleTitle => '日数にカウントされる条件';

  @override
  String get goalNoteRule => '選んだ項目にメモを書くと、1日1回までカウントされます。';

  @override
  String get goalWalkRule => '「運動」で「散歩」を選び、時間を入力してください。';

  @override
  String get goalNoteDays => 'メモを残した日数';

  @override
  String get goalWalkFrom => '散歩の最低時間';

  @override
  String get goalPrefs => '好きなものは？';

  @override
  String get goalPark => '公園';

  @override
  String get goalMusic => '音楽';

  @override
  String get goalFriends => '友達';

  @override
  String get goalPrefsHint => '好みに合わせてヒントを表示します。';

  @override
  String get goalRemindDays => 'リマインダーの曜日';

  @override
  String get goalRemindHint => 'どの曜日の記録も進捗に反映されます。';

  @override
  String get goalAlertBody => '目標に向かって一歩踏み出しましょう。';

  @override
  String get goalEnd => '目標を終了';

  @override
  String get goalEndHint => 'リマインダーが停止します。今週とそれ以前の進捗は履歴に残ります。';

  @override
  String get goalEnded => '目標を終了しました';

  @override
  String get goalAdded => '目標を追加しました';

  @override
  String get goalThisWeek => '今週';

  @override
  String get goalLastWeek => '先週';

  @override
  String get goalEmpty => '取り組み中の目標はありません';

  @override
  String get goalEmptyHint => '項目を選び、週に何日取り組むか決めましょう。';

  @override
  String get goalNoAreas => '目標を作成するには、設定で項目を追加するか有効にしてください。';

  @override
  String get goalIdea => '新しい目標のヒント';

  @override
  String get goalWorkHint => '今日できたことを書き留めましょう。';

  @override
  String get goalParkHint => '公園のおなじみの小道を歩いてみましょう。';

  @override
  String get goalMusicHint => '好きな音楽を聴きながら散歩してみましょう。';

  @override
  String get goalFriendsHint => '友達を散歩に誘ってみましょう。';

  @override
  String get goalCounted => 'カウントされた記録';

  @override
  String get goalNoEntries => 'まだカウントされた記録はありません';

  @override
  String get goalReward => 'ごほうび';

  @override
  String get goalRewardItems => 'テーマ「夜明け」とサウンド「波」';

  @override
  String get goalRewardHint => '目標達成のごほうびを保存しました。デザインの選択は今後利用できるようになります。';

  @override
  String get goalArchived => '過去の週の記録は閲覧のみ可能です。';

  @override
  String get goalHistoryEmpty => '先週の目標はありません';

  @override
  String get goalInactive => '項目が非表示のため、リマインダーを一時停止しています。';

  @override
  String get goalProgressTitle => '目標の進捗';

  @override
  String get goalOpenEntry => '記録を開く';

  @override
  String get goalCountedToday => '今日はカウント済みです';

  @override
  String get calendarFirstTitle => 'ここに記録が表示されます';

  @override
  String get calendarFirstHint => '最初の記録を残しましょう。あとで日付から探せます。';

  @override
  String get calendarFirstAction => '最初の記録を書く';

  @override
  String get calendarNoMatches => 'この月は選択した項目の記録がありません。';

  @override
  String get calendarClearFilter => 'すべての項目を表示';

  @override
  String get calendarToday => '今日に戻る';

  @override
  String get archiveWeek => '週の統計';

  @override
  String get archiveWeekEmpty => 'この週の記録はありません。';

  @override
  String statsRatedOf(String count, String total) {
    return '評価した日数 · $total日中$count日';
  }

  @override
  String statsHighDays(String count, String total) {
    return '$total日中$count日は4点か5点でした。';
  }

  @override
  String get statsViewEntries => 'すべての記録を見る';

  @override
  String get statsBestMonth => '気分が最も良かった月';

  @override
  String get statsStreak => '最長連続記録（日）';

  @override
  String get statsUnrated => '評価のない記録';

  @override
  String get statsRatings => '評価数';

  @override
  String get statsPrevious => '前の期間';

  @override
  String get statsNext => '次の期間';

  @override
  String get statsCurrent => '現在の期間';

  @override
  String get statsPeriod => '集計期間';

  @override
  String statsThrough(String date) {
    return '$dateまで';
  }

  @override
  String get statsYearEmpty => 'この年の記録はありません';

  @override
  String get statsSample => '例 · 1週間のまとめ';

  @override
  String get statsStart => 'どんなときに気分が上がりますか？';

  @override
  String get statsHint =>
      'その日の気分に点数をつけて、何をしたか書いてみましょう。数日たつと、どんなときに気分が良かったかが見えてきます。';

  @override
  String get statsChange => '前の週の同じ曜日と比較';

  @override
  String get statsInsight => '今週の振り返り';

  @override
  String statsPeak(String score) {
    return '気分の最高点 · 5点満点で$score点';
  }

  @override
  String get statsNoRatings => '気分に点数をつけると平均が表示されます。';

  @override
  String get statsFieldSummary => '追加の入力欄';

  @override
  String get statsAverage => '平均';

  @override
  String get statsWalks => '散歩の回数';

  @override
  String get statsWalkTime => '散歩の合計時間';

  @override
  String get statsTimedWalks => '時間を記録した散歩の回数';

  @override
  String get statsScaleNote => '同じ評価方法でつけた点数だけを比較します。';

  @override
  String get statsNoAreaScore => 'この期間にこの項目の評価はありません。';

  @override
  String get statsRelated => '関連する日記';

  @override
  String get statsWalkMood => '散歩と気分';

  @override
  String get statsWithWalk => '散歩の記録あり';

  @override
  String get statsNoWalkMark => '散歩の記録なし';

  @override
  String get statsWalkMissing => '比較するには、散歩の記録がある日とない日の両方で気分に点数をつけてください。';

  @override
  String get statsWalkCaution => '1週間だけではまだ判断できません。記録がない日にも散歩をしたかもしれません。';

  @override
  String get statsLocalTip => '日記に基づくヒント · この端末で作成';

  @override
  String statsWalkIdea(String minutes) {
    return '$minutes分ほど散歩してみませんか？ 帰ったら気分に点数をつけてみましょう。';
  }

  @override
  String get statsWalkPlan => '散歩の計画を見る';

  @override
  String get statsCreateWalk => '散歩の計画を立てる';

  @override
  String get statsEnableSport => '散歩の計画を立てるには「運動」を有効にしてください。';

  @override
  String get statsWalkDiff => '気分の平均点の差';

  @override
  String get statsRatedDays => '評価した日数';

  @override
  String get statsWalkDays => '散歩を記録した日数';

  @override
  String get statsLowest => '気分の最低点';

  @override
  String get planWhenAlert => '通知のタイミング';

  @override
  String get planAlertPast => '通知時刻を過ぎています。';

  @override
  String get planAlertMissing => 'この日は時計が進むため、この時刻は存在しません。';

  @override
  String get planAlertNone => 'このタスクの次の通知はありません。';

  @override
  String get planAlertSkip => '通知なしで保存しますか？';

  @override
  String get planAlertLater => '今後の分だけ通知が予約されます。';

  @override
  String get planAlertFull =>
      '通知の予約件数が上限に達しました。タスクの日が近づいたら Denoti を開いてスケジュールを更新してください。';

  @override
  String get planSaved => 'タスクを保存しました';

  @override
  String get planAlertScheduled => '通知を予約しました';

  @override
  String get planAlertNotSet => '通知は予約されていません';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes分前';
  }

  @override
  String get planHourBefore => '1時間前';

  @override
  String get repeatReminderMonth =>
      '指定した日がない月は、月末にリマインダーが届きます。以降は元のスケジュールに従います。';

  @override
  String get repeatAlarmMonth => '指定した日がない月は、月末にアラームが鳴ります。以降は元のスケジュールに従います。';

  @override
  String get repeatTaskCount => '予定したタスクは、スキップしても1回と数えます。';

  @override
  String get repeatReminderCount => 'リマインダーは設定した時刻ごとに1回と数えます。一時停止しても期間は延びません。';

  @override
  String get repeatAlarmCount => '予定したアラームはそれぞれ1回と数えます。スヌーズしても回数は増えません。';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return '1日$times回 · 計$days日';
  }

  @override
  String get repeatLastAlert => '最後の通知';

  @override
  String get repeatLastAlarm => '最後のアラーム';

  @override
  String get soundRemoveFailed => 'サウンドを削除できませんでした。もう一度お試しください。';

  @override
  String get soundFromArea => '項目の通知音';

  @override
  String get soundFromGroup => 'グループの通知音';

  @override
  String get soundForReminder => 'このリマインダー';

  @override
  String get scheduleStartHint => '選択した日から開始します。';

  @override
  String get scheduleEndTitle => '終了日';

  @override
  String get scheduleEndHint => 'この日もスケジュールに含まれます。';

  @override
  String get scheduleChooseEnd => '日付を選択';

  @override
  String scheduleTaskAt(String time) {
    return '$timeのタスク';
  }

  @override
  String get scheduleStartInvalid => '開始日には最終日以前の日付を選んでください。';

  @override
  String get notesAllTab => 'すべて';

  @override
  String get notesFolders => 'フォルダ';

  @override
  String get notesFolder => 'フォルダ';

  @override
  String get notesFolderName => 'フォルダ名';

  @override
  String get notesUnfiled => '未分類';

  @override
  String get notesMyFolders => 'マイフォルダ';

  @override
  String get notesByDate => '日付別';

  @override
  String get notesNewFolder => '新規フォルダ';

  @override
  String get notesEditFolder => 'フォルダを編集';

  @override
  String get notesFolderColor => 'フォルダの色';

  @override
  String get notesMoveFolder => 'フォルダを移動';

  @override
  String get notesMove => 'フォルダに移動';

  @override
  String get notesDeleteFolder => 'フォルダを削除しますか？';

  @override
  String get notesDeleteFolderHint => 'メモは「未分類」に移動し、サブフォルダは1階層上に移動します。';

  @override
  String get notesSorting => '並べ替え';

  @override
  String get notesSortName => '名前順';

  @override
  String get notesSortChanged => '更新順';

  @override
  String get notesSortNew => '新しい順';

  @override
  String get notesSortOld => '古い順';

  @override
  String get notesSortManual => 'カスタム順';

  @override
  String get notesFolderSearch => 'フォルダを検索';

  @override
  String get notesEmptyFolder => '空のフォルダ';

  @override
  String get notesSubfolders => 'サブフォルダ';

  @override
  String get notesLinkDay => '日付にリンク';

  @override
  String get notesCreate => 'メモを作成';

  @override
  String get notesEmptyTitle => '最初のひらめきを書き留めよう';

  @override
  String get notesEmptyBody => '短い言葉から始めましょう。';

  @override
  String get notesSearch => 'メモを検索';

  @override
  String get notesPinned => 'ピン留め済み';

  @override
  String get notesRecent => '最近のメモ';

  @override
  String get notesResults => '検索結果';

  @override
  String get notesNoResults => 'メモが見つかりません';

  @override
  String get notesClearSearch => '検索をクリア';

  @override
  String get notesTitle => 'タイトル';

  @override
  String get notesBody => '思いついたことを書こう…';

  @override
  String get notesSaving => '保存中…';

  @override
  String get notesSaveError => 'メモを保存できませんでした。入力した内容は編集画面に残っています。';

  @override
  String get notesPin => 'メモをピン留め';

  @override
  String get notesUnpin => 'ピン留めを解除';

  @override
  String get notesDelete => 'メモを削除';

  @override
  String get notesDeleteTitle => 'このメモを削除しますか？';

  @override
  String get notesDeleteBody => 'メモとその関連付けが削除されます。日記やタスクは変更されません。';

  @override
  String get notesActionError => 'メモを更新できませんでした。もう一度お試しください。';

  @override
  String get notesEmptyError => '保存するにはタイトルまたは本文を入力してください。';

  @override
  String get notesEdit => 'メモを編集';

  @override
  String get noteLink => '関連付け';

  @override
  String get noteLinkTitle => 'メモを関連付ける';

  @override
  String get noteLinkHint => '複数の項目に関連付けられます。';

  @override
  String get noteUnlink => '関連付けを解除';

  @override
  String get noteLinkTask => 'タスクを選択';

  @override
  String get noteLinkArea => '分野を選択';

  @override
  String get noteLinkDay => '日付を選択';

  @override
  String get noteLinkSeries => 'すべての繰り返し';

  @override
  String get noteLinkOnce => '今回のみ';

  @override
  String get noteLinkDayHint => '日付に関連付けても、その日の評価や統計は変わりません。';

  @override
  String get noteLinkNoResults => '該当する項目がありません';

  @override
  String get notesForDay => '選択した日のメモ';

  @override
  String get notesAll => 'すべてのメモ';

  @override
  String get notesLinkExisting => '既存のメモを関連付ける';

  @override
  String get notesNoneForDay => 'この日のメモはまだありません';

  @override
  String get notesLinkEmpty => '関連付けられるメモは他にありません';

  @override
  String get notesUnlinkDayHint => 'メモは一覧に残ります。他の関連付けも維持されます。';

  @override
  String get notesForDayFilter => 'この日';

  @override
  String get notesForArea => '項目のメモ';

  @override
  String get notesAllInArea => '項目のすべてのメモ';

  @override
  String notesOnDate(String date) {
    return '$dateの分';
  }

  @override
  String get notesNoneForArea => 'この項目にはまだメモがありません';

  @override
  String get notesNoneForAreaDay => '選択した日のこの項目にはメモがありません';

  @override
  String get notesUnlinkAreaHint => 'メモと他の関連付けは残ります。';

  @override
  String get notesInactiveArea =>
      'この項目は非表示になっているか削除されています。メモを関連付けるには「私の一日」に戻してください。';

  @override
  String get notesCreateHere => 'ここで作成';

  @override
  String get notesNoActiveAreas => 'メモを関連付けるには「日記」で項目を追加してください。';

  @override
  String get notesLinkAreaDay => 'メモはこの項目と選択した日の両方に関連付けられます。';

  @override
  String get notesForTask => 'タスクのメモ';

  @override
  String get notesThisOccurrence => '今回';

  @override
  String get notesNoneForTask => 'このタスクにはまだメモがありません';

  @override
  String get notesNoneForOccurrence => '今回のタスクにはまだメモがありません';

  @override
  String get notesNoneForSeries => 'すべての繰り返しに共通するメモはまだありません';

  @override
  String get notesUnlinkTaskHint => 'メモと他の関連付けは残ります。';

  @override
  String get notesUnlinkSeriesHint =>
      'このメモはすべての繰り返しに共通するメモではなくなります。個別の繰り返しとの関連付けは残ります。';

  @override
  String get notesAttachSeriesHint => 'このタスクが繰り返されるたびにメモを確認できます。';

  @override
  String get notesAttachOccurrenceHint => 'メモは今回のタスクにのみ関連付けられます。';

  @override
  String get notesTaskUnavailable => '今回のタスクは利用できなくなりました。';

  @override
  String get notesTaskCalendarHint => 'タスクが予定されている日を選んでください。';

  @override
  String get notesTextMode => 'テキスト';

  @override
  String get notesReadMode => '読む';

  @override
  String get notesFormatting => '書式設定';

  @override
  String get notesPlain => '書式なし';

  @override
  String get notesHeading => '見出し';

  @override
  String get notesBold => '太字';

  @override
  String get notesItalic => '斜体';

  @override
  String get notesBullets => '箇条書き';

  @override
  String get notesNumbered => '番号付きリスト';

  @override
  String get notesChecklist => 'チェックリスト';

  @override
  String get notesQuote => '引用';

  @override
  String get notesCode => 'コード';

  @override
  String get notesStrike => '取り消し線';

  @override
  String get notesLargerText => '文字を大きくする';

  @override
  String get notesNormalText => '標準の文字サイズ';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => '元に戻す';

  @override
  String get notesRedo => 'やり直す';

  @override
  String get notesImportFile => '.md を読み込む';

  @override
  String get notesExportFile => '.md で保存';

  @override
  String get notesFilePreview => '読み取り専用';

  @override
  String get notesFileCopyHint => 'Denoti にコピーを追加します。元のファイルは変更されません。';

  @override
  String get notesFileAdd => 'メモに追加';

  @override
  String get notesFileInvalid =>
      'UTF-8 でエンコードされた .md または .markdown のテキストファイルを選択してください。';

  @override
  String get notesFileTooLarge => '2 MB 以下のファイルを選択してください。';

  @override
  String get notesFileEmpty => 'ファイルにテキストがありません。';

  @override
  String get notesFileReadError => 'ファイルを読み取れませんでした。';

  @override
  String get notesFileChooseAnother => '別のファイルを選択';

  @override
  String get notesFileWriteError => 'ファイルを保存できませんでした。別の保存先を選ぶか、もう一度お試しください。';

  @override
  String get notesFileSaved => 'ファイルを保存しました';

  @override
  String get notesFileExportTitle => 'ファイルとして保存';

  @override
  String get notesFileExportHint =>
      'ファイルにはタイトルと本文のみが含まれます。関連付けは Denoti に残ります。ファイルはアプリのパスワードでは保護されません。';

  @override
  String get notesFileBack => 'メモに戻る';

  @override
  String get notesFileName => 'ファイル名';

  @override
  String get notesFileDuplicate => 'このメモはすでにあります。続けると、さらにコピーが作成されます。';

  @override
  String get notesFileUnsupported => 'このデバイスではファイルを選択できません。';

  @override
  String get hideKeyboard => 'キーボードを閉じる';

  @override
  String get localDevice => '日記はこのデバイスにのみ保存';

  @override
  String get settingsDevice => 'このデバイスに保存';

  @override
  String get storagePrivacy =>
      '日記はこのデバイスに保存されます。同意すると、Denotiはエンドツーエンド暗号化を使って確認済みのデバイス間で変更を同期します。サーバーは保存が確認された時点、または30日後のいずれか早い方で変更を削除します。';

  @override
  String get welcomeTasksDetail => '1回限りのタスクと繰り返しタスク。';

  @override
  String get subtaskList => 'サブタスク';

  @override
  String get subtaskAdd => 'サブタスクを追加';

  @override
  String get subtaskEdit => 'サブタスクを編集';

  @override
  String get subtaskDetails => '説明';

  @override
  String get subtaskClose => 'サブタスクを完了';

  @override
  String get subtaskRemoved => 'サブタスクを完了しました';

  @override
  String get areaCloseToday => 'この日の項目を完了にする';

  @override
  String get areaReopenToday => '完了を取り消す';

  @override
  String get areaClosedToday => 'この日の項目を完了にしました';

  @override
  String get areaUndo => '元に戻す';

  @override
  String get timerNotifications => 'タイマーの通知';

  @override
  String get timerLockScreen => 'ロック画面に表示';

  @override
  String get timerLockDenied => 'iPhoneの「設定」でDenotiの「ライブアクティビティ」を許可してください。';

  @override
  String get timerLockFailed => 'ロック画面にタイマーを表示できませんでした。';

  @override
  String get timerNextTask => '次へ';

  @override
  String get timerPause => '一時停止';

  @override
  String get timerResume => '再開';

  @override
  String get timerEndedBody => '時間になりました。Denotiでタイマーを確認してください。';

  @override
  String get buildLabel => 'ビルド';

  @override
  String get workTimer => 'タイマー';

  @override
  String get workEndTime => '終了時刻';

  @override
  String get workTimerReset => 'タイマーをリセット';

  @override
  String get workTimerResetHint => 'タイマーと経過時間がリセットされます。';

  @override
  String get workTimerExpired => '時間になりました';

  @override
  String get workTimerAlert => '終了時に通知';

  @override
  String get workTimerRunning => '計測中';

  @override
  String get subtaskClearConfirm => 'サブタスクを残して、このタスクを完了しますか？';

  @override
  String get workScheduleConfirm =>
      'スケジュールを変更すると、一部の繰り返しとそれに関連するタイマーやサブタスクが削除されます。変更を保存しますか？';

  @override
  String get healthIntegrations => '連携';

  @override
  String get healthAutoImport => '日記に自動で追加';

  @override
  String get healthAutoHint =>
      '睡眠時間と各ワークアウトの種類・時間は、過去の日付の分も含めて自動的に更新されます。同期がオンの場合、この情報は信頼済みのデバイスに送信されます。';

  @override
  String get healthAutoRemove =>
      'オフにしたカテゴリの自動集計を日記と同期済みのデバイスから削除しますか？手入力した記録は残ります。';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'ワークアウト';

  @override
  String get healthHint =>
      'このiPhoneで選択したデータをプレビューします。Denotiがデータを日記に保存したり、サーバーに送信したりすることはありません。';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      '「ヘルスケア」でプロフィール →「アプリとサービス」→ Connectを開き、睡眠とワークアウトの書き込みを許可します。Garmin Connectを開いたまま時計を同期してください。Denotiで選択したデータの読み取りを許可します。';

  @override
  String get healthSourceReview =>
      'Denotiに戻ると、開いているプレビューが自動で更新されます。2つのソースに同じワークアウトがある場合は、片方だけを追加してください。';

  @override
  String get healthSources => 'データソース';

  @override
  String get healthSourceSetup => 'アプリの連携方法';

  @override
  String get healthStravaGuide =>
      'Stravaで「あなた」→「設定」→「アプリとデバイスの管理」→「Health」を開きます。「+」→「Connect」をタップし、ワークアウトの書き込みを許可して「Send to Health」をオンにします。';

  @override
  String get healthPolarGuide =>
      'Polar Flowで「その他」→「一般設定」を開き、Apple Healthをオンにします。睡眠とワークアウトの書き込みを許可します。データが表示されない場合は「今すぐ同期」をタップしてください。';

  @override
  String get healthOuraGuide =>
      'Ouraのメニューから「設定」→「データ共有」→「Apple Health」を開き、「Connect to Health」をオンにします。睡眠ステージを含む睡眠データとワークアウトの書き込みを許可してください。Gen3以降は有効なOuraメンバーシップが必要です。';

  @override
  String get healthSleepStages => '睡眠ステージ';

  @override
  String get healthSleepCore => '浅い睡眠';

  @override
  String get healthSleepDeep => '深い睡眠';

  @override
  String get healthSleepREM => 'レム睡眠';

  @override
  String get healthSleepUnspecified => 'ステージ未指定';

  @override
  String get healthAllSources => 'すべてのソース';

  @override
  String get healthWorkoutDuplicate =>
      '複数のソースに同じワークアウトが記録されている可能性があります。追加する記録を選んでください。';

  @override
  String get healthRead => 'アクセスをリクエストしてプレビュー';

  @override
  String get healthUnavailable => 'このデバイスではAppleのヘルスケアを利用できません。';

  @override
  String get healthEmpty => '表示できる記録がありません';

  @override
  String get healthHelp =>
      'ヘルスケア → プロフィール → アプリでDenotiのアクセス権を確認してください。手動でも引き続き入力できます。';

  @override
  String get healthError => 'データを読み取れませんでした。もう一度お試しください。';

  @override
  String get healthCancelled => 'リクエストがキャンセルされました。';

  @override
  String get healthSleepWindow => '夜の睡眠は目覚めた日に記録されます。昼寝は別に追加できます。';

  @override
  String get healthOverlap => '時間帯が重なるワークアウトは合計に含まれません。';

  @override
  String get healthWalking => 'ウォーキング';

  @override
  String get healthRunning => 'ランニング';

  @override
  String get healthCycling => 'サイクリング';

  @override
  String get healthSwimming => '水泳';

  @override
  String get healthOtherWorkout => 'その他のワークアウト';

  @override
  String get healthTotal => '合計';

  @override
  String get healthPreview => 'プレビュー';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => '筋力トレーニング';

  @override
  String get healthHiking => 'ハイキング';

  @override
  String get healthYoga => 'ヨガ';

  @override
  String get healthHiit => '高強度インターバルトレーニング';

  @override
  String get healthElliptical => 'エリプティカル';

  @override
  String get healthRowing => 'ローイング';

  @override
  String get healthPilates => 'ピラティス';

  @override
  String get healthAdd => 'この日に追加';

  @override
  String get healthSkip => 'スキップ';

  @override
  String get healthAdded => 'この日に追加済み';

  @override
  String get healthSkipped => 'スキップ済み';

  @override
  String get healthKeep => '手入力の記録を残す';

  @override
  String get healthSeparate => '別々に集計';

  @override
  String get healthConflict => 'すでに集計済みですか？';

  @override
  String get healthConflictHint => '別のワークアウトの場合は、別々に集計してください。記録とタイマーは変更されません。';

  @override
  String get healthManual => '手入力の記録';

  @override
  String get healthReplace => '時間が重なるワークアウトを置き換えますか？';

  @override
  String get healthReplaceHint => '選択したワークアウトのみが合計に含まれます。';

  @override
  String get healthShowSport => '「マイデイ」に「運動」を表示';

  @override
  String get healthClear => 'ワークアウトの選択をクリア';

  @override
  String get healthClearHint =>
      'このiPhoneに保存されたこの日記の選択内容をすべて消去しますか？ヘルスケアの記録と手入力の記録は変更されません。';

  @override
  String get healthMissing =>
      '確認済みのワークアウトの一部を利用できません。「ヘルスケア」で記録とアクセス権を確認してください。';

  @override
  String get healthClearDay => 'この日の選択をクリア';

  @override
  String get healthClearDayHint =>
      'このiPhoneでこの日のワークアウトの選択をクリアしますか？手入力の記録と「ヘルスケア」のデータは変更されません。';

  @override
  String get healthWorkoutHint =>
      'このiPhoneの「運動」には確認済みのワークアウトのみが表示されます。ヘルスケアデータがサーバーに送信されることはありません。';

  @override
  String get healthFrom => 'Appleの「ヘルスケア」から';

  @override
  String get healthReview => 'ワークアウトを確認';

  @override
  String get healthNight => '夜の睡眠';

  @override
  String get healthNap => '昼寝';

  @override
  String get healthReviewSleep => '睡眠を確認';

  @override
  String get healthSleepHint =>
      'このiPhoneの「睡眠」には確認済みの記録だけが表示されます。データはこのデバイス内に保存されます。';

  @override
  String get healthSleepManual =>
      '手入力の記録があります。そのまま残すか、「ヘルスケア」の睡眠を別に表示できます。時間は重複して集計されません。';

  @override
  String get healthSleepSeparate => '別に表示';

  @override
  String get healthSleepOverlap => '睡眠時間帯ごとにデータソースを1つ選んでください。';

  @override
  String get healthSleepReplace => 'この睡眠時間帯のデータソースを変更しますか？';

  @override
  String get healthShowSleep => '「私の一日」に「睡眠」を表示';

  @override
  String get healthSleepMissing => '一部の睡眠記録を利用できません。「ヘルスケア」で記録とアクセス権を確認してください。';

  @override
  String get healthClearSleep => '睡眠の選択をクリア';

  @override
  String get healthClearSleepDay => 'この日の睡眠の選択をクリア';

  @override
  String get healthClearSleepHint =>
      'このiPhoneでこの日記の睡眠の選択をクリアしますか？手入力の記録と「ヘルスケア」のデータは変更されません。';

  @override
  String get healthClearSleepDayHint =>
      'この日の睡眠の選択をクリアしますか？手入力の記録と「ヘルスケア」のデータは変更されません。';

  @override
  String get healthAsNap => '昼寝として記録';

  @override
  String get healthAsNight => '夜の睡眠として記録';
}
