import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;

class ConnectivityStateService extends GetxService {
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final Connectivity _connectivity = Connectivity();
  bool _isConnected = true;
  bool _previousResult = true;

  // String get ipAddress => _connectivity.i

  @override
  void onReady() {
    super.onReady();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initConnectivity();
      _connectivitySubscription =
          _connectivity.onConnectivityChanged.listen(_updateState);
    });
  }

  Future<void> initConnectivity() async {
    List<ConnectivityResult> connectivityResult;
    connectivityResult = await _connectivity.checkConnectivity();
    return _updateState(connectivityResult);
  }

  void _updateState(List<ConnectivityResult> result) {
    _isConnected = !result.contains(ConnectivityResult.none);
    if (!(Get.context?.mounted ?? false)) return;
    if (_isConnected) {
      if (_previousResult) return;
      _previousResult = true;
      Get
        ..closeAllSnackbars()
        ..showSnackbar(
          const GetSnackBar(
            title: 'Note',
            message: 'Internet connection has been restored',
            duration: Duration(milliseconds: 1500),
            backgroundColor: Colors.green,
            icon: Icon(
              Icons.check_circle_outline,
              color: Colors.white,
            ),
          ),
        );
    } else {
      _previousResult = false;
      Get.showSnackbar(
        const GetSnackBar(
          title: 'Alert ',
          message: 'Internet connection not found',
          backgroundColor: Colors.red,
          icon: Icon(
            Icons.error_outline,
            color: Colors.white,
          ),
        ),
      );
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
