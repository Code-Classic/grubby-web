// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************


ErrorModel _$ErrorModelFromJson(Map<String, dynamic> json) => ErrorModel(
  errorCode: json['errorCode'] as String,
  errorUserMsg: json['errorUserMsg'] as String?,
  step: json['step'] as String?,
  referenceId: json['referenceId'] as String?,
  traceId: json['traceId'] as String?,
  error: json['error'] as String?,
  errors: (json['errors'] as List<dynamic>?)
      ?.map(
          (e) => ErrorsDescriptionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ErrorModelToJson(ErrorModel instance) =>
    <String, dynamic>{
      'errorUserMsg': instance.errorUserMsg,
      'step': instance.step,
      'referenceId': instance.referenceId,
      'traceId': instance.traceId,
      'errorCode': instance.errorCode,
      'error': instance.error,
      'errors': instance.errors,
    };

ErrorsDescriptionModel _$ErrorsDescriptionModelFromJson(
    Map<String, dynamic> json) =>
    ErrorsDescriptionModel(
      code: json['code'] as String,
      message: json['message'] as String,
    );

Map<String, dynamic> _$ErrorsDescriptionModelToJson(
    ErrorsDescriptionModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
    };
