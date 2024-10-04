import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/firebase_options.dart';
import 'package:tijoree_current_onboard/my_app.dart';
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


