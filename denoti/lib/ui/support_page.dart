import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:material_ui/material_ui.dart';

import '../build_info.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import '../support/support_client.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard;

part 'support_screenshot.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({
    super.key,
    required this.store,
    required this.client,
    this.profile = 'local',
  });

  final JournalStore store;
  final SupportClient client;
  final String profile;

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> with WidgetsBindingObserver {
  final _message = TextEditingController();
  final _contact = TextEditingController();
  final _scroll = ScrollController();
  final _contactFocus = FocusNode();
  String _id = SupportDraft.newId();
  SupportTopic _topic = SupportTopic.bug;
  bool _device = false;
  bool _sending = false;
  bool _checking = false;
  bool _dirty = false;
  bool _saveFailed = false;
  bool _pending = false;
  bool _editing = false;
  bool _picking = false;
  bool _pickFailed = false;
  SupportScreenshot? _screenshot;
  SupportResult? _result;
  Timer? _debounce;

  SupportDraft get _draft => SupportDraft(
    id: _id,
    topic: _topic,
    message: _message.text,
    contact: _contact.text,
    includeDevice: _device,
    screenshot: _screenshot,
    pending: _pending || _sending,
  );

  bool get _sent => _result == SupportResult.sent;
  bool get _busy => _sending || _checking || _picking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    try {
      final saved = SupportDraft.load(widget.store, profile: widget.profile);
      if (saved != null) {
        _id = saved.id;
        _topic = saved.topic;
        _message.text = saved.message;
        _contact.text = saved.contact;
        _device = saved.includeDevice;
        _screenshot = saved.screenshot;
        _pending = saved.pending;
      }
    } catch (_) {
      _saveFailed = true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _dirty) {
      setState(_persist);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    if (_dirty) _persist();
    _message.dispose();
    _contact.dispose();
    _contactFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _persist() {
    _debounce?.cancel();
    try {
      if (_sent ||
          (_message.text.isEmpty &&
              _contact.text.isEmpty &&
              _screenshot == null)) {
        SupportDraft.clear(widget.store, profile: widget.profile);
      } else {
        _draft.save(widget.store, profile: widget.profile);
      }
      _dirty = _saveFailed = false;
    } catch (_) {
      _dirty = _saveFailed = true;
    }
  }

  Future<void> _pickScreenshot() async {
    if (_busy || _sent) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _picking = true;
      _pickFailed = false;
    });
    try {
      final bytes = await const MethodChannel(
        'app.denoti.journal/support_screenshot',
      ).invokeMethod<Uint8List>('pick');
      if (!mounted || bytes == null) return;
      _setScreenshot(SupportScreenshot.fromJpeg(bytes));
    } on Object {
      if (mounted) setState(() => _pickFailed = true);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _setScreenshot(SupportScreenshot? image) {
    _screenshot = image;
    _pickFailed = false;
    _changed();
    _persist();
  }

  void _changed() {
    setState(() {
      if (_pending || _result != null) _id = SupportDraft.newId();
      _pending = false;
      _result = null;
      _dirty = true;
    });
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => setState(_persist),
    );
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _submit() async {
    if (_busy || _sent) return;
    if (!_pending && !_draft.valid) {
      if (!_draft.validContact) _contactFocus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    final checking = _pending;
    setState(() {
      _checking = checking;
      _sending = !checking;
      _editing = false;
      _result = null;
      if (!checking) {
        // After an interrupted request only the receipt can safely be checked.
        _persist();
      }
    });
    final result = checking
        ? await widget.client.check(_id)
        : await widget.client.send(_draft);
    if (!mounted) return;
    setState(() {
      _sending = _checking = false;
      _result = result;
      _pending = !_sent && (checking || result == SupportResult.unknown);
      _persist();
    });
    _top();
  }

  void _newMessage() {
    setState(() {
      _message.clear();
      _contact.clear();
      _id = SupportDraft.newId();
      _result = null;
      _topic = SupportTopic.bug;
      _screenshot = null;
      _pickFailed = false;
      _pending = _editing = _device = false;
      _persist();
    });
    _top();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final receipt = _sent || (_pending && !_editing);
    final failure = switch (_result) {
      SupportResult.offline => s.supportOffline,
      SupportResult.unavailable => s.supportUnavailable,
      SupportResult.limited => s.supportLimited,
      SupportResult.dailyLimit => s.supportDailyLimit,
      SupportResult.invalid => s.supportInvalid,
      _ => null,
    };
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide =
                  constraints.maxWidth >= 780 &&
                  MediaQuery.textScalerOf(context).scale(15) <= 20;
              final gap = wide || receipt ? 14.0 : 10.0;
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  if (_saveFailed)
                    _Notice(
                      icon: Icons.warning_amber_rounded,
                      title: s.supportDraftError,
                      color: p.danger,
                    ),
                  if (failure != null)
                    _Notice(
                      icon: _result == SupportResult.offline
                          ? Icons.wifi_off_rounded
                          : Icons.error_outline,
                      title: failure,
                      detail: _saveFailed ? null : s.supportDraftSaved,
                      color: p.gold,
                    ),
                  if (receipt) ...[
                    _Receipt(sent: _sent, draft: _draft),
                  ] else ...[
                    if (failure == null)
                      _Notice(
                        icon: Icons.chat_outlined,
                        title: wide ? s.supportWrite : s.supportTeam,
                        detail: s.supportExplain,
                        color: p.accent,
                      ),
                    _TopicPicker(
                      topic: _topic,
                      onChanged: _busy
                          ? null
                          : (topic) {
                              if (_topic == topic) return;
                              _topic = topic;
                              _changed();
                            },
                    ),
                    _fields(s, p),
                    JournalCard(
                      padding: EdgeInsets.zero,
                      child: SwitchListTile.adaptive(
                        key: const ValueKey('support-device'),
                        contentPadding: const EdgeInsetsDirectional.only(
                          start: 14,
                          end: 10,
                        ),
                        title: Text(s.supportDevice, style: _label),
                        subtitle: Text(
                          'Denoti ${displayBuildVersion(context)} · ${_platform()}',
                          style: _small(p),
                        ),
                        value: _device,
                        activeTrackColor: p.accent,
                        onChanged: _busy
                            ? null
                            : (value) {
                                _device = value;
                                _changed();
                              },
                      ),
                    ),
                  ],
                  if (!wide && !receipt) const _Privacy(),
                  FilledButton.icon(
                    key: const ValueKey('support-submit'),
                    onPressed: _busy
                        ? null
                        : _sent
                        ? _newMessage
                        : _pending || _draft.valid
                        ? _submit
                        : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    icon: _sending || _checking
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _sent
                                ? Icons.add_rounded
                                : _pending || failure != null
                                ? Icons.refresh_rounded
                                : Icons.send_outlined,
                            size: 20,
                          ),
                    label: Text(
                      _checking
                          ? s.supportChecking
                          : _sending
                          ? s.supportSending
                          : _sent
                          ? s.supportNew
                          : _pending
                          ? s.supportCheck
                          : failure != null
                          ? s.supportRetry
                          : s.supportSend,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (receipt && !_sent)
                    TextButton.icon(
                      key: const ValueKey('support-edit'),
                      onPressed: _busy
                          ? null
                          : () => setState(() => _editing = true),
                      icon: const Icon(Icons.edit_outlined, size: 19),
                      label: Text(s.dayEdit),
                    ),
                ],
              );
              return SingleChildScrollView(
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(18, wide ? 6 : 0, 18, 18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 826 : 550),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: TextButton.icon(
                                key: const ValueKey('support-back'),
                                onPressed: _busy
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 16,
                                ),
                                label: Text(wide ? s.settings : s.supportTitle),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(48, 48),
                                ),
                              ),
                            ),
                            if (wide) ...[
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: p.muted,
                              ),
                              Flexible(
                                child: Text(s.supportTitle, style: _label),
                              ),
                            ],
                          ],
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            wide
                                ? s.supportTitle
                                : receipt
                                ? s.supportMine
                                : _result == SupportResult.offline
                                ? s.draft
                                : s.supportWrite,
                            style: p.pageTitle(wide ? 31 : 26, height: 1.25),
                          ),
                        ),
                        SizedBox(height: gap),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: content),
                              const SizedBox(width: 20),
                              const Expanded(flex: 3, child: _Help()),
                            ],
                          )
                        else
                          content,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fields(Strings s, AppPalette p) {
    final limit = _draft.messageLimit;
    final tooLong = _message.text.trim().length > limit;
    InputDecoration decoration(String hint) => InputDecoration(
      hintText: hint,
      hintMaxLines: 3,
      hintStyle: TextStyle(color: p.muted, fontSize: 14),
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: p.border),
        borderRadius: BorderRadius.circular(14),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      errorMaxLines: 4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _labelRow(s.supportMessage, s.supportRequired, p),
        TextField(
          key: const ValueKey('support-message'),
          controller: _message,
          readOnly: _busy,
          minLines: 3,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.newline,
          maxLength: SupportDraft.maxMessage,
          decoration: decoration(s.supportHint).copyWith(counterText: ''),
          onChanged: (_) => _changed(),
        ),
        Wrap(
          alignment: _screenshot == null
              ? WrapAlignment.spaceBetween
              : WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (_screenshot == null &&
                defaultTargetPlatform != TargetPlatform.fuchsia)
              TextButton.icon(
                key: const ValueKey('support-screenshot-add'),
                style: TextButton.styleFrom(
                  foregroundColor: p.accent,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                onPressed: _busy ? null : _pickScreenshot,
                icon: _picking
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 20),
                label: Text(s.supportScreenshotAdd),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4, top: 4),
              child: Text(
                '${_message.text.length} / $limit',
                textDirection: TextDirection.ltr,
                style: _small(p).copyWith(color: tooLong ? p.danger : p.muted),
              ),
            ),
          ],
        ),
        if (_pickFailed || (tooLong && _screenshot != null))
          Semantics(
            liveRegion: true,
            child: Text(
              _pickFailed
                  ? s.supportScreenshotError
                  : s.supportScreenshotLimit(SupportDraft.maxCaption),
              style: _small(p).copyWith(color: p.danger),
            ),
          ),
        if (_screenshot case final screenshot?)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: _ScreenshotPreview(
              screenshot: screenshot,
              onRemove: _busy ? null : () => _setScreenshot(null),
              editable: true,
            ),
          ),
        const SizedBox(height: 6),
        _labelRow(s.supportContact, s.optional, p),
        TextField(
          key: const ValueKey('support-contact'),
          controller: _contact,
          focusNode: _contactFocus,
          readOnly: _busy,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          maxLength: SupportDraft.maxContact,
          decoration: decoration(s.supportContactHint).copyWith(
            counterText: '',
            prefixIcon: Icon(
              Icons.mail_outline_rounded,
              size: 19,
              color: p.muted,
            ),
            errorText: _draft.validContact ? null : s.supportInvalidContact,
          ),
          onChanged: (_) => _changed(),
        ),
        const SizedBox(height: 6),
        Text(
          _contact.text.trim().isEmpty
              ? s.supportNoContact
              : s.supportContactHint,
          style: _small(p),
        ),
      ],
    );
  }
}

String _platform() => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 'iOS',
  TargetPlatform.macOS => 'macOS',
  TargetPlatform.android => 'Android',
  TargetPlatform.windows => 'Windows',
  TargetPlatform.linux => 'Linux',
  TargetPlatform.fuchsia => 'Fuchsia',
};

const _label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
TextStyle _small(AppPalette p) => TextStyle(
  fontSize: 13,
  height: 1.4,
  color: p.muted,
  fontWeight: FontWeight.w500,
);

Widget _labelRow(String title, String info, AppPalette p) => Padding(
  padding: const EdgeInsets.only(bottom: 5),
  child: Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 8,
    runSpacing: 3,
    children: [
      Text(title, style: _label),
      Text(info, style: _small(p)),
    ],
  ),
);

String _topicLabel(SupportTopic topic, Strings s) => switch (topic) {
  SupportTopic.bug => s.supportBug,
  SupportTopic.idea => s.supportIdea,
  SupportTopic.question => s.supportQuestion,
};

class _TopicPicker extends StatelessWidget {
  const _TopicPicker({required this.topic, required this.onChanged});
  final SupportTopic topic;
  final ValueChanged<SupportTopic>? onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.supportTopic, style: _label),
        const SizedBox(height: 7),
        JournalCard(
          padding: const EdgeInsets.all(4),
          child: LayoutBuilder(
            builder: (context, box) {
              final vertical =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(302);
              Widget item(SupportTopic value) {
                final selected = value == topic;
                return Semantics(
                  selected: selected,
                  inMutuallyExclusiveGroup: true,
                  child: TextButton(
                    key: ValueKey('support-topic-${value.name}'),
                    onPressed: onChanged == null
                        ? null
                        : () => onChanged!(value),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 48),
                      backgroundColor: selected ? p.softAccent : null,
                      foregroundColor: selected ? p.accent : p.muted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (selected) ...[
                          const Icon(Icons.check_rounded, size: 16),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            _topicLabel(value, s),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return vertical
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: SupportTopic.values.map(item).toList(),
                    )
                  : Row(
                      children: [
                        for (final v in SupportTopic.values)
                          Expanded(child: item(v)),
                      ],
                    );
            },
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.title,
    required this.color,
    this.detail,
  });
  final IconData icon;
  final String title;
  final String? detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: .1), p.surface),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(title, style: _label),
                    if (detail != null)
                      Text(detail!, style: _small(p).copyWith(color: p.text)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Privacy extends StatelessWidget {
  const _Privacy();
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.verified_user_outlined, size: 18, color: p.mint),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${s.supportIntro} ${s.supportPrivacy}',
            style: _small(p),
          ),
        ),
      ],
    );
  }
}

class _Help extends StatelessWidget {
  const _Help();
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final tips = [
      s.supportSyncOnline,
      s.supportSyncAccount,
      s.supportSyncTrust,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Color.alphaBlend(p.accent.withValues(alpha: .07), p.surface),
            borderRadius: BorderRadius.circular(p.radius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Icon(Icons.verified_user_outlined, color: p.mint),
                Text(
                  s.supportPrivacyTitle,
                  style: _label.copyWith(fontSize: 17),
                ),
                Text(s.supportIntro),
                Text(s.supportPrivacy, style: _small(p)),
              ],
            ),
          ),
        ),
        JournalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Row(
                children: [
                  Icon(Icons.cloud_outlined, color: p.accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.settingsSync,
                      style: _label.copyWith(fontSize: 17),
                    ),
                  ),
                ],
              ),
              Text(
                s.supportSyncTitle,
                style: _label.copyWith(color: p.muted, fontSize: 14),
              ),
              for (final (i, tip) in tips.indexed)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      alignment: Alignment.center,
                      width: 25,
                      height: 25,
                      decoration: BoxDecoration(
                        color: p.softAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: _label.copyWith(color: p.accent, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(tip, style: const TextStyle(height: 1.4)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.sent, required this.draft});
  final bool sent;
  final SupportDraft draft;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final color = sent ? p.mint : p.gold;
    final contact = draft.contact.trim();
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Color.alphaBlend(color.withValues(alpha: .13), p.surface),
              borderRadius: BorderRadius.circular(p.radius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                spacing: 10,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: .14),
                      border: Border.all(color: color.withValues(alpha: .28)),
                    ),
                    child: Icon(
                      sent
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      color: color,
                      size: 46,
                    ),
                  ),
                  Text(
                    sent ? s.supportSent : s.supportUnknown,
                    style: p.pageTitle(21),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    sent ? s.supportThanks : s.supportUnknownDetail,
                    textAlign: TextAlign.center,
                  ),
                  Text(s.supportNumber, style: _label.copyWith(color: color)),
                  SelectableText(
                    draft.id,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: _small(p).copyWith(color: p.text),
                  ),
                ],
              ),
            ),
          ),
          JournalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 19,
                      color: p.accent,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(_topicLabel(draft.topic, s), style: _label),
                    ),
                  ],
                ),
                SelectableText(draft.message.trim()),
                if (draft.screenshot case final image?)
                  _ScreenshotPreview(screenshot: image),
                Divider(color: p.border),
                Text(s.supportContact, style: _small(p)),
                SelectableText(
                  contact.isEmpty ? s.supportNotProvided : contact,
                  textDirection: contact.isEmpty ? null : TextDirection.ltr,
                ),
              ],
            ),
          ),
          Text(
            !sent
                ? s.supportCheckInfo
                : contact.isEmpty
                ? s.supportNoContact
                : s.supportReply,
            style: _small(p),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
