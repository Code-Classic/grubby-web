import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';

import '../../utils/app_color_utils.dart';
import '../../utils/png_utils.dart';
import '../../utils/svg_utils.dart';

class KycDocumentScreen extends GetResponsiveView<HomeController> {
  KycDocumentScreen({super.key}) : super(alwaysUseBuilder: false);

  @override
  Widget builder() {
    return Scaffold(
      backgroundColor: AppColorUtils.whiteColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: SizedBox(
              width: Get.width > 980 ? 980 : Get.width,
              child: Obx(
                () => controller.isTokenValid.value == false
                    ? Center(
                        child: SizedBox(
                          width: screen.width > 600
                              ? screen.width > 1000
                                  ? 1000 * 0.35
                                  : screen.width * 0.35
                              : screen.width,
                          height: screen.height * 0.75,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'This link is invalid'.tr,
                                style: TextStyles.mainVariantTitle,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(
                                height: 25,
                              ),
                              Text(
                                'Please contact Tijoree to receive a new URL. The URL will be active for 24 hours'
                                    .tr,
                                style: TextStyles.warningSubTitle,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Image.asset(
                              PngUtils.tijoreeLogo,
                              width: 100,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Onboarding KYC for Tijoree',
                              style: TextStyles.mainVariantTitle.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColorUtils.blackColor),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Please note that this portal’s file sharing follows a more secure file transfer process than standard email channels with bank-grade 256-bit and 2-way SSL encryption. These documents will not be shared with any entity other than the relevant partner bank.',
                              style: TextStyles.subTitle.copyWith(
                                  color: AppColorUtils.blackColor
                                      .withOpacity(0.8)),
                            ),
                            const SizedBox(
                              height: 24,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(20),
                                      topRight: Radius.circular(20)),
                                  border: Border.all(
                                      color: AppColorUtils.kTableBorderColor)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Document Name',
                                      style: TextStyles.successSubTitle
                                          .copyWith(
                                              color: AppColorUtils.blackColor,
                                              fontSize: 18),
                                    ),
                                    Obx(
                                      () => Row(
                                        children: [
                                          if (controller.isFileUploaded.value ==
                                              true)
                                            Text(
                                              'Your progress has been saved to draft',
                                              style: TextStyles.textfieldContent
                                                  .copyWith(
                                                      color: AppColorUtils
                                                          .blackColor
                                                          .withOpacity(0.75),
                                                      fontWeight:
                                                          FontWeight.w300),
                                            ),
                                          const SizedBox(width: 24),
                                          if (controller.orgsDocs.isNotEmpty)
                                            if (controller.orgStatus.value
                                                    .toLowerCase() !=
                                                'approved' && controller.orgStatus.value
                                                .toLowerCase() !=
                                                'uploaded')
                                              MouseRegion(
                                                cursor:
                                                    SystemMouseCursors.click,
                                                child: SizedBox(
                                                  width: 141,
                                                  height: 40,
                                                  child: Material(
                                                    surfaceTintColor:
                                                        AppColorUtils
                                                            .backGroundColor,
                                                    color: AppColorUtils
                                                        .kFoundationPurple700,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            64),
                                                    child: InkWell(
                                                      onTap: () => controller
                                                          .submitDocument(),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              64),
                                                      child: Center(
                                                        child: Text(
                                                          "Submit",
                                                          style: TextStyles
                                                              .subTitle
                                                              .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: AppColorUtils
                                                                      .whiteColor),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _buildDocumentList(),
                          ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentList() {
    return Expanded(
      child: Obx(
        () => ListView.builder(
          itemCount: controller.orgsDocs.length,
          itemBuilder: (context, index) {
            return Material(
              color: AppColorUtils.whiteColor,
              borderRadius: BorderRadius.circular(8),
              borderOnForeground: true,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColorUtils.kTableBorderColor),
                    left: BorderSide(color: AppColorUtils.kTableBorderColor),
                    right: BorderSide(color: AppColorUtils.kTableBorderColor),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              controller.orgsDocs[index].title ?? '-',
                              style: TextStyles.textfieldContent.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppColorUtils.blackColor),
                            ),
                            const SizedBox(width: 24),
                            if (controller.orgsDocs[index].formatNeeded == true)
                              SizedBox(
                                width: 140,
                                child: InkWell(
                                  onTap: () => controller.downloadFormat(
                                      controller.orgsDocs[index].formatPath),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.file_download_outlined,
                                          color: AppColorUtils
                                              .kFoundationPurple700,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "Download Format",
                                          style: TextStyles.textfieldContent
                                              .copyWith(
                                                  color: AppColorUtils
                                                      .kFoundationPurple700),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            if (controller.orgsDocs[index].formatNeeded == true)
                              const SizedBox(width: 8),
                            if (controller.orgsDocs[index].formatNeeded == true)
                              Text(
                                "(Please use format before uploading)",
                                style: TextStyles.textfieldContent.copyWith(
                                    fontWeight: FontWeight.w300,
                                    color: AppColorUtils.blackColor),
                              ),
                          ],
                        ),
                        if (controller
                            .orgsDocs[index].fileResponses!.isNotEmpty)
                          SizedBox(
                            width: 85,
                            height: 24,
                            child: Material(
                              surfaceTintColor: AppColorUtils.backGroundColor,
                              color: AppColorUtils.whiteColor,
                              borderRadius: BorderRadius.circular(72),
                              elevation: 2,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: AppColorUtils.successColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Uploaded",
                                    style: TextStyles.textfieldHeader.copyWith(
                                        color: AppColorUtils.blackColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (controller.orgsDocs[index].description != null)
                      const SizedBox(
                        height: 8,
                      ),
                    if (controller.orgsDocs[index].description != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 150),
                        child: Text(
                          controller.orgsDocs[index].description!,
                          style: TextStyles.textfieldContent.copyWith(
                              fontWeight: FontWeight.w300,
                              color: AppColorUtils.mediumRed),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 3,
                        ),
                      ),
                    const SizedBox(
                      height: 16,
                    ),
                    Row(
                      children: [
                        if (controller.orgsDocs[index].fileResponses!.isEmpty)
                          SizedBox(
                            width: 124,
                            height: 36,
                            child: Material(
                              surfaceTintColor: AppColorUtils.backGroundColor,
                              color: AppColorUtils.whiteColor,
                              borderRadius: BorderRadius.circular(72),
                              elevation: 4,
                              child: InkWell(
                                onTap: () => controller.uploadInvoice(
                                    controller.orgsDocs[index].id!,
                                    controller.uniqueId!),
                                borderRadius: BorderRadius.circular(72),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      SvgUtils.addFileIcon,
                                      height: 18,
                                      width: 18,
                                      //fit: BoxFit.scaleDown,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Upload File",
                                      style: Get.textTheme.bodyMedium?.copyWith(
                                          fontSize: 15,
                                          height: 0,
                                          color: AppColorUtils
                                              .kFoundationPurple700),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (controller
                            .orgsDocs[index].fileResponses!.isNotEmpty)
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              runSpacing: 16,
                              children: [
                                ...List.generate(
                                  controller
                                      .orgsDocs[index].fileResponses!.length,
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: SizedBox(
                                      height: 36,
                                      child: Material(
                                        surfaceTintColor:
                                            AppColorUtils.backGroundColor,
                                        color: controller
                                                    .orgsDocs[index]
                                                    .fileResponses?[e]
                                                    .kycDocStatus
                                                    ?.toLowerCase() ==
                                                'reject'
                                            ? AppColorUtils.lightRedColor
                                            : AppColorUtils.kTableBorderColor,
                                        borderRadius: BorderRadius.circular(72),
                                        child: InkWell(
                                          onTap: () => controller.downloadFile(
                                              controller.orgsDocs[index]
                                                      .fileResponses?[e].path ??
                                                  ''),
                                          borderRadius:
                                              BorderRadius.circular(72),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 8, right: 10),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  height: 20,
                                                  width: 24,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            50),
                                                    color: AppColorUtils
                                                        .whiteColor,
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      '#${e + 1}',
                                                      style: TextStyles
                                                          .warningTextStyle
                                                          .copyWith(
                                                              color: AppColorUtils
                                                                  .blackColor),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  controller
                                                          .orgsDocs[index]
                                                          .fileResponses?[e]
                                                          .filename ??
                                                      '-',
                                                  style: TextStyles
                                                      .textfieldContent,
                                                ),
                                                if (controller
                                                        .orgsDocs[index]
                                                        .fileResponses?[e]
                                                        .kycDocStatus
                                                        ?.toLowerCase() !=
                                                    'approve')
                                                  const SizedBox(width: 24),
                                                if (controller
                                                        .orgsDocs[index]
                                                        .fileResponses?[e]
                                                        .kycDocStatus
                                                        ?.toLowerCase() !=
                                                    'approve')
                                                  InkWell(
                                                    onTap: () =>
                                                        controller.deleteFile(
                                                            controller
                                                                .orgsDocs[index]
                                                                .fileResponses?[
                                                                    e]
                                                                .fileId,
                                                            controller
                                                                .uniqueId),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            40),
                                                    child: SvgPicture.asset(
                                                      SvgUtils.deleteMinusIcon,
                                                      height: 16,
                                                      width: 16,
                                                      fit: BoxFit.fill,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (controller
                                    .orgsDocs[index].fileResponses!.isNotEmpty)
                                  SizedBox(
                                    width: 56,
                                    height: 36,
                                    child: Material(
                                      surfaceTintColor:
                                          AppColorUtils.backGroundColor,
                                      color: AppColorUtils.whiteColor,
                                      elevation: 4,
                                      borderRadius: BorderRadius.circular(64),
                                      child: InkWell(
                                        onTap: () {
                                          if (controller
                                              .orgsDocs[index].fileResponses!
                                              .every((h) =>
                                                  h.kycDocStatus
                                                      ?.toLowerCase() ==
                                                  'approve')) {
                                          } else {
                                            controller.uploadInvoice(
                                                controller.orgsDocs[index].id!,
                                                controller.uniqueId!);
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(64),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 19, vertical: 9),
                                          child: Opacity(
                                            opacity: controller.orgsDocs[index]
                                                    .fileResponses!
                                                    .every((h) =>
                                                        h.kycDocStatus
                                                            ?.toLowerCase() ==
                                                        'approve')
                                                ? 0.3
                                                : 1,
                                            child: SvgPicture.asset(
                                              SvgUtils.addFileIcon,
                                              height: 16,
                                              width: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (controller.orgsDocs[index].fileResponses!.isNotEmpty)
                      if (controller
                              .orgsDocs[index].fileResponses?.first.kycDocStatus
                              ?.toLowerCase() ==
                          'reject')
                        const SizedBox(height: 16),
                    if (controller.orgsDocs[index].fileResponses!.isNotEmpty)
                      if (controller
                              .orgsDocs[index].fileResponses?.first.kycDocStatus
                              ?.toLowerCase() ==
                          'reject')
                        Text(
                          'Document not satisfactory, please review and replace.',
                          style: TextStyles.textfieldContent
                              .copyWith(color: AppColorUtils.mediumRed),
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
