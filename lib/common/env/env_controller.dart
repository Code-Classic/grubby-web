import 'package:flutter/foundation.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:get/get.dart' hide Response;
import '../constant/env_constant.dart';

class EnvController extends GetxService {
  EnvController() {
    switch (FlavorConfig.instance.name) {
      case EnvConstants.dev:
        onFlavor(Flavor.dev);
        break;
      case EnvConstants.stage:
        onFlavor(Flavor.stage);
        break;
      case EnvConstants.preProd:
        onFlavor(Flavor.preProd);
        break;
      case EnvConstants.prod:
        onFlavor(Flavor.prod);
        break;
      default:
        networkUrl = localhostNetworkUrl;
    }

    if (kIsWeb) {
      if (Uri.base.origin.contains('tijoree.money') ||
          Uri.base.origin.contains('tijoree-money')) {
        onFlavor(Flavor.prod);
      } else if (Uri.base.origin.contains('prod')) {
        onFlavor(Flavor.preProd);
      } else if (Uri.base.origin.contains('stage')) {
        onFlavor(Flavor.stage);
      } else if (Uri.base.origin.contains('dev')) {
        onFlavor(Flavor.dev);
      }
    }
  }
  static final EnvController to = Get.find();

  Flavor? flavor;
  bool isTokenBeingRefreshed = false;
  String localhostNetworkUrl = EnvConstants.devBaseUrlDev;

  //! Do not edit This
  // this check the domain on which the project is deployed and sets the network Url accordingly
  late String networkUrl;
  late String s3Url;

  void onFlavor(Flavor flavor) {
    this.flavor = flavor;
    switch (flavor) {
      case Flavor.dev:
        {
          networkUrl = EnvConstants.devBaseUrlDev;
          // s3Url = EnvConstants.devS3BaseUrl;
          break;
        }
      case Flavor.stage:
        {
          networkUrl = EnvConstants.stageBaseUrlDev;
          // s3Url = EnvConstants.stageS3BaseUrl;
          break;
        }
      case Flavor.preProd:
        {
          networkUrl = EnvConstants.preProdBaseUrlDev;
          // s3Url = EnvConstants.preProdS3BaseUrl;
          break;
        }
      case Flavor.prod:
        {
          networkUrl = EnvConstants.prodBaseUrlDev;
          // s3Url = EnvConstants.prodS3BaseUrl;
          break;
        }
    }
  }
}

enum Flavor {
  dev,
  stage,
  preProd,
  prod,
}
