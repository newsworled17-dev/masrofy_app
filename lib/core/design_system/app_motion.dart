import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 220);
  static const emphasis = Duration(milliseconds: 1200);
  static const standardCurve = Curves.easeOut;
  static const emphasisCurve = Curves.easeInOut;
  static const voiceScaleMin = 1.0;
  static const voiceScaleMax = 1.06;
}
