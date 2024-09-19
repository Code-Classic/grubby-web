// ignore_for_file: prefer_single_quotes

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:tijoree_current_onboard/network/TJ_Transformer.dart';

import 'package:tijoree_current_onboard/utils/snackbar_alerts.dart' as snack;

import '../common/env/env_controller.dart';
import '../models/error_model.dart';
import 'api_helper.dart';
import 'package:http_parser/http_parser.dart';

class ApiHelperImpl with ApiHelper {
  factory ApiHelperImpl() => _singleton;
  ApiHelperImpl._internal() {
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: true,
      requestHeader: false,
      responseHeader: false,
      request: false,
    ));
    //dio.interceptors.add(AuthInterceptor(dio, cancelToken));
  }
  static final ApiHelperImpl _singleton = ApiHelperImpl._internal();

  final _snackBar = snack.SnackbarAlerts();

  static BaseOptions options = BaseOptions(
    baseUrl: EnvController.to.networkUrl,
    // connectTimeout: EnvConstants.timeout,
    // receiveTimeout: EnvConstants.timeout,
    contentType: Headers.jsonContentType,
  );

  final dio = Dio(options)..transformer = TJTransformer();
  CancelToken cancelToken = CancelToken();

  @override
  Future<Response> apiGet(
      String endPoint, {
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
      }) async {
    final response = await dio.get(
      servicePath + endPoint,
      // headers: headers,
      options: Options(headers: headers),
      queryParameters: query,
      //cancelToken: cancelToken,
    );
    if (response.statusCode == 200) {
      return response;
    } else if (response.statusCode == 500) {
      final error = response.data;
      if (error is ErrorModel) {
        unawaited(
          _snackBar.snackbarError(
            title: 'Error',
            subtitle: error.displayError,
          ),
        );
        throw error;
      } else {
        throw response;
      }
    }
    print('Error details3 ::');
    final error = response.data;
    if (error is ErrorModel) {
      unawaited(
        _snackBar.snackbarError(
          title: 'Error',
          subtitle: error.displayError,
        ),
      );
      throw error;
    } else {
      throw response;
    }
  }

  @override
  Future<Response> apiPost(
      String endPoint,
      dynamic body, {
        String? contentType,
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
        dynamic Function(int p1, int p2)? uploadProgress,
      }) async {
    final response = await dio.post(
      servicePath + endPoint,
      data: body,
      options: Options(
        headers: headers,
        contentType: contentType,
      ),
      onSendProgress: uploadProgress,
      queryParameters: query,
      cancelToken: cancelToken,
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 202 ||
        response.statusCode == 204) {
      return response;
    } else if (response.statusCode == 500) {
      final error = response.data;
      if (error is ErrorModel) {
        unawaited(
          _snackBar.snackbarError(
            title: 'Error',
            subtitle: error.displayError,
          ),
        );
        throw error;
      } else {
        throw response;
      }
    }
    final error = response.data;
    if (error is ErrorModel) {
      unawaited(
        _snackBar.snackbarError(
          title: 'Error',
          subtitle: error.displayError,
        ),
      );
      throw error;
    } else {
      throw response;
    }
  }

  @override
  Future<Response> apiPut(
      String endPoint, {
        dynamic body,
        String? contentType,
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
        dynamic Function(dynamic p1)? decoder,
        Function(double p1)? uploadProgress,
      }) async {
    final response = await dio
        .put(
      servicePath + endPoint,
      data: body,
      options: Options(
        headers: headers,
        contentType: contentType,
      ),
      queryParameters: query,
    )
        .catchError((e) {
      throw e as Object;
    });

    if (response.statusCode == 200) {
      return response;
    } else if (response.statusCode == 500) {
      final error = response.data;
      if (error is ErrorModel) {
        unawaited(
          _snackBar.snackbarError(
            title: 'Error',
            subtitle: error.displayError,
          ),
        );
        throw error;
      } else {
        throw response;
      }
    }
    final error = response.data;
    if (error is ErrorModel) {
      unawaited(
        _snackBar.snackbarError(
          title: 'Error',
          subtitle: error.displayError,
        ),
      );
      throw error;
    } else {
      throw response;
    }
  }

  @override
  Future<Response> apiUpload(
      String endPoint,
      fileToUpload,
      String fileName, [
        Map<String, dynamic>? fields,
        dynamic Function(int p0, int p1)? uploadProgress,
        String servicePath = 'utility-mail/',
      ]) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        fileToUpload,
        filename: fileName,
        contentType: MediaType.parse(lookupMimeType(fileName)!),
      ),
      if (fields != null) ...fields,
    });

    final response = await dio.post(
      servicePath + endPoint,
      data: form,
      onSendProgress: uploadProgress,
      cancelToken: cancelToken,
    );
    if (response.statusCode == 200) {
      return response;
    } else if (response.statusCode == 503) {
      //showUnderMaintenance();
    } else if (response.statusCode == 400) {
      return response;
      //controller.doLogout();
    }
    throw response;
  }

  // @override
  // Future<Response> apiDownload(
  //     String endPoint, {
  //       String? fileName,
  //       String servicePath = 'ccc/',
  //       bool isGetCall = true,
  //       Map<String, dynamic>? body,
  //       List<dynamic>? altBody,
  //       String? stringBody,
  //       String? fileType,
  //     }) async {
  //   final res = isGetCall
  //       ? await dio.get(servicePath + endPoint,
  //       options: Options(
  //           responseType: ResponseType.bytes,
  //           contentType: (body ?? altBody ?? stringBody) == null
  //               ? 'application/octet-stream'
  //               : Headers.jsonContentType))
  //       : (body ?? altBody ?? stringBody) == null
  //       ? await dio.post(servicePath + endPoint,
  //       options: Options(
  //           responseType: ResponseType.bytes,
  //           contentType: (body ?? altBody ?? stringBody) == null
  //               ? 'application/octet-stream'
  //               : Headers.jsonContentType))
  //       : await dio.post(
  //     servicePath + endPoint,
  //     options: Options(
  //       responseType: ResponseType.bytes,
  //       contentType: (body ?? altBody ?? stringBody) == null
  //           ? 'application/octet-stream'
  //           : Headers.jsonContentType,
  //     ),
  //     data: jsonEncode(body ?? altBody ?? stringBody),
  //   );
  //
  //   if (res.statusCode == 200) {
  //     // await FileSaver.saveFile(name: fileName!, bytes: res.bodyBytes);
  //
  //     print('response runtime type::  ${res.data.runtimeType}');
  //     await HelperFunctions.saveFile(
  //       res.data,
  //       fileName ?? 'name not found',
  //       lookupMimeType(fileName ?? '')!,
  //     );
  //   }
  //   return res;
  // }

  // @override
  // Future<Response> apiPostDownload(
  //     String endPoint, {
  //       String servicePath = 'ccc/',
  //       dynamic body,
  //       required String fileName,
  //       void Function(int, int)? downloadProgress,
  //     }) async {
  //   final res = await dio.post(
  //     servicePath + endPoint,
  //     data: body,
  //     onReceiveProgress: downloadProgress,
  //     options: Options(responseType: ResponseType.bytes),
  //   );
  //
  //   if (res.statusCode == 200) {
  //     await FileSaver().saveFile(name: fileName, bytes: res.data);
  //   }
  //   return res;
  // }

  @override
  Future<Response> apiDelete(
      String endPoint, {
        Map<String, String>? headers,
        dynamic body,
        String servicePath = 'ccc/',
        Map<String, dynamic>? query,
        dynamic Function(dynamic p1)? decoder,
      }) async {
    final response = await dio.delete(
      servicePath + endPoint,
      data: body,
      options: Options(
        headers: headers,
        contentType: 'application/json'
      ),
      queryParameters: query,
      cancelToken: cancelToken,
    );

    if (response.statusCode == 200) {
      return response;
    } else if (response.statusCode == 500) {
      final error = response.data;
      if (error is ErrorModel) {
        unawaited(
          _snackBar.snackbarError(
            title: 'Error',
            subtitle: error.displayError,
          ),
        );
        throw error;
      } else {
        throw response;
      }
    }
    final error = response.data;
    if (error is ErrorModel) {
      unawaited(
        _snackBar.snackbarError(
          title: 'Error',
          subtitle: error.displayError,
        ),
      );
      throw error;
    } else {
      throw response;
    }
  }

  // @override
  // Future<Uint8List> apiDownloadFile(String url) async {
  //   final resp = await http.get(Uri.parse(url)).catchError((e) {
  //     throw Exception(e);
  //   });
  //   return resp.bodyBytes;
  // }
}
