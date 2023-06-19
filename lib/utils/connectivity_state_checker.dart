import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/utils/helper_functions.dart';

class ConnectionManagerController extends GetxController {
  //0 = No Internet, 1 = WIFI Connected ,2 = Mobile Data Connected.
  var connectionType = 1.obs;

  final Connectivity _connectivity = Connectivity();

  StreamSubscription? _streamSubscription;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getConnectivityType().catchError((ex) => print('error: ${ex}'));
    });

    _streamSubscription =
        _connectivity.onConnectivityChanged.listen(_updateState);
  }

  Future<void> getConnectivityType() async {
    ConnectivityResult connectivityResult = ConnectivityResult.none;
    try {
      connectivityResult = await (_connectivity.checkConnectivity());
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print(e.toString());
      }
    }
    return _updateState(connectivityResult);
  }

  _updateState(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        if (connectionType.value != 1) {
          HelperFunctions.snackBarAlert(
              title: 'Note !!',
              subtitle: 'Internet connection has been restored !!');
        }
        connectionType.value = 1;
        break;
      case ConnectivityResult.mobile:
        if (connectionType.value != 2) {
          HelperFunctions.snackBarAlert(
              title: 'Note !!',
              subtitle: 'Internet connection has been restored !!');
        }
        connectionType.value = 2;
        break;
      case ConnectivityResult.none:
        if (connectionType.value != 0) {
          HelperFunctions.snackBarError(
              title: 'Alert !!', subtitle: 'Internet connection not found !!');
        }
        connectionType.value = 0;
        break;
      default:
        try {
          HelperFunctions.snackBarError(
              title: 'Error', subtitle: 'Failed to get connection type');
        } catch (e) {
          print('error:: ${e}');
        }

        break;
    }
  }

  @override
  void onClose() {
    _streamSubscription?.cancel();
  }
}
