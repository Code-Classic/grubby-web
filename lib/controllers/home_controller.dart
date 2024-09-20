import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/organisation_model.dart';
import '../network/api_provider.dart';
import '../utils/snackbar_alerts.dart';

class HomeController extends GetxController {
  RxList<DocumentList> orgsDocs = <DocumentList>[].obs;
  String? uniqueId;
  String? OrgName;
  String? email;
  RxInt docLength = 10.obs;
  String? token;
  String? token_1;
  RxBool isTokenValid = true.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() async {
    await fetchOrganizationDoc(token: 'CwxXIMWP1726641610215');
    //await fetchData();
    super.onInit();
  }

  fetchData() async {
    var tokenParameters = Get.parameters['i'];
    var tokenUrl = Get.currentRoute.substring(1);
    if (kDebugMode) {
      print('tokens: ${Get.parameters['i']}');
    }
    if (kDebugMode) {
      print('tokens: ${Get.currentRoute.substring(1)}');
    }
    token = tokenParameters;

    if (token != null) {
      isTokenValid.value = true;
      await fetchOrganizationDoc(token: token);
    } else {
      isTokenValid.value = false;
    }
  }

  Future<void> fetchOrganizationDoc({String? token}) async {
    final orgDoc = await ApiProvider()
        .getOrganizationDocuments(
      uniqueId: 'CwxXIMWP1726641610215',
    )
        .catchError((e) {
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    final jsonData = OrgDocumentsModel.fromJson(orgDoc as Map<String, dynamic>);
    uniqueId = jsonData.uniqueId;
    OrgName = jsonData.name;
    email = jsonData.email;
    docLength.value = jsonData.documentList!.length;
    orgsDocs.value = jsonData.documentList!;
    Uri uri = Uri.parse(jsonData.link!);
    token_1 = uri.queryParameters['i'];
  }

  Future<void> downloadFile(String preSignedUrl) async {
    // final signedUrl = await ApiProvider()
    //     .getSignedUrl(
    //   unsignedUrl: unsignedUrl,
    // )
    //     .catchError((e) {
    //   SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
    //   return null;
    // });

    if (await canLaunchUrl(Uri.parse(preSignedUrl))) {
      await launchUrl(Uri.parse(preSignedUrl), webOnlyWindowName: '_blank');
    } else {
      throw 'Could not launch $preSignedUrl';
    }
  }

  Future<void> downloadFormat(String? formatUrl) async {
    if (await canLaunchUrl(Uri.parse(formatUrl!))) {
      await launchUrl(Uri.parse(formatUrl), webOnlyWindowName: '_blank');
    } else {
      throw 'Could not launch $formatUrl';
    }
  }

  Future<void> deleteFile(String? fileId, String? uniqueId) async {
    try {
      final deleteFileRes = await ApiProvider()
          .deleteDocument(
        fileId: fileId ?? '',
        uniqueId: uniqueId ?? '',
      )
          .catchError((e) {
        SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
        return null;
      });

      if (deleteFileRes.toString() == 'Deleted Successfully') {
        await fetchOrganizationDoc(token: token_1);
        SnackbarAlerts().snackbarAlert(
            title: 'Success', subtitle: 'Document removed successfully');
      }
    } catch (e) {}
  }

  Future<void> uploadInvoice(int id, String uniqueId) async {
    isLoading.value = true;
    final selectedFile = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (selectedFile != null) {
      final fileBytes = selectedFile.files.first.bytes!;
      final fileName = selectedFile.files.first.name;
      final fileType = selectedFile.files.first.extension!;
      final fileSize = fileBytes.lengthInBytes;

      if (fileType == 'pdf') {
        if (fileSize <= 4 * 1024 * 1024) {
          await ApiProvider()
              .uploadInvoice(
            fileToUpload: fileBytes,
            fileName: fileName,
            fileType: fileType,
            id: id,
            uniqueId: uniqueId,
          )
              .then((value) async {
            if (value != null) {
              await fetchOrganizationDoc(token: token_1);
              SnackbarAlerts().snackbarAlert(
                  title: 'Success', subtitle: 'File uploaded successfully');
            }
          }).catchError((e) {
            SnackbarAlerts().snackbarError(
              title: 'Error',
              subtitle: 'Please upload a pdf of less than 4MB',
            );
          });
        } else {
          SnackbarAlerts().snackbarError(
            title: 'Error',
            subtitle: 'Please upload a pdf of less than 4MB',
          );
        }
      } else {
        SnackbarAlerts().snackbarError(
          title: 'Alert',
          subtitle: 'Please select a pdf file',
        );
      }
    }
    isLoading.value = false;
  }

  void submitDocument() {
    final title = orgsDocs.firstWhere((e) => e.fileResponses!.isEmpty).title;
    if(title == null){
      SnackbarAlerts().snackbarAlert(
          title: 'Success', subtitle: 'Documents are submitted successfully');
    } else{
      SnackbarAlerts().snackbarAlert(
          title: 'Alert', subtitle: 'Please upload $title document.');
    }
  }
}
