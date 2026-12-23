// Material moves to material_ui in its own change, since that affects host apps.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class SecureContentPolicy {
  const SecureContentPolicy({
    this.requireBiometricOnResume = false,
    this.biometricReason = 'Authenticate to continue',
    this.inactivityTimeout,
    this.enableIntegrityChecks = false,
    this.hardBlockOnIntegrityRisk = false,
    this.enableRiskWatermark = true,
    this.watermarkText = 'Sensitive',
    this.watermarkStyle,
  });

  final bool requireBiometricOnResume;
  final String biometricReason;
  final Duration? inactivityTimeout;
  final bool enableIntegrityChecks;
  final bool hardBlockOnIntegrityRisk;
  final bool enableRiskWatermark;
  final String watermarkText;
  final TextStyle? watermarkStyle;
}
