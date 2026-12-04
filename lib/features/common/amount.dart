import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';

final _whole = NumberFormat('#,##0');

/// An amount with smaller decimals and currency, digits aligned.
/// Income gets a "+" and the income colour; spending a "−" in the normal
/// text colour (red is kept for errors). [signed] false shows no sign.
class Amount extends StatelessWidget {
  const Amount(
    this.cents, {
    super.key,
    this.isDebit,
    this.style,
    this.muted = false,
  });

  final int cents;

  /// null: no sign, normal colour (balances, totals).
  final bool? isDebit;
  final TextStyle? style;

  /// Grey it out (own transfers).
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? Theme.of(context).textTheme.titleSmall!).copyWith(
      fontFeatures: tabular,
    );
    final color = muted
        ? context.colors.muted
        : isDebit == false
        ? context.colors.income
        : base.color ?? Theme.of(context).colorScheme.onSurface;
    final small = base.copyWith(
      fontSize: (base.fontSize ?? 14) * 0.72,
      fontWeight: FontWeight.w500,
      color: color,
    );
    final sign = switch (isDebit) {
      true => '−',
      false => '+',
      null => '',
    };
    final abs = cents.abs();
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$sign${cents < 0 ? '−' : ''}${_whole.format(abs ~/ 100)}',
            style: base.copyWith(color: color),
          ),
          TextSpan(
            text: '.${(abs % 100).toString().padLeft(2, '0')} ETB',
            style: small,
          ),
        ],
      ),
      maxLines: 1,
      semanticsLabel:
          '${isDebit == true
              ? 'minus '
              : isDebit == false
              ? 'plus '
              : ''}'
          '${_whole.format(abs ~/ 100)}.${(abs % 100).toString().padLeft(2, '0')} birr',
    );
  }
}
