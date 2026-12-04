import 'package:flutter/material.dart';

import '../models/models.dart';

/// Invented sample data for previewing the design (iOS simulator, or Android
/// before real SMS are parsed). The SMS wording is NOT real bank wording.

const sampleAccounts = <Account>[
  Account(
    id: 'cbe',
    institution: 'CBE',
    maskedNumber: '1000****1234',
    displayName: 'CBE Savings',
    balanceCents: 843055,
    color: Color(0xFF6A1B9A),
  ),
  Account(
    id: 'telebirr',
    institution: 'telebirr',
    maskedNumber: '09****5678',
    displayName: 'telebirr',
    balanceCents: 124000,
    color: Color(0xFF1E88E5),
  ),
  Account(
    id: 'awash',
    institution: 'Awash',
    maskedNumber: '0132****9012',
    displayName: 'Awash Current',
    balanceCents: 2215075,
    color: Color(0xFFEF6C00),
  ),
];

List<LedgerTxn> buildSampleTransactions() {
  final now = DateTime.now();
  DateTime ago(int days, int hour, int minute) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);

  return [
    LedgerTxn(
      id: 't1',
      accountId: 'cbe',
      direction: Direction.debit,
      amountCents: 125000,
      feeCents: 500,
      balanceAfterCents: 843055,
      occurredAt: ago(0, 9, 42),
      counterparty: 'Abebe K.',
      reference: 'FT26337ABCD',
      rawSms:
          'Dear Customer, your Account 1****1234 has been debited with '
          'ETB 1,250.00 on transfer to Abebe K. Your current balance is '
          'ETB 8,430.55. Ref: FT26337ABCD',
    ),
    LedgerTxn(
      id: 't2',
      accountId: 'telebirr',
      direction: Direction.debit,
      amountCents: 10000,
      balanceAfterCents: 124000,
      occurredAt: ago(0, 8, 15),
      counterparty: 'Airtime',
      reference: 'CHB1X2Y3Z',
      rawSms:
          'You have bought airtime of 100.00 Birr. Your telebirr '
          'balance is 1,240.00 Birr. Transaction number CHB1X2Y3Z.',
      category: 'Airtime',
      description: 'Phone top-up',
    ),
    LedgerTxn(
      id: 't3',
      accountId: 'awash',
      direction: Direction.credit,
      amountCents: 3500000,
      balanceAfterCents: 2215075,
      occurredAt: ago(1, 17, 3),
      counterparty: 'ACME PLC',
      reference: 'AW9981234',
      rawSms:
          'Your account 0132****9012 has been credited with ETB '
          '35,000.00 from ACME PLC. Balance: ETB 22,150.75. Ref AW9981234',
      category: 'Salary',
      description: 'November salary',
    ),
    LedgerTxn(
      id: 't4',
      accountId: 'cbe',
      direction: Direction.debit,
      amountCents: 45000,
      balanceAfterCents: 968555,
      occurredAt: ago(1, 13, 20),
      counterparty: 'Kaldi\'s Coffee',
      reference: 'POS77120',
      rawSms:
          'Your Account 1****1234 has been debited with ETB 450.00 at '
          'KALDIS COFFEE POS. Your current balance is ETB 9,685.55.',
    ),
    LedgerTxn(
      id: 't5',
      accountId: 'awash',
      direction: Direction.debit,
      amountCents: 1500000,
      balanceAfterCents: 715075,
      occurredAt: ago(2, 10, 0),
      counterparty: 'Landlord - Tigist',
      reference: 'AW9970001',
      rawSms:
          'Your account 0132****9012 has been debited with ETB '
          '15,000.00 to TIGIST M. Balance: ETB 7,150.75. Ref AW9970001',
      category: 'Rent',
      description: 'December rent',
    ),
    LedgerTxn(
      id: 't6',
      accountId: 'cbe',
      direction: Direction.debit,
      amountCents: 200000,
      balanceAfterCents: 1013555,
      occurredAt: ago(3, 18, 45),
      counterparty: 'telebirr',
      reference: 'FT26334WXYZ',
      rawSms:
          'Your Account 1****1234 has been debited with ETB 2,000.00 '
          'transfer to telebirr 09****5678. Ref: FT26334WXYZ',
      isOwnTransfer: true,
      category: 'Other',
      description: 'Top up my telebirr',
    ),
    LedgerTxn(
      id: 't7',
      accountId: 'telebirr',
      direction: Direction.credit,
      amountCents: 200000,
      balanceAfterCents: 210000,
      occurredAt: ago(3, 18, 46),
      counterparty: 'CBE',
      reference: 'CHA9Q8W7E',
      rawSms:
          'You have received 2,000.00 Birr from CBE 1****1234. Your '
          'telebirr balance is 2,100.00 Birr.',
      isOwnTransfer: true,
      category: 'Other',
      description: 'Top up my telebirr',
    ),
    LedgerTxn(
      id: 't8',
      accountId: 'telebirr',
      direction: Direction.debit,
      amountCents: 86000,
      balanceAfterCents: 124000,
      occurredAt: ago(4, 20, 10),
      counterparty: 'Shoa Supermarket',
      reference: 'CHA1234QW',
      rawSms:
          'You have paid 860.00 Birr to SHOA SUPERMARKET. Your telebirr '
          'balance is 1,240.00 Birr.',
    ),
    LedgerTxn(
      id: 't9',
      accountId: 'cbe',
      direction: Direction.debit,
      amountCents: 32000,
      balanceAfterCents: 1213555,
      occurredAt: ago(6, 7, 55),
      counterparty: 'Ethio Electric',
      reference: 'FT26331ELEC',
      rawSms:
          'Your Account 1****1234 has been debited with ETB 320.00 for '
          'bill payment to ETHIOPIAN ELECTRIC UTILITY.',
      category: 'Utilities',
      description: 'Electricity bill',
    ),
    LedgerTxn(
      id: 't10',
      accountId: 'cbe',
      direction: Direction.debit,
      amountCents: 18000,
      balanceAfterCents: 1245555,
      occurredAt: ago(8, 19, 30),
      counterparty: 'Ride',
      reference: 'FT26329RIDE',
      rawSms:
          'Your Account 1****1234 has been debited with ETB 180.00 to '
          'RIDE TRANSPORT.',
    ),
  ];
}
