import 'package:flutter/material.dart';
import '../models/nepali_date.dart';

/// Controls the visual appearance of the individual day cells inside the
/// [NepaliCalendarWidget].
class NepaliCalendarStyle {
  /// Decoration for today's cell (when not selected).
  final BoxDecoration todayDecoration;

  /// Decoration for the selected day cell.
  final BoxDecoration selectedDecoration;

  /// Decoration for days from the previous/next month shown in the grid.
  final BoxDecoration outsideDayDecoration;

  /// Decoration for a normal (not selected, not today) day cell.
  final BoxDecoration defaultDecoration;

  /// Text style for today's day number.
  final TextStyle todayTextStyle;

  /// Text style for the selected day number.
  final TextStyle selectedTextStyle;

  /// Text style for a normal (unselected) day number.
  final TextStyle defaultTextStyle;

  /// Text style for days outside the current month.
  final TextStyle outsideDayTextStyle;

  /// Text style for disabled days (before [firstDate] or after [lastDate]).
  final TextStyle disabledTextStyle;

  /// Whether to show days from neighbouring months to fill the grid rows.
  final bool showOutsideDays;

  /// When `true`, each day cell shows a secondary date number in small text
  /// below the primary date number.
  ///
  /// Which number is primary and which is secondary is controlled by
  /// [datePriority].
  final bool showEnglishDate;

  /// Controls which calendar system is the primary (large) date in each cell.
  ///
  /// * [DatePriority.nepali] *(default)* – BS day large, AD day small.
  /// * [DatePriority.english] – AD day large, BS day small (or hidden).
  ///
  /// Only has a visible effect when [showEnglishDate] is `true`.
  final DatePriority datePriority;

  /// When `false` and [datePriority] is [DatePriority.english], the BS
  /// sub-date is hidden entirely. Defaults to `true`.
  final bool showNepaliDate;

  /// Text style for the small secondary day number sub-label.
  ///
  /// Applied to the AD day when [datePriority] is [DatePriority.nepali], or
  /// to the BS day when [datePriority] is [DatePriority.english].
  final TextStyle englishDateTextStyle;

  /// Cell size (width & height). Defaults to 42 when [showEnglishDate] is
  /// true (taller to fit two lines), otherwise 38.
  final double cellSize;

  const NepaliCalendarStyle({
    this.todayDecoration = const BoxDecoration(
      color: Color(0xFFE53935),
      shape: BoxShape.circle,
    ),
    this.selectedDecoration = const BoxDecoration(
      color: Color(0x99E53935),
      shape: BoxShape.circle,
    ),
    this.outsideDayDecoration = const BoxDecoration(shape: BoxShape.circle),
    this.defaultDecoration = const BoxDecoration(shape: BoxShape.circle),
    this.todayTextStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    this.selectedTextStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    this.defaultTextStyle = const TextStyle(
      color: Colors.black87,
      fontSize: 13,
    ),
    this.outsideDayTextStyle = const TextStyle(
      color: Colors.black26,
      fontSize: 13,
    ),
    this.disabledTextStyle = const TextStyle(
      color: Colors.black26,
      fontSize: 13,
    ),
    this.showOutsideDays = true,
    this.showEnglishDate = false,
    this.datePriority = DatePriority.nepali,
    this.showNepaliDate = true,
    this.englishDateTextStyle = const TextStyle(
      color: Colors.black38,
      fontSize: 9,
    ),
    this.cellSize = 38.0,
  });

  NepaliCalendarStyle copyWith({
    BoxDecoration? todayDecoration,
    BoxDecoration? selectedDecoration,
    BoxDecoration? outsideDayDecoration,
    BoxDecoration? defaultDecoration,
    TextStyle? todayTextStyle,
    TextStyle? selectedTextStyle,
    TextStyle? defaultTextStyle,
    TextStyle? outsideDayTextStyle,
    TextStyle? disabledTextStyle,
    bool? showOutsideDays,
    bool? showEnglishDate,
    DatePriority? datePriority,
    bool? showNepaliDate,
    TextStyle? englishDateTextStyle,
    double? cellSize,
  }) {
    return NepaliCalendarStyle(
      todayDecoration: todayDecoration ?? this.todayDecoration,
      selectedDecoration: selectedDecoration ?? this.selectedDecoration,
      outsideDayDecoration: outsideDayDecoration ?? this.outsideDayDecoration,
      defaultDecoration: defaultDecoration ?? this.defaultDecoration,
      todayTextStyle: todayTextStyle ?? this.todayTextStyle,
      selectedTextStyle: selectedTextStyle ?? this.selectedTextStyle,
      defaultTextStyle: defaultTextStyle ?? this.defaultTextStyle,
      outsideDayTextStyle: outsideDayTextStyle ?? this.outsideDayTextStyle,
      disabledTextStyle: disabledTextStyle ?? this.disabledTextStyle,
      showOutsideDays: showOutsideDays ?? this.showOutsideDays,
      showEnglishDate: showEnglishDate ?? this.showEnglishDate,
      datePriority: datePriority ?? this.datePriority,
      showNepaliDate: showNepaliDate ?? this.showNepaliDate,
      englishDateTextStyle: englishDateTextStyle ?? this.englishDateTextStyle,
      cellSize: cellSize ?? this.cellSize,
    );
  }
}
