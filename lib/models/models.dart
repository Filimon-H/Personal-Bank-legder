import 'package:flutter/material.dart';

enum Direction { debit, credit }

class Account {
  const Account({
    required this.id,
    required this.institution,
    required this.maskedNumber,
    required this.displayName,
    required this.balanceCents,
    required this.color,
  });

  final String id;
  final String institution; // "CBE", "telebirr"
  final String maskedNumber; // "1000****1234"
  final String displayName;
  final int balanceCents; // money is always integer cents (santim)
  final Color color;
}

class Category {
  const Category(this.name, this.icon, {this.isIncome = false});

  final String name;
  final IconData icon;
  final bool isIncome;
}

/// One ledger entry. Named LedgerTxn to avoid clashing with database
/// "transaction" APIs later.
class LedgerTxn {
  LedgerTxn({
    required this.id,
    required this.accountId,
    required this.direction,
    required this.amountCents,
    required this.occurredAt,
    required this.counterparty,
    required this.rawSms,
    this.feeCents = 0,
    this.balanceAfterCents,
    this.reference,
    this.category,
    this.description,
    this.isOwnTransfer = false,
  });

  final String id;
  final String accountId;
  final Direction direction;
  final int amountCents;
  final int feeCents;
  final int? balanceAfterCents;
  final DateTime occurredAt;
  final String counterparty;
  final String? reference;
  final String rawSms;

  String? category;
  String? description;
  bool isOwnTransfer;

  bool get needsDescription => category == null && description == null;
  bool get isDebit => direction == Direction.debit;
}
