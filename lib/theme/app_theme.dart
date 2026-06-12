import 'package:flutter/material.dart';

//colors
class AppColors {
  static const Color primary = Color(0xFF2563EB);

  static const Color primaryDark = Color(0xFF155DFC);

  static const Color surface = Color(0xFFFFFFFF);

  static const Color background = Color(0xFFF3F4F6);

  static const Color textDark = Color(0xFF111827);

  static const Color textGrey = Color(0xFF6B7280);

  static const Color income = Color(0xFF22C55E);

  static const Color expense = Color(0xFFEF4444);

  static const Color inputFill = Color(0xFFF9FAFB);

  static const Color inputBorder = Color(0xFFE5E7EB);
}

class AppTextStyles {
  //Home screen welcome back student
  static const TextStyle heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700, // Bold in Figma = w700
    color: Color.fromARGB(255, 255, 255, 255),
  );

  //total money
  static const TextStyle balance = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800, // Extra bold
    color: Colors.white,
  );

  //Welcome
  static const TextStyle loginTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
  );

  //sign in to your NUSave account login page
  static const TextStyle subtitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textGrey,
  );
  static const TextStyle expense = TextStyle(
    color: Color(0xFF0A0A0A),
    fontSize: 18,
    fontWeight: FontWeight.w700,
    fontFamily: 'Inter',
    height:1.56,
  );
  //small labels "email", "password", etc
  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textGrey,
  );

  //transaction names "UTown starbucks", "part-time salary", etc
  static const TextStyle transactionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );
}

class AppSizes {
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;

  static const double radiusCard = 14.0;
  static const double radiusButton = 10.0;
  static const double radiusIcon = 12.0;
}
