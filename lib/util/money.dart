import 'package:intl/intl.dart';

final _amount = NumberFormat('#,##0.00');

/// 125000 -> "1,250.00"
String formatCents(int cents) => _amount.format(cents / 100);

/// Signed amount with currency: "-1,250.00 ETB" / "+3,000.00 ETB".
String formatSigned(
  int cents, {
  required bool isDebit,
  String currency = 'ETB',
}) => '${isDebit ? '-' : '+'}${formatCents(cents)} $currency';

String formatDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return DateFormat(d.year == now.year ? 'EEE, d MMM' : 'EEE, d MMM yyyy')
      .format(d);
}

String formatTime(DateTime d) => DateFormat('HH:mm').format(d);
