import 'package:flutter/material.dart';

/// App-wide constants: API config, categories, asset paths.
class AppConstants {
  AppConstants._();

  /// Base URL, overridable at build time:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const String cardAssetDir = 'assets/cards/';
  static const String cardBackAsset = 'assets/cards/back.png';
}

/// A reading category with its Thai label and icon.
class TarotCategory {
  final String value; // backend enum: love|career|finance|health
  final String labelTh;
  final IconData icon;

  const TarotCategory(this.value, this.labelTh, this.icon);

  static const List<TarotCategory> all = [
    TarotCategory('love', 'ความรัก', Icons.favorite),
    TarotCategory('career', 'การงาน', Icons.work),
    TarotCategory('finance', 'การเงิน', Icons.savings),
    TarotCategory('health', 'สุขภาพ', Icons.health_and_safety),
  ];

  static String labelFor(String value) =>
      all.firstWhere((c) => c.value == value, orElse: () => all.first).labelTh;
}
