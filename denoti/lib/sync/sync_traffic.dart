import 'package:listen/listen.dart' show ValueListenable, ValueNotifier;

/// Cumulative counts for a single debug isolate. Never accept packet contents.
enum SyncTraffic {
  exchanges,
  rosterGets,
  wsAttempts,
  wsReady,
  eventReady,
  framesOut,
  framesIn;

  static const enabled =
      !bool.fromEnvironment('dart.vm.product') &&
      !bool.fromEnvironment('dart.vm.profile') &&
      bool.fromEnvironment('DENOTI_SYNC_DIAGNOSTICS');
  static final _counts = List<int>.filled(values.length, 0);
  static final _revision = ValueNotifier(0);
  static ValueListenable<int> get revision => _revision;
  static String get summary =>
      values.map((v) => '${v.name}=${v.count}').join(' ');

  int get count => _counts[index];

  void record() {
    if (!enabled) return;
    _counts[index]++;
    _revision.value++;
  }
}
