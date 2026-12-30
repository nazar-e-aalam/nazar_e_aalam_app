/// Extra times shown on the home screen, as 24 hour "HH:mm".
///
/// TODO: these are placeholder values. Fill them from the API.
class ExtraPrayerTimes {
  final String sehriEnd;
  final String subahSadiq;
  final String ishraq;
  final String zawal;
  final String iftar;

  const ExtraPrayerTimes({
    required this.sehriEnd,
    required this.subahSadiq,
    required this.ishraq,
    required this.zawal,
    required this.iftar,
  });

  static const placeholder = ExtraPrayerTimes(
    sehriEnd: '05:30',
    subahSadiq: '05:35',
    ishraq: '07:30',
    zawal: '12:20',
    iftar: '18:10',
  );
}
