import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/routes/routes.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Kyc OnBoarding',
      debugShowCheckedModeBanner: false,
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      theme: ThemeData(
        useMaterial3: false,
        primarySwatch: Colors.purple,
        fontFamily: "Spotify",
        scaffoldBackgroundColor: ColorUtils.backGroundColor,
      ),
      getPages: Routes.routes,
      initialRoute: Routes.homeRoute,
    );
  }
}