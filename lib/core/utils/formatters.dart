import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _month = DateFormat('MMMM yyyy', 'id_ID');

  static String rupiah(num value) => _rupiah.format(value);
  static String date(DateTime value) => _date.format(value);
  static String month(DateTime value) => _month.format(value);

  /// Format kolom DATE PostgreSQL (yyyy-MM-dd).
  static String sqlDate(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
