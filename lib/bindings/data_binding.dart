import 'package:get/get.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';

import '../common/env/env_controller.dart';
import '../network/api_helper.dart';
import '../network/api_helper_impl.dart';

class DataBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut<ApiHelper>(ApiHelperImpl.new);
    Get.put(EnvController());
  }
}
