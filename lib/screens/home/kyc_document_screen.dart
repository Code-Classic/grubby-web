import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:tijoree_current_onboard/controllers/home_controller.dart';
import 'package:tijoree_current_onboard/utils/text_styles.dart';

import '../../utils/app_color_utils.dart';
import '../../utils/png_utils.dart';
import '../../utils/svg_utils.dart';
import '../../widgets/tj_data_table.dart';

class KycDocumentScreen extends GetResponsiveView<HomeController> {
  KycDocumentScreen({super.key}) : super(alwaysUseBuilder: false);

  @override
  Widget builder() {
    return Scaffold(
      backgroundColor: AppColorUtils.whiteColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 200, vertical: 48),
          child: Column(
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
                style: TextStyles.subTitle
                    .copyWith(color: AppColorUtils.blackColor.withOpacity(0.8)),
              ),
              const SizedBox(
                height: 24,
              ),
              Expanded(child: _buildTable()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable() {
    return Expanded(
      child: Obx(
        () => TJDataTable(
          source: OrgTagsTable(controller),
          dataRowHeight: 156,
          columns: [
            DataColumn2(
              label: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Document Name'),
                  Row(
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: SizedBox(
                          width: 125,
                          height: 40,
                          child: Material(
                            surfaceTintColor: AppColorUtils.backGroundColor,
                            color: AppColorUtils.kTableBorderColor,
                            borderRadius: BorderRadius.circular(64),
                            child: InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(64),
                              child: Center(
                                child: Text(
                                  "Save Draft",
                                  style: TextStyles.subTitle
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: SizedBox(
                          width: 181,
                          height: 40,
                          child: Material(
                            surfaceTintColor: AppColorUtils.backGroundColor,
                            color: AppColorUtils.kFoundationPurple700,
                            borderRadius: BorderRadius.circular(64),
                            child: InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(64),
                              child: Center(
                                child: Text(
                                  "Submit Document",
                                  style: TextStyles.subTitle.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColorUtils.whiteColor),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          hidePaginator: true,
          rowsPerPage:
              controller.docLength.value == 0 ? 10 : controller.docLength.value,
        ),
      ),
    );
  }
}

class OrgTagsTable extends DataTableSource {
  final HomeController controller;

  OrgTagsTable(this.controller);

  @override
  DataRow? getRow(int index) {
    return DataRow.byIndex(
      index: index,
      color: const WidgetStatePropertyAll(Colors.transparent),
      //selected: controller.selectedRows.contains(controller.orgTags[index]),
      cells: [
        DataCell(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      controller.orgsDocs.elementAt(index).title ?? '-',
                      style: TextStyles.textfieldContent.copyWith(
                          fontSize: 15, color: AppColorUtils.blackColor),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (controller.orgsDocs
                        .elementAt(index)
                        .fileResponses!
                        .isNotEmpty)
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
                                style: TextStyles.textfieldHeader
                                    .copyWith(color: AppColorUtils.blackColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                if (controller.orgsDocs.elementAt(index).description != null)
                  const SizedBox(
                    height: 8,
                  ),
                if (controller.orgsDocs.elementAt(index).description != null)
                  SizedBox(
                    width: 600,
                    child: Text(
                      controller.orgsDocs.toList()[index].description!,
                      style: TextStyles.textfieldContent.copyWith(
                          fontWeight: FontWeight.w300,
                          color: AppColorUtils.mediumRed),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                const SizedBox(
                  height: 16,
                ),
                Row(
                  children: [
                    if (controller.orgsDocs
                        .elementAt(index)
                        .fileResponses!
                        .isEmpty)
                      SizedBox(
                        width: 124,
                        height: 36,
                        child: Material(
                          surfaceTintColor: AppColorUtils.backGroundColor,
                          color: AppColorUtils.whiteColor,
                          borderRadius: BorderRadius.circular(72),
                          elevation: 4,
                          child: InkWell(
                            onTap: () {},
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
                                      color:
                                          AppColorUtils.kFoundationPurple700),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (controller.orgsDocs
                        .elementAt(index)
                        .fileResponses!
                        .isEmpty)
                      const SizedBox(width: 12),
                    if (controller.orgsDocs
                        .elementAt(index)
                        .fileResponses!
                        .isNotEmpty)
                      Row(
                        children: [
                          ...List.generate(
                            controller.orgsDocs
                                .elementAt(index)
                                .fileResponses!
                                .length,
                            (e) => SizedBox(
                              height: 36,
                              child: Material(
                                surfaceTintColor: AppColorUtils.backGroundColor,
                                color: AppColorUtils.kTableBorderColor,
                                borderRadius: BorderRadius.circular(72),
                                child: InkWell(
                                  onTap: () {},
                                  borderRadius: BorderRadius.circular(72),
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
                                                BorderRadius.circular(50),
                                            color: AppColorUtils.whiteColor,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '#${e + 1}',
                                              style: TextStyles.warningTextStyle
                                                  .copyWith(
                                                      color: AppColorUtils
                                                          .blackColor),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          controller.orgsDocs
                                                  .elementAt(index)
                                                  .fileResponses?[e]
                                                  .filename ??
                                              '-',
                                          style: TextStyles.textfieldContent,
                                        ),
                                        const SizedBox(width: 24),
                                        InkWell(
                                          onTap: () {},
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
                        ],
                      ),
                    const SizedBox(width: 12),
                    if (controller.orgsDocs
                        .elementAt(index)
                        .fileResponses!
                        .isNotEmpty)
                      SizedBox(
                        width: 56,
                        height: 36,
                        child: Material(
                          surfaceTintColor: AppColorUtils.backGroundColor,
                          color: AppColorUtils.whiteColor,
                          elevation: 4,
                          borderRadius: BorderRadius.circular(64),
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(64),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 19, vertical: 9),
                              child: SvgPicture.asset(
                                SvgUtils.addFileIcon,
                                height: 16,
                                width: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 24),
                    if (controller.orgsDocs.elementAt(index).formatNeeded ==
                        true)
                      InkWell(
                        onTap: () {},
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.file_download_outlined,
                                color: AppColorUtils.kFoundationPurple700,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Download Format",
                                style: TextStyles.textfieldContent.copyWith(
                                    color: AppColorUtils.kFoundationPurple700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (controller.orgsDocs.elementAt(index).formatNeeded ==
                        true)
                      const SizedBox(width: 8),
                    if (controller.orgsDocs.elementAt(index).formatNeeded ==
                        true)
                      Text(
                        "(Please use format before uploading)",
                        style: TextStyles.textfieldContent.copyWith(
                            fontWeight: FontWeight.w300,
                            color: AppColorUtils.blackColor),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => controller.orgsDocs.length;

  @override
  int get selectedRowCount => 0;
}
