import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/firebase_options.dart';
import 'package:tijoree_current_onboard/routes/routes.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:tijoree_current_onboard/utils/connectivity_state_checker.dart';
import 'package:url_strategy/url_strategy.dart';

Future<void> main() async {
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Get.put(ConnectionManagerController());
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
        useMaterial3: false,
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
      initialRoute: Routes.homeRoute,
    );
  }
}
