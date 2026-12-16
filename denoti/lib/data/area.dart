enum AreaScale {
  faces,
  points,
  hearts;

  int get maxRating => this == hearts ? 2 : 5;
}

class Area {
  const Area({
    required this.id,
    this.name = '',
    required this.scale,
    this.visible = true,
    this.field = '',
    this.unit = '',
  });

  final String id;
  // Built-in areas keep an empty name until the user renames them.
  final String name;
  final AreaScale scale;
  final bool visible;
  final String field;
  final String unit;

  Area copyWith({
    String? name,
    AreaScale? scale,
    bool? visible,
    String? field,
    String? unit,
  }) => Area(
    id: id,
    name: name ?? this.name,
    scale: scale ?? this.scale,
    visible: visible ?? this.visible,
    field: field ?? this.field,
    unit: unit ?? this.unit,
  );

  @override
  bool operator ==(Object other) =>
      other is Area &&
      id == other.id &&
      name == other.name &&
      scale == other.scale &&
      visible == other.visible &&
      field == other.field &&
      unit == other.unit;

  @override
  int get hashCode => Object.hash(id, name, scale, visible, field, unit);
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

  bool validDuration(String id) =>
      duration == null || (duration! >= 0 && duration! <= maxDuration(id));
  bool get validMetric =>
      metric == null || (metric! >= 0 && metric! <= maxMetric);

  bool get isEmpty =>
      rating == null &&
      note.trim().isEmpty &&
      duration == null &&
      !walk &&
      metric == null;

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
      unit == other.unit;

  @override
  int get hashCode =>
      Object.hash(scale, rating, note, duration, walk, metric, field, unit);
}
