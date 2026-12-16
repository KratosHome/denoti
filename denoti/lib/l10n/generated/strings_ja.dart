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
  String get welcomeBody =>
      'その日の気分や出来事を記録しましょう。1週間後に振り返ると、気分のよかった日の共通点が見えてきます。';

  @override
  String get localPhone => '日記はスマホにのみ保存';

  @override
  String get localMac => '日記はMacにのみ保存';

  @override
  String get localDetail => '登録不要。無料で使えます。';

  @override
  String get sync => 'デバイス間で同期';

  @override
  String get syncDetail => '近日公開 · 月額\$5';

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
  String get stats => '統計';

  @override
  String get settings => '設定';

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
  String get saved => '日記を保存しました';

  @override
  String get saveError => '保存できませんでした。もう一度お試しください。';

  @override
  String get readError => '日記を読み込めませんでした。データはこのデバイスに残っています。';

  @override
  String get retry => '再試行';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => 'システムの言語';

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
  String get weekEmpty => '最初の日記を保存すると統計が表示されます。';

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
}
