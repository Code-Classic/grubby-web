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

  @override
  void onInit() async {
    await fetchData();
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
    token = tokenParameters ?? tokenUrl;

    print('yyyyyyyyyyyyyyyyyyyyyyy$token');

    if (token != null) {
      await fetchOrganizationDoc(token: token);
    }
  }

  Future<void> fetchOrganizationDoc({String? token}) async {
    final orgDoc = await ApiProvider()
        .getOrganizationDocuments(
      uniqueId: 'aAF4JnBE1726141307297',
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
  }

  Future<void> downloadFile(String unsignedUrl) async {
    final signedUrl = await ApiProvider()
        .getSignedUrl(
      unsignedUrl: unsignedUrl,
    )
        .catchError((e) {
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    if (await canLaunchUrl(signedUrl)) {
      await launchUrl(signedUrl, webOnlyWindowName: '_blank');
    } else {
      throw 'Could not launch $signedUrl';
    }
  }

  Future<void> deleteFile(int? id, String? uniqueId) async {
    final deleteFileRes = await ApiProvider()
        .deleteDocument(
      id: id ?? 0,
      uniqueId: uniqueId ?? '',
    )
        .catchError((e) {
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    if(deleteFileRes != null){
      SnackbarAlerts().snackbarAlert(title: 'Success', subtitle: 'Document removed successfully');
    }
  }

  Future<void> uploadInvoice(int id, String uniqueId) async {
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
            await fetchOrganizationDoc(token: token);
            SnackbarAlerts().snackbarAlert(
                title: 'Success', subtitle: 'File uploaded successfully');
          }
        }).catchError((e) {
          SnackbarAlerts().snackbarError(
            title: 'Error',
            subtitle: e.toString(),
          );
        });
      } else {
        SnackbarAlerts().snackbarError(
          title: 'Alert',
          subtitle: 'Please select a pdf file',
        );
      }
    }
  }

  void submitDocument() {
    SnackbarAlerts().snackbarAlert(
        title: 'Success', subtitle: 'Documents are submitted successfully');
  }
}
