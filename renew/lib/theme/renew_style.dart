import 'package:flutter/material.dart';

class RenewStyle {
  static const Color primaryBlue = Color(0xFF004F9E);
  static const Color greenOK = Color(0xFF28C76F);
  static const Color warning = Color(0xFFFFB020);
  static const Color danger = Color(0xFFE53935);

  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    color: Colors.black87,
  );

  static const TextStyle valueLarge = TextStyle(
    fontSize: 42,
    fontWeight: FontWeight.bold,
    color: primaryBlue,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    color: Colors.black54,
    letterSpacing: 1.2,
  );

  static BoxDecoration card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    boxShadow: [
      BoxShadow(blurRadius: 8, offset: Offset(0, 3), color: Colors.black12),
    ],
  );
}
