import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

mixin ApiHelper {
  static ApiHelper get to => Get.find();

  bool isRefreshing = false;

  Future<Response> apiPost(
      String endPoint,
      dynamic body, {
        String? contentType,
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
        dynamic Function(int, int)? uploadProgress,
      });

  Future<Response> apiUpload(
      String endPoint,
      fileToUpload,
      String fileName, [
        Map<String, dynamic>? fields,
        dynamic Function(int, int)? uploadProgress,
        String servicePath = 'utility-mail',
      ]);

  Future<Response> apiPut(
      String endPoint, {
        dynamic body,
        String? contentType,
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
        dynamic Function(dynamic)? decoder,
      });

  Future<Response> apiDelete(
      String endPoint, {
        dynamic body,
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
        dynamic Function(dynamic)? decoder,
      });

  // Future<Response> apiPatch(
  //     String endPoint, {
  //       dynamic body,
  //       String? contentType,
  //       String servicePath = 'ccc/',
  //       Map<String, String>? headers,
  //       Map<String, dynamic>? query,
  //       dynamic Function(dynamic)? decoder,
  //     });

  // Future<Uint8List> apiDownloadFile(String url);

  // Future<Response> apiDownload(
  //     String endPoint, {
  //       String? fileName,
  //       String servicePath = 'ccc/',
  //       bool isGetCall = true,
  //       final Map<String, dynamic>? body,
  //       final List? altBody,
  //       final String? stringBody,
  //       String? fileType,
  //     });
  //
  // Future<Response> apiPostDownload(
  //     String endPoint, {
  //       required String fileName,
  //       String servicePath = 'ccc/',
  //       final dynamic body,
  //       void Function(int, int)? downloadProgress,
  //     });

  Future<Response> apiGet(
      String endPoint, {
        String servicePath = 'ccc/',
        Map<String, String>? headers,
        Map<String, dynamic>? query,
      });

  // Future<Response> apiDelete(
  //     String endPoint, {
  //       dynamic body,
  //       String servicePath = 'ccc/',
  //       Map<String, String>? headers,
  //       Map<String, dynamic>? query,
  //       dynamic Function(dynamic)? decoder,
  //     });

  // Future apiLogout({
  //   Map<String, String>? headers,
  //   String servicePath = 'ccc/',
  //   Map<String, dynamic>? query,
  //   dynamic Function(dynamic p1)? decoder,
  // });
  //
  // Future<Response> ioApiDownload(
  //     String url, {
  //       required String fileName,
  //       String servicePath = 'ccc/',
  //       final dynamic body,
  //       void Function(int, int)? downloadProgress,
  //     });
}
