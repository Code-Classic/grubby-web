import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

import '../utils/snackbar_alerts.dart';
part 'error_model.g.dart';

@JsonSerializable()
class ErrorModel {
  ErrorModel({
    required this.errorCode,
    this.errorUserMsg,
    this.step,
    this.referenceId,
    this.traceId,
    this.error,
    this.errors,
  }) : displayError = errors != null && errors.isNotEmpty
      ? errors.map((e) => '• ${e.message}').toList().join('\n')
      : errorUserMsg ?? error ?? errorCode;

  factory ErrorModel.fromJson(dynamic json) =>
      _$ErrorModelFromJson(json as Map<String, dynamic>);
  final String? errorUserMsg;
  final String? step;
  final String? referenceId;
  final String? traceId;
  final String errorCode;
  final String? error;
  final List<ErrorsDescriptionModel>? errors;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String displayError;

  Map<String, dynamic> toJson() => _$ErrorModelToJson(this);

  void snackbarAlert() => SnackbarAlerts().snackbarError(
    title: 'Error',
    subtitle: displayError,
  );

  static void catchError(dynamic e, {String? from}) {
    try {
      final error = ErrorModel.fromJson(e);
      SnackbarAlerts().snackbarError(subtitle: error.displayError);
    } catch (et) {
      if (kDebugMode) print('$from:: $et');
    }
  }

  @override
  String toString() {
    return toJson().toString();
  }
}

@JsonSerializable()
class ErrorsDescriptionModel {
  const ErrorsDescriptionModel({
    required this.code,
    required this.message,
  });

  factory ErrorsDescriptionModel.fromJson(Map<String, dynamic> json) =>
      _$ErrorsDescriptionModelFromJson(json);
  final String code;
  final String message;

  Map<String, dynamic> toJson() => _$ErrorsDescriptionModelToJson(this);

  @override
  String toString() => toJson().toString();
}
