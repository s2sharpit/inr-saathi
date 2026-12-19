import 'package:flutter/services.dart';

/// Rejects any edit that would make the text stop matching [pattern].
/// The pattern must match every intermediate state while typing (e.g. "2.").
class _PatternFormatter extends TextInputFormatter {
  _PatternFormatter(this.pattern);
  final RegExp pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => pattern.hasMatch(newValue.text) ? newValue : oldValue;
}

/// INR value: up to 2 digits, optionally a decimal point (or comma) and one
/// decimal place, e.g. "2", "2.", "2.5", "10.0". Letters can't be typed.
final inrValueFormatters = <TextInputFormatter>[
  _PatternFormatter(RegExp(r'^\d{0,2}([.,]\d?)?$')),
];

/// Indian mobile number: digits only, at most 10.
final mobileNumberFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// A valid Indian mobile number: 10 digits starting with 6, 7, 8 or 9.
bool isValidIndianMobile(String s) => RegExp(r'^[6-9]\d{9}$').hasMatch(s);
