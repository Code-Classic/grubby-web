import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/utils/helper_functions.dart';

class ConnectionManagerController extends GetxController {
  final Connectivity _connectivity = Connectivity();

  late StreamSubscription _streamSubscription;

  ConnectivityResult _connectivityResult = ConnectivityResult.wifi;

  @override
  onReady() {
    super.onReady();
    getConnectivityType();
    _streamSubscription =
        _connectivity.onConnectivityChanged.listen(_updateState);
  }

  Future<void> getConnectivityType() async {
    ConnectivityResult? connectivityResult;
    try {
      connectivityResult = await (_connectivity.checkConnectivity());
    } on PlatformException catch (e) {}
    return _updateState(connectivityResult!);
  }

  _updateState(ConnectivityResult result) {
    if (result != _connectivityResult) {
      _connectivityResult = result;
      if (_connectivityResult == ConnectivityResult.mobile ||
          _connectivityResult == ConnectivityResult.wifi) {
        HelperFunctions.snackBarAlert(
            title: 'Note ', subtitle: 'Internet connection has been restored ');
      } else if (_connectivityResult == ConnectivityResult.none) {
        HelperFunctions.snackBarError(
            title: 'Alert ', subtitle: 'Internet connection not found ');
      } else {
        HelperFunctions.snackBarError(
            title: 'Error', subtitle: 'Failed to get connection type');
      }
    }
  }

  @override
  void onClose() {
    _streamSubscription.cancel();
  }
}
