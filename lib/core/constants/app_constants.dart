import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  /// Toggle to show/use country code selector across all phone inputs.
  /// - `true`: displays country code dropdown (default `+91`) and prepends code (`+917458086472`).
  /// - `false`: hides country code dropdown everywhere and submits plain phone number without country code.
  static const bool showCountryCode = false;

  /// Automatically `true` in debug builds and `false` in release builds.
  /// Controls whether API `debug_otp` is shown at the top of the OTP screen for easy filling.
  static const bool showDebugOtp = kDebugMode;
}
