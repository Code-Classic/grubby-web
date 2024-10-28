import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/common/constant/env_constant.dart';
import 'package:tijoree_current_onboard/firebase_options.dart';
import 'package:tijoree_current_onboard/my_app.dart';
import 'package:tijoree_current_onboard/utils/connectivity_state_checker.dart';
import 'package:url_strategy/url_strategy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FlavorConfig(
    name: EnvConstants.dev,
    color: Colors.orangeAccent,
  );
  Get.put(ConnectivityStateService());
  runApp(const MyApp());  
}


