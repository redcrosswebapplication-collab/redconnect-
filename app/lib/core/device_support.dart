import 'package:flutter/widgets.dart';

bool supportsAndroidDevices({
  required bool isWeb,
  required TargetPlatform platform,
  required Size screenSize,
  bool allowWebPreview = false,
}) {
  final isAndroid = !isWeb && platform == TargetPlatform.android;
  final isNarrowWebPreview =
      isWeb && allowWebPreview && screenSize.shortestSide < 600;
  return screenSize.shortestSide > 0 &&
      (isAndroid || isNarrowWebPreview);
}
