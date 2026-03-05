import 'package:flutter/material.dart';
import '../converter/nepali_date_converter.dart';
import '../models/nepali_date.dart';
import '../styles/nepali_calendar_style.dart';
import '../styles/nepali_days_of_week_style.dart';
import '../styles/nepali_header_style.dart';
import '../styles/nepali_range_style.dart';
import '../theme/nepali_calendar_theme.dart';
import 'nepali_calendar_widget.dart';

/// Result returned by [showNepaliDateRangePicker].
class NepaliDateRangePickerResult {
  /// The selected date range in Bikram Sambat.
  final NepaliDateRange bsRange;

  /// The range start as a Gregorian date.
  final DateTime adStart;

  /// The range end as a Gregorian date.
  final DateTime adEnd;

  const NepaliDateRangePickerResult({
    required this.bsRange,
    required this.adStart,
    required this.adEnd,
  });
}

/// Shows a modal dialog containing a [NepaliCalendarWidget] in range-selection
/// mode and returns the selected range as a [NepaliDateRangePickerResult],
/// or `null` if dismissed without completing the selection.
///
/// ### Minimal usage
/// ```dart
/// final result = await showNepaliDateRangePicker(context: context);
/// if (result != null) {
///   print('BS start: ${result.bsRange.start}');
///   print('BS end:   ${result.bsRange.end}');
///   print('AD range: ${result.adStart} – ${result.adEnd}');
/// }
/// ```
///
/// ### With theme customization
/// ```dart
/// final result = await showNepaliDateRangePicker(
///   context: context,
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.indigo,
///     showEnglishDate: true,
///   ),
///   rangeStyle: NepaliCalendarRangeStyle(
///     rangeStartDecoration: BoxDecoration(
///       color: Colors.indigo,
///       shape: BoxShape.circle,
///     ),
///     rangeEndDecoration: BoxDecoration(
///       color: Colors.indigo,
///       shape: BoxShape.circle,
///     ),
///     inRangeDecoration: BoxDecoration(
///       color: Color(0x33303F9F),
///     ),
///   ),
/// );
/// ```
Future<NepaliDateRangePickerResult?> showNepaliDateRangePicker({
  required BuildContext context,

  /// Pre-selected range start. Defaults to null (no pre-selection).
  NepaliDate? initialStartDate,

  /// Pre-selected range end. Defaults to null (no pre-selection).
  NepaliDate? initialEndDate,

  /// The month shown initially. Defaults to today (or [initialStartDate] if set).
  NepaliDate? initialDisplayDate,

  /// Earliest selectable date. Defaults to BS 1970/01/01.
  NepaliDate firstDate = const NepaliDate(1970, 1, 1),

  /// Latest selectable date. Defaults to BS 2250/12/30.
  NepaliDate lastDate = const NepaliDate(2250, 12, 30),

  /// Language for month and day labels.
  NepaliLocale locale = NepaliLocale.english,

  /// One-stop theme object.
  NepaliCalendarThemeData? theme,

  /// Primary accent colour — shorthand if you don't need a full [theme].
  Color primaryColor = const Color(0xFFE53935),

  /// Show the corresponding AD day number in small text in each cell.
  bool showEnglishDate = false,

  /// Which calendar system is shown as the large primary date.
  DatePriority datePriority = DatePriority.nepali,

  /// Visual style for the range highlight.
  NepaliCalendarRangeStyle rangeStyle = const NepaliCalendarRangeStyle(),

  /// Horizontal inset of the dialog.
  double horizontalInset = 24.0,

  /// Custom calendar style (overrides [theme] when provided).
  NepaliCalendarStyle? calendarStyle,

  /// Custom header style (overrides [theme] when provided).
  NepaliHeaderStyle? headerStyle,

  /// Custom days-of-week style (overrides [theme] when provided).
  NepaliDaysOfWeekStyle? daysOfWeekStyle,

  /// Text for the confirm button. Defaults to "OK".
  String confirmText = 'OK',

  /// Text for the cancel button. Defaults to "Cancel".
  String cancelText = 'Cancel',
}) async {
  final effective =
      initialDisplayDate ?? initialStartDate ?? NepaliDateConverter.today();

  // Resolve theme
  final effectiveTheme = theme ??
      NepaliCalendarThemeData(
        primaryColor: primaryColor,
        showEnglishDate: showEnglishDate,
        datePriority: datePriority,
      );

  // Resolve per-part style overrides
  final resolvedCalendarStyle =
      calendarStyle ?? effectiveTheme.toStyles().calendarStyle;
  final resolvedHeaderStyle =
      headerStyle ?? effectiveTheme.toStyles().headerStyle;
  final resolvedDaysOfWeekStyle =
      daysOfWeekStyle ?? effectiveTheme.toStyles().daysOfWeekStyle;

  return showDialog<NepaliDateRangePickerResult>(
    context: context,
    builder: (ctx) {
      NepaliDate? pickedStart = initialStartDate;
      NepaliDate? pickedEnd = initialEndDate;

      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: horizontalInset,
              vertical: 80,
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: NepaliCalendarWidget(
                initialDate: effective,
                firstDate: firstDate,
                lastDate: lastDate,
                locale: locale,
                theme: effectiveTheme,
                calendarStyle:
                    calendarStyle != null ? resolvedCalendarStyle : null,
                headerStyle:
                    headerStyle != null ? resolvedHeaderStyle : null,
                daysOfWeekStyle:
                    daysOfWeekStyle != null ? resolvedDaysOfWeekStyle : null,
                selectionMode: NepaliSelectionMode.range,
                rangeStartDate: pickedStart,
                rangeEndDate: pickedEnd,
                rangeStyle: rangeStyle,
                onRangeSelected: (range) {
                  setState(() {
                    pickedStart = range.start;
                    pickedEnd = range.end;
                  });
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: Text(
                  cancelText,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: effectiveTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: pickedStart == null
                    ? null // disable OK until at least the start is picked
                    : () {
                        // If only start is picked (no end yet), treat as
                        // a single-day range: start == end
                        final start = pickedStart!;
                        final end = pickedEnd ?? start;
                        Navigator.of(ctx).pop(
                          NepaliDateRangePickerResult(
                            bsRange: NepaliDateRange(start: start, end: end),
                            adStart: NepaliDateConverter.bsToAd(start),
                            adEnd: NepaliDateConverter.bsToAd(end),
                          ),
                        );
                      },
                child: Text(confirmText),
              ),
            ],
          );
        },
      );
    },
  );
}
