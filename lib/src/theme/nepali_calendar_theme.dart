import 'package:flutter/material.dart';
import '../models/nepali_date.dart';
import '../models/calendar_mode.dart';
import '../styles/nepali_calendar_style.dart';
import '../styles/nepali_days_of_week_style.dart';
import '../styles/nepali_header_style.dart';

/// A unified theme object that lets you configure all visual aspects of the
/// Nepali Calendar with a single constructor call.
///
/// Pass a [NepaliCalendarThemeData] to [NepaliCalendarWidget] or
/// [showNepaliDatePicker] to apply consistent colours, font sizes, and
/// decorations across every part of the calendar.
///
/// ### Quick example – red accent, larger font, English sub-dates
/// ```dart
/// NepaliCalendarWidget(
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.red,
///     dayFontSize: 15,
///     showEnglishDate: true,
///   ),
///   onDaySelected: (bs, ad) {},
/// )
/// ```
///
/// ### Example – blue accent, Nepali locale, custom header background
/// ```dart
/// NepaliCalendarWidget(
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.blue,
///     headerBackgroundColor: Colors.blue.shade50,
///     titleFontSize: 18,
///     weekdayFontSize: 13,
///   ),
///   locale: NepaliLocale.nepali,
///   onDaySelected: (bs, ad) {},
/// )
/// ```
class NepaliCalendarThemeData {
  // ─── Colour knobs ─────────────────────────────────────────────────────────

  /// The main accent colour.
  ///
  /// Applied to: today's circle, selected-day circle (at 60 % opacity),
  /// chevron icons, header title, weekday-row Sunday label, confirm button,
  /// and event-marker dots.
  ///
  /// Defaults to `Color(0xFFE53935)` (Material red 600).
  final Color primaryColor;

  /// Background of the whole calendar card. Null = transparent.
  final Color? backgroundColor;

  /// Background of the header row (month + year title + chevrons).
  /// Null = transparent.
  final Color? headerBackgroundColor;

  /// Background of the days-of-week row (Sun, Mon, …).
  /// Null = transparent.
  final Color? weekdayRowBackgroundColor;

  /// Colour of normal (unselected, not-today) day numbers.
  /// Defaults to `Colors.black87`.
  final Color dayColor;

  /// Colour of disabled-day numbers (outside firstDate–lastDate range).
  /// Defaults to `Colors.black26`.
  final Color disabledDayColor;

  /// Colour of days from the previous / next month shown in the grid.
  /// Defaults to `Colors.black26`.
  final Color outsideDayColor;

  /// Colour of the day number shown on today when NOT selected.
  /// Defaults to `Colors.white` (on the [primaryColor] circle).
  final Color todayTextColor;

  /// Colour of the selected day number.
  /// Defaults to `Colors.white`.
  final Color selectedTextColor;

  /// Colour of the weekday labels (Mon–Sat).
  /// Defaults to `Colors.black54`.
  final Color weekdayColor;

  /// Colour of the header title text.
  /// Defaults to [primaryColor].
  final Color? titleColor;

  /// Colour of the secondary date (sub-label) for normal days.
  /// This is used for the smaller date shown below the main date.
  /// Defaults to `Colors.black54`.
  final Color secondaryDateColor;

  /// Colour of the secondary date when the day is selected.
  /// Defaults to `Colors.white`.
  final Color selectedSecondaryDateColor;

  /// Colour of the secondary date for today when NOT selected.
  /// Defaults to `Colors.white`.
  final Color todaySecondaryDateColor;

  // ─── Font-size knobs ──────────────────────────────────────────────────────

  /// Font size for regular day numbers. Defaults to `13`.
  final double dayFontSize;

  /// Font size for the small English (AD) day sub-label.
  /// Only visible when [showEnglishDate] is true. Defaults to `9`.
  final double englishDateFontSize;

  /// Font size for the header title (month + year). Defaults to `16`.
  final double titleFontSize;

  /// Font size for the weekday row labels. Defaults to `12`.
  final double weekdayFontSize;

  // ─── Misc knobs ───────────────────────────────────────────────────────────

  /// When `true`, each day cell shows a secondary date number in small text.
  ///
  /// Which number is primary vs secondary is controlled by [datePriority].
  /// Defaults to `false`.
  final bool showEnglishDate;

  /// Controls which calendar system is shown as the large (primary) date.
  ///
  /// * [DatePriority.nepali] *(default)* – BS day large, AD day small.
  /// * [DatePriority.english] – AD day large, BS day small (or hidden).
  ///
  /// Only has a visible effect when [showEnglishDate] is `true`.
  final DatePriority datePriority;

  /// When `false` and [datePriority] is [DatePriority.english], the BS
  /// (Nepali) sub-date is hidden entirely — only the AD day is shown.
  ///
  /// Has no effect when [datePriority] is [DatePriority.nepali].
  /// Defaults to `true`.
  final bool showNepaliDate;

  /// Size (width & height) of each day cell in logical pixels.
  /// Defaults to `38`, or `46` automatically when [showEnglishDate] is `true`.
  final double? cellSize;

  /// Height of the days-of-week row. Defaults to `28`.
  final double weekdayRowHeight;

  // ─── Shape knobs ──────────────────────────────────────────────────────────

  /// Shape used for the today cell. Defaults to a filled circle.
  final BoxShape todayCellShape;

  /// Shape used for the selected cell. Defaults to a filled circle.
  final BoxShape selectedCellShape;

  // ─── Calendar mode ────────────────────────────────────────────────────────

  /// Controls which calendar system the grid follows.
  ///
  /// * [CalendarMode.nepali] *(default)* – Uses Nepali (Bikram Sambat) months
  /// * [CalendarMode.gregorian] – Uses English (Gregorian) months
  ///
  /// When set to `gregorian`, the calendar displays a standard English calendar
  /// with Gregorian month structure (January-December with correct day counts).
  final CalendarMode calendarMode;

  // ─── Constructor ──────────────────────────────────────────────────────────

  const NepaliCalendarThemeData({
    this.primaryColor = const Color(0xFFE53935),
    this.backgroundColor,
    this.headerBackgroundColor,
    this.weekdayRowBackgroundColor,
    this.dayColor = Colors.black87,
    this.disabledDayColor = Colors.black26,
    this.outsideDayColor = Colors.black26,
    this.todayTextColor = Colors.white,
    this.selectedTextColor = Colors.white,
    this.weekdayColor = Colors.black54,
    this.titleColor,
    this.secondaryDateColor = Colors.black54,
    this.selectedSecondaryDateColor = Colors.white,
    this.todaySecondaryDateColor = Colors.white,
    this.dayFontSize = 13,
    this.englishDateFontSize = 9,
    this.titleFontSize = 16,
    this.weekdayFontSize = 12,
    this.showEnglishDate = false,
    this.datePriority = DatePriority.nepali,
    this.showNepaliDate = true,
    this.cellSize,
    this.weekdayRowHeight = 28,
    this.todayCellShape = BoxShape.circle,
    this.selectedCellShape = BoxShape.circle,
    this.calendarMode = CalendarMode.nepali,
  });

  // ─── Derived resolved values ───────────────────────────────────────────────

  Color get _resolvedTitleColor => titleColor ?? primaryColor;

  double get _resolvedCellSize =>
      cellSize ?? (showEnglishDate ? 46.0 : 38.0);

  // ─── Conversion helpers ───────────────────────────────────────────────────

  /// Expands this theme into the three granular style objects consumed by
  /// [NepaliCalendarWidget].
  ({
    NepaliCalendarStyle calendarStyle,
    NepaliHeaderStyle headerStyle,
    NepaliDaysOfWeekStyle daysOfWeekStyle,
  }) toStyles() {
    return (
      calendarStyle: NepaliCalendarStyle(
        showEnglishDate: showEnglishDate,
        datePriority: datePriority,
        showNepaliDate: showNepaliDate,
        cellSize: _resolvedCellSize,
        todayDecoration: BoxDecoration(
          color: primaryColor,
          shape: todayCellShape,
        ),
        selectedDecoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.6),
          shape: selectedCellShape,
        ),
        defaultDecoration: const BoxDecoration(shape: BoxShape.circle),
        outsideDayDecoration: const BoxDecoration(shape: BoxShape.circle),
        todayTextStyle: TextStyle(
          color: todayTextColor,
          fontWeight: FontWeight.bold,
          fontSize: dayFontSize,
        ),
        selectedTextStyle: TextStyle(
          color: selectedTextColor,
          fontWeight: FontWeight.bold,
          fontSize: dayFontSize,
        ),
        defaultTextStyle: TextStyle(
          color: dayColor,
          fontSize: dayFontSize,
        ),
        outsideDayTextStyle: TextStyle(
          color: outsideDayColor,
          fontSize: dayFontSize,
        ),
        disabledTextStyle: TextStyle(
          color: disabledDayColor,
          fontSize: dayFontSize,
        ),
        englishDateTextStyle: TextStyle(
          color: Colors.black38,
          fontSize: englishDateFontSize,
        ),
      ),
      headerStyle: NepaliHeaderStyle(
        headerBackgroundColor: headerBackgroundColor,
        titleTextStyle: TextStyle(
          fontSize: titleFontSize,
          fontWeight: FontWeight.bold,
          color: _resolvedTitleColor,
        ),
        leftChevronIcon: Icon(Icons.chevron_left, color: primaryColor),
        rightChevronIcon: Icon(Icons.chevron_right, color: primaryColor),
      ),
      daysOfWeekStyle: NepaliDaysOfWeekStyle(
        backgroundColor: weekdayRowBackgroundColor,
        rowHeight: weekdayRowHeight,
        weekdayTextStyle: TextStyle(
          fontSize: weekdayFontSize,
          fontWeight: FontWeight.w600,
          color: weekdayColor,
        ),
        weekendTextStyle: TextStyle(
          fontSize: weekdayFontSize,
          fontWeight: FontWeight.w600,
          color: primaryColor,
        ),
      ),
    );
  }

  /// Returns a copy of this theme with the given fields replaced.
  NepaliCalendarThemeData copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? headerBackgroundColor,
    Color? weekdayRowBackgroundColor,
    Color? dayColor,
    Color? disabledDayColor,
    Color? outsideDayColor,
    Color? todayTextColor,
    Color? selectedTextColor,
    Color? weekdayColor,
    Color? titleColor,
    double? dayFontSize,
    double? englishDateFontSize,
    double? titleFontSize,
    double? weekdayFontSize,
    bool? showEnglishDate,
    DatePriority? datePriority,
    bool? showNepaliDate,
    double? cellSize,
    double? weekdayRowHeight,
    BoxShape? todayCellShape,
    BoxShape? selectedCellShape,
  }) {
    return NepaliCalendarThemeData(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      headerBackgroundColor:
          headerBackgroundColor ?? this.headerBackgroundColor,
      weekdayRowBackgroundColor:
          weekdayRowBackgroundColor ?? this.weekdayRowBackgroundColor,
      dayColor: dayColor ?? this.dayColor,
      disabledDayColor: disabledDayColor ?? this.disabledDayColor,
      outsideDayColor: outsideDayColor ?? this.outsideDayColor,
      todayTextColor: todayTextColor ?? this.todayTextColor,
      selectedTextColor: selectedTextColor ?? this.selectedTextColor,
      weekdayColor: weekdayColor ?? this.weekdayColor,
      titleColor: titleColor ?? this.titleColor,
      dayFontSize: dayFontSize ?? this.dayFontSize,
      englishDateFontSize: englishDateFontSize ?? this.englishDateFontSize,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      weekdayFontSize: weekdayFontSize ?? this.weekdayFontSize,
      showEnglishDate: showEnglishDate ?? this.showEnglishDate,
      datePriority: datePriority ?? this.datePriority,
      showNepaliDate: showNepaliDate ?? this.showNepaliDate,
      cellSize: cellSize ?? this.cellSize,
      weekdayRowHeight: weekdayRowHeight ?? this.weekdayRowHeight,
      todayCellShape: todayCellShape ?? this.todayCellShape,
      selectedCellShape: selectedCellShape ?? this.selectedCellShape,
    );
  }
}
