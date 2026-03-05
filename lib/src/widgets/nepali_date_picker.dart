import 'package:flutter/material.dart';
import '../converter/nepali_date_converter.dart';
import '../models/nepali_date.dart';
import '../styles/nepali_calendar_style.dart';
import '../styles/nepali_days_of_week_style.dart';
import '../styles/nepali_header_style.dart';
import '../theme/nepali_calendar_theme.dart';
import 'nepali_calendar_widget.dart';

/// Result returned by [showNepaliDatePicker].
class NepaliDatePickerResult {
  /// The selected date in Bikram Sambat.
  final NepaliDate bsDate;

  /// The corresponding Gregorian date.
  final DateTime adDate;

  const NepaliDatePickerResult({required this.bsDate, required this.adDate});
}

/// Style configuration for the cancel / confirm buttons in [showNepaliDatePicker].
///
/// ### Example
/// ```dart
/// cancelButtonStyle: NepaliDatePickerButtonStyle(
///   text: 'Back',
///   textStyle: TextStyle(color: Colors.red),
/// ),
/// confirmButtonStyle: NepaliDatePickerButtonStyle(
///   text: 'Choose',
///   backgroundColor: Colors.green,
///   foregroundColor: Colors.white,
///   borderRadius: BorderRadius.circular(4),
/// ),
/// ```
class NepaliDatePickerButtonStyle {
  /// Button label. Falls back to the top-level [cancelText] / [confirmText].
  final String? text;

  /// Text style for the button label.
  final TextStyle? textStyle;

  /// Background colour (only for the confirm / elevated button).
  /// Ignored by the cancel TextButton.
  final Color? backgroundColor;

  /// Foreground / text colour (only for the confirm / elevated button).
  /// Ignored by the cancel TextButton.
  final Color? foregroundColor;

  /// Corner radius of the button. Defaults to 8 for confirm, no rounding for cancel.
  final BorderRadius? borderRadius;

  /// Minimum size override.
  final Size? minimumSize;

  /// Padding override.
  final EdgeInsetsGeometry? padding;

  const NepaliDatePickerButtonStyle({
    this.text,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.minimumSize,
    this.padding,
  });
}

/// Shows a modal dialog containing a [NepaliCalendarWidget] and returns the
/// selected date as a [NepaliDatePickerResult], or `null` if dismissed.
///
/// ### Minimal usage
/// ```dart
/// final result = await showNepaliDatePicker(context: context);
/// if (result != null) {
///   print('BS: ${result.bsDate}');
///   print('AD: ${result.adDate}');
/// }
/// ```
///
/// ### With theme customization
/// ```dart
/// final result = await showNepaliDatePicker(
///   context: context,
///   initialDate: NepaliDateConverter.today(),
///   locale: NepaliLocale.english,
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.indigo,
///     dayFontSize: 14,
///     showEnglishDate: true,
///   ),
/// );
/// ```
///
/// ### With explicit year range
/// ```dart
/// final result = await showNepaliDatePicker(
///   context: context,
///   firstDate: const NepaliDate(2070, 1, 1),
///   lastDate: const NepaliDate(2090, 12, 30),
/// );
/// ```
///
/// ### With custom button styles
/// ```dart
/// final result = await showNepaliDatePicker(
///   context: context,
///   cancelButtonStyle: NepaliDatePickerButtonStyle(
///     text: 'Back',
///     textStyle: TextStyle(color: Colors.grey),
///   ),
///   confirmButtonStyle: NepaliDatePickerButtonStyle(
///     text: 'Pick',
///     backgroundColor: Colors.green,
///     borderRadius: BorderRadius.circular(4),
///   ),
/// );
/// ```
Future<NepaliDatePickerResult?> showNepaliDatePicker({
  required BuildContext context,

  /// Pre-selected / highlighted date. Defaults to today.
  NepaliDate? initialDate,

  /// Earliest selectable date. Defaults to BS 1970/01/01.
  NepaliDate firstDate = const NepaliDate(1970, 1, 1),

  /// Latest selectable date. Defaults to BS 2250/12/30.
  NepaliDate lastDate = const NepaliDate(2250, 12, 30),

  /// Language for month and day labels.
  NepaliLocale locale = NepaliLocale.english,

  /// One-stop theme object. Takes precedence over [primaryColor] and
  /// [showEnglishDate] when provided.
  NepaliCalendarThemeData? theme,

  /// Primary accent colour — shorthand if you don't need a full [theme].
  /// Ignored when [theme] is provided.
  Color primaryColor = const Color(0xFFE53935),

  /// Show the corresponding AD day number in small text in each cell —
  /// shorthand if you don't need a full [theme].
  /// Ignored when [theme] is provided.
  bool showEnglishDate = false,

  /// Which calendar system is shown as the large primary date in each cell.
  ///
  /// * [DatePriority.nepali] *(default)* – BS day large, AD day small.
  /// * [DatePriority.english] – AD day large, BS day small.
  ///
  /// Shorthand — ignored when [theme] is provided.
  DatePriority datePriority = DatePriority.nepali,

  /// Horizontal inset of the dialog.
  double horizontalInset = 24.0,

  /// Custom calendar style (overrides [theme] / [primaryColor] when provided).
  NepaliCalendarStyle? calendarStyle,

  /// Custom header style (overrides [theme] when provided).
  NepaliHeaderStyle? headerStyle,

  /// Custom days-of-week style (overrides [theme] when provided).
  NepaliDaysOfWeekStyle? daysOfWeekStyle,

  /// Text for the confirm button. Defaults to "Submit".
  /// Can also be set via [confirmButtonStyle.text].
  String confirmText = 'Submit',

  /// Text for the cancel button. Defaults to "Cancel".
  /// Can also be set via [cancelButtonStyle.text].
  String cancelText = 'Cancel',

  /// Visual customization for the cancel (TextButton) button.
  NepaliDatePickerButtonStyle? cancelButtonStyle,

  /// Visual customization for the confirm (ElevatedButton) button.
  NepaliDatePickerButtonStyle? confirmButtonStyle,
}) async {
  final effective = initialDate ?? NepaliDateConverter.today();

  // Resolve the effective theme
  final effectiveTheme = theme ??
      NepaliCalendarThemeData(
        primaryColor: primaryColor,
        showEnglishDate: true, // must be true so AD day numbers are computed
        datePriority: DatePriority.nepali,
        //showNepaliDate: false, // hide the BS sub-label; only AD day shown
      );

  // Per-part style overrides (if calendarStyle supplied directly it wins)
  final resolvedCalendarStyle =
      calendarStyle ?? effectiveTheme.toStyles().calendarStyle;

  final resolvedHeaderStyle =
      headerStyle ?? effectiveTheme.toStyles().headerStyle;

  final resolvedDaysOfWeekStyle =
      daysOfWeekStyle ?? effectiveTheme.toStyles().daysOfWeekStyle;

  return showDialog<NepaliDatePickerResult>(
    context: context,
    builder: (ctx) {
      NepaliDate? picked;

      return StatefulBuilder(
        builder: (ctx, setState) {
          // ── Resolve cancel button ──────────────────────────────────────────
          final cancelLabel = cancelButtonStyle?.text ?? cancelText;
          final cancelTextStyle = cancelButtonStyle?.textStyle ??
              TextStyle(
                color: Colors.grey.shade500,
                fontSize: 18,
              );
          final cancelPadding = cancelButtonStyle?.padding;
          final cancelMinSize = cancelButtonStyle?.minimumSize;
          final cancelShape = cancelButtonStyle?.borderRadius != null
              ? RoundedRectangleBorder(
                  borderRadius: cancelButtonStyle!.borderRadius!)
              : null;

          // ── Resolve confirm button ─────────────────────────────────────────
          final confirmLabel = confirmButtonStyle?.text ?? confirmText;
          final confirmFg = confirmButtonStyle?.foregroundColor ??
              effectiveTheme.primaryColor;
          final confirmBorderRadius =
              confirmButtonStyle?.borderRadius ?? BorderRadius.circular(8);
          final confirmPadding = confirmButtonStyle?.padding;
          final confirmMinSize = confirmButtonStyle?.minimumSize;
          final confirmTextStyle = confirmButtonStyle?.textStyle ??
              TextStyle(
                color: effectiveTheme.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              );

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
                theme: effectiveTheme,
                initialDate: effective,
                selectedDate: picked ?? effective,
                firstDate: firstDate,
                lastDate: lastDate,
                locale: locale,
                calendarStyle:
                    calendarStyle != null ? resolvedCalendarStyle : null,
                headerStyle: headerStyle != null ? resolvedHeaderStyle : null,
                daysOfWeekStyle:
                    daysOfWeekStyle != null ? resolvedDaysOfWeekStyle : null,
                onDaySelected: (bsDate, adDate) {
                  setState(() => picked = bsDate);
                },
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              // ── Cancel button ──────────────────────────────────────────────
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                style: TextButton.styleFrom(
                  padding: cancelPadding,
                  minimumSize: cancelMinSize,
                  shape: cancelShape,
                ),
                child: Text(cancelLabel, style: cancelTextStyle),
              ),

              // ── Confirm button ─────────────────────────────────────────────
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  // backgroundColor: confirmBg,
                  foregroundColor: confirmFg,
                  padding: confirmPadding,
                  minimumSize: confirmMinSize,
                  shape: RoundedRectangleBorder(
                    borderRadius: confirmBorderRadius,
                  ),
                ),
                onPressed: () {
                  final selected = picked ?? effective;
                  Navigator.of(ctx).pop(
                    NepaliDatePickerResult(
                      bsDate: selected,
                      adDate: NepaliDateConverter.bsToAd(selected),
                    ),
                  );
                },
                child: Text(
                  confirmLabel,
                  style: confirmTextStyle,
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
