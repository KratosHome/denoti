import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class JournalTabs extends StatelessWidget {
  const JournalTabs({
    super.key,
    required this.selected,
    required this.labels,
    required this.onSelect,
  }) : assert(labels.length == items.length),
       assert(selected >= 0 && selected < labels.length);
  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelect;
  static const double _iosHeight = 66;

  static double bottomExtent(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    return Platform.isIOS ? _iosHeight + safe : 64 + math.max(safe, 14);
  }

  // Trailing space inside scroll views keeps the final action reachable.
  static double contentInset(BuildContext context) =>
      bottomExtent(context) + 24;

  // Widget keys identify destinations independently of their display order.
  static const items = [
    (key: 'tab-0', icon: Icons.menu_book_rounded),
    (key: 'tab-1', icon: Icons.check_circle_outline_rounded),
    (key: 'tab-2', icon: Icons.note_alt_outlined),
    (key: 'tab-3', icon: Icons.bar_chart_rounded),
    (key: 'tab-apps', icon: Icons.timer_outlined),
    (key: 'tab-4', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) => Listener(
    // Keep taps off controls behind the menu without painting over the list.
    behavior: HitTestBehavior.opaque,
    child: _bar(context, context.palette),
  );

  Widget _glass(Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(34),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: child,
    ),
  );

  Widget _bar(BuildContext context, AppPalette p) {
    if (Platform.isIOS) {
      return SafeArea(
        top: false,
        bottom: false,
        child: SizedBox(
          height: bottomExtent(context),
          child: _AppleTabs(
            theme: p,
            selected: selected,
            labels: labels,
            rtl: Directionality.of(context) == TextDirection.rtl,
            onSelect: onSelect,
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.light ? .12 : .22),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: _glass(
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  border: Border.all(color: p.border),
                  color: p.surface.withValues(alpha: .76),
                  borderRadius: BorderRadius.circular(34),
                ),
                child: Row(
                  children: List.generate(labels.length, (i) {
                    final active = i == selected;
                    final tint = active ? p.accent : p.muted;
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: active,
                        label: labels[i],
                        child: Tooltip(
                          message: labels[i],
                          excludeFromSemantics: true,
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              key: ValueKey(items[i].key),
                              borderRadius: BorderRadius.circular(28),
                              onTap: () => onSelect(i),
                              child: AnimatedContainer(
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  color: active
                                      ? p.softAccent
                                      : Colors.transparent,
                                ),
                                child: ExcludeSemantics(
                                  child: Icon(
                                    items[i].icon,
                                    size: 25,
                                    color: tint,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppleTabs extends StatefulWidget {
  const _AppleTabs({
    required this.selected,
    required this.labels,
    required this.rtl,
    required this.theme,
    required this.onSelect,
  });
  final int selected;
  final List<String> labels;
  final bool rtl;
  final AppPalette theme;
  final ValueChanged<int> onSelect;
  @override
  State<_AppleTabs> createState() => _AppleTabsState();
}

class _AppleTabsState extends State<_AppleTabs> {
  MethodChannel? _channel;
  Map<String, Object> get _config => {
    'index': widget.selected,
    'labels': widget.labels,
    'rtl': widget.rtl,
    'light': widget.theme.light,
    'tint': widget.theme.accent.toARGB32(),
    'muted': widget.theme.muted.toARGB32(),
  };

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  void _connect(int id) {
    if (!mounted) return;
    _channel = MethodChannel('app.denoti.journal/tabs/$id')
      ..setMethodCallHandler((call) async {
        final index = call.arguments;
        if (call.method == 'select' &&
            mounted &&
            index is int &&
            index >= 0 &&
            index < widget.labels.length) {
          widget.onSelect(index);
        }
      });
    _channel!.invokeMethod<void>('update', _config);
  }

  @override
  void didUpdateWidget(covariant _AppleTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected ||
        widget.rtl != oldWidget.rtl ||
        widget.theme != oldWidget.theme ||
        !listEquals(widget.labels, oldWidget.labels)) {
      _channel?.invokeMethod<void>('update', _config);
    }
  }

  @override
  Widget build(BuildContext context) => UiKitView(
    viewType: 'app.denoti.journal/tabs',
    creationParams: _config,
    creationParamsCodec: const StandardMessageCodec(),
    onPlatformViewCreated: _connect,
  );
}
