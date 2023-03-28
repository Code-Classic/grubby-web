import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:tijoree_current_onboard/network/api_provider.dart';
import 'package:tijoree_current_onboard/utils/app_texts.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';

import '../models/organisation_model.dart';

class HomeController extends GetxController {
  TextEditingController acNoCtrl = TextEditingController();
  final acNoFieldKey = GlobalKey<FormFieldState>();
  RxBool acNoValidated = false.obs;
  String? acNumberApi;
  RxString businessName = ''.obs;
  RxBool checkBoxValue = false.obs;
  // String? emailApi;
  String? customerIdApi;

  TextEditingController customerIdCtrl = TextEditingController();
  final customerIdFieldKey = GlobalKey<FormFieldState>();
  RxBool customerIdValidated = false.obs;
  TextEditingController emailCtrl = TextEditingController();
  final emailFieldKey = GlobalKey<FormFieldState>();
  RxBool emailValidated = false.obs;
  final formKey = GlobalKey<FormState>();
  RxBool isOnBoarded = true.obs;
  RxBool isSubmitButtonEnabled = false.obs;
  RxBool linkExpired = false.obs;
  RxBool linkInvalid = false.obs;
  RxBool loadedData = false.obs;
  TextEditingController mobileCtrl = TextEditingController();
  final mobileFieldKey = GlobalKey<FormFieldState>();
  String? mobileNumberApi;
  RxBool mobileValidated = false.obs;

  String? accountName;

  RxBool alreadyActivated = false.obs;

  String? token;

  OrganizationModel? org;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  fetchData() async {
    print('tokens: ${Get.parameters['token']}');
    token = Get.parameters['token'];

    org = token != null
        ? await ApiProvider()
            .getOrganizationalData(token: token!)
            .catchError((ex) {
            alreadyActivated.value = ex == 'org.customerId.alreadyExist.error';
            return null;
          })
        : null;
    if (org == null) {
      linkInvalid.value = true;
    } else {
      businessName.value = org!.accountName;
      mobileNumberApi =
          org!.mobileNumber.substring(org!.mobileNumber.length - 4);
      customerIdApi = org!.customerId.substring(org!.customerId.length - 4);
      acNumberApi = org!.accountNo.substring(org!.accountNo.length - 4);
      accountName = org!.accountName;
      isOnBoarded.value = false;
    }
    // linkExpired.value = JwtDecoder.isExpired(yourToken);

    loadedData.value = true;
  }

  void checkBoxOnChange(bool? value) {
    checkBoxValue.value = value!;
    isSubmitButtonEnabled.value =
        formKey.currentState!.validate() && checkBoxValue.value;
  }

  void onFormSubmit() {
    if (formKey.currentState!.validate()) {
      Get.defaultDialog(
          title: AppTexts.confirmSubmission.tr,
          contentPadding:
              const EdgeInsets.only(left: 100, right: 100, bottom: 50),
          titlePadding: const EdgeInsets.only(top: 50),
          titleStyle: TextStyles.mainTitle,
          barrierDismissible: false,
          radius: 50,
          confirm: FilledButton(
            onPressed: () async {
              org = await ApiProvider().postData(
                  token: token!,
                  accountNo: acNoCtrl.text,
                  customerId: customerIdCtrl.text,
                  email: emailCtrl.text,
                  mobile: mobileCtrl.text,
                  accountName: accountName!);
              if (org != null) {
                isOnBoarded.value = true;
              }

              Get.back();
            },
            style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5))),
            child: Text(AppTexts.submit.tr),
          ),
          cancel: OutlinedButton(
            onPressed: Get.back,
            style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
                side: const BorderSide(color: ColorUtils.primaryComponentColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5))),
            child: Text(AppTexts.cancel.tr),
          ),
          content: Column(
            children: [
              const SizedBox(
                height: 15,
              ),
              Text(AppTexts.areYouSureInfoProvidedIsCorrect.tr),
              const SizedBox(
                height: 20,
              ),
            ],
          ));
    }
  }

  String? mobileValidator(String? mobileNumber) {
    if (mobileNumber != null &&
        mobileNumber.length > 4 &&
        mobileNumber.substring(mobileNumber.length - 4) == mobileNumberApi) {
      mobileValidated.value = true;
      return null;
    } else {
      mobileValidated.value = false;
      return AppTexts.invalidMobileNumber;
    }
  }

  String? emailValidator(String? email) {
    // if (email != emailApi) {
    //   return AppTexts.invalidEmail;
    // }
    if (email != null) {
      emailValidated.value = RegExp(
              r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
          .hasMatch(email);
      return emailValidated.value ? null : 'Invalid Email';
    }
    return null;
  }

  String? customerIdValidator(String? customerId) {
    if (customerId != null &&
        customerId.length == 6 &&
        customerId.substring(customerId.length - 4) == customerIdApi) {
      customerIdValidated.value = true;
      return null;
    } else {
      customerIdValidated.value = false;
      return AppTexts.invalidCustomerId;
    }
  }

  String? acNoValidator(String? acNumber) {
    if (acNumber != null &&
        acNumber.length == 15 &&
        acNumber.substring(acNumber.length - 4) == acNumberApi) {
      acNoValidated.value = true;
      return null;
    } else {
      acNoValidated.value = false;
      return AppTexts.invalidAccountNumber;
    }
  }

  void mobileOnChanged(String? mobileNumber) {
    mobileValidated.value = mobileNumber != null &&
        mobileNumber.length > 4 &&
        mobileNumber.substring(mobileNumber.length - 4) == mobileNumberApi;
  }

  void emailOnChanged(String? email) {
    email != null
        ? emailValidated.value = RegExp(
                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
            .hasMatch(email)
        : emailValidated.value = false;
  }

  void customerIdOnChanged(String? customerId) {
    customerIdValidated.value = customerId != null &&
        customerId.length == 6 &&
        customerId.substring(customerId.length - 4) == customerIdApi;
  }

  void acNoOnChanged(String? acNumber) {
    acNoValidated.value = acNumber != null &&
        acNumber.length == 15 &&
        acNumber.substring(acNumber.length - 4) == acNumberApi;
  }
}
