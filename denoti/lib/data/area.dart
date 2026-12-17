import 'dart:collection';

enum AreaScale {
  faces,
  points,
  hearts;

  int get maxRating => this == hearts ? 2 : 5;
}

enum AreaFieldKind { number, text, yesNo }

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class AreaField {
  const AreaField({
    required this.id,
    required this.name,
    required this.kind,
    this.unit = '',
  });

  final String id;
  final String name;
  final AreaFieldKind kind;
  final String unit;

  bool get integer => id == 'meetings' || id == 'together';
  int get maximum => switch (id) {
    'focus' => 24,
    'together' => 1440,
    _ => AreaEntry.maxMetric,
  };

  // Empty built-in labels and units are localized when displayed.
  static const _defaults = {
    'work': [
      AreaField(id: 'focus', name: '', kind: AreaFieldKind.number),
      AreaField(id: 'meetings', name: '', kind: AreaFieldKind.number),
    ],
    'sport': [AreaField(id: 'distance', name: '', kind: AreaFieldKind.number)],
    'love': [AreaField(id: 'together', name: '', kind: AreaFieldKind.number)],
  };

  factory AreaField._legacy(String name, String unit) => AreaField(
    id: 'legacy',
    name: name,
    kind: AreaFieldKind.number,
    unit: unit,
  );

  bool get valid =>
      id.trim().isNotEmpty &&
      (name.trim().isNotEmpty ||
          const {
            'focus',
            'meetings',
            'distance',
            'together',
            'legacy',
          }.contains(id));

  factory AreaField.fromJson(Map<String, dynamic> json) => AreaField(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: AreaFieldKind.values.byName(json['kind'] as String),
    unit: json['unit'] as String,
  );

  Map<String, String> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'unit': unit,
  };

  @override
  bool operator ==(Object other) =>
      other is AreaField &&
      id == other.id &&
      name == other.name &&
      kind == other.kind &&
      unit == other.unit;

  @override
  int get hashCode => Object.hash(id, name, kind, unit);
}

class AreaAnswer {
  const AreaAnswer({required this.field, required this.value});

  // Save the field definition with each response, even after a rename or deletion.
  final AreaField field;
  final String value;

  static final _decimal = RegExp(r'^(?:\d+|\d*[.,]\d{1,3})$');
  static final _integer = RegExp(r'^\d+$');

  bool get valid {
    if (!field.valid) return false;
    switch (field.kind) {
      case AreaFieldKind.yesNo:
        return value == 'yes' || value == 'no';
      case AreaFieldKind.text:
        return value.trim().isNotEmpty;
      case AreaFieldKind.number:
        if (!(field.integer ? _integer : _decimal).hasMatch(value)) {
          return false;
        }
        return double.parse(value.replaceAll(',', '.')) <= field.maximum;
    }
  }

  factory AreaAnswer.fromJson(Map<String, dynamic> json) => AreaAnswer(
    field: AreaField.fromJson(json['field'] as Map<String, dynamic>),
    value: json['value'] as String,
  );

  Map<String, Object> toJson() => {'field': field.toJson(), 'value': value};

  @override
  bool operator ==(Object other) =>
      other is AreaAnswer && field == other.field && value == other.value;

  @override
  int get hashCode => Object.hash(field, value);
}

class Area {
  const Area({
    required this.id,
    this.name = '',
    required this.scale,
    this.visible = true,
    this.field = '',
    this.unit = '',
    this.icon = '',
    this.question = '',
    this._fields,
  });

  final String id;
  // Built-in areas keep an empty name until the user renames them.
  final String name;
  final AreaScale scale;
  final bool visible;
  final String field;
  final String unit;
  final String icon;
  final String question;
  final List<AreaField>? _fields;

  // Only pre-v11 definitions use defaults. An explicit [] means no fields.
  List<AreaField> get fields => _fields == null
      ? AreaField._defaults[id] ?? const []
      : UnmodifiableListView(_fields);

  List<AreaField> get allFields {
    final configured = fields;
    if (field.trim().isEmpty || configured.any((f) => f.id == 'legacy')) {
      return configured;
    }
    return List.unmodifiable([...configured, AreaField._legacy(field, unit)]);
  }

  Area copyWith({
    String? name,
    AreaScale? scale,
    bool? visible,
    String? field,
    String? unit,
    String? icon,
    String? question,
    List<AreaField>? fields,
  }) => Area(
    id: id,
    name: name ?? this.name,
    scale: scale ?? this.scale,
    visible: visible ?? this.visible,
    field: field ?? this.field,
    unit: unit ?? this.unit,
    icon: icon ?? this.icon,
    question: question ?? this.question,
    fields: fields == null ? _fields : List.unmodifiable(fields),
  );

  @override
  bool operator ==(Object other) =>
      other is Area &&
      id == other.id &&
      name == other.name &&
      scale == other.scale &&
      visible == other.visible &&
      field == other.field &&
      unit == other.unit &&
      icon == other.icon &&
      question == other.question &&
      _sameList(fields, other.fields);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    scale,
    visible,
    field,
    unit,
    icon,
    question,
    Object.hashAll(fields),
  );
}

class AreaEntry {
  static const maxMetric = 999999;
  static int maxDuration(String areaId) => switch (areaId) {
    'sport' => 1440,
    'sleep' => 24,
    _ => throw ArgumentError('Unsupported duration for this area'),
  };

  const AreaEntry({
    required this.scale,
    this.rating,
    this.note = '',
    this.duration,
    this.walk = false,
    this.metric,
    this.field = '',
    this.unit = '',
    this._answers = const [],
  });

  // Historical ratings and measurements keep their original scales and units.
  final AreaScale scale;
  final int? rating;
  final String note;
  final int? duration;
  final bool walk;
  final int? metric;
  final String field;
  final String unit;
  final List<AreaAnswer> _answers;

  List<AreaAnswer> get answers => UnmodifiableListView(_answers);

  List<AreaAnswer> get allAnswers {
    if (metric == null || _answers.any((a) => a.field.id == 'legacy')) {
      return answers;
    }
    return List.unmodifiable([
      ..._answers,
      AreaAnswer(
        field: AreaField._legacy(field, unit),
        value: metric.toString(),
      ),
    ]);
  }

  bool get validAnswers {
    final ids = <String>{};
    return _answers.every((a) => a.valid && ids.add(a.field.id));
  }

  bool validDuration(String id) =>
      duration == null || (duration! >= 0 && duration! <= maxDuration(id));
  bool get validMetric =>
      metric == null || (metric! >= 0 && metric! <= maxMetric);

  bool get isEmpty =>
      rating == null &&
      note.trim().isEmpty &&
      duration == null &&
      !walk &&
      metric == null &&
      _answers.isEmpty;

  // Explicit null clears a number. An omitted argument preserves it.
  static const _unchanged = Object();

  AreaEntry copyWith({
    AreaScale? scale,
    Object? rating = _unchanged,
    String? note,
    Object? duration = _unchanged,
    bool? walk,
    Object? metric = _unchanged,
    String? field,
    String? unit,
    List<AreaAnswer>? answers,
  }) => AreaEntry(
    scale: scale ?? this.scale,
    rating: identical(rating, _unchanged) ? this.rating : rating as int?,
    note: note ?? this.note,
    duration: identical(duration, _unchanged)
        ? this.duration
        : duration as int?,
    walk: walk ?? this.walk,
    metric: identical(metric, _unchanged) ? this.metric : metric as int?,
    field: field ?? this.field,
    unit: unit ?? this.unit,
    answers: answers == null ? _answers : List.unmodifiable(answers),
  );

  @override
  bool operator ==(Object other) =>
      other is AreaEntry &&
      scale == other.scale &&
      rating == other.rating &&
      note == other.note &&
      duration == other.duration &&
      walk == other.walk &&
      metric == other.metric &&
      field == other.field &&
      unit == other.unit &&
      _sameList(_answers, other._answers);

  @override
  int get hashCode => Object.hash(
    scale,
    rating,
    note,
    duration,
    walk,
    metric,
    field,
    unit,
    Object.hashAll(_answers),
  );
}
