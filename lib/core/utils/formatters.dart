import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static final _date = DateFormat('d MMM yyyy', 'id_ID');

  static String rupiah(num value) => _rupiah.format(value);
  static String date(DateTime value) => _date.format(value);
}
