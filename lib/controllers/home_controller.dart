import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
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

  @override
  void onInit() {
    super.onInit();

    print('tokens: ${Get.parameters['q']}');
    String yourToken = Get.parameters['q'] ?? '';
    Map<String, dynamic> decodedToken = JwtDecoder.decode(yourToken);
    // linkExpired.value = JwtDecoder.isExpired(yourToken);
    mobileNumberApi = decodedToken['mobile_number'];
    emailApi = decodedToken['email'];
    customerIdApi = '222-2222-2222';
    acNumberApi = '1234';
    isOnBoarded.value = false;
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
          title: "Confirm Submission!",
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
            child: const Text('Submit'),
          ),
          cancel: OutlinedButton(
            onPressed: Get.back,
            style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
                side: const BorderSide(color: ColorUtils.primaryComponentColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5))),
            child: const Text('Cancel'),
          ),
          content: Column(
            children: const [
              SizedBox(
                height: 15,
              ),
              Text("Are you sure the information you provided is correct?"),
              SizedBox(
                height: 20,
              ),
            ],
          ));
    }
  }

  String? mobileValidator(String? mobileNumber) {
    if (mobileNumber != mobileNumberApi) {
      return 'Invalid mobile number';
    }
    return null;
  }

  String? emailValidator(String? email) {
    if (email != emailApi) {
      return 'Invalid email';
    }
    return null;
  }

  String? customerIdValidator(String? customerId) {
    if (customerId != customerIdApi) {
      return 'Invalid customer Id';
    }
    return null;
  }

  String? acNoValidator(String? acNumber) {
    if (acNumber != acNumberApi) {
      return 'Invalid account number';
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
