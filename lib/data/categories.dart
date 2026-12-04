import 'package:flutter/material.dart';

import '../models/models.dart';

const categories = <Category>[
  Category('Food', Icons.restaurant),
  Category('Groceries', Icons.shopping_basket),
  Category('Transport', Icons.directions_car),
  Category('Rent', Icons.home),
  Category('Utilities', Icons.bolt),
  Category('Airtime', Icons.phone_android),
  Category('Family', Icons.favorite),
  Category('Health', Icons.local_hospital),
  Category('Shopping', Icons.shopping_bag),
  Category('Fees', Icons.receipt_long),
  Category('Other', Icons.more_horiz),
  Category('Salary', Icons.work, isIncome: true),
  Category('Income', Icons.savings, isIncome: true),
];

Category? categoryByName(String? name) {
  if (name == null) return null;
  for (final c in categories) {
    if (c.name == name) return c;
  }
  return null;
}
