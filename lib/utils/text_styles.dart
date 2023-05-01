import 'package:flutter/material.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';

class TextStyles {
  static const TextStyle mainTitle = TextStyle(
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    fontSize: 36,
    color: ColorUtils.primaryColor,
  );

  static const TextStyle mainVariantTitle = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 24,
    color: ColorUtils.primaryColor,
  );

  static const TextStyle successSubTitle = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: ColorUtils.successIconColor,
  );

  static const TextStyle warningSubTitle = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: ColorUtils.warningColor,
  );

  static const TextStyle subTitle = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: ColorUtils.blackColor,
  );

  static const TextStyle mutedHeader = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: ColorUtils.mutedPrimaryColor,
  );

  static const TextStyle textfieldHeader = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: ColorUtils.textfieldColor,
  );

  static const TextStyle textfieldContent = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: ColorUtils.blackColor,
  );

  static const TextStyle textFieldHint = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    letterSpacing: 3,
    color: ColorUtils.textfieldHintColor,
  );

  static const TextStyle warningTextStyle = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: ColorUtils.warningColor,
  );
}
