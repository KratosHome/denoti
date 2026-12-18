import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class JournalTabs extends StatelessWidget {
  const JournalTabs({
    super.key,
    required this.selected,
    required this.labels,
    required this.onSelect,
  }) : assert(labels.length == icons.length),
       assert(selected >= 0 && selected < labels.length);
  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelect;
  static const icons = [
    Icons.menu_book_rounded,
    Icons.check_circle_outline_rounded,
    Icons.note_alt_outlined,
    Icons.bar_chart_rounded,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return SizedBox(
        height: 66 + MediaQuery.viewPaddingOf(context).bottom,
        child: _AppleTabs(
          selected: selected,
          labels: labels,
          onSelect: onSelect,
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
              boxShadow: const [
                BoxShadow(
                  color: Color(0x61050817),
                  blurRadius: 24,
                  offset: Offset(0, 8),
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
                    border: Border.all(color: const Color(0x618d95b8)),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xdc333a57), Color(0xe21e233b)],
                    ),
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: Row(
                    children: List.generate(labels.length, (i) {
                      final active = i == selected;
                      final tint = active
                          ? const Color(0xffdacdff)
                          : const Color(0xffeef0fc);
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
                                key: ValueKey('tab-$i'),
                                borderRadius: BorderRadius.circular(28),
                                onTap: () => onSelect(i),
                                child: AnimatedContainer(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  height: 54,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    color: active
                                        ? const Color(0x5c9685ca)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: active
                                          ? const Color(0x33ebe6ff)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: ExcludeSemantics(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(icons[i], size: 23, color: tint),
                                        const SizedBox(height: 2),
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              labels[i],
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 11,
                                                height: 1.35,
                                                fontWeight: active
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                                color: tint,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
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
    required this.onSelect,
  });
  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelect;
  @override
  State<_AppleTabs> createState() => _AppleTabsState();
}

class _AppleTabsState extends State<_AppleTabs> {
  MethodChannel? _channel;
  Map<String, Object> get _config => {
    'index': widget.selected,
    'labels': widget.labels,
    'rtl': Directionality.of(context) == TextDirection.rtl,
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
