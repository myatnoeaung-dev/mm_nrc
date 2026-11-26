/// An NRC split into its four text parts, without validation.
///
/// Returned by `MmNrc.splitNrc`. For a validated value with resolved
/// state, township and type, use `MmNrcValue`.
class Nrc {
  /// State code text, such as `12`.
  final String stateCode;

  /// Township short code text, such as `LAMANA`.
  final String townshipCode;

  /// NRC type text, such as `N`.
  final String nrcType;

  /// Registration number text, such as `123456`.
  final String nrcNo;

  /// Creates a [Nrc].
  const Nrc({
    required this.stateCode,
    required this.townshipCode,
    required this.nrcType,
    required this.nrcNo,
  });
}
