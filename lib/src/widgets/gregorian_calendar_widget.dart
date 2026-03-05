import 'package:flutter/material.dart';
import '../models/nepali_date.dart';
import '../converter/nepali_date_converter.dart';
import '../theme/nepali_calendar_theme.dart';

/// A Gregorian (English) calendar widget that displays months in standard
/// Gregorian calendar format (January-December) with correct day counts.
///
/// This widget can optionally show Nepali dates as sub-labels for dual display.
class GregorianCalendarWidget extends StatefulWidget {
  final DateTime initialDate;
  final DateTime? selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final NepaliCalendarThemeData theme;
  final bool showNepaliDate;
  final Function(DateTime date, NepaliDate nepaliDate)? onDaySelected;

  GregorianCalendarWidget({
    super.key,
    required this.initialDate,
    this.selectedDate,
    DateTime? firstDate,
    DateTime? lastDate,
    required this.theme,
    this.showNepaliDate = false,
    this.onDaySelected,
  })  : firstDate = firstDate ?? DateTime(1900),
        lastDate = lastDate ?? DateTime(2100);

  @override
  State<GregorianCalendarWidget> createState() => _GregorianCalendarWidgetState();
}

class _GregorianCalendarWidgetState extends State<GregorianCalendarWidget> {
  late int _year;
  late int _month;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _year = widget.initialDate.year;
    _month = widget.initialDate.month;
    _selectedDate = widget.selectedDate;
  }

  void _previousMonth() {
    setState(() {
      if (_month == 1) {
        _month = 12;
        _year--;
      } else {
        _month--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_month == 12) {
        _month = 1;
        _year++;
      } else {
        _month++;
      }
    });
  }

  List<DateTime?> _generateCalendarDays() {
    final firstDayOfMonth = DateTime(_year, _month, 1);
    final lastDayOfMonth = DateTime(_year, _month + 1, 0);

    // Get the weekday of the first day (0 = Sunday, 6 = Saturday)
    final firstWeekday = firstDayOfMonth.weekday % 7;

    // Calculate total cells needed (6 rows × 7 days)
    final List<DateTime?> days = [];

    // Add empty cells for days before the month starts
    for (int i = 0; i < firstWeekday; i++) {
      days.add(null);
    }

    // Add all days of the month
    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      days.add(DateTime(_year, _month, day));
    }

    // Fill remaining cells to complete the grid (42 cells = 6 rows)
    while (days.length < 42) {
      days.add(null);
    }

    return days;
  }

  String _getMonthName() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_month - 1]} $_year';
  }

  @override
  Widget build(BuildContext context) {
    final cellSize = widget.theme.cellSize ?? (widget.showNepaliDate ? 46.0 : 38.0);
    final days = _generateCalendarDays();
    final today = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: widget.theme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: widget.theme.headerBackgroundColor,
              borderRadius: BorderRadius.circular(4),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: widget.theme.primaryColor),
                  onPressed: _previousMonth,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Text(
                  _getMonthName(),
                  style: TextStyle(
                    fontSize: widget.theme.titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: widget.theme.titleColor ?? widget.theme.primaryColor,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: widget.theme.primaryColor),
                  onPressed: _nextMonth,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Weekday headers
          Container(
            decoration: BoxDecoration(
              color: widget.theme.weekdayRowBackgroundColor,
              borderRadius: BorderRadius.circular(4),
            ),
            height: widget.theme.weekdayRowHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'
              ].map((day) => SizedBox(
                width: cellSize,
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      fontSize: widget.theme.weekdayFontSize,
                      fontWeight: FontWeight.w600,
                      color: day == 'Sun' ? widget.theme.primaryColor : widget.theme.weekdayColor,
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),

          const SizedBox(height: 4),

          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              final date = days[index];
              if (date == null) {
                return SizedBox(width: cellSize, height: cellSize);
              }

              final isToday = date.year == today.year &&
                             date.month == today.month &&
                             date.day == today.day;
              final isSelected = _selectedDate != null &&
                                date.year == _selectedDate!.year &&
                                date.month == _selectedDate!.month &&
                                date.day == _selectedDate!.day;
              final isDisabled = date.isBefore(widget.firstDate) ||
                                date.isAfter(widget.lastDate);

              return _buildDayCell(date, isToday, isSelected, isDisabled, cellSize);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime date, bool isToday, bool isSelected, bool isDisabled, double cellSize) {
    final textColor = isDisabled
        ? widget.theme.disabledDayColor
        : isSelected
            ? widget.theme.selectedTextColor
            : isToday
                ? widget.theme.todayTextColor
                : widget.theme.dayColor;

    final secondaryTextColor = isDisabled
        ? widget.theme.disabledDayColor
        : isSelected
            ? widget.theme.selectedSecondaryDateColor
            : isToday
                ? widget.theme.todaySecondaryDateColor
                : widget.theme.secondaryDateColor;

    final decoration = isSelected
        ? BoxDecoration(
            color: widget.theme.primaryColor.withValues(alpha: 0.6),
            shape: widget.theme.selectedCellShape,
          )
        : isToday
            ? BoxDecoration(
                color: widget.theme.primaryColor,
                shape: widget.theme.todayCellShape,
              )
            : null;

    NepaliDate? nepaliDate;
    if (widget.showNepaliDate) {
      try {
        nepaliDate = NepaliDateConverter.adToBs(date);
      } catch (e) {
        // If conversion fails, don't show Nepali date
      }
    }

    return GestureDetector(
      onTap: isDisabled ? null : () {
        setState(() {
          _selectedDate = date;
        });
        if (widget.onDaySelected != null) {
          final nepDate = NepaliDateConverter.adToBs(date);
          widget.onDaySelected!(date, nepDate);
        }
      },
      child: Container(
        width: cellSize,
        height: cellSize,
        decoration: decoration,
        child: Center(
          child: widget.showNepaliDate && nepaliDate != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: widget.theme.dayFontSize,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    Text(
                      '${nepaliDate.day}',
                      style: TextStyle(
                        fontSize: widget.theme.englishDateFontSize,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                )
              : Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: widget.theme.dayFontSize,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }
}
