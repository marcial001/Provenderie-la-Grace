import 'package:flutter/material.dart';

/// Payment methods offered at checkout.
enum PaymentMethod {
  mtnMomo('MTN MoMo', Icons.phone_android),
  orangeMoney('Orange Money', Icons.phone_iphone),
  cash('Cash', Icons.payments_outlined),
  bankTransfer('Bank Transfer', Icons.account_balance_outlined);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;
}
