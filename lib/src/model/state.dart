import 'dart:convert';

import 'name.dart';

/// A state or region, numbered 1 to 14 on NRC cards.
class StateDivision {
  /// Unique id (UUID v4).
  final String id;

  /// Upper-case English code, such as `YANGON`.
  final String code;

  /// NRC state number.
  final Number number;

  /// Display name.
  final Name name;

  /// Creates a [StateDivision].
  const StateDivision({
    required this.id,
    required this.code,
    required this.number,
    required this.name,
  });

  /// Returns a copy with the given fields replaced.
  StateDivision copyWith({
    String? id,
    String? code,
    Number? number,
    Name? name,
  }) {
    return StateDivision(
      id: id ?? this.id,
      code: code ?? this.code,
      number: number ?? this.number,
      name: name ?? this.name,
    );
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'number': number.toMap(),
      'name': name.toMap(),
    };
  }

  /// Creates a [StateDivision] from a map produced by `toMap`.
  factory StateDivision.fromMap(Map<String, dynamic> map) {
    return StateDivision(
      id: map['id'] as String,
      code: map['code'] as String,
      number: Number.fromMap(map['number'] as Map<String, dynamic>),
      name: Name.fromMap(map['name'] as Map<String, dynamic>),
    );
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [StateDivision] from a JSON string produced by `toJson`.
  factory StateDivision.fromJson(String source) =>
      StateDivision.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'State(id: $id, code: $code, number: $number, name: $name)';
  }

  @override
  bool operator ==(covariant StateDivision other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.code == code &&
        other.number == number &&
        other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^ code.hashCode ^ number.hashCode ^ name.hashCode;
  }
}

/// An NRC state number in English and Myanmar digits, such as `12`
/// and `၁၂`.
class Number {
  /// Number in ASCII digits.
  final String en;

  /// Number in Myanmar digits.
  final String mm;

  /// Creates a [Number].
  const Number({required this.en, required this.mm});

  /// Returns a copy with the given fields replaced.
  Number copyWith({String? en, String? mm}) {
    return Number(en: en ?? this.en, mm: mm ?? this.mm);
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{'en': en, 'mm': mm};
  }

  /// Creates a [Number] from a map produced by `toMap`.
  factory Number.fromMap(Map<String, dynamic> map) {
    return Number(en: map['en'] as String, mm: map['mm'] as String);
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [Number] from a JSON string produced by `toJson`.
  factory Number.fromJson(String source) =>
      Number.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Number(en: $en, mm: $mm)';

  @override
  bool operator ==(covariant Number other) {
    if (identical(this, other)) return true;

    return other.en == en && other.mm == mm;
  }

  @override
  int get hashCode => en.hashCode ^ mm.hashCode;
}
