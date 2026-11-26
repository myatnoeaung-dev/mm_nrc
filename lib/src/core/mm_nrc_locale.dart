/// The script an NRC is written in.
///
/// `english` produces `12/LAMANA(N)123456`; `myanmar` produces
/// `၁၂/လမန(နိုင်)၁၂၃၄၅၆`.
enum MmNrcLocale {
  /// Myanmar script and digits.
  myanmar,

  /// Latin script and ASCII digits.
  english,
}
