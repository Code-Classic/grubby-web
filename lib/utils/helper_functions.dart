import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:tijoree_current_onboard/utils/app_color_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class HelperFunctions {
  static DateTime toDateTime(String? date, {DateFormat? dateFormat}) {
    String newDate = date ?? toStringDateDash(date: DateTime.now());

    final DateFormat selectedDateFormat = dateFormat ?? DateFormat.yMMMEd();

    return selectedDateFormat.parse(newDate);
  }

  static String toStringDateDash(
      {@required dynamic date, DateFormat? dateFormat}) {
    final DateFormat selectedDateFormat = dateFormat ?? DateFormat.yMMMEd();

    return selectedDateFormat
        .format(date is! DateTime ? DateTime.parse(date) : date);
  }

  static String toStringDayMonth(
      {@required dynamic date,
      final bool isWithYear = false,
      final bool isFullMonthName = false}) {
    final DateTime formattedDate =
        date is String ? DateTime.tryParse(date) : date;

    final month = isFullMonthName
        ? DateFormat.EEEE().format(formattedDate)
        : DateFormat.MMMM().format(formattedDate);

    final year = "'${DateFormat('yy').format(formattedDate)}";

    return isWithYear
        ? "${formattedDate.day} $month $year"
        : "${formattedDate.day} $month";
  }

  static String toTime({@required dynamic date}) {
    final formattedDateTime = date is String ? DateTime.tryParse(date) : date;

    final time = DateFormat.jm().format(formattedDateTime);
    return time;
  }

  static void snackBarError({required String title, required String subtitle}) {
    // Get.snackbar(title, subtitle,
    //     backgroundColor: AppColorUtils.darkRed,
    //     colorText: AppColorUtils.whiteColor,
    //
    // );
    Get.snackbar(title, subtitle,
        // icon: Icon(Icons.error, color: AppColorUtils.mediumRed),
        leftBarIndicatorColor: AppColorUtils.mediumRed,
        // instantInit: false,
              snackPosition: SnackPosition.top,

        backgroundColor: AppColorUtils.whiteColor,
        borderRadius: 20,
        margin: const EdgeInsets.all(15),
        colorText: AppColorUtils.paymentModeTextColor,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
        maxWidth: 250,
        reverseAnimationCurve: Curves.easeInOut);
  }

  static void snackBarAlert({required String title, required String subtitle}) {
    Get.snackbar(title, subtitle,
        // instantInit: false,
              snackPosition: SnackPosition.top,

        backgroundColor: AppColorUtils.whiteColor,
        leftBarIndicatorColor: AppColorUtils.blueColor,
        maxWidth: 250,
        colorText: AppColorUtils.paymentModeTextColor,
        borderRadius: 20,
        margin: const EdgeInsets.all(15),
        duration: const Duration(seconds: 4),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
        reverseAnimationCurve: Curves.easeInOut);

    // Get.defaultDialog(
    //   title: "",
    //   content: SizedBox(
    //     width: Get.width*0.4,
    //     height: Get.height*0.3,
    //     child: Column(
    //       children: [
    //         Icon(Icons.check_circle,size: 80,color: AppColorUtils.greenColor,),
    //         SizedBox(height: 20,),
    //         Text(title,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600),),
    //         SizedBox(height: 10,),
    //         Text(subtitle,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400),),
    //         SizedBox(height: 20,),
    //         ColouredButton(text: "Ok", onPressed: (){
    //           Get.back();
    //         },
    //         )
    //       ],
    //     ),
    //   ),
    // );
  }

  static String decodeErrorMessage(Map<String, dynamic> response) {
    String errorMessage = "";
    print("Printing response $response");
    print("Error user message is ${response.containsKey('errorUserMsg')}");
    if (response.containsKey("errors") && response['errors'].isNotEmpty) {
      List errors = response['errors'];
      for (var element in errors) {
        errorMessage = "${errorMessage + element['message']}\n";
      }
    } else if (response.containsKey('errorUserMsg')) {
      errorMessage = response['errorUserMsg'];
    } else {
      errorMessage = "Failed to get error message";
    }

    if (errorMessage.isEmpty) {
      errorMessage = "Failed to get error message";
    }
    return errorMessage.trim();
  }

  static String toRupeeCurrencyFormat(double amount, {isDecimal = true}) {
    if (amount == null) return '₹ 0';
    var format = NumberFormat.currency(
      name: "INR",
      locale: 'en_IN',
      decimalDigits: isDecimal ? 2 : 0,
      symbol: '₹',
    );

    return format.format(amount);
  }

  static String getDoubleDecimalFormat(double amount) {
    // get only the decimal part of a number
    final decimalPart = amount - amount.truncateToDouble();
    // get the decimal part as a string
    final decimalPartString = decimalPart.toStringAsFixed(2);

    return decimalPartString.substring(2);
  }

  static Future<void> openTermsAndConditions() async {
    final url = Uri.parse('https://www.tijoree.money/terms-conditions');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }
}
