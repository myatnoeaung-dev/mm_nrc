/// Where Material NRC fields show their labels.
///
/// Cupertino fields always show labels above the field.
enum MmNrcLabelPlacement {
  /// Above the field for Myanmar, floating inside it otherwise.
  ///
  /// Myanmar labels are taller and often longer than English ones, so they
  /// get cut off inside narrow outlined fields.
  auto,

  /// Inside the field, floating up when it has a value or focus (Material
  /// 3 default).
  floating,

  /// Above the field, like Cupertino.
  above,
}
