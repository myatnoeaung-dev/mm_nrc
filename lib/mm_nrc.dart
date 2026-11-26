/// Myanmar National Registration Card (NRC) data and utilities.
///
/// This library contains no widgets. It provides the state, township and
/// type datasets ([MmNrcData]), parsing ([MmNrcParser], [MmNrcValue]),
/// validation ([MmNrcValidator]) and formatting ([MmNrcFormatter]) in
/// English and Myanmar script.
library;

export 'src/constants.dart';
export 'src/core/data/mm_nrc_data.dart';
export 'src/core/mm_nrc_formatter.dart';
export 'src/core/mm_nrc_locale.dart';
export 'src/core/mm_nrc_normalizer.dart';
export 'src/core/mm_nrc_parser.dart';
export 'src/core/mm_nrc_validator.dart';
export 'src/core/mm_nrc_value.dart';
export 'src/enum.dart';
export 'src/mm_nrc.dart';
export 'src/model/model.dart';
