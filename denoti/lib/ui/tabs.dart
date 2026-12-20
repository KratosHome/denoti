import 'dart:io';
import 'dart:ui' as ui;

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
  Widget build(BuildContext context) {
    final p = context.palette;
    if (Platform.isIOS) {
      return SafeArea(
        top: false,
        bottom: false,
        child: SizedBox(
          height: 66 + MediaQuery.viewPaddingOf(context).bottom,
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
                  color: Colors.black.withValues(alpha: p.light ? .12 : .35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border.all(color: p.border),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        p.raised.withValues(alpha: .91),
                        p.surface.withValues(alpha: .94),
                      ],
                    ),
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
                                  height: 54,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    color: active
                                        ? p.softAccent
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: active
                                          ? p.accent.withValues(alpha: .24)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: ExcludeSemantics(
                                    child: Icon(
                                      items[i].icon,
                                      size: 27,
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
  final AppTheme theme;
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
