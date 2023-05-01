import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/color_utils.dart';

class FormCard extends Container {
  final double screenWidth;
  FormCard({
    super.key,
    super.child,
    super.alignment,
    super.clipBehavior,
    super.constraints,
    super.foregroundDecoration,
    super.height,
    super.margin,
    super.transform,
    super.transformAlignment,
    super.width,
    this.screenWidth = 350,
  }) : super(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(color: ColorUtils.cardShadowColor, blurRadius: 20)
              ],
              borderRadius: BorderRadius.circular(10),
              color: ColorUtils.cardBackgroundColor,
            ),
            padding: EdgeInsets.symmetric(
                vertical: 20, horizontal: screenWidth <= 500 ? 20 : 60));
}
