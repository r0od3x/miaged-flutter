import 'package:intl/intl.dart';

/// Helpers de formatage partages par les ecrans.
class Formatters {
  Formatters._();

  static final NumberFormat _price = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'EUR',
    decimalDigits: 2,
  );

  static final DateFormat _date = DateFormat('dd/MM/yyyy');

  /// Formate un prix : 19.9 -> "19,90 EUR".
  static String price(num value) => _price.format(value).trim();

  /// Formate une date : DateTime -> "12/12/1993".
  static String date(DateTime value) => _date.format(value);

  /// Parse une date au format "12/12/1993". Retourne null si invalide.
  static DateTime? tryParseDate(String value) {
    try {
      return _date.parseStrict(value);
    } catch (_) {
      return null;
    }
  }
}
