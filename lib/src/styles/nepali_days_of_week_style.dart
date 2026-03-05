import 'package:flutter/material.dart';

/// Controls the appearance of the days-of-week row (Sun, Mon, …).
class NepaliDaysOfWeekStyle {
  /// Text style for weekday labels (Mon–Sat).
  final TextStyle weekdayTextStyle;

  /// Text style for Sunday (and optionally Saturday) labels.
  final TextStyle weekendTextStyle;

  /// Background colour of the weekday row.
  final Color? backgroundColor;

  /// Height of the row. Defaults to 28.
  final double rowHeight;

  const NepaliDaysOfWeekStyle({
    this.weekdayTextStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.black54,
    ),
    this.weekendTextStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xFFE53935),
    ),
    this.backgroundColor,
    this.rowHeight = 28.0,
  });

  NepaliDaysOfWeekStyle copyWith({
    TextStyle? weekdayTextStyle,
    TextStyle? weekendTextStyle,
    Color? backgroundColor,
    double? rowHeight,
  }) {
    return NepaliDaysOfWeekStyle(
      weekdayTextStyle: weekdayTextStyle ?? this.weekdayTextStyle,
      weekendTextStyle: weekendTextStyle ?? this.weekendTextStyle,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      rowHeight: rowHeight ?? this.rowHeight,
    );
  }
}
