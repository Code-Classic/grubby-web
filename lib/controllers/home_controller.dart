import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:tijoree_current_onboard/network/api_provider.dart';
import 'package:tijoree_current_onboard/utils/app_texts.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:tijoree_current_onboard/utils/encryption_helper.dart';
import 'package:tijoree_current_onboard/utils/png_utils.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';
import 'package:tijoree_current_onboard/widgets/custom_otp_get_resend.dart';

import '../models/organisation_model.dart';

class HomeController extends GetxController {
  TextEditingController acNoCtrl = TextEditingController();
  TextEditingController ifscCtrl = TextEditingController();
  final acNoFieldKey = GlobalKey<FormFieldState>();
  final customerNumberFieldKey = GlobalKey<FormFieldState>();
  RxBool acNoValidated = false.obs;
  // RxString acNumberApi = 'XXXX'.obs;
  RxString businessName = ''.obs;
  RxBool checkBoxValue = false.obs;
  // String? emailApi;
  // RxString customerIdApi = 'XXXX'.obs;

  TextEditingController customerIdCtrl = TextEditingController();
  // TextEditingController relationshipManagerCtrl = TextEditingController();
  RxBool customerIdValidated = false.obs;
  TextEditingController emailCtrl = TextEditingController();
  RxBool emailValidated = false.obs;
  RxBool ifscValidated = false.obs;
  final formKey = GlobalKey<FormState>();
  RxBool isOnBoarded = true.obs;
  RxBool isSubmitButtonEnabled = false.obs;
  RxBool linkExpired = false.obs;
  RxBool linkInvalid = false.obs;
  RxBool loadedData = false.obs;
  TextEditingController mobileCtrl = TextEditingController();
  RxString mobileNumberApi = 'XXXX'.obs;
  RxBool mobileValidated = false.obs;

  RxBool isSubmitLoading = false.obs;

  RxString emailHint = 'XXXXXXXXX@XXXXXXX.XXX'.obs;

  String? accountName;
  String? relationshipManager;
  RxnString bankingPartner = RxnString();

  RxBool alreadyActivated = false.obs;

  String? token;

  OrganizationModel? org;

  TextEditingController otpFieldController = TextEditingController();

  RxBool isOTPEntered = false.obs;

  RxBool isOTPSent = false.obs;

  RxBool isTimerCompleted = false.obs;

  RxString otp = ''.obs;

  final changePasswordFormKey = GlobalKey<FormState>();

  final customerIdMask = FilteringTextInputFormatter.allow(RegExp(r'[0-9]'));

  final mobileNumberFormatter = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
    LengthLimitingTextInputFormatter(10)
  ];

  final acNoMask = FilteringTextInputFormatter.allow(RegExp(r'[0-9]'));

  RxBool isVerifyButtonLoading = false.obs;
  RxBool acNoApiValidated = false.obs;

  String? addressApi;

  RxBool isFinalSubmitLoading = false.obs;
  String? ifscApi;

  String? acNotVerifiedReason;

  String? emailApi;

  // MaskTextInputFormatter(
  //     mask: '###-####-####-####',
  //     filter: {"#": RegExp(r'[0-9]')},
  //     type: MaskAutoCompletionType.lazy);

  // final ifscMask = MaskTextInputFormatter(
  //     mask: 'AAAA0######',
  //     filter: {"#": RegExp(r'^[a-zA-Z0-9]'), "A": RegExp(r'[a-zA-Z]')},
  //     type: MaskAutoCompletionType.lazy);

  @override
  void onInit() {
    super.onInit();
    // InternetConnectionCheckerPlus().onStatusChange.listen(
    //   (InternetConnectionStatus status) {
    //     if (status == InternetConnectionStatus.disconnected) {
    //       Get.defaultDialog(
    //         barrierDismissible: false,
    //         contentPadding: const EdgeInsets.all(20),
    //         titlePadding: const EdgeInsets.only(top: 20),
    //         title: "No Internet Connection",
    //         middleText: "Please check your internet connection and try again",
    //         textConfirm: "OK",
    //         confirmTextColor: ColorUtils.whiteColor,
    //         onConfirm: () async {
    //           if (await InternetConnectionCheckerPlus().hasConnection) {
    //             Get.back();
    //           }
    //         },
    //       );
    //     }
    //   },
    // );
    // get the index of @ in the emailHint and replace the characters before it with X

    fetchData();
  }

  fetchData() async {
    var tokenParameters = Get.parameters['token'];
    var tokenUrl = Get.currentRoute.substring(1);
    if (kDebugMode) {
      print('tokens: ${Get.parameters['token']}');
    }
    if (kDebugMode) {
      print('tokens: ${Get.currentRoute.substring(1)}');
    }
    token = tokenParameters ?? tokenUrl;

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
      addressApi = org!.address;
      mobileNumberApi.value =
          org!.mobileNumber.substring(org!.mobileNumber.length - 4);
      // customerIdApi.value =
      //     org!.customerId.substring(org!.customerId.length - 4);
      // acNumberApi.value = org!.accountNo.substring(org!.accountNo.length - 4);
      accountName = org!.accountName;
      bankingPartner.value = org!.bankingPartner;

      relationshipManager = org!.relationshipManager;
      emailApi = org!.email;

      linkExpired.value = org!.status == 'EXPIRED';

      alreadyActivated.value = org!.status == 'ACCEPTED';

      ifscApi = org!.ifscCode;

      emailHint.value = changeEmailToHint(org!.email);

      isOnBoarded.value = false;
    }
    // linkExpired.value = JwtDecoder.isExpired(yourToken);

    loadedData.value = true;
  }

  String changeEmailToHint(String email) {
    String firstPart = email.split('@').first;
    String lastPart = email.split('@').last;

    if (firstPart.length > 2) {
      firstPart = List.filled(firstPart.length - 2, "X").join() +
          firstPart.substring(firstPart.length - 2);
    } else {
      firstPart = List.filled(firstPart.length, "X").join();
    }
    return '$firstPart@$lastPart';
  }

  void checkBoxOnChange(bool? value) {
    checkBoxValue.value = value!;
    //! removed checkbox validation
    // isSubmitButtonEnabled.value =
    //     formKey.currentState!.validate() && checkBoxValue.value;
  }

  void otpDialog() {
    Get.dialog(
      
        Dialog(
          insetPadding: const EdgeInsets.all(8),
          child: Container(
            width: MediaQuery.of(Get.context!).size.width>500? 500 : null,
            child: Padding(
              padding: MediaQuery.of(Get.context!).size.width>500?const EdgeInsets.all(16.0):const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                        
                    Text(AppTexts.confirmSubmission.tr, style: TextStyles.mainTitle, textAlign: TextAlign.center,),
                    const SizedBox(height: 20,),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Obx(
                          () => CustomOtpGetResend(
                            otpButtonColor: const Color(0xff7E1DBF),
                            phoneNumber: mobileCtrl.text,
                            otpButtonAlignment: MainAxisAlignment.center,
                            isOtpSent: isOTPSent.value,
                            isTimerCompleted: isTimerCompleted.value,
                            otpFieldController: otpFieldController,
                            startTimer: isOTPSent.value,
                            otpCode: passwordSetOTP,
                            getOtpPressed: sendPasswordChangeOtp,
                            resendOTPPressed: sendPasswordChangeOtp, onCompleted: () async { 
                              isFinalSubmitLoading.value = true;
                              final bool isOnboarded = await ApiProvider().postData(
                                  token: token!,
                                  accountNo: acNoCtrl.text,
                                  customerId: customerIdCtrl.text,
                                  email: emailCtrl.text.toLowerCase(),
                                  mobile: mobileCtrl.text,
                                  accountName: accountName!,
                                  bankingPartner: bankingPartner.value!,
                                  address: addressApi,
                                  ifscCode: ifscApi!,
                                  relationshipManager: relationshipManager!,
                                  otp: otpFieldController.text);
                              isFinalSubmitLoading.value = false;
                              
                              if (isOnboarded) {
                                isOnBoarded.value = isOnboarded;
                                if(Get.isDialogOpen!=null && Get.isDialogOpen!){
                                  Get.back();
                                }
                              }
                             },
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    ),
                    OverflowBar(
                      alignment: MainAxisAlignment.center,
                      children: [
                        Obx(
                () => FilledButton(
                  onPressed: isOTPEntered.value && !isFinalSubmitLoading.value
                      ? () async {
                          isFinalSubmitLoading.value = true;
                          final bool isOnboarded = await ApiProvider().postData(
                              token: token!,
                              accountNo: acNoCtrl.text,
                              customerId: customerIdCtrl.text,
                              email: emailCtrl.text.toLowerCase(),
                              mobile: mobileCtrl.text,
                              accountName: accountName!,
                              bankingPartner: bankingPartner.value!,
                              address: addressApi,
                              ifscCode: ifscApi!,
                              relationshipManager: relationshipManager!,
                              otp: otpFieldController.text);
                          isFinalSubmitLoading.value = false;
                          if (kDebugMode) {
                            print('otp1:: ${isOTPEntered.value}');
                          }
                          if (isOnboarded) {
                            isOnBoarded.value = isOnboarded;
                            Get.back();
                            if (kDebugMode) {
                              print('otp2:: ${isOTPEntered.value}');
                            }
                          }
                          if (kDebugMode) {
                            print('otp3:: ${isOTPEntered.value}');
                          }
                          //
                        }
                      : null,
                  style: FilledButton.styleFrom(
                      padding:
                          const EdgeInsets.symmetric(vertical: 10, horizontal: 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5))),
                  child: Obx(() {
                    if (isFinalSubmitLoading.value) {
                      return const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(ColorUtils.whiteColor),
                        ),
                      );
                    }
                    return Text(AppTexts.submit.tr);
                  }),
                ),
                      ),
                      SizedBox(width: 20,),
                      OutlinedButton(
                onPressed: Get.back,
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
                    side: const BorderSide(color: ColorUtils.primaryComponentColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                child: Text(AppTexts.cancel.tr),
                      )
                      ],
                    )
                        
                ]),
              ),
            ),
          ),

        ));
  }

  Future<void> onFormSubmit() async {
    if (kDebugMode) {
      sendPasswordChangeOtp();
      otpDialog();
    } else {
      if (!acNoApiValidated.value) {
        verifyAcNoApi();
      }
      if (formKey.currentState!.validate() && checkBoxValue.value) {
        isSubmitLoading.value = true;
        sendPasswordChangeOtp();
        await Future.delayed(const Duration(milliseconds: 400));
        isSubmitLoading.value = false;
        otpDialog();
      }
    }
  }

  String? mobileValidator(String? mobileNumber) {
    if (mobileNumber != null &&
        mobileNumber.length > 4 &&
        mobileNumber.substring(mobileNumber.length - 4) ==
            mobileNumberApi.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        mobileValidated.value = true;
      });

      return null;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        mobileValidated.value = false;
      });

      return AppTexts.invalidMobileNumber;
    }
  }

  String? emailValidator(String? email) {
    // if (email != emailApi) {
    //   return AppTexts.invalidEmail;
    // }
    if (email != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        emailValidated.value = email.isEmail;
      });
      
      if(email != emailApi) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
        emailValidated.value = false;
      });
      return AppTexts.emailMismatch;
      }
      
      return emailValidated.value ? null : 'Invalid Email';
    }

    return null;
  }

  String? relationshipManagerValidator(String? relationshipManager) {
    if (relationshipManager!.isEmpty) {
      return AppTexts.invalidName;
    }
    return null;
  }

  String? customerIdValidator(String? customerId) {
    if (customerId!.length >= 6 && customerId.length <= 9
        // &&
        // customerId.substring(customerId.length - 4) == customerIdApi.value
        ) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        customerIdValidated.value = true;
      });
      return null;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        customerIdValidated.value = false;
      });
      return AppTexts.invalidCustomerId;
    }
  }

  String? acNoValidator(String? acNumber) {
    // acNumber = acNoMask.getUnmaskedText();

    if (acNumber!.length >= 8 && acNumber.length <= 20 && acNoApiValidated.value
        // &&
        //     acNumber.substring(acNumber.length - 4) == acNumberApi.value
        ) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        acNoValidated.value = true;
      });
      return null;
    } else if (!acNoApiValidated.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        acNoValidated.value = false;
      });
      return 
      Get.find<HomeController>().acNotVerifiedReason ??
      AppTexts.contactTijoreeForSolution;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        acNoValidated.value = false;
      });
      return AppTexts.invalidAccountNumber;
    }
  }

  String? ifscValidator(String? ifscCode) {
    // ifscCode = ifscMask.getUnmaskedText();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ifscValidated.value = ifscCode != null && ifscCode.isNotEmpty;

      // ifscValidated.value = ifscCode != null
      //     ? RegExp(r"^[A-Z]{4}0[A-Z0-9]{6}$").hasMatch(ifscCode)
      //     : false;
    });

    return ifscValidated.value ? null : AppTexts.invalidIfscCode;
  }

  void mobileOnChanged(String? mobileNumber) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mobileValidated.value = mobileNumber != null &&
          mobileNumber.length > 4 &&
          mobileNumber.substring(mobileNumber.length - 4) ==
              mobileNumberApi.value;
    });
  }

  void emailOnChanged(String? email) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      email != null
          ? emailValidated.value = email.isEmail && email == emailApi
          : emailValidated.value = false;
    });
  }

  void ifscOnChanged(String? ifscCode) {
    // ifscCode = ifscMask.getUnmaskedText();

    // ifscCtrl.text = ifscCtrl.text.replaceRange(0, 3, AppTexts.yesbIfscPrefix);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ifscValidated.value = ifscCode != null && ifscCode.isNotEmpty;
      // ifscValidated.value = ifscCode != null
      //     ? RegExp(r"^[A-Z]{4}0[A-Z0-9]{6}$").hasMatch(ifscCode)
      //     : false;
    });
  }

  void customerIdOnChanged(String? customerId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      customerIdValidated.value =
              customerId!.length >= 6 && customerId.length <= 9
          // &&
          // customerId.substring(customerId.length - 4) == customerIdApi.value
          ;
    });
  }

  // void acNoOnChanged(String? acNumber) {
  //   // acNumber = acNoMask.getUnmaskedText();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     acNoValidated.value = acNumber!.length >= 8 &&
  //             acNumber.length <= 20 &&
  //             acNoApiValidated.value
  //         // &&
  //         //     acNumber.substring(acNumber.length - 4) == acNumberApi.value
  //         ;
  //   });
  // }

  void passwordSetOTP(String otpCode) {
    otpFieldController.text = otpCode;
    otp.value = otpCode;
    isOTPEntered.value = otp.value.length == 6;
    if (isOTPEntered.value) {
      refresh();
    }
  }

  Future<void> sendPasswordChangeOtp() async {
    if (kDebugMode) {
      print('response: test');
    }
    final response =
        await ApiProvider().fetchOtp(mobileNumber: mobileCtrl.text.trim());

    if (response != null) {
      if (kDebugMode) {
        print('response: $response');
      }
      isOTPSent.value = true;
    } else {
      isOTPSent.value = false;
      otpFieldController.clear();
    }
  }

  static String decodeErrorMessage(Map<String, dynamic> response) {
    String errorMessage = "";
    if (kDebugMode) {
      print("Printing response $response");
    }
    if (kDebugMode) {
      print("Error user message is ${response.containsKey('errorUserMsg')}");
    }
    if (response.containsKey("errors") && response['errors'].isNotEmpty) {
      List errors = response['errors'];
      for (var element in errors) {
        errorMessage = "${errorMessage + element['message']}\n";
      }
    } else if (response.containsKey('errorUserMsg')) {
      errorMessage = response['errorUserMsg'];
    } else {
      errorMessage = "Failed to get error message";
    }

    if (errorMessage.isEmpty) {
      errorMessage = "Failed to get error message";
    }
    return errorMessage.trim();
  }

  Future<void> verifyAccountNumber() async {
    isVerifyButtonLoading.value = true;
    if(customerNumberFieldKey.currentState!.validate())
    {acNoApiValidated.value = await verifyAcNoApi();
    acNoFieldKey.currentState!.validate();}

    isVerifyButtonLoading.value = false;
  }

  Future<bool> verifyAcNoApi() async {
    return await ApiProvider().verifyAcNumber(
      accountNumber: acNoCtrl.text,
      inviteToken: token!,
      bankingPartner: bankingPartner.value!,
      customerId: customerIdCtrl.text.trim(),
    );
  }
}

// const Map<String, dynamic> bankLogos = {
//   'YES_BANK': PngUtils.yesBankLogo,
//   'UNITY': PngUtils.unityLogo,
//   'KOTAK': PngUtils.kotakLogo,
// };
