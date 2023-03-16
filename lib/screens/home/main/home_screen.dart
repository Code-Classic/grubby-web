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
  final customerIdMaskFormatter = MaskTextInputFormatter(mask: '###-####-####');

  @override
  Widget builder() {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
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
                      Obx(() => controller.linkExpired.value
                          ? SizedBox(
                              width: screen.width > 600
                                  ? screen.width > 1000
                                      ? 1000 * 0.35
                                      : screen.width * 0.35
                                  : screen.width,
                              height: screen.height * 0.75,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    AppTexts.thisLinkExpired,
                                    style: TextStyles.mainTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(
                                    height: 25,
                                  ),
                                  Text(
                                    AppTexts.contactTijoreeReceiveNewLink,
                                    style: TextStyles.successSubTitle,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : Obx(() => controller.isOnBoarded.value
                              ? SizedBox(
                                  width: screen.width > 600
                                      ? screen.width > 1000
                                          ? 1000 * 0.35
                                          : screen.width * 0.35
                                      : screen.width,
                                  height: screen.height * 0.75,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        AppTexts.thankYou,
                                        style: TextStyles.mainTitle,
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(
                                        height: 25,
                                      ),
                                      Text(
                                        AppTexts
                                            .accountWillBeActivatedWithin24Hours,
                                        style: TextStyles.successSubTitle,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      AppTexts.welcome,
                                      style: TextStyles.mainTitle,
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ),
                                    const Text(
                                      AppTexts
                                          .fewClicksAwayFromVerifyingYourself,
                                      style: TextStyles.subTitle,
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    const Text(
                                      AppTexts.businessName,
                                      style: TextStyles.mutedHeader,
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
                                                  keyboardType:
                                                      TextInputType.phone,
                                                  autofillHints: const [
                                                    AutofillHints
                                                        .telephoneNumberNational
                                                  ],
                                                  textFieldKey:
                                                      controller.mobileFieldKey,
                                                  headerText: AppTexts
                                                      .enterYourRegisteredMobileNumber,
                                                  hintText:
                                                      AppTexts.hintMobileNumber,
                                                  txtCtrl:
                                                      controller.mobileCtrl,
                                                  validator: controller
                                                      .mobileValidator,
                                                  isValidated: controller
                                                      .mobileValidated.value,
                                                  onChanged: controller
                                                      .mobileOnChanged,
                                                )),
                                            Obx(() => FormTextField(
                                                  keyboardType: TextInputType
                                                      .emailAddress,
                                                  autofillHints: const [
                                                    AutofillHints.email
                                                  ],
                                                  textFieldKey:
                                                      controller.emailFieldKey,
                                                  headerText: AppTexts
                                                      .enterYourRegisteredEmailAddress,
                                                  hintText:
                                                      AppTexts.hintEmailAddress,
                                                  txtCtrl: controller.emailCtrl,
                                                  validator:
                                                      controller.emailValidator,
                                                  isValidated: controller
                                                      .emailValidated.value,
                                                  onChanged:
                                                      controller.emailOnChanged,
                                                )),
                                            Obx(() => FormTextField(
                                                  maskFormatter:
                                                      customerIdMaskFormatter,
                                                  textFieldKey: controller
                                                      .customerIdFieldKey,
                                                  headerText: AppTexts
                                                      .enterYourCustomerID,
                                                  hintText:
                                                      AppTexts.hintCustomerId,
                                                  txtCtrl:
                                                      controller.customerIdCtrl,
                                                  validator: controller
                                                      .customerIdValidator,
                                                  isValidated: controller
                                                      .customerIdValidated
                                                      .value,
                                                  onChanged: controller
                                                      .customerIdOnChanged,
                                                )),
                                            Obx(() => FormTextField(
                                                  textFieldKey:
                                                      controller.acNoFieldKey,
                                                  headerText: AppTexts
                                                      .enterYourAccountNumber,
                                                  hintText: AppTexts
                                                      .hintAccountNumber,
                                                  txtCtrl: controller.acNoCtrl,
                                                  validator:
                                                      controller.acNoValidator,
                                                  isValidated: controller
                                                      .acNoValidated.value,
                                                  onChanged:
                                                      controller.acNoOnChanged,
                                                )),
                                            const Text(
                                              AppTexts
                                                  .thisLinkWillExpireWithin24Hrs,
                                              style:
                                                  TextStyles.warningTextStyle,
                                            ),
                                            const SizedBox(
                                              height: 15,
                                            ),
                                            Row(
                                              children: [
                                                Obx(() => Checkbox(
                                                    shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(3)),
                                                    side: const BorderSide(
                                                        color: ColorUtils
                                                            .checkboxBorderColor),
                                                    value: controller
                                                        .checkBoxValue.value,
                                                    onChanged: controller
                                                        .checkBoxOnChange)),
                                                const SizedBox(
                                                  width: 4,
                                                ),
                                                const Text.rich(TextSpan(
                                                    text: AppTexts.iHaveReadAll,
                                                    children: [
                                                      TextSpan(
                                                          text: AppTexts
                                                              .termsAndConditions,
                                                          style: TextStyle(
                                                              color: ColorUtils
                                                                  .checkboxUnderlineTextColor,
                                                              decoration:
                                                                  TextDecoration
                                                                      .underline))
                                                    ],
                                                    style: TextStyle(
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
                                                                .withOpacity(
                                                                    0.5),
                                                        disabledForegroundColor:
                                                            ColorUtils
                                                                .whiteColor,
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                    5)),
                                                        padding: const EdgeInsets.symmetric(
                                                            horizontal: 48.5,
                                                            vertical: 20)),
                                                    onPressed: controller
                                                            .isSubmitButtonEnabled
                                                            .value
                                                        ? controller.onFormSubmit
                                                        : null,
                                                    child: const Text(AppTexts.submit))),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )))
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  const FormTextField(
      {super.key,
      required this.headerText,
      required this.hintText,
      required this.txtCtrl,
      this.validator,
      this.onChanged,
      this.isValidated = false,
      this.textFieldKey,
      this.maskFormatter,
      this.keyboardType,
      this.autofillHints});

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
