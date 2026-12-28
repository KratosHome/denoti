import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

class _ReminderSync extends Fake implements JournalSync {
  @override
  final ValueNotifier<int> revision = ValueNotifier(0);
  @override
  int get pendingCount => 0;
  @override
  SyncDeliveryStats get deliveryStats => (
    pending: pendingCount,
    queued: 0,
    expiresAt: null,
    lastExchangeAt: null,
    recovering: false,
  );
  @override
  String get deviceId => 'local';
  @override
  List<SyncConflict> conflicts = [];

  void show(String kind, String field, String? first, String second) {
    conflicts = [
      SyncConflict(
        recordId: 'record',
        field: field,
        kind: kind,
        title: 'Рух · Ранок · 2026-12-21',
        variants: [
          SyncVariant(deviceId: 'local', operationId: 'one', value: first),
          SyncVariant(deviceId: 'other', operationId: 'two', value: second),
        ],
      ),
    ];
    revision.value++;
  }
}

void main() {
  testWidgets('Reminder choices show local times, dates and disabled alerts', (
    t,
  ) async {
    final sync = _ReminderSync();
    addTearDown(sync.revision.dispose);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: Scaffold(
          body: SyncConflictSection(sync: sync, onChanged: () {}),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('sync-conflicts')));
    await t.pumpAndSettle();
    final context = t.element(find.byType(ListView));
    final s = Strings.of(context);
    final monday = DateTime(2026, 12, 21);
    final date = DateFormat.yMMMd(s.localeName).format(monday);
    final weekday = DateFormat.E(s.localeName);
    final days = [
      monday,
      DateTime(2026, 12, 23),
    ].map(weekday.format).join(', ');
    final morning = const TimeOfDay(hour: 8, minute: 0).format(context);
    final evening = const TimeOfDay(hour: 19, minute: 30).format(context);

    sync.show('journalReminder', 'customTime', '[true,480]', '[false,1170]');
    await t.pumpAndSettle();
    expect(find.text(s.journalPromptTitle), findsOneWidget);
    expect(find.text(s.journalCustomTime), findsOneWidget);
    expect(find.text(morning), findsOneWidget);
    expect(find.text('${s.settingsOff} · $evening'), findsOneWidget);
    expect(find.textContaining('['), findsNothing);

    sync.show('journalReminder', 'weekdays', '5', '64');
    await t.pumpAndSettle();
    expect(find.text(days), findsOneWidget);
    expect(find.text(weekday.format(DateTime(2026, 12, 27))), findsOneWidget);

    sync.show('journalReminder', 'skipSaved', '0', '1');
    await t.pumpAndSettle();
    expect(find.text(s.journalSkipSaved), findsOneWidget);
    expect(find.text(s.areaNo), findsOneWidget);
    expect(find.text(s.areaYes), findsOneWidget);

    sync.show('goalAlert', 'goalTime', '[5,1170]', '[0,480]');
    await t.pumpAndSettle();
    expect(find.text('Рух · Ранок · $date'), findsOneWidget);
    expect(find.text('$days · $evening'), findsOneWidget);
    expect(find.text('${s.settingsOff} · $morning'), findsOneWidget);

    sync.show('planAlert', 'offset', null, '30');
    await t.pumpAndSettle();
    expect(find.text('Рух · Ранок · $date'), findsOneWidget);
    expect(find.text(s.alertOff), findsOneWidget);
    expect(find.text(s.planMinutesBefore('30')), findsOneWidget);

    sync.show('planAlert', 'offset', '0', '60');
    await t.pumpAndSettle();
    expect(find.text(s.alertAtStart), findsOneWidget);
    expect(find.text(s.planHourBefore), findsOneWidget);

    sync.show('reminder', 'paused', '0', '1');
    await t.pumpAndSettle();
    expect(find.text(s.active), findsOneWidget);
    expect(find.text(s.paused), findsOneWidget);

    sync.show(
      'reminder',
      'schedule',
      '["2026-12-21",[480,1170],"week",1,5,null,null,null,6]',
      '["invalid"]',
    );
    await t.pumpAndSettle();
    expect(find.textContaining('$morning, $evening'), findsOneWidget);
    expect(
      find.textContaining('$days · ${s.repeatAfter('6')}'),
      findsOneWidget,
    );
    expect(find.text(s.readError), findsOneWidget);
    expect(find.textContaining('['), findsNothing);
    await t.tap(find.byKey(const ValueKey('sync-choose-schedule-one')));
    await t.pumpAndSettle();
    expect(find.textContaining('$morning, $evening'), findsNWidgets(2));
    expect(t.takeException(), isNull);
  });
}
