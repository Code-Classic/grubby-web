import 'package:get/get.dart';

import '../bindings/data_binding.dart';
import '../screens/home/home_screen.dart';

class Routes {
  static final routes = [
    GetPage(name: '/onboard', page: () => Home(), binding: DataBinding()),
  ];
}
