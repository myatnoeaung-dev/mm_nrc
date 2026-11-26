// Public API names predate the lowerCamelCase lint; renaming would break users.
// ignore_for_file: constant_identifier_names

/// State code enum for State Name and Code
enum StateCode {
  /// Kachin State, NRC code 1.
  KACHIN('1', 'KACHIN'),

  /// Kayah State, NRC code 2.
  KAYAH('2', 'KAYAH'),

  /// Kayin State, NRC code 3.
  KAYIN('3', 'KAYIN'),

  /// Chin State, NRC code 4.
  CHIN('4', 'CHIN'),

  /// Sagaing Region, NRC code 5.
  SAGAING('5', 'SAGAING'),

  /// Tanintharyi Region, NRC code 6.
  TANINTHARYI('6', 'TANINTHARYI'),

  /// Bago Region, NRC code 7.
  BAGO('7', 'BAGO'),

  /// Magway Region, NRC code 8.
  MAGWAY('8', 'MAGWAY'),

  /// Mandalay Region (includes Naypyitaw townships), NRC code 9.
  MANDALAY('9', 'MANDALAY'),

  /// Mon State, NRC code 10.
  MON('10', 'MON'),

  /// Rakhine State, NRC code 11.
  RAKHINE('11', 'RAKHINE'),

  /// Yangon Region, NRC code 12.
  YANGON('12', 'YANGON'),

  /// Shan State, NRC code 13.
  SHAN('13', 'SHAN'),

  /// Ayeyawady Region, NRC code 14.
  AYEYAWADY('14', 'AYEYAWADY'),

  /// Naypyitaw Union Territory. Not a separate NRC state code; its
  /// townships use 9 (Mandalay).
  @Deprecated(
    'Naypyitaw townships use state code 9 and are listed under '
    'MANDALAY. No state in the dataset has code 15.',
  )
  NAYPYITAW('15', 'NAYPYITAW');

  /// Represent for state code.
  final String code;

  /// Represent for state name.
  final String name;

  const StateCode(this.code, this.name);
}
