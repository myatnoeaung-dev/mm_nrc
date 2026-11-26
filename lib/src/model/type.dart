import 'dart:convert';

import 'name.dart';

/// An NRC type such as `N` (နိုင်) or `E` (ဧည့်).
class Types {
  /// Unique id (UUID v4).
  final String id;

  /// Type name, such as `N` and `နိုင်`.
  final Name name;

  /// Creates a [Types].
  const Types({required this.id, required this.name});

  /// Returns a copy with the given fields replaced.
  Types copyWith({String? id, Name? name}) {
    return Types(id: id ?? this.id, name: name ?? this.name);
  }

  /// Converts to a JSON-compatible map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'name': name.toMap()};
  }

  /// Creates a [Types] from a map produced by `toMap`.
  factory Types.fromMap(Map<String, dynamic> map) {
    return Types(
      id: map['id'] as String,
      name: Name.fromMap(map['name'] as Map<String, dynamic>),
    );
  }

  /// Encodes as a JSON string.
  String toJson() => json.encode(toMap());

  /// Decodes a [Types] from a JSON string produced by `toJson`.
  factory Types.fromJson(String source) =>
      Types.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Types(id: $id, name: $name)';

  @override
  bool operator ==(covariant Types other) {
    if (identical(this, other)) return true;

    return other.id == id && other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
