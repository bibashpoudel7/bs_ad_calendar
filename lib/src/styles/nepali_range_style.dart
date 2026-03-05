import 'package:flutter/material.dart';

/// Controls the visual appearance of the date-range selection highlight
/// inside [NepaliCalendarWidget] when [selectionMode] is
/// [NepaliSelectionMode.range].
class NepaliCalendarRangeStyle {
  /// Decoration for the range-start day cell.
  /// Defaults to a filled circle using [primaryColor].
  final BoxDecoration rangeStartDecoration;

  /// Decoration for the range-end day cell.
  /// Defaults to a filled circle using [primaryColor].
  final BoxDecoration rangeEndDecoration;

  /// Decoration for days that fall inside the selected range
  /// (between start and end, exclusive).
  /// Defaults to a semi-transparent rectangle.
  final BoxDecoration inRangeDecoration;

  /// Text style for the range-start day number.
  final TextStyle rangeStartTextStyle;

  /// Text style for the range-end day number.
  final TextStyle rangeEndTextStyle;

  /// Text style for days inside the range.
  final TextStyle inRangeTextStyle;

  /// Whether the range highlight should use rounded caps on the
  /// start and end cells and a flat bar between them.
  ///
  /// When `true` (default) the in-range cells get a rectangular background
  /// that connects flush to the circular start/end caps — like a standard
  /// booking-range picker.
  final bool useRoundedRangeBar;

  const NepaliCalendarRangeStyle({
    this.rangeStartDecoration = const BoxDecoration(
      color: Color(0xFFE53935),
      shape: BoxShape.circle,
    ),
    this.rangeEndDecoration = const BoxDecoration(
      color: Color(0xFFE53935),
      shape: BoxShape.circle,
    ),
    this.inRangeDecoration = const BoxDecoration(
      color: Color(0x33E53935), // 20 % red
    ),
    this.rangeStartTextStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    this.rangeEndTextStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
    this.inRangeTextStyle = const TextStyle(
      color: Color(0xFFE53935),
      fontSize: 13,
    ),
    this.useRoundedRangeBar = true,
  });

  NepaliCalendarRangeStyle copyWith({
    BoxDecoration? rangeStartDecoration,
    BoxDecoration? rangeEndDecoration,
    BoxDecoration? inRangeDecoration,
    TextStyle? rangeStartTextStyle,
    TextStyle? rangeEndTextStyle,
    TextStyle? inRangeTextStyle,
    bool? useRoundedRangeBar,
  }) {
    return NepaliCalendarRangeStyle(
      rangeStartDecoration: rangeStartDecoration ?? this.rangeStartDecoration,
      rangeEndDecoration: rangeEndDecoration ?? this.rangeEndDecoration,
      inRangeDecoration: inRangeDecoration ?? this.inRangeDecoration,
      rangeStartTextStyle: rangeStartTextStyle ?? this.rangeStartTextStyle,
      rangeEndTextStyle: rangeEndTextStyle ?? this.rangeEndTextStyle,
      inRangeTextStyle: inRangeTextStyle ?? this.inRangeTextStyle,
      useRoundedRangeBar: useRoundedRangeBar ?? this.useRoundedRangeBar,
    );
  }
}
