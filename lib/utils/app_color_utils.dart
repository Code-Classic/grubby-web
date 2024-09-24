import 'package:flutter/material.dart';

class AppColorUtils {
  static const Color purpleColor = Color(0xff7161EF);
  static const Color blackColor = Color(0xff222222);
  static const Color selectedSidebarItemColor = Color(0xffFBFBFB);
  static const Color sidebarItemColor = Color(0xff696969);
  static const Color whiteColor = Color(0xffffffff);
  static const Color paymentModeTextColor = Color(0xff222222);
  static const Color titleTextColor = Color(0xff072654);
  static const Color badgeColor = Color(0xffFFBD00);
  static const Color extraLightGrayColor = Color(0xffE8E8E8);
  static const Color lightGrayColor = Color.fromARGB(255, 207, 207, 207);
  static const Color greyColor = Color(0xffBEBEBE);
  static const Color greyDark = Color(0xff292D32);

  static const Color darkBluePurple = Color(0xff130F26);

  static const Color foundationWhite400 = Color(0xff8E98A8);
  static const Color foundationWhite600 = Color(0xffE4E4E4);
  static const Color foundationWhite900 = Color(0xff696969);
  static const Color kTableBorderColor = Color(0xffF1F1F1);

  static const Color purpleDark = Color(0xff290064);
  static const Color purpleLight = Color(0xff8133F1);
  static const Color mediumGreen = Color(0xff0FB269);
  static const Color greenColor = Color(0xff38B000);

  static const Color mediumRed = Color(0xffF82B00);
  static const Color darkRed = Color(0xffAC2A0E);

  static const Color mediumGrey = Color(0xff455A64);

  static const Color extraLightBlue = Color.fromRGBO(175, 201, 255, 0.12);
  static const Color extraLightBlueGrey = Color(0xffF4F6FE);
  static const Color lightBlueGrey = Color(0xff4B94ED);

  static const Color foundationBlue400 = Color(0xff8D81F2);

  static const Color skyBlue = Color(0xff0093E5);
  static const Color successColor = Color(0xff0FB21F);
  static const Color successSecondaryColor = Color(0xff5EC394);

  static const Color darkBlue = Color(0xff6200EE);
  static const Color lightBlue = Color.fromRGBO(175, 201, 255, 0.12);
  static const Color backGroundColor = const Color(0xffF5F5F5);
  static Color textColor = const Color(0xff1d1d1d);
  static const Color subTextColor = Color(0xff525A76);
  static Color headingTextColor = const Color(0xff072654).withOpacity(0.9);
  static Color textFieldTextColor = const Color(0xff072654).withOpacity(0.5);
  static Color textFieldBGColor = const Color(0xffF8F8FB);
  static Color textFieldBorderColor = const Color(0xffE9EBF8);
  static const Color blueColor = Color(0xff0B72E7);
  static Color blueGrey = const Color.fromRGBO(142, 152, 168, 1);
  static const Color borderColor = Color.fromRGBO(0, 0, 0, 0.06);
  static const Color borderShadow = Color.fromRGBO(0, 0, 0, 0.08);
  static const Color borderShadowColouredButton = Color.fromRGBO(0, 0, 0, 0.25);
  static const Color dividerColor =
      Color(0xffBCBCBC); // currently used in calendar divider
  static const Color lightRedColor = Color(0xffFFDDD6);
  static const Color tileBackgroundColor = Color(0xffF8F9FF);
  // static const Color tableHeaderColor = Color.fromRGBO(233, 235, 248, 0.7);
  static final Color tableHeaderColor = Colors.deepPurple[50]!;
  static const Color stepperEnableColor = Color(0xff712EFF);
  static const Color stepperDisableColor = Color(0xffEFE6FD);
  static const Color stepperTextColor = Color(0xff424242);

  static const Color subTitleColor = Color(0xff8E98A8);
  static const Color textFieldLabelBorderColor = Color(0xff8E98A8);
  static const Color textFieldLabelBgColor = Color(0xffFDFDFD);
  static const Color clearTextColor = Color(0xff0B72E7);
  static const Color lightTextColor = Color(0xff818597);

  static const Color signInButtonColor = Color(0xff5E0A96);

  static const Color kFoundationPurple700 = Color(0xff4600A9);

  static const Color purpleButtonColor = Color.fromARGB(255, 77, 14, 117);
  static Color lightGreyColor = const Color(0xff8E98A8);
  static Color lightPurpleColor = const Color(0xffF1EFFD);
  static const Color radioButtonTextColor = Color(0xff222222);
  static const Color greyBorderColor = Color(0xff818597);
  static const Color dropdownBorderColor = Color(0xffE9EBF8);
  static final Color dropdownBgColor = Color(0xffF8F8FB);
  // static final Color dropdownBgColor = Colors.purple[50];
  static const Color charLimit = Color(0xff525A76);
  static const Color purpleGradientFirst = Color(0xff7E1DBF);

  static const Color purpleGradientSecond = Color(0xff5E0A96);
  static const Color teamMembersTileColor = Color(0xffFAFAFF);

  static const Color foundationPurple300 = Color(0xff9654F4);
  static const Color foundationWhite700 = Color(0xffB2B2B2);

  static const Color subTextPrimaryColor = Color(0xff663399);

  static const purpleLinearGradient = LinearGradient(
    colors: [
      Color(0xff7E1DBF),
      Color(0xff5E0A96),
    ],
  );

  static const redLinearGradient =
      LinearGradient(colors: [Color(0xffF82B00), Color(0xffCF2C09)]);

  static List<Color> graphGreyColor = [
    const Color(0xff8E98A8).withOpacity(0.31),
    const Color(0xff8E98A8).withOpacity(0.03),
  ];

  static LinearGradient debitCardGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [
        0.4,
        0.6,
        1
      ],
      colors: [
        purpleColor,
        purpleColor.withOpacity(0.7),
        purpleColor,
      ]);
  static const LinearGradient accountCardGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: [
        0.4,
        0.6,
        1
      ],
      colors: [
        purpleGradientFirst,
        // Color.fromRGBO(85, 68, 211, 0.9),
        Color.fromRGBO(85, 68, 211, 0.61),
        purpleGradientSecond,
        // Color.fromRGBO(85, 68, 211, 0.9),
      ]);
  static const LinearGradient creditCardGradient = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      stops: [
        0.2,
        0.5,
        0.8,
        1
      ],
      colors: [
        Color.fromARGB(227, 19, 90, 79),
        Color.fromARGB(226, 3, 66, 57),
        Color.fromARGB(226, 24, 132, 116),
        Color.fromARGB(226, 36, 211, 185),
      ]);

  static const Color circleAvatarGreyColor = Color(0xffF8F8F8);
}
