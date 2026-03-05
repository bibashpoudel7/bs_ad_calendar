import 'package:flutter/material.dart';

/// Controls the appearance of the calendar header (navigation row).
class NepaliHeaderStyle {
  /// Text style for the month+year title in the header.
  final TextStyle titleTextStyle;

  /// Left-chevron icon widget.
  final Widget leftChevronIcon;

  /// Right-chevron icon widget.
  final Widget rightChevronIcon;

  /// Padding around the header row.
  final EdgeInsets headerPadding;

  /// Whether to center the title text.
  final bool titleCentered;

  /// Background colour of the header row.
  final Color? headerBackgroundColor;

  const NepaliHeaderStyle({
    this.titleTextStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
    this.leftChevronIcon = const Icon(Icons.chevron_left, color: Color(0xFFE53935)),
    this.rightChevronIcon = const Icon(Icons.chevron_right, color: Color(0xFFE53935)),
    this.headerPadding = const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    this.titleCentered = true,
    this.headerBackgroundColor,
  });

  NepaliHeaderStyle copyWith({
    TextStyle? titleTextStyle,
    Widget? leftChevronIcon,
    Widget? rightChevronIcon,
    EdgeInsets? headerPadding,
    bool? titleCentered,
    Color? headerBackgroundColor,
  }) {
    return NepaliHeaderStyle(
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      leftChevronIcon: leftChevronIcon ?? this.leftChevronIcon,
      rightChevronIcon: rightChevronIcon ?? this.rightChevronIcon,
      headerPadding: headerPadding ?? this.headerPadding,
      titleCentered: titleCentered ?? this.titleCentered,
      headerBackgroundColor:
          headerBackgroundColor ?? this.headerBackgroundColor,
    );
  }
}
