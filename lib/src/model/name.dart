import 'dart:convert';

/// An English and Myanmar pair of display names.
class Name {
  /// English text.
  final String en;

  /// Myanmar text.
  final String mm;

  /// Creates a [Name].
  const Name({required this.en, required this.mm});

  /// Returns a copy with the given fields replaced.
  Name copyWith({String? en, String? mm}) {
    return Name(en: en ?? this.en, mm: mm ?? this.mm);
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{'en': en, 'mm': mm};
  }

  /// Creates a [Name] from a map produced by `toMap`.
  factory Name.fromMap(Map<String, dynamic> map) {
    return Name(en: map['en'] as String, mm: map['mm'] as String);
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [Name] from a JSON string produced by `toJson`.
  factory Name.fromJson(String source) =>
      Name.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Name(en: $en, mm: $mm)';

  @override
  bool operator ==(covariant Name other) {
    if (identical(this, other)) return true;

    return other.en == en && other.mm == mm;
  }

  @override
  int get hashCode => en.hashCode ^ mm.hashCode;
}
