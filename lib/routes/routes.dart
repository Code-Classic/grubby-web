import 'package:get/get.dart';

import '../bindings/data_binding.dart';
import '../screens/home/main/home_screen.dart';

class Routes {
  static final routes = [
    GetPage(name: '/:q', page: () => Home(), binding: DataBinding()),
  ];
}
