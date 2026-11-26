import 'dart:convert';

import 'name.dart';

/// A township and its NRC short code.
class Township {
  /// Unique id (UUID v4).
  final String id;

  /// Upper-case English code, such as `HLAING`.
  final String code;

  /// NRC short code.
  final Short short;

  /// Display name.
  final Name name;

  /// Id of the [StateDivision] this township belongs to.
  final String stateId;

  /// NRC state number in ASCII digits, such as `12`.
  final String stateCode;

  /// Creates a [Township].
  const Township({
    required this.id,
    required this.code,
    required this.short,
    required this.name,
    required this.stateId,
    required this.stateCode,
  });

  /// Returns a copy with the given fields replaced.
  Township copyWith({
    String? id,
    String? code,
    Short? short,
    Name? name,
    String? stateId,
    String? stateCode,
  }) {
    return Township(
      id: id ?? this.id,
      code: code ?? this.code,
      short: short ?? this.short,
      name: name ?? this.name,
      stateId: stateId ?? this.stateId,
      stateCode: stateCode ?? this.stateCode,
    );
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'short': short.toMap(),
      'name': name.toMap(),
      'stateId': stateId,
      'stateCode': stateCode,
    };
  }

  /// Creates a [Township] from a map produced by `toMap`.
  factory Township.fromMap(Map<String, dynamic> map) {
    return Township(
      id: map['id'] as String,
      code: map['code'] as String,
      short: Short.fromMap(map['short'] as Map<String, dynamic>),
      name: Name.fromMap(map['name'] as Map<String, dynamic>),
      stateId: map['stateId'] as String,
      stateCode: map['stateCode'] as String,
    );
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [Township] from a JSON string produced by `toJson`.
  factory Township.fromJson(String source) =>
      Township.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Township(id: $id, code: $code, short: $short, name: $name, stateId: $stateId, stateCode: $stateCode)';
  }

  @override
  bool operator ==(covariant Township other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.code == code &&
        other.short == short &&
        other.name == name &&
        other.stateId == stateId &&
        other.stateCode == stateCode;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        code.hashCode ^
        short.hashCode ^
        name.hashCode ^
        stateId.hashCode ^
        stateCode.hashCode;
  }
}

/// A township short code in English and Myanmar, such as `LAMANA`
/// and `လမန`.
class Short {
  /// Short code in Latin letters.
  final String en;

  /// Short code in Myanmar script.
  final String mm;

  /// Creates a [Short].
  const Short({required this.en, required this.mm});

  /// Returns a copy with the given fields replaced.
  Short copyWith({String? en, String? mm}) {
    return Short(en: en ?? this.en, mm: mm ?? this.mm);
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{'en': en, 'mm': mm};
  }

  /// Creates a [Short] from a map produced by `toMap`.
  factory Short.fromMap(Map<String, dynamic> map) {
    return Short(en: map['en'] as String, mm: map['mm'] as String);
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [Short] from a JSON string produced by `toJson`.
  factory Short.fromJson(String source) =>
      Short.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Short(en: $en, mm: $mm)';

  @override
  bool operator ==(covariant Short other) {
    if (identical(this, other)) return true;

    return other.en == en && other.mm == mm;
  }

  @override
  int get hashCode => en.hashCode ^ mm.hashCode;
}
