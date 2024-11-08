import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/utils/app_color_utils.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/organisation_model.dart';
import '../network/api_provider.dart';
import '../utils/snackbar_alerts.dart';
import '../utils/text_styles.dart';

class HomeController extends GetxController {
  RxList<DocumentList> orgsDocs = <DocumentList>[].obs;
  String? uniqueId;
  String? OrgName;
  String? email;
  RxInt docLength = 10.obs;
  String? token;
  String? token_1;
  RxString orgStatus = ''.obs;
  RxBool isTokenValid = false.obs;
  RxBool isLoading = false.obs;
  RxBool isFileUploaded = false.obs;
  Timer? timer;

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
      uniqueId: token!,
    )
        .catchError((e) {
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    final jsonData = OrgDocumentsModel.fromJson(orgDoc as Map<String, dynamic>);
    uniqueId = jsonData.uniqueId;
    OrgName = jsonData.name;
    email = jsonData.email;
    orgStatus.value = jsonData.orgStatus ?? '';
    docLength.value = jsonData.documentList!.length;
    orgsDocs.value = jsonData.documentList!;
    Uri uri = Uri.parse(jsonData.link!);
    token_1 = uri.queryParameters['i'];

    timer = Timer(const Duration(minutes: 15), () {
      timer?.cancel();
      if (orgsDocs.value.any((e) => e.fileResponses!.isNotEmpty)) {
        Get.dialog(
            Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: 300,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColorUtils.whiteColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Session Expired',
                        style: TextStyles.mainVariantTitle.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColorUtils.blackColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please refresh this page to continue.',
                        style: TextStyles.subTitle.copyWith(
                            fontSize: 15, fontWeight: FontWeight.w300),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Container(
                            width: 110,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(72),
                              color: AppColorUtils.kFoundationPurple700,
                            ),
                            child: InkWell(
                              onTap: () {
                                Get.close();
                                fetchOrganizationDoc(token: token_1);
                              },
                              borderRadius: BorderRadius.circular(72),
                              child: Center(
                                child: Text(
                                  'Refresh',
                                  style: TextStyles.subTitle.copyWith(
                                      color: AppColorUtils.whiteColor),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            barrierDismissible: false);
      }
    });
  }

  Future<void> submitDocsApi({String? uniqueId}) async {
    final submitResponse = await ApiProvider()
        .submitDocument(
      uniqueId: uniqueId!,
    )
        .catchError((e) {
      SnackbarAlerts().snackbarError(title: 'Error', subtitle: e.toString());
      return null;
    });

    if (submitResponse == 'KYC Submitted Send Successfully !') {
      Get.close();
      SnackbarAlerts().snackbarAlert(
          title: 'Success', subtitle: 'Documents are submitted successfully');
      await fetchOrganizationDoc(token: token_1);
    }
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
      allowedExtensions: ['pdf', 'xls', 'png', 'jpg', 'webp', 'doc'],
    );

    if (selectedFile != null) {
      final fileBytes = selectedFile.files.first.bytes!;
      final fileName = selectedFile.files.first.name;
      final fileType = selectedFile.files.first.extension!;
      final fileSize = fileBytes.lengthInBytes;

      // if (fileType == 'pdf') {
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
            isFileUploaded.value = true;
            await Future.delayed(const Duration(seconds: 2), () {
              isFileUploaded.value = false;
            });
          }
        }).catchError((e) {
          SnackbarAlerts().snackbarError(
            title: 'Error',
            subtitle: 'Please upload a file of less than 4MB',
          );
        });
      } else {
        SnackbarAlerts().snackbarError(
          title: 'Error',
          subtitle: 'Please upload a file of less than 4MB',
        );
      }
      // } else {
      //   SnackbarAlerts().snackbarError(
      //     title: 'Alert',
      //     subtitle: 'Please select a pdf file',
      //   );
      // }
    }
    isLoading.value = false;
  }

  void openWarningDialog() {
    Get.dialog(Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 400,
        height: 208,
        decoration: BoxDecoration(
          color: AppColorUtils.whiteColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Submit Documents',
                style: TextStyles.mainVariantTitle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColorUtils.blackColor),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to submit the documents? Changes cannot be made after confirming.',
                style: TextStyles.subTitle
                    .copyWith(fontSize: 15, fontWeight: FontWeight.w300),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      width: 100,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(72),
                        color: AppColorUtils.backGroundColor,
                      ),
                      child: InkWell(
                        onTap: () {
                          Get.close();
                        },
                        borderRadius: BorderRadius.circular(72),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: TextStyles.subTitle
                                .copyWith(color: AppColorUtils.blackColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      width: 110,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(72),
                        color: AppColorUtils.kFoundationPurple700,
                      ),
                      child: InkWell(
                        onTap: () {
                          submitDocsApi(uniqueId: uniqueId);
                        },
                        borderRadius: BorderRadius.circular(72),
                        child: Center(
                          child: Text(
                            'Confirm',
                            style: TextStyles.subTitle
                                .copyWith(color: AppColorUtils.whiteColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    ));
  }

  void submitDocument() {
    final isDocEmpty = orgsDocs.any((e) => e.fileResponses!.isEmpty);
    if (isDocEmpty == true) {
      final title = orgsDocs.firstWhere((e) => e.fileResponses!.isEmpty).title;
      if (title?.toLowerCase() == 'other documents') {
        openWarningDialog();
      } else {
        SnackbarAlerts().snackbarAlert(
            title: 'Error',
            subtitle: 'Upload all documents before submitting.');
      }
    } else {
      openWarningDialog();
    }
  }
}
