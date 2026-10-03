import 'package:flutter/material.dart';

/// Payment methods offered at checkout.
///
/// The wireframe settles payment with three options; earlier drafts of the app
/// split mobile money into separate MTN and Orange entries, which the design
/// merges into a single "Mobile" choice.
enum PaymentMethod {
  cash('Cash', 'Physical cash', Icons.payments_outlined),
  mobileMoney('Mobile (MTN/Orange)', 'Mobile money', Icons.smartphone),
  credit('Credit / Debt', 'Customer account', Icons.credit_card);

  const PaymentMethod(this.label, this.description, this.icon);

  /// Label shown under the icon on the payment selector.
  final String label;

  /// Supporting text used where there is room for a second line.
  final String description;

  /// Icon drawn above the label.
  final IconData icon;
}
