import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/src/response.dart';

import '../models/error_model.dart';
import '../models/organisation_model.dart';
import '../utils/snackbar_alerts.dart';
import 'api_helper.dart';

const buildVariant = String.fromEnvironment('VARIANT', defaultValue: 'staging');

class ApiProvider {
  final ApiHelper _apiHelper = ApiHelper.to;

  // GetHttpClient get httpClient => GetHttpClient(
  //       allowAutoSignedCert: super.allowAutoSignedCert,
  //       baseUrl: _baseUrl,
  //       findProxy: super.findProxy,
  //       followRedirects: super.followRedirects,
  //       maxAuthRetries: super.maxAuthRetries,
  //       maxRedirects: super.maxRedirects,
  //       sendUserAgent: super.sendUserAgent,
  //       timeout: const Duration(seconds: 30),
  //       userAgent: super.userAgent,
  //       trustedCertificates: super.trustedCertificates,
  //       withCredentials: super.withCredentials,
  //     );

  // final _baseUrl = 'https://api.tijoree.money';
  // final _baseUrl = buildVariant.toLowerCase() == 'dev'
  //     ? 'https://apidev.tijoree.money:8443'
  //     : buildVariant.toLowerCase() == 'stage'
  //         ? 'https://apistage.tijoree.money:8443'
  //         : 'https://api.tijoree.money:8443';
  // final _baseUrl = 'https://api.tijoree.money:8443';

  Future getSignedUrl({
    String? unsignedUrl,
  }) async {
    final body = {"unsignedUrl": unsignedUrl, "durationInMinutes": null};
    final resp = await _apiHelper
        .apiPost(
      'aws/presigned-url',
      body,
      servicePath: 'ccc/',
    )
        .catchError((e) {
      throw Exception(e);
    });
    if (resp.data != null) {
    } else {
      throw Exception(resp.data);
    }
  }

  Future getOrganizationDocuments({
    required String uniqueId,
  }) async {
    final resp = await _apiHelper
        .apiGet(
      'doc-collection/fetch-company?uniqueId=$uniqueId',
      servicePath: '/utility-mail/',
    )
        .catchError((e) {
      throw Exception(e);
    });
    return resp.data;
  }

  Future<void> downloadFile(String url, String filename) async {
    try {
      Directory? directory;
      if (Platform.isWindows) {
        directory =
            Directory('${Platform.environment['USERPROFILE']}\\Desktop');
      } else if (Platform.isLinux || Platform.isMacOS) {
        directory = Directory('${Platform.environment['HOME']}/Desktop');
      }

      if (directory != null) {
        String savePath = '${directory.path}/$filename';

        Dio dio = Dio();
        await dio.download(url, savePath);

        print("File downloaded to: $savePath");
      } else {
        print("Couldn't find the desktop directory.");
      }
    } catch (e) {
      print("Error while downloading: $e");
    }
  }

  Future<dynamic> deleteDocument({
    required String fileId,
    required String uniqueId,
  }) async {
    final response = await _apiHelper.apiDelete('doc-collection/delete-upload',
        servicePath: 'utility-mail/',
        query: {
          'fileId': fileId,
          'unique': uniqueId,
        }).catchError((e) {
      final error = e.response?.data;
      if (error != null && error is ErrorModel) {
        throw error.displayError;
      } else {
        SnackbarAlerts().snackbarError();
      }
    });

    return response;
  }

  Future uploadInvoice({
    required fileToUpload,
    required String fileName,
    required int id,
    required String uniqueId,
    String? fileType = 'pdf',
  }) async {
    final response = await _apiHelper
        .apiUpload('doc-collection/upload', fileToUpload, fileName, {
      'id': id,
      'unique': uniqueId,
    }).catchError((e) {
      final error = e.response?.data;
      if (error != null && error is ErrorModel) {
        throw error.displayError;
      } else {
        SnackbarAlerts().snackbarError();
      }
    });
    return response.data;
  }

  Future submitDocument({
    String? uniqueId,
  }) async {
    final payload = {
      'uniqueId': uniqueId,
    };
    payload.removeWhere((key, value) => value == null);
    final resp = await _apiHelper
        .apiPut('/utility-mail/doc-collection/submit',
            servicePath: '', query: payload, contentType: 'application/json')
        .catchError(
      (e) {
        final error = e.response?.data;
        if (error != null && error is ErrorModel) {
          throw error.displayError;
        } else {
          SnackbarAlerts().snackbarError();
        }
      },
    );
    if (resp.data != null) {
      return resp.data;
    } else {
      return null;
    }
  }
}
