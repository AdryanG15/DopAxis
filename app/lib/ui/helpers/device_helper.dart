import 'package:flutter/material.dart';

class DeviceHelper {
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }

  static bool isPhone(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide < 600;
  }

  static double getResponsiveFontSize(BuildContext context, {
    required double phoneSize,
    required double tabletSize,
  }) {
    return isTablet(context) ? tabletSize : phoneSize;
  }

  static EdgeInsets getResponsivePadding(BuildContext context, {
    required EdgeInsets phonePadding,
    required EdgeInsets tabletPadding,
  }) {
    return isTablet(context) ? tabletPadding : phonePadding;
  }

  static double getResponsiveSize(BuildContext context, {
    required double phoneSize,
    required double tabletSize,
  }) {
    return isTablet(context) ? tabletSize : phoneSize;
  }

  static double getDialogWidth(BuildContext context) {
    return isTablet(context) 
        ? MediaQuery.of(context).size.width * 0.6
        : MediaQuery.of(context).size.width * 0.95;
  }

  static double getDialogHeight(BuildContext context) {
    return isTablet(context)
        ? MediaQuery.of(context).size.height * 0.7
        : MediaQuery.of(context).size.height * 0.85;
  }

  static BorderRadius getResponsiveBorderRadius(BuildContext context, {
    required double phoneRadius,
    required double tabletRadius,
  }) {
    return BorderRadius.circular(isTablet(context) ? tabletRadius : phoneRadius);
  }
} 