import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/firebase_options.dart';
import 'package:tijoree_current_onboard/my_app.dart';
import 'package:tijoree_current_onboard/utils/connectivity_state_checker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Get.put(ConnectivityStateService());
  runApp(const MyApp());
}


