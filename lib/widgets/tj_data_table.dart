import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide Response;
import 'package:tijoree_current_onboard/utils/app_color_utils.dart';

class TJDataTable extends StatefulWidget {
  const TJDataTable({
    required this.source,
    required this.columns,
    super.key,
    this.empty,
    this.rowsPerPage = 10,
    this.paginatorController,
    this.hidePaginator = false,
    this.dataRowHeight = 48,
    this.wrapInCard = false,
    this.minWidth = 700,
    this.columnSpacing = 16,
    this.autoRowsHeight = false,
    this.smRatio = 0.67,
    this.lmRatio = 1.2,
    this.headingRowHeight = 56.0,
    this.overlayController,
    this.overlayChildBuilder,
    this.dataRowCheckboxTheme,
    this.headerCheckboxTheme,
    this.onTapOutside,
    this.isOverlayChildEnabled = true,
  }) : _columnSpacing = columnSpacing * 2;

  final Widget? empty;
  final int rowsPerPage;
  final bool hidePaginator;
  final double dataRowHeight;
  final bool wrapInCard;
  final dynamic source;
  final List<DataColumn> columns;
  final PaginatorController? paginatorController;
  final double minWidth;
  final double columnSpacing;
  final double _columnSpacing;
  final bool autoRowsHeight;
  final double smRatio;
  final double lmRatio;
  final double headingRowHeight;
  final OverlayPortalController? overlayController;
  final Widget Function(BuildContext)? overlayChildBuilder;
  final CheckboxThemeData? dataRowCheckboxTheme;
  final CheckboxThemeData? headerCheckboxTheme;
  final VoidCallback? onTapOutside;
  final bool isOverlayChildEnabled;

  @override
  State<TJDataTable> createState() => _TJDataTableState();

  static final defaultCheckboxTheme = CheckboxThemeData(
    splashRadius: 10,
    side: WidgetStateBorderSide.resolveWith(
      (Set<WidgetState> states) => BorderSide(
        color: states.contains(WidgetState.error)
            ? AppColorUtils.mediumRed
            : states.contains(WidgetState.disabled)
                ? AppColorUtils.whiteColor
                : AppColorUtils.purpleButtonColor,
      ),
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _TJDataTableState extends State<TJDataTable> {
  GlobalKey overlayKey = GlobalKey();
  RenderBox? renderBox;

  @override
  Widget build(BuildContext context) => decoration;

  DecoratedBox get decoration => DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColorUtils.backGroundColor),
          ),
        ),
        child: clipTable,
      );

  ClipRRect get clipTable => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _theme,
      );

  Theme get _theme => Theme(
        data: ThemeData(useMaterial3: false),
        child: overlay,
      );

  Widget get overlay =>
      widget.overlayController != null && widget.overlayChildBuilder != null
          ? KeyboardListener(
              focusNode: FocusNode(),
              autofocus: true,
              onKeyEvent: (value) {
                if (value.logicalKey == LogicalKeyboardKey.escape) {
                  widget.overlayController!.hide();
                  widget.source.deselectAll();
                  widget.onTapOutside?.call();
                }
              },
              child: TapRegion(
                onTapOutside: (event) {
                  // if (widget.onTapOutside == null) return;
                  renderBox = overlayKey.currentContext?.findRenderObject()
                      as RenderBox?;
                  if (renderBox == null) return;
                  final boxPos = renderBox!.localToGlobal(Offset.zero);
                  final tapPosition = event.localPosition;
                  if (tapPosition.dx >= boxPos.dx) return;
                  widget.overlayController?.hide();
                  widget.source.deselectAll();
                  widget.onTapOutside?.call();
                },
                child: OverlayPortal(
                  controller: widget.overlayController!,
                  overlayChildBuilder: (ctx) => !widget.isOverlayChildEnabled
                      ? const SizedBox()
                      : Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            key: overlayKey,
                            child: widget.overlayChildBuilder!(ctx),
                          ),
                        ).animate().slide(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                            duration: Durations.short4,
                            curve: Curves.easeInOut,
                          ),
                  child: _table,
                ),
              ),
            )
          : _table;

  Widget get _table {
    const headingRowDecoration = BoxDecoration(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
      ),
    );
    const tableBorder = TableBorder.symmetric(
      inside: BorderSide(color: AppColorUtils.kTableBorderColor),
      outside: BorderSide(color: AppColorUtils.kTableBorderColor),
    );
    if (widget.source is AsyncDataTableSource) {
      return AsyncPaginatedDataTable2(
        smRatio: widget.smRatio,
        lmRatio: widget.lmRatio,
        // horizontalMargin: 16,
        minWidth: widget.minWidth,
        columnSpacing: widget._columnSpacing,
        rowsPerPage: widget.rowsPerPage,
        columns: widget.columns,
        autoRowsToHeight: widget.autoRowsHeight,
        controller: widget.paginatorController,
        pageSyncApproach: PageSyncApproach.goToFirst,
        loading: _loading,
        source: widget.source,
        dataRowHeight: widget.dataRowHeight,
        headingRowHeight: widget.headingRowHeight,
        headingRowDecoration: headingRowDecoration,
        border: tableBorder,
        headingTextStyle: Get.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColorUtils.blackColor.withOpacity(1)),
        dataTextStyle: Get.textTheme.titleMedium,
        hidePaginator: widget.hidePaginator,
        dividerThickness: 0,
        wrapInCard: widget.wrapInCard,
        empty: widget.empty ?? _emptyNoData,
        //errorBuilder: _errorNoData,
        isHorizontalScrollBarVisible: true,
        isVerticalScrollBarVisible: true,
        datarowCheckboxTheme:
            widget.dataRowCheckboxTheme ?? TJDataTable.defaultCheckboxTheme,
        headingCheckboxTheme:
            widget.headerCheckboxTheme ?? TJDataTable.defaultCheckboxTheme,
        renderEmptyRowsInTheEnd: false,
        checkboxHorizontalMargin: 8,
      );
    } else {
      return PaginatedDataTable2(
        smRatio: widget.smRatio,
        lmRatio: widget.lmRatio,
        // horizontalMargin: 16,
        minWidth: widget.minWidth,
        columnSpacing: widget._columnSpacing,
        rowsPerPage: widget.rowsPerPage,
        columns: widget.columns,
        autoRowsToHeight: widget.autoRowsHeight,
        controller: widget.paginatorController,
        // pageSyncApproach: PageSyncApproach.goToFirst,
        // loading: _loading,
        source: widget.source,
        dataRowHeight: widget.dataRowHeight,
        headingRowHeight: widget.headingRowHeight,
        headingRowDecoration: headingRowDecoration,
        border: tableBorder,
        headingTextStyle: Get.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColorUtils.blackColor.withOpacity(1)),
        dataTextStyle: Get.textTheme.titleMedium,
        hidePaginator: widget.hidePaginator,
        dividerThickness: 0,
        wrapInCard: widget.wrapInCard,
        empty: widget.empty ?? _emptyNoData,
        // errorBuilder: _errorNoData,
        isHorizontalScrollBarVisible: true,
        isVerticalScrollBarVisible: true,
        datarowCheckboxTheme:
            widget.dataRowCheckboxTheme ?? TJDataTable.defaultCheckboxTheme,
        headingCheckboxTheme:
            widget.headerCheckboxTheme ?? TJDataTable.defaultCheckboxTheme,
        renderEmptyRowsInTheEnd: false,
        checkboxHorizontalMargin: 8,
      );
    }
  }

  Center get _loading => const Center(
        child: SizedBox(
          width: 34,
          height: 34,
          child: CircularProgressIndicator(),
        ),
      );

  Center get _emptyNoData => Center(
        child: Text(
          'No data',
          style: Get.textTheme.titleMedium
              ?.copyWith(color: AppColorUtils.blackColor.withOpacity(0.75)),
        ),
      );

// Center _errorNoData(Object? error) {
//   return Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         VectorGraphic(
//           loader: AssetBytesLoader(AppImages.quickRefrenceIcon),
//           width: 74,
//           colorFilter: ColorFilter.mode(
//             AppColorUtils.blackColor.withOpacity(0.3),
//             BlendMode.srcIn,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           kDebugMode
//               ? error.toString()
//               : 'Technical Error, Please try again later.',
//           style: Get.textTheme.titleMedium
//               ?.copyWith(color: AppColorUtils.blackColor.withOpacity(0.75)),
//         ),
//         const SizedBox(height: 6),
//         FilledButton(
//           style: FilledButton.styleFrom(
//             padding: Get.width > 450
//                 ? const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
//                 : null,
//             backgroundColor: AppColorUtils.greyBorderColor,
//             foregroundColor: AppColorUtils.blackColor,
//             elevation: 0,
//             shape: const StadiumBorder(),
//             textStyle: Get.textTheme.titleMedium,
//           ),
//           onPressed: widget.source.refreshDatasource,
//           child: const Text('Go Back'),
//         ),
//       ],
//     ),
//   );
// }
}
