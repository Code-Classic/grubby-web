import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:tijoree_current_onboard/components/form_card.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';
import 'package:tijoree_current_onboard/utils/app_texts.dart';
import 'package:tijoree_current_onboard/utils/color_utils.dart';
import 'package:tijoree_current_onboard/utils/png_utils.dart';
import 'package:tijoree_current_onboard/utils/svg_utils.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';

class Home extends GetResponsiveView<HomeController> {
  Home({super.key}) : super(alwaysUseBuilder: false);

  //customer id will be numeric and have a length of 8 digits
  final accountNumberMaskFormatter =
      MaskTextInputFormatter(mask: '###-####-####');

  @override
  Widget builder() {
    return Scaffold(
        body: SafeArea(
            child: Stack(children: [
      SvgPicture.asset(
        SvgUtils.bgImage,
        height: Get.height * 2,
        fit: BoxFit.cover,
      ),
      Center(
          child: SingleChildScrollView(
              child: FormCard(
                  screenWidth: screen.width,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Image.asset(
                          PngUtils.tijoreeYesBank,
                          width: 100,
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Obx(() {
                          if (controller.loadedData.value == false) {
                            return const CircularProgressIndicator.adaptive();
                          }

                          if (controller.alreadyActivated.value) {
                            return SizedBox(
                              width: screen.width > 600
                                  ? screen.width > 1000
                                      ? 1000 * 0.35
                                      : screen.width * 0.35
                                  : screen.width,
                              height: screen.height * 0.75,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppTexts.accountAlreadyOnBoardedTitle.tr,
                                    style: TextStyles.mainVariantTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(
                                    height: 25,
                                  ),
                                  Text(
                                    AppTexts.thisAccountAlreadyOnBoarded.tr,
                                    style: TextStyles.warningSubTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }

                          if (controller.linkInvalid.value) {
                            return SizedBox(
                              width: screen.width > 600
                                  ? screen.width > 1000
                                      ? 1000 * 0.35
                                      : screen.width * 0.35
                                  : screen.width,
                              height: screen.height * 0.75,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppTexts.thisLinkInvalid.tr,
                                    style: TextStyles.mainVariantTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(
                                    height: 25,
                                  ),
                                  Text(
                                    AppTexts.contactTijoreeReceiveNewLink.tr,
                                    style: TextStyles.warningSubTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          } else if (controller.linkExpired.value) {
                            return SizedBox(
                              width: screen.width > 600
                                  ? screen.width > 1000
                                      ? 1000 * 0.35
                                      : screen.width * 0.35
                                  : screen.width,
                              height: screen.height * 0.75,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppTexts.thisLinkExpired.tr,
                                    style: TextStyles.mainVariantTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(
                                    height: 25,
                                  ),
                                  Text(
                                    AppTexts.contactTijoreeReceiveNewLink.tr,
                                    style: TextStyles.warningSubTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          } else if (controller.isOnBoarded.value) {
                            return SizedBox(
                              width: screen.width > 600
                                  ? screen.width > 1000
                                      ? 1000 * 0.35
                                      : screen.width * 0.35
                                  : screen.width,
                              height: screen.height * 0.75,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppTexts.thankYou.tr,
                                    style: TextStyles.mainTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(
                                    height: 25,
                                  ),
                                  Text(
                                    AppTexts
                                        .accountWillBeActivatedWithin24Hours.tr,
                                    style: TextStyles.successSubTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            );
                          }
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppTexts.welcome.tr,
                                style: TextStyles.mainTitle,
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Text(
                                AppTexts.fewClicksAwayFromVerifyingYourself.tr,
                                style: TextStyles.subTitle,
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Obx(
                                () => Text(
                                  controller.businessName.value,
                                  style: TextStyles.mutedHeader,
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                width: screen.width > 600
                                    ? screen.width > 1000
                                        ? 1000 * 0.35
                                        : screen.width * 0.35
                                    : screen.width,
                                child: Form(
                                  key: controller.formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Obx(() => FormTextField(
                                            keyboardType: TextInputType.phone,
                                            autofillHints: const [
                                              AutofillHints
                                                  .telephoneNumberNational
                                            ],
                                            obscureText: true,
                                            textFieldKey:
                                                controller.mobileFieldKey,
                                            headerText: AppTexts
                                                .enterYourRegisteredMobileNumber
                                                .tr,
                                            hintText:
                                                AppTexts.hintMobileNumber.tr,
                                            txtCtrl: controller.mobileCtrl,
                                            validator:
                                                controller.mobileValidator,
                                            isValidated: controller
                                                .mobileValidated.value,
                                            // onChanged:
                                            //     controller.mobileOnChanged,
                                          )),
                                      Obx(() => FormTextField(
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            autofillHints: const [
                                              AutofillHints.email
                                            ],
                                            textFieldKey:
                                                controller.emailFieldKey,
                                            headerText: AppTexts
                                                .enterYourRegisteredEmailAddress
                                                .tr,
                                            hintText:
                                                AppTexts.hintEmailAddress.tr,
                                            txtCtrl: controller.emailCtrl,
                                            validator:
                                                controller.emailValidator,
                                            isValidated:
                                                controller.emailValidated.value,
                                          )),
                                      Obx(() => FormTextField(
                                            // maskFormatter:
                                            //     accountNumberMaskFormatter,
                                            textFieldKey:
                                                controller.customerIdFieldKey,
                                            headerText:
                                                AppTexts.enterYourCustomerID.tr,
                                            hintText:
                                                AppTexts.hintCustomerId.tr,
                                            txtCtrl: controller.customerIdCtrl,
                                            validator:
                                                controller.customerIdValidator,
                                            isValidated: controller
                                                .customerIdValidated.value,
                                            onChanged:
                                                controller.customerIdOnChanged,
                                          )),
                                      Obx(() => FormTextField(
                                            textFieldKey:
                                                controller.acNoFieldKey,
                                            headerText: AppTexts
                                                .enterYourAccountNumber.tr,
                                            hintText:
                                                AppTexts.hintAccountNumber.tr,
                                            txtCtrl: controller.acNoCtrl,
                                            validator: controller.acNoValidator,
                                            isValidated:
                                                controller.acNoValidated.value,
                                            onChanged: controller.acNoOnChanged,
                                          )),
                                      Text(
                                        AppTexts
                                            .thisLinkWillExpireWithin24Hrs.tr,
                                        style: TextStyles.warningTextStyle,
                                      ),
                                      const SizedBox(
                                        height: 15,
                                      ),
                                      Row(
                                        children: [
                                          Obx(() => Checkbox(
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(3)),
                                              side: const BorderSide(
                                                  color: ColorUtils
                                                      .checkboxBorderColor),
                                              value: controller
                                                  .checkBoxValue.value,
                                              onChanged:
                                                  controller.checkBoxOnChange)),
                                          const SizedBox(
                                            width: 4,
                                          ),
                                          Text.rich(TextSpan(
                                              text: AppTexts.iHaveReadAll.tr,
                                              children: [
                                                TextSpan(
                                                    text: AppTexts
                                                        .termsAndConditions.tr,
                                                    style: const TextStyle(
                                                        color: ColorUtils
                                                            .checkboxUnderlineTextColor,
                                                        decoration:
                                                            TextDecoration
                                                                .underline))
                                              ],
                                              style: const TextStyle(
                                                  color: ColorUtils
                                                      .checkboxTextColor)))
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Obx(() => FilledButton(
                                              style: FilledButton.styleFrom(
                                                  disabledBackgroundColor:
                                                      ColorUtils.primaryColor
                                                          .withOpacity(0.5),
                                                  disabledForegroundColor:
                                                      ColorUtils.whiteColor,
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5)),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 48.5,
                                                          vertical: 20)),
                                              onPressed: controller
                                                      .isSubmitButtonEnabled
                                                      .value
                                                  ? controller.onFormSubmit
                                                  : null,
                                              child: Text(AppTexts.submit.tr))),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        })
                      ]))))
    ])));
  }
}

class FormTextField extends StatelessWidget {
  final String headerText;
  final String hintText;
  final TextEditingController txtCtrl;
  final String? Function(String?)? validator;
  final Function(String?)? onChanged;
  final Key? textFieldKey;
  final bool isValidated;
  final MaskTextInputFormatter? maskFormatter;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;

  final bool obscureText;

  const FormTextField({
    super.key,
    required this.headerText,
    required this.hintText,
    required this.txtCtrl,
    this.validator,
    this.onChanged,
    this.isValidated = false,
    this.textFieldKey,
    this.maskFormatter,
    this.keyboardType,
    this.autofillHints,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          headerText,
          style: TextStyles.textfieldHeader,
        ),
        const SizedBox(
          height: 5,
        ),
        TextFormField(
          key: textFieldKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: onChanged,
          controller: txtCtrl,
          validator: validator,
          inputFormatters: maskFormatter != null ? [maskFormatter!] : null,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          obscureText: obscureText,
          decoration: InputDecoration(
              suffixIcon: isValidated ? const Icon(Icons.done) : null,
              suffixIconColor: isValidated ? Colors.green : null,
              isDense: true,
              enabledBorder: isValidated
                  ? OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.green),
                      borderRadius: BorderRadius.circular(5))
                  : OutlineInputBorder(
                      borderSide:
                          const BorderSide(color: ColorUtils.textfieldColor),
                      borderRadius: BorderRadius.circular(5)),
              focusedBorder: isValidated
                  ? OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.green),
                      borderRadius: BorderRadius.circular(5))
                  : null,
              border: isValidated
                  ? OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.green),
                      borderRadius: BorderRadius.circular(5))
                  : OutlineInputBorder(
                      borderSide:
                          const BorderSide(color: ColorUtils.textfieldColor),
                      borderRadius: BorderRadius.circular(5)),
              hintText: hintText,
              hintStyle: TextStyles.textFieldHint),
        ),
        const SizedBox(
          height: 15,
        ),
      ],
    );
  }
}
