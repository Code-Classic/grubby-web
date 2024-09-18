// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:tijoree_current_onboard/components/form_card.dart';
// import 'package:tijoree_current_onboard/controllers/home_controller.dart';
// import 'package:tijoree_current_onboard/utils/app_color_utils.dart';
// import 'package:tijoree_current_onboard/utils/app_texts.dart';
// import 'package:tijoree_current_onboard/utils/color_utils.dart';
// import 'package:tijoree_current_onboard/utils/helper_functions.dart';
// import 'package:tijoree_current_onboard/utils/png_utils.dart';
// import 'package:tijoree_current_onboard/utils/svg_utils.dart';
// import 'package:tijoree_current_onboard/utils/text_styles.dart';
//
// class Home extends GetResponsiveView<HomeController> {
//   Home({super.key}) : super(alwaysUseBuilder: false);
//
//   @override
//   Widget builder() {
//     if (kDebugMode) {
//       print('Bank is ${controller.bankingPartner}');
//     }
//     return Scaffold(
//         body: SafeArea(
//             child: Stack(children: [
//       SvgPicture.asset(
//         SvgUtils.bgImage,
//         height: Get.height * 2,
//         fit: BoxFit.cover,
//       ),
//       Center(
//           child: SingleChildScrollView(
//               child: FormCard(
//                   screenWidth: screen.width,
//                   child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: <Widget>[
//                         Image.asset(
//                           PngUtils.tijoreeYesBank,
//                           width: 100,
//                         ),
//                         const SizedBox(
//                           height: 8,
//                         ),
//                         Obx(() => Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Text(
//                                   'Powered by ',
//                                   style: Theme.of(Get.context!)
//                                       .textTheme
//                                       .titleSmall!
//                                       .copyWith(color: AppColorUtils.greyDark),
//                                 ),
//                                 if (controller.bankingPartner.value != null &&
//                                     controller.bankingPartner.value!
//                                         .toLowerCase()
//                                         .contains('yes'))
//                                   Image.asset(
//                                     PngUtils.yesBankLogo,
//                                     width: 100,
//                                     fit: BoxFit.contain,
//                                   ),
//                                 if (controller.bankingPartner.value != null &&
//                                     controller.bankingPartner.value!
//                                         .toLowerCase()
//                                         .contains('unity'))
//                                   Image.asset(
//                                     PngUtils.unityLogo,
//                                     width: 100,
//                                   ),
//                                 if (controller.bankingPartner.value != null &&
//                                     controller.bankingPartner.value!
//                                         .toLowerCase()
//                                         .contains('kotak'))
//                                   Image.asset(
//                                     PngUtils.kotakLogo,
//                                     width: 100,
//                                   ),
//                               ],
//                             )),
//                         const SizedBox(
//                           height: 10,
//                         ),
//                         Obx(() {
//                           if (controller.loadedData.value == false) {
//                             return const CircularProgressIndicator.adaptive();
//                           }
//
//                           if (controller.alreadyActivated.value) {
//                             return SizedBox(
//                               width: screen.width > 600
//                                   ? screen.width > 1000
//                                       ? 1000 * 0.35
//                                       : screen.width * 0.35
//                                   : screen.width,
//                               height: screen.height * 0.75,
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppTexts.accountAlreadyOnBoardedTitle.tr,
//                                     style: TextStyles.mainVariantTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   const SizedBox(
//                                     height: 25,
//                                   ),
//                                   Text(
//                                     AppTexts.thisAccountAlreadyOnBoarded.tr,
//                                     style: TextStyles.warningSubTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }
//
//                           if (kDebugMode
//                               ? false
//                               : controller.linkInvalid.value) {
//                             return SizedBox(
//                               width: screen.width > 600
//                                   ? screen.width > 1000
//                                       ? 1000 * 0.35
//                                       : screen.width * 0.35
//                                   : screen.width,
//                               height: screen.height * 0.75,
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppTexts.thisLinkInvalid.tr,
//                                     style: TextStyles.mainVariantTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   const SizedBox(
//                                     height: 25,
//                                   ),
//                                   Text(
//                                     AppTexts.contactTijoreeReceiveNewLink.tr,
//                                     style: TextStyles.warningSubTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ],
//                               ),
//                             );
//                           } else if (controller.linkExpired.value) {
//                             return SizedBox(
//                               width: screen.width > 600
//                                   ? screen.width > 1000
//                                       ? 1000 * 0.35
//                                       : screen.width * 0.35
//                                   : screen.width,
//                               height: screen.height * 0.75,
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppTexts.thisLinkExpired.tr,
//                                     style: TextStyles.mainVariantTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   const SizedBox(
//                                     height: 25,
//                                   ),
//                                   Text(
//                                     AppTexts.contactTijoreeReceiveNewLink.tr,
//                                     style: TextStyles.warningSubTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ],
//                               ),
//                             );
//                           } else if (kDebugMode
//                               ? false
//                               : controller.isOnBoarded.value) {
//                             return SizedBox(
//                               width: screen.width > 600
//                                   ? screen.width > 1000
//                                       ? 1000 * 0.35
//                                       : screen.width * 0.35
//                                   : screen.width,
//                               height: screen.height * 0.75,
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppTexts.thankYou.tr,
//                                     style: TextStyles.mainTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   const SizedBox(
//                                     height: 25,
//                                   ),
//                                   Text(
//                                     AppTexts
//                                         .accountWillBeActivatedWithin24Hours.tr,
//                                     style: TextStyles.successSubTitle,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }
//                           return Column(
//                             mainAxisSize: MainAxisSize.min,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 AppTexts.welcome.tr,
//                                 style: TextStyles.mainTitle,
//                               ),
//                               const SizedBox(
//                                 height: 4,
//                               ),
//                               Text(
//                                 AppTexts.fewClicksAwayFromVerifyingYourself.tr,
//                                 style: TextStyles.subTitle,
//                               ),
//                               const SizedBox(
//                                 height: 10,
//                               ),
//                               Obx(
//                                 () => Text(
//                                   controller.businessName.value,
//                                   style: TextStyles.mutedHeader,
//                                 ),
//                               ),
//                               const SizedBox(
//                                 height: 10,
//                               ),
//                               SizedBox(
//                                 width: screen.width > 600
//                                     ? screen.width > 1000
//                                         ? 1000 * 0.35
//                                         : screen.width * 0.35
//                                     : screen.width,
//                                 child: Form(
//                                   key: controller.formKey,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Obx(() => FormTextField(
//                                             inputTextFormatter: controller
//                                                 .mobileNumberFormatter,
//                                             keyboardType: TextInputType.phone,
//                                             autofillHints: const [
//                                               AutofillHints
//                                                   .telephoneNumberNational
//                                             ],
//                                             obscureText: true,
//                                             headerText: AppTexts
//                                                 .enterYourRegisteredMobileNumber
//                                                 .tr,
//                                             hintText:
//                                                 '${AppTexts.hintMobileNumber.tr}${controller.mobileNumberApi.value}',
//                                             txtCtrl: controller.mobileCtrl,
//                                             validator:
//                                                 controller.mobileValidator,
//                                             isValidated: controller
//                                                 .mobileValidated.value,
//                                             // onChanged:
//                                             //     controller.mobileOnChanged,
//                                           )),
//                                       Obx(() => FormTextField(
//                                             keyboardType:
//                                                 TextInputType.emailAddress,
//                                             autofillHints: const [
//                                               AutofillHints.email
//                                             ],
//                                             headerText: AppTexts
//                                                 .enterYourRegisteredEmailAddress
//                                                 .tr,
//                                             hintText:
//                                                 controller.emailHint.value,
//                                             txtCtrl: controller.emailCtrl,
//                                             validator:
//                                                 controller.emailValidator,
//                                             isValidated:
//                                                 controller.emailValidated.value,
//                                           )),
//                                       Obx(() => FormTextField(
//                                             // maskFormatter:
//                                             //     accountNumberMaskFormatter,
//                                             textFieldKey: controller.customerNumberFieldKey,
//                                             inputTextFormatter: [
//                                               controller.customerIdMask
//                                             ],
//                                             keyboardType: TextInputType.number,
//                                             headerText:
//                                                 AppTexts.enterYourCustomerID.tr,
//                                             hintText:
//                                                 '${AppTexts.hintCustomerId.tr}XXX', // ${controller.customerIdApi.value}',
//                                             txtCtrl: controller.customerIdCtrl,
//                                             validator:
//                                                 controller.customerIdValidator,
//                                             isValidated: controller
//                                                 .customerIdValidated.value,
//                                             onChanged:
//                                                 controller.customerIdOnChanged,
//                                           )),
//                                       // FormTextField(
//                                       //   headerText: AppTexts
//                                       //       .enterYourRelationshipManager.tr,
//                                       //   hintText:
//                                       //       '${AppTexts.hintRelationshipManager.tr}XXX', // ${controller.customerIdApi.value}',
//                                       //   txtCtrl:
//                                       //       controller.relationshipManagerCtrl,
//                                       //   validator: controller
//                                       //       .relationshipManagerValidator,
//                                       // ),
//                                       Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Expanded(
//                                             child: Obx(() => FormTextField(
//                                                   isEnabled: !controller
//                                                       .acNoApiValidated.value,
//                                                   textFieldKey:
//                                                       controller.acNoFieldKey,
//                                                   inputTextFormatter: [
//                                                     controller.acNoMask
//                                                   ],
//                                                   manualValidation: true,
//                                                   keyboardType:
//                                                       TextInputType.number,
//                                                   headerText: AppTexts
//                                                       .enterYourAccountNumber
//                                                       .tr,
//                                                   hintText:
//                                                       '${AppTexts.hintAccountNumber.tr}XXXX', //${controller.acNumberApi.value}',
//                                                   txtCtrl: controller.acNoCtrl,
//                                                   validator:
//                                                       controller.acNoValidator,
//                                                   isValidated: controller
//                                                       .acNoValidated.value,
//                                                 )),
//                                           ),
//                                           const SizedBox(width: 10),
//                                           Column(
//                                             mainAxisSize: MainAxisSize.min,
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.start,
//                                             children: [
//                                               const Text(
//                                                 '',
//                                                 style:
//                                                     TextStyles.textfieldHeader,
//                                               ),
//                                               const SizedBox(
//                                                 height: 4,
//                                               ),
//                                               Obx(() => FilledButton(
//                                                   onPressed: controller
//                                                               .acNoApiValidated
//                                                               .value ||
//                                                           controller
//                                                               .isVerifyButtonLoading
//                                                               .value
//                                                       ? null
//                                                       : controller
//                                                           .verifyAccountNumber,
//                                                   style: FilledButton.styleFrom(
//                                                       minimumSize: const Size(
//                                                           100, 48),
//                                                       backgroundColor:
//                                                           AppColorUtils
//                                                               .purpleGradientFirst,
//                                                       shape:
//                                                           RoundedRectangleBorder(
//                                                               borderRadius:
//                                                                   BorderRadius
//                                                                       .circular(
//                                                                           5))),
//                                                   child: Obx(() {
//                                                     if (controller
//                                                         .isVerifyButtonLoading
//                                                         .value) {
//                                                       return const SizedBox(
//                                                         height: 15,
//                                                         width: 15,
//                                                         child:
//                                                             CircularProgressIndicator(
//                                                           strokeWidth: 2,
//                                                           valueColor:
//                                                               AlwaysStoppedAnimation<
//                                                                       Color>(
//                                                                   Colors.white),
//                                                         ),
//                                                       );
//                                                     }
//                                                     return const Text('Verify');
//                                                   }))),
//                                             ],
//                                           )
//                                         ],
//                                       ),
//                                       // Obx(() => FormTextField(
//                                       //       // maskFormatter: controller.ifscMask,
//                                       //       allCaps: true,
//                                       //       inputTextFormatter: [
//                                       //         LengthLimitingTextInputFormatter(
//                                       //             11)
//                                       //       ],
//                                       //       prefixText: AppTexts.yesbIfscPrefix,
//                                       //       headerText:
//                                       //           AppTexts.enterYourIfscCode.tr,
//                                       //       hintText: AppTexts.hintIfscCode.tr,
//                                       //       txtCtrl: controller.ifscCtrl,
//                                       //       validator: controller.ifscValidator,
//                                       //       isValidated:
//                                       //           controller.ifscValidated.value,
//                                       //       onChanged: controller.ifscOnChanged,
//                                       //     )),
//                                       Text(
//                                         AppTexts
//                                             .thisLinkWillExpireWithin24Hrs.tr,
//                                         style: TextStyles.warningTextStyle,
//                                       ),
//                                       const SizedBox(
//                                         height: 15,
//                                       ),
//                                       Row(
//                                         children: [
//                                           Obx(() => Checkbox(
//                                               shape: RoundedRectangleBorder(
//                                                   borderRadius:
//                                                       BorderRadius.circular(3)),
//                                               side: const BorderSide(
//                                                   color: ColorUtils
//                                                       .checkboxBorderColor),
//                                               value: controller
//                                                   .checkBoxValue.value,
//                                               onChanged:
//                                                   controller.checkBoxOnChange)),
//                                           const SizedBox(
//                                             width: 4,
//                                           ),
//                                           Text.rich(TextSpan(
//                                               text: AppTexts.iHaveReadAll.tr,
//                                               children: [
//                                                 WidgetSpan(
//                                                   child: InkWell(
//                                                     onTap: HelperFunctions
//                                                         .openTermsAndConditions,
//                                                     child: Text(
//                                                       AppTexts
//                                                           .termsAndConditions
//                                                           .tr,
//                                                       style: const TextStyle(
//                                                           color: ColorUtils
//                                                               .checkboxUnderlineTextColor,
//                                                           decoration:
//                                                               TextDecoration
//                                                                   .underline),
//                                                     ),
//                                                   ),
//                                                 )
//                                               ],
//                                               style: const TextStyle(
//                                                   color: ColorUtils
//                                                       .checkboxTextColor)))
//                                         ],
//                                       ),
//                                       const SizedBox(
//                                         height: 8,
//                                       ),
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: [
//                                           FilledButton(
//                                               style: FilledButton.styleFrom(
//                                                   disabledBackgroundColor:
//                                                       ColorUtils.primaryColor
//                                                           .withOpacity(0.5),
//                                                   disabledForegroundColor:
//                                                       ColorUtils.whiteColor,
//                                                   shape: RoundedRectangleBorder(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                               5)),
//                                                   padding: const EdgeInsets
//                                                           .symmetric(
//                                                       horizontal: 48.5,
//                                                       vertical: 20)),
//                                               onPressed:
//                                                   controller.onFormSubmit,
//                                               child: Obx(() {
//                                                 if (controller
//                                                     .isSubmitLoading.value) {
//                                                   return const SizedBox(
//                                                     height: 20,
//                                                     width: 20,
//                                                     child:
//                                                         CircularProgressIndicator(
//                                                       strokeWidth: 2,
//                                                       valueColor:
//                                                           AlwaysStoppedAnimation<
//                                                                   Color>(
//                                                               ColorUtils
//                                                                   .whiteColor),
//                                                     ),
//                                                   );
//                                                 }
//                                                 return Text(AppTexts.submit.tr);
//                                               })),
//                                         ],
//                                       )
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           );
//                         })
//                       ]))))
//     ])));
//   }
// }
//
// class FormTextField extends StatelessWidget {
//   final String headerText;
//   final String hintText;
//   final TextEditingController txtCtrl;
//   final String? Function(String?)? validator;
//   final Function(String?)? onChanged;
//   final bool isValidated;
//   final List<TextInputFormatter>? inputTextFormatter;
//   final TextInputType? keyboardType;
//   final Iterable<String>? autofillHints;
//   final bool allCaps;
//   final bool obscureText;
//   final String? prefixText;
//   final Key? textFieldKey;
//   final bool manualValidation;
//   final double? height;
//   final bool? isEnabled;
//
//   const FormTextField({
//     super.key,
//     required this.headerText,
//     required this.hintText,
//     required this.txtCtrl,
//     this.validator,
//     this.onChanged,
//     this.isValidated = false,
//     this.keyboardType,
//     this.autofillHints,
//     this.obscureText = false,
//     this.inputTextFormatter,
//     this.allCaps = false,
//     this.prefixText,
//     this.textFieldKey,
//     this.manualValidation = false,
//     this.height,
//     this.isEnabled,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           headerText,
//           style: TextStyles.textfieldHeader,
//         ),
//         const SizedBox(
//           height: 5,
//         ),
//         SizedBox(
//           height: height,
//           child: TextFormField(
//             key: textFieldKey,
//             enabled: isEnabled,
//             textCapitalization: allCaps
//                 ? TextCapitalization.characters
//                 : TextCapitalization.none,
//             autovalidateMode: manualValidation
//                 ? AutovalidateMode.disabled
//                 : AutovalidateMode.onUserInteraction,
//             onChanged: onChanged,
//             controller: txtCtrl,
//             validator: validator,
//             inputFormatters: inputTextFormatter,
//             keyboardType: keyboardType,
//             autofillHints: autofillHints,
//             obscureText: obscureText,
//             style: TextStyles.textfieldContent,
//             decoration: InputDecoration(
//                 suffixIcon: isValidated ? const Icon(Icons.done) : null,
//                 suffixIconColor: isValidated ? Colors.green : null,
//                 isDense: true,
//                 errorMaxLines: 2,
//                 prefixIcon: prefixText != null
//                     ? Padding(
//                         padding: const EdgeInsets.only(left: 10),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(prefixText!,
//                                 style: TextStyles.textfieldContent),
//                           ],
//                         ),
//                       )
//                     : null,
//                 prefixStyle: TextStyles.textfieldContent,
//                 enabledBorder: isValidated
//                     ? OutlineInputBorder(
//                         borderSide: const BorderSide(color: Colors.green),
//                         borderRadius: BorderRadius.circular(5))
//                     : OutlineInputBorder(
//                         borderSide:
//                             const BorderSide(color: ColorUtils.textfieldColor),
//                         borderRadius: BorderRadius.circular(5)),
//                 focusedBorder: isValidated
//                     ? OutlineInputBorder(
//                         borderSide: const BorderSide(color: Colors.green),
//                         borderRadius: BorderRadius.circular(5))
//                     : null,
//                 border: isValidated
//                     ? OutlineInputBorder(
//                         borderSide: const BorderSide(color: Colors.green),
//                         borderRadius: BorderRadius.circular(5))
//                     : OutlineInputBorder(
//                         borderSide:
//                             const BorderSide(color: ColorUtils.textfieldColor),
//                         borderRadius: BorderRadius.circular(5)),
//                 hintText: hintText,
//                 hintStyle: TextStyles.textFieldHint),
//           ),
//         ),
//         const SizedBox(
//           height: 15,
//         ),
//       ],
//     );
//   }
// }
