import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:tijoree_current_onboard/utils/app_texts.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';

class HomeController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final mobileFieldKey = GlobalKey<FormFieldState>();
  final emailFieldKey = GlobalKey<FormFieldState>();
  final customerIdFieldKey = GlobalKey<FormFieldState>();
  final acNoFieldKey = GlobalKey<FormFieldState>();

  RxBool checkBoxValue = false.obs;

  TextEditingController mobileCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController customerIdCtrl = TextEditingController();
  TextEditingController acNoCtrl = TextEditingController();

  RxBool isSubmitButtonEnabled = false.obs;

  RxBool mobileValidated = false.obs;
  RxBool emailValidated = false.obs;
  RxBool customerIdValidated = false.obs;
  RxBool acNoValidated = false.obs;

  String? mobileNumberApi;
  String? emailApi;
  String? customerIdApi;
  String? acNumberApi;

  RxBool isOnBoarded = true.obs;

  RxBool linkExpired = false.obs;

  RxBool linkInvalid = false.obs;

  @override
  void onInit() {
    super.onInit();

    print('tokens: ${Get.parameters['token']}');

    String yourToken = Get.parameters['token'] ?? '';
    Map<String, dynamic>? decodedToken = JwtDecoder.tryDecode(yourToken);
    if (decodedToken == null) {
      linkInvalid.value = true;
    } else {
      mobileNumberApi = decodedToken['mobile_number'];
      emailApi = decodedToken['email'];
      customerIdApi = '22222222';
      acNumberApi = '1234';
      isOnBoarded.value = false;
    }
    // linkExpired.value = JwtDecoder.isExpired(yourToken);

    print('DecodedToken: ${decodedToken}');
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
            onPressed: () {
              isOnBoarded.value = true;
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
    if (mobileNumber != mobileNumberApi) {
      return AppTexts.invalidMobileNumber;
    }
    return null;
  }

  String? emailValidator(String? email) {
    if (email != emailApi) {
      return AppTexts.invalidEmail;
    }
    return null;
  }

  String? customerIdValidator(String? customerId) {
    if (customerId != customerIdApi) {
      return AppTexts.invalidCustomerId;
    }
    return null;
  }

  String? acNoValidator(String? acNumber) {
    if (acNumber != acNumberApi) {
      return AppTexts.invalidAccountNumber;
    }
    return null;
  }

  void mobileOnChanged(String? mobileNumber) {
    mobileValidated.value = mobileNumber == mobileNumberApi;
  }

  void emailOnChanged(String? email) {
    emailValidated.value = email == emailApi;
  }

  void customerIdOnChanged(String? customerId) {
    customerIdValidated.value = customerId == customerIdApi;
  }

  void acNoOnChanged(String? acNumber) {
    acNoValidated.value = acNumber == acNumberApi;
  }
}
