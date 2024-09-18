import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;

import 'app_color_utils.dart';

class SnackbarAlerts {
  factory SnackbarAlerts() => _singleton;
  SnackbarAlerts._internal();
  static final SnackbarAlerts _singleton = SnackbarAlerts._internal();

  int lastSnackTime = DateTime.now().millisecondsSinceEpoch;

  Future<void> snackbarError({String? title, String? subtitle}) async {
    if (DateTime.now().millisecondsSinceEpoch - lastSnackTime < 4000) return;
    lastSnackTime = DateTime.now().millisecondsSinceEpoch;
    Get.snackbar(
      title ?? 'Error',
      subtitle ?? '',
      instantInit: false,
      animationDuration: const Duration(milliseconds: 100),
      leftBarIndicatorColor: Colors.red,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColorUtils.whiteColor,
      borderRadius: 6,
      margin: const EdgeInsets.all(15),
      colorText: AppColorUtils.blackColor,
      duration: const Duration(seconds: 4),
      isDismissible: true,
      boxShadows: [
        BoxShadow(
          color: AppColorUtils.blackColor.withOpacity(0.2),
          blurRadius: 25,
          spreadRadius: 1,
        ),
      ],
      messageText: Text(
        subtitle ?? '',
        textAlign: TextAlign.justify,
        maxLines: 5,
        overflow: TextOverflow.ellipsis,
      ),
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOut,
      maxWidth: 410,
      reverseAnimationCurve: Curves.easeInOut,
    );
  }

  void snackbarAlert({required String title, String? subtitle}) {
    if (DateTime.now().millisecondsSinceEpoch - lastSnackTime < 4000) return;
    lastSnackTime = DateTime.now().millisecondsSinceEpoch;
    Get.snackbar(
      title,
      subtitle ?? '',
      instantInit: false,
      animationDuration: const Duration(milliseconds: 300),
      leftBarIndicatorColor: AppColorUtils.kFoundationPurple700,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColorUtils.whiteColor,
      borderRadius: 6,
      margin: const EdgeInsets.all(15),
      colorText: AppColorUtils.blackColor,
      duration: const Duration(seconds: 4),
      isDismissible: true,
      boxShadows: [
        BoxShadow(
          color: AppColorUtils.blackColor.withOpacity(0.2),
          blurRadius: 25,
          spreadRadius: 1,
        ),
      ],
      messageText: Text(
        subtitle ?? '',
        // textAlign: TextAlign.justify,
        maxLines: 5,
        overflow: TextOverflow.ellipsis,
      ),
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOut,
      maxWidth: 410,
      reverseAnimationCurve: Curves.easeInOut,
    );
  }
}
