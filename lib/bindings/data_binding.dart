import 'package:get/get.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';

class DataBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
  }
}
