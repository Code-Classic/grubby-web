import 'package:get/get.dart';

import '../bindings/data_binding.dart';
import '../screens/home/home_screen.dart';

class Routes {
  static const homeRoute = '/';

  static final routes = [
    GetPage(name: '/', page: () => Home(), binding: DataBinding()),
  ];
}
