import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart' show timerCommandMain;
import 'package:denoti/private_diagnostics.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _secret = 'PRIVATE-NOTE-87 / Bearer test-token-72';

Future<void> _captureDiagnostics(
  Future<void> Function(List<String?>) run,
) async {
  final originalPrint = debugPrint;
  final onError = FlutterError.onError;
  final presentError = FlutterError.presentError;
  final builder = ErrorWidget.builder;
  final dispatcher = PlatformDispatcher.instance;
  final onUncaught = dispatcher.onError;
  final messages = <String?>[];
  try {
    debugPrint = (message, {wrapWidth}) => messages.add(message);
    await run(messages);
  } finally {
    debugPrint = originalPrint;
    FlutterError.onError = onError;
    FlutterError.presentError = presentError;
    ErrorWidget.builder = builder;
    dispatcher.onError = onUncaught;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Framework and async diagnostics never format exception data', () {
    return _captureDiagnostics((messages) async {
      installPrivateDiagnostics();
      final error = FormatException(_secret, _secret);
      final stack = StackTrace.fromString(_secret);
      var collected = false;
      final details = FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: _secret,
        context: ErrorDescription(_secret),
        informationCollector: () {
          collected = true;
          return [ErrorDescription(_secret)];
        },
      );
      FlutterError.reportError(details);
      FlutterError.presentError(details);
      FlutterError.reportError(details.copyWith(silent: true));
      expect(PlatformDispatcher.instance.onError!(error, stack), isTrue);
      expect(collected, isFalse);
      expect(messages, [
        'Denoti: framework error',
        'Denoti: framework error',
        'Denoti: uncaught application error',
      ]);
    });
  });

  testWidgets('A failed widget build omits the exception from the tree', (
    tester,
  ) async {
    await _captureDiagnostics((messages) async {
      installPrivateDiagnostics();
      await tester.pumpWidget(
        Builder(builder: (_) => throw FlutterError(_secret)),
      );
      final error = tester.widget<ErrorWidget>(find.byType(ErrorWidget));
      expect(error.message, isNot(contains(_secret)));
      expect(error.toStringDeep(), isNot(contains(_secret)));
      expect(messages, ['Denoti: framework error']);
    });
  });

  test('Timer entry point keeps failures catchable and closes the request', () {
    const channel = MethodChannel('app.denoti.journal/timer-command');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final replies = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'request') {
        throw PlatformException(code: 'failed', message: _secret);
      }
      if (call.method == 'result') replies.add(call.arguments);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    return _captureDiagnostics((messages) async {
      await expectLater(timerCommandMain(), throwsA(isA<PlatformException>()));
      expect(replies, [null]);
      expect(messages, isEmpty);
      final uncaught = PlatformDispatcher.instance.onError!;
      expect(uncaught(StateError(_secret), StackTrace.current), isTrue);
      expect(messages, ['Denoti: uncaught application error']);
    });
  });

  testWidgets('Journal statistics stay local with analytics enabled', (
    tester,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final today = DateTime(2026, 12, 16);
    final origin = Uri.parse('https://analytics.invalid');
    var attempts = 0;
    await HttpOverrides.runZoned(
      () async {
        store
          ..setAnalyticsEnabled(origin, true)
          ..save(DateTime(2026, 12, 15), (mood: 2, note: _secret))
          ..save(today, (mood: 5, note: 'Today'));
        expect(store.analyticsEnabled(origin), isTrue);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: Strings.supportedLocales,
            localizationsDelegates: Strings.localizationsDelegates,
            home: Scaffold(
              body: StatsPage(
                store: store,
                today: today,
                revision: 0,
                active: true,
                showCalendar: false,
                onEdit: (_) {},
                onViewChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('3.5'), findsOneWidget);
        expect(find.text(_secret), findsOneWidget);
      },
      createHttpClient: (_) {
        attempts++;
        throw StateError('Unexpected network access');
      },
    );
    expect(attempts, 0);
  });
}
