import 'package:dio/dio.dart';

import '../models/error_model.dart';
import '../utils/snackbar_alerts.dart';

class TJTransformer<T> extends BackgroundTransformer {
  @override
  JsonDecodeCallback get jsonDecodeCallback {
    return (String responseBody) async {
      final val = await super.jsonDecodeCallback(responseBody);
      if (val is Map<String, dynamic> && val['errorCode'] != null) {
        final error = ErrorModel.fromJson(val);
        if (error.errorCode != 'invalid.jwt.token' &&
            error.errorCode != 'invalid.refresh.token') {
          SnackbarAlerts().snackbarError(subtitle: error.displayError);
        }
        return error;
      }
      return val;
    };
  }
}
