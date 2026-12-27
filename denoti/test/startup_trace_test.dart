import 'package:denoti/startup_trace.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app.denoti.journal/startup');
  final messenger = binding.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  testWidgets('Only the first painted welcome and first tap are recorded', (
    t,
  ) async {
    final trace = StartupTrace()..attach();
    trace.attach();
    trace.mark(StartupEvent.pathStart);
    trace.mark(StartupEvent.pathEnd);
    await t.pumpWidget(
      Builder(
        builder: (context) {
          trace.afterFrame(context, StartupEvent.welcomeFrame);
          trace.afterFrame(context, StartupEvent.welcomeFrame);
          return const SizedBox();
        },
      ),
    );
    trace.mark(StartupEvent.startTap);
    trace.mark(StartupEvent.startTap);
    trace.mark(StartupEvent.dayFrame);
    trace.mark(StartupEvent.lockFrame);
    final launch = calls.where((c) => c.method != 'firstFrame');
    expect(launch.map((c) => c.method), [
      'dartMain',
      'bindingReady',
      'pathStart',
      'pathEnd',
      'welcomeFrame',
      'startTap',
      'dayFrame',
    ]);
    expect(calls.every((c) => c.arguments is int), isTrue);
    final times = calls.skip(1).map((c) => c.arguments as int).toList();
    expect(times, orderedEquals(times.toList()..sort()));
  });

  testWidgets('Day timing separates waiting for a frame from building it', (
    t,
  ) async {
    final trace = StartupTrace()..attach();
    final events = calls.where((c) => c.method.startsWith('day'));
    await t.pumpWidget(
      Builder(
        builder: (context) {
          trace.afterFrame(context, StartupEvent.dayFrame);
          trace.afterFrame(context, StartupEvent.dayFrame);
          return const SizedBox();
        },
      ),
    );
    expect(events.map((e) => e.method), ['dayFrame']);
    expect(binding.hasScheduledFrame, isFalse);
    binding.scheduleFrame();
    await t.pump();
    binding.scheduleFrame();
    await t.pump();
    expect(events.map((e) => e.method), [
      'dayFrame',
      'dayNextBegin',
      'dayNextEnd',
    ]);
    final times = events.map((e) => e.arguments as int).toList();
    expect(times, orderedEquals(times.toList()..sort()));
  });

  for (final end in [StartupEvent.startupError, StartupEvent.lockFrame]) {
    testWidgets('A retry or unlock cannot replace ${end.name}', (t) async {
      final trace = StartupTrace()..attach();
      trace.mark(end);
      trace.mark(StartupEvent.welcomeFrame);
      trace.mark(StartupEvent.dayFrame);
      expect(calls.last.method, end.name);
      expect(calls.map((c) => c.method), isNot(contains('welcomeFrame')));
    });
  }

  testWidgets('Absent or failing native tracing does not block launch', (
    t,
  ) async {
    messenger.setMockMethodCallHandler(channel, null);
    final trace = StartupTrace()..attach();
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'unavailable');
    });
    trace.mark(StartupEvent.statusStart);
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
