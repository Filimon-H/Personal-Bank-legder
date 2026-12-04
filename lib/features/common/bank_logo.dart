import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/ledger_store.dart' show bankColor;

const _logos = {
  'cbe': 'assets/banks/cbe.png',
  'telebirr': 'assets/banks/telebirr.png',
  'dashen': 'assets/banks/dashen.png',
  'awash': 'assets/banks/awash.png',
};

/// A bank's logo on a white rounded-square tile (logos read best on a
/// light, square-ish frame), or its initial in the bank colour when there is
/// no logo for it.
class BankLogo extends StatelessWidget {
  const BankLogo(this.bank, {super.key, this.size = 40});

  final String bank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = _logos[bank.toLowerCase()];
    return Semantics(
      label: bank,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: asset == null ? bankColor(bank) : Colors.white,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: context.colors.hairline),
        ),
        padding: EdgeInsets.all(size * 0.08),
        child: asset == null
            ? Center(
                child: Text(
                  bank.isEmpty ? '?' : bank[0].toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: size * 0.45,
                  ),
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(size * 0.22),
                child: Image.asset(asset, fit: BoxFit.contain),
              ),
      ),
    );
  }
}
