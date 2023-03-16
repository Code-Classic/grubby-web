import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/routes/routes.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:url_strategy/url_strategy.dart';

void main() {
  setPathUrlStrategy();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Tijoree Current Account OnBoarding',
      debugShowCheckedModeBanner: false,
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      theme: ThemeData(
        primarySwatch: Colors.purple,
        fontFamily: "Spotify",
        scaffoldBackgroundColor: ColorUtils.backGroundColor,
        // appBarTheme: const AppBarTheme(
        //   backgroundColor: ColorUtils.whiteColor,
        //   elevation: 0.0,
        //   titleSpacing: 8.0,
        //   iconTheme: IconThemeData(
        //     color: ColorUtils.blackColor,
        //     size: 28,
        //   ),
        // ),
      ),
      getPages: Routes.routes,
      initialRoute: '/onboard',
    );
  }
}
