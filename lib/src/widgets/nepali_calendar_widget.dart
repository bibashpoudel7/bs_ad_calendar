import 'package:flutter/material.dart';
import '../converter/nepali_date_converter.dart';
import '../models/nepali_date.dart';
import '../styles/nepali_calendar_style.dart';
import '../styles/nepali_days_of_week_style.dart';
import '../styles/nepali_header_style.dart';
import '../styles/nepali_range_style.dart';
import '../theme/nepali_calendar_theme.dart';

/// A fully customizable Nepali (Bikram Sambat) calendar widget.
///
/// Displays a monthly grid in BS dates and optionally shows the corresponding
/// AD day number in small text inside each cell.
///
/// ### Basic usage
/// ```dart
/// NepaliCalendarWidget(
///   initialDate: NepaliDateConverter.today(),
///   onDaySelected: (bsDate, adDate) {
///     print('Selected BS: $bsDate, AD: $adDate');
///   },
/// )
/// ```
///
/// ### With theme — one-stop colour + font-size customization
/// ```dart
/// NepaliCalendarWidget(
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.blue,
///     dayFontSize: 15,
///     showEnglishDate: true,
///   ),
///   onDaySelected: (bs, ad) {},
/// )
/// ```
///
/// ### With granular styles (overrides [theme] when provided)
/// ```dart
/// NepaliCalendarWidget(
///   calendarStyle: NepaliCalendarStyle(
///     showEnglishDate: true,
///     todayDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
///   ),
///   onDaySelected: (bs, ad) {},
/// )
/// ```
class NepaliCalendarWidget extends StatefulWidget {
  /// The month displayed initially. Defaults to today.
  final NepaliDate? initialDate;

  /// Currently selected date (controlled). Leave null for uncontrolled.
  /// Only used when [selectionMode] is [NepaliSelectionMode.single].
  final NepaliDate? selectedDate;

  /// Called when the user taps a day.
  /// Receives the BS [NepaliDate] and the corresponding AD [DateTime].
  /// Only fired when [selectionMode] is [NepaliSelectionMode.single].
  final void Function(NepaliDate bsDate, DateTime adDate)? onDaySelected;

  /// Called whenever the displayed month changes.
  final void Function(int bsYear, int bsMonth)? onPageChanged;

  /// The earliest selectable date (inclusive). Defaults to BS 1970/01/01.
  final NepaliDate firstDate;

  /// The latest selectable date (inclusive). Defaults to BS 2250/12/30.
  final NepaliDate lastDate;

  /// Locale for month / day-of-week label language.
  final NepaliLocale locale;

  /// One-stop theme: sets colours, font sizes, and English sub-date flag.
  ///
  /// Individual [calendarStyle], [headerStyle], and [daysOfWeekStyle] take
  /// precedence over theme values when explicitly provided.
  final NepaliCalendarThemeData? theme;

  /// Customise the day cells (overrides [theme] when provided).
  final NepaliCalendarStyle? calendarStyle;

  /// Customise the navigation header (overrides [theme] when provided).
  final NepaliHeaderStyle? headerStyle;

  /// Customise the day-of-week row (overrides [theme] when provided).
  final NepaliDaysOfWeekStyle? daysOfWeekStyle;

  /// Return a list of event objects for a given BS date.
  /// Any non-empty list causes a marker dot to appear below the day number.
  final List<Object> Function(NepaliDate day)? eventLoader;

  /// Build a custom marker widget for days that have events.
  /// If null, a default coloured dot is shown.
  final Widget Function(BuildContext context, NepaliDate day, List<Object> events)?
      markerBuilder;

  // ── Range selection ─────────────────────────────────────────────────────────

  /// Whether the calendar allows single-day or range selection.
  ///
  /// * [NepaliSelectionMode.single] *(default)* – one tap selects a date.
  /// * [NepaliSelectionMode.range] – first tap sets the start, second tap sets
  ///   the end; days between are highlighted.
  final NepaliSelectionMode selectionMode;

  /// Pre-selected range start (controlled). Only used in range mode.
  final NepaliDate? rangeStartDate;

  /// Pre-selected range end (controlled). Only used in range mode.
  final NepaliDate? rangeEndDate;

  /// Called when the user completes a range selection (both start and end set).
  /// Only fired when [selectionMode] is [NepaliSelectionMode.range].
  final void Function(NepaliDateRange range)? onRangeSelected;

  /// Visual style for range start/end caps and the in-range bar.
  /// Defaults to a red-accented style.
  final NepaliCalendarRangeStyle rangeStyle;

  const NepaliCalendarWidget({
    super.key,
    this.initialDate,
    this.selectedDate,
    this.onDaySelected,
    this.onPageChanged,
    this.firstDate = const NepaliDate(1970, 1, 1),
    this.lastDate = const NepaliDate(2250, 12, 30),
    this.locale = NepaliLocale.english,
    this.theme,
    this.calendarStyle,
    this.headerStyle,
    this.daysOfWeekStyle,
    this.eventLoader,
    this.markerBuilder,
    this.selectionMode = NepaliSelectionMode.single,
    this.rangeStartDate,
    this.rangeEndDate,
    this.onRangeSelected,
    this.rangeStyle = const NepaliCalendarRangeStyle(),
  });

  @override
  State<NepaliCalendarWidget> createState() => _NepaliCalendarWidgetState();
}

class _NepaliCalendarWidgetState extends State<NepaliCalendarWidget> {
  late int _year;
  late int _month;

  // ── Single-selection state ───────────────────────────────────────────────
  NepaliDate? _selectedDate;

  // ── Range-selection state ────────────────────────────────────────────────
  NepaliDate? _rangeStart;
  NepaliDate? _rangeEnd;
  /// true  = waiting for the user to pick the end date
  /// false = either complete range or nothing selected
  bool _pickingEnd = false;

  @override
  void initState() {
    super.initState();
    final base = widget.initialDate ?? NepaliDateConverter.today();
    _year = base.year;
    _month = base.month;
    _selectedDate = widget.selectedDate;
    _rangeStart = widget.rangeStartDate;
    _rangeEnd = widget.rangeEndDate;
    _pickingEnd = _rangeStart != null && _rangeEnd == null;
  }

  @override
  void didUpdateWidget(NepaliCalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate) {
      _selectedDate = widget.selectedDate;
    }
    if (widget.rangeStartDate != oldWidget.rangeStartDate ||
        widget.rangeEndDate != oldWidget.rangeEndDate) {
      _rangeStart = widget.rangeStartDate;
      _rangeEnd = widget.rangeEndDate;
      _pickingEnd = _rangeStart != null && _rangeEnd == null;
    }
  }

  // ── Range tap handler ────────────────────────────────────────────────────

  void _handleRangeTap(NepaliDate tapped) {
    if (!_pickingEnd) {
      // First tap — set start, clear end, begin picking end
      setState(() {
        _rangeStart = tapped;
        _rangeEnd = null;
        _pickingEnd = true;
      });
    } else {
      // Second tap — set end (swap if needed so start ≤ end)
      NepaliDate start = _rangeStart!;
      NepaliDate end = tapped;
      if (end.isBefore(start)) {
        final tmp = start;
        start = end;
        end = tmp;
      }
      setState(() {
        _rangeStart = start;
        _rangeEnd = end;
        _pickingEnd = false;
      });
      widget.onRangeSelected?.call(NepaliDateRange(start: start, end: end));
    }
  }

  // ── Range query helpers ──────────────────────────────────────────────────

  bool _isRangeStart(NepaliDate d) =>
      _rangeStart != null && d.isSameDay(_rangeStart!);

  bool _isRangeEnd(NepaliDate d) =>
      _rangeEnd != null && d.isSameDay(_rangeEnd!);

  bool _isInRange(NepaliDate d) {
    if (_rangeStart == null || _rangeEnd == null) return false;
    return d.isAfter(_rangeStart!) && d.isBefore(_rangeEnd!);
  }

  // ─── Resolved styles ────────────────────────────────────────────────────────

  NepaliCalendarStyle get _calendarStyle {
    if (widget.calendarStyle != null) return widget.calendarStyle!;
    if (widget.theme != null) return widget.theme!.toStyles().calendarStyle;
    return const NepaliCalendarStyle();
  }

  NepaliHeaderStyle get _headerStyle {
    if (widget.headerStyle != null) return widget.headerStyle!;
    if (widget.theme != null) return widget.theme!.toStyles().headerStyle;
    return const NepaliHeaderStyle();
  }

  NepaliDaysOfWeekStyle get _daysOfWeekStyle {
    if (widget.daysOfWeekStyle != null) return widget.daysOfWeekStyle!;
    if (widget.theme != null) return widget.theme!.toStyles().daysOfWeekStyle;
    return const NepaliDaysOfWeekStyle();
  }

  Color get _accentColor =>
      widget.theme?.primaryColor ?? const Color(0xFFE53935);

  // ─── Navigation ─────────────────────────────────────────────────────────────

  void _prevMonth() {
    setState(() {
      if (_month == 1) {
        _month = 12;
        _year--;
      } else {
        _month--;
      }
    });
    widget.onPageChanged?.call(_year, _month);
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
    widget.onPageChanged?.call(_year, _month);
  }

  // ─── Year / month picker ────────────────────────────────────────────────────

  Future<void> _showYearMonthPicker() async {
    final firstYear = widget.firstDate.year;
    final lastYear = widget.lastDate.year;

    // Show a dialog with a year grid + month row
    final result = await showDialog<({int year, int month})>(
      context: context,
      builder: (ctx) => _YearMonthPickerDialog(
        currentYear: _year,
        currentMonth: _month,
        firstYear: firstYear,
        lastYear: lastYear,
        accentColor: _accentColor,
        locale: widget.locale,
      ),
    );

    if (result != null) {
      setState(() {
        _year = result.year;
        _month = result.month;
      });
      widget.onPageChanged?.call(_year, _month);
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  /// BS weekday index (0=Sun) for the 1st of the current month.
  int get _firstWeekdayOfMonth {
    final adDate = NepaliDateConverter.bsToAd(NepaliDate(_year, _month, 1));
    // DateTime.weekday: 1=Mon … 7=Sun → convert to Sun=0 … Sat=6
    return adDate.weekday % 7;
  }

  int get _daysInCurrentMonth =>
      NepaliDateConverter.daysInMonth(_year, _month);

  int get _daysInPrevMonth {
    final prevMonth = _month == 1 ? 12 : _month - 1;
    final prevYear = _month == 1 ? _year - 1 : _year;
    return NepaliDateConverter.daysInMonth(prevYear, prevMonth);
  }

  bool _isToday(int day) {
    final today = NepaliDateConverter.today();
    return today.year == _year && today.month == _month && today.day == day;
  }

  bool _isSelected(int day) {
    return _selectedDate != null &&
        _selectedDate!.year == _year &&
        _selectedDate!.month == _month &&
        _selectedDate!.day == day;
  }

  bool _isDisabled(int year, int month, int day) {
    final d = NepaliDate(year, month, day);
    return d.isBefore(widget.firstDate) || d.isAfter(widget.lastDate);
  }

  // English-month names for the AD header (standard Gregorian).
  static const List<String> _adMonthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String _monthLabel() {
    // Always respect the locale setting for the header
    switch (widget.locale) {
      case NepaliLocale.nepali:
        return '${NepaliDate.monthNamesNp[_month - 1]} ${NepaliDate.toNepaliNumerals(_year)}';
      case NepaliLocale.both:
        return '${NepaliDate.monthNamesEn[_month - 1]} $_year  /  ${NepaliDate.monthNamesNp[_month - 1]} ${NepaliDate.toNepaliNumerals(_year)}';
      case NepaliLocale.english:
        return '${NepaliDate.monthNamesEn[_month - 1]} $_year';
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(),
        _buildDaysOfWeekRow(),
        _buildCalendarGrid(),
      ],
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final hs = _headerStyle;
    return Container(
      color: hs.headerBackgroundColor,
      padding: hs.headerPadding,
      child: Row(
        children: [
          IconButton(
            icon: hs.leftChevronIcon,
            onPressed: _prevMonth,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Expanded(
            child: GestureDetector(
              onTap: _showYearMonthPicker,
              child: Row(
                mainAxisAlignment: hs.titleCentered
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Text(
                    _monthLabel(),
                    style: hs.titleTextStyle,
                    textAlign: hs.titleCentered
                        ? TextAlign.center
                        : TextAlign.start,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: hs.titleTextStyle.color ?? _accentColor,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: hs.rightChevronIcon,
            onPressed: _nextMonth,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // ─── Day-of-week row ─────────────────────────────────────────────────────────

  Widget _buildDaysOfWeekRow() {
    final dow = _daysOfWeekStyle;
    final style = _calendarStyle;
    final forceEnglish = style.datePriority == DatePriority.english;
    final isBoth = !forceEnglish && widget.locale == NepaliLocale.both;
    final rowHeight = isBoth ? dow.rowHeight * 1.7 : dow.rowHeight;

    return Container(
      color: dow.backgroundColor,
      height: rowHeight,
      child: Row(
        children: List.generate(7, (i) {
          final isWeekend = i == 0; // Sunday
          final ts = isWeekend ? dow.weekendTextStyle : dow.weekdayTextStyle;

          Widget label;
          if (forceEnglish) {
            // English-priority mode: always show English weekday labels.
            label = Text(NepaliDate.weekdayShortEn[i], style: ts);
          } else if (isBoth) {
            // Two-line: Nepali on top, English below
            label = Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  NepaliDate.weekdayShortNp[i],
                  style: ts,
                ),
                Text(
                  NepaliDate.weekdayShortEn[i],
                  style: ts.copyWith(
                    fontSize: (ts.fontSize ?? 12) * 0.85,
                    color: (ts.color ?? const Color(0xFF000000)).withValues(alpha: 0.65),
                  ),
                ),
              ],
            );
          } else if (widget.locale == NepaliLocale.nepali) {
            label = Text(NepaliDate.weekdayShortNp[i], style: ts);
          } else {
            label = Text(NepaliDate.weekdayShortEn[i], style: ts);
          }

          return Expanded(
            child: Center(child: label),
          );
        }),
      ),
    );
  }

  // ─── Calendar grid ───────────────────────────────────────────────────────────

  Widget _buildCalendarGrid() {
    final style = _calendarStyle;
    final rs = widget.rangeStyle;
    final isRangeMode = widget.selectionMode == NepaliSelectionMode.range;
    final startOffset = _firstWeekdayOfMonth;
    final totalDays = _daysInCurrentMonth;
    final prevMonthDays = _daysInPrevMonth;

    // Total cells = leading offset + current month days, rounded up to full rows
    final totalCells = ((startOffset + totalDays) / 7).ceil() * 7;

    final cells = <Widget>[];

    for (int i = 0; i < totalCells; i++) {
      if (i < startOffset) {
        // Previous month overflow
        final prevDay = prevMonthDays - startOffset + i + 1;
        final prevMonth = _month == 1 ? 12 : _month - 1;
        final prevYear = _month == 1 ? _year - 1 : _year;
        cells.add(
          _DayCell(
            bsDay: prevDay,
            adDay: style.showEnglishDate
                ? NepaliDateConverter.bsToAd(
                        NepaliDate(prevYear, prevMonth, prevDay))
                    .day
                : null,
            datePriority: style.datePriority,
            showNepaliDate: style.showNepaliDate,
            decoration: style.outsideDayDecoration,
            textStyle: style.outsideDayTextStyle,
            englishDateTextStyle: style.englishDateTextStyle,
            isVisible: style.showOutsideDays,
            cellSize: style.cellSize,
          ),
        );
      } else if (i < startOffset + totalDays) {
        // Current month
        final day = i - startOffset + 1;
        final bsDate = NepaliDate(_year, _month, day);
        final disabled = _isDisabled(_year, _month, day);

        int? adDay;
        if (style.showEnglishDate) {
          adDay = NepaliDateConverter.bsToAd(bsDate).day;
        }

        if (isRangeMode) {
          // ── Range mode ────────────────────────────────────────────────────
          final isStart = _isRangeStart(bsDate);
          final isEnd = _isRangeEnd(bsDate);
          final inRange = _isInRange(bsDate);

          // Column position in this week row (0=Sun, 6=Sat)
          final col = i % 7;
          final isFirstInRow = col == 0;
          final isLastInRow = col == 6;

          cells.add(
            GestureDetector(
              onTap: disabled ? null : () => _handleRangeTap(bsDate),
              child: _RangeDayCell(
                bsDay: day,
                adDay: adDay,
                datePriority: style.datePriority,
                showNepaliDate: style.showNepaliDate,
                cellSize: style.cellSize,
                englishDateTextStyle: style.englishDateTextStyle,
                defaultDecoration: style.defaultDecoration,
                defaultTextStyle: style.defaultTextStyle,
                disabledTextStyle: style.disabledTextStyle,
                todayDecoration: style.todayDecoration,
                todayTextStyle: style.todayTextStyle,
                isToday: _isToday(day),
                isDisabled: disabled,
                isStart: isStart,
                isEnd: isEnd,
                isInRange: inRange,
                rangeStyle: rs,
                isFirstInRow: isFirstInRow,
                isLastInRow: isLastInRow,
              ),
            ),
          );
        } else {
          // ── Single-selection mode ─────────────────────────────────────────
          final isToday = _isToday(day);
          final isSelected = _isSelected(day);
          final events = widget.eventLoader?.call(bsDate) ?? [];

          BoxDecoration deco;
          TextStyle ts;
          if (isSelected) {
            deco = style.selectedDecoration;
            ts = style.selectedTextStyle;
          } else if (isToday) {
            deco = style.todayDecoration;
            ts = style.todayTextStyle;
          } else if (disabled) {
            deco = style.defaultDecoration;
            ts = style.disabledTextStyle;
          } else {
            deco = style.defaultDecoration;
            ts = style.defaultTextStyle;
          }

          cells.add(
            GestureDetector(
              onTap: disabled
                  ? null
                  : () {
                      setState(() => _selectedDate = bsDate);
                      final adDate = NepaliDateConverter.bsToAd(bsDate);
                      widget.onDaySelected?.call(bsDate, adDate);
                    },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _DayCell(
                    bsDay: day,
                    adDay: adDay,
                    datePriority: style.datePriority,
                    showNepaliDate: style.showNepaliDate,
                    decoration: deco,
                    textStyle: ts,
                    englishDateTextStyle: style.englishDateTextStyle,
                    cellSize: style.cellSize,
                  ),
                  if (events.isNotEmpty)
                    Positioned(
                      bottom: 4,
                      child: widget.markerBuilder != null
                          ? widget.markerBuilder!(context, bsDate, events)
                          : _DefaultMarker(
                              count: events.length,
                              color: _accentColor,
                            ),
                    ),
                ],
              ),
            ),
          );
        }
      } else {
        // Next month overflow
        final nextDay = i - startOffset - totalDays + 1;
        final nextMonth = _month == 12 ? 1 : _month + 1;
        final nextYear = _month == 12 ? _year + 1 : _year;
        cells.add(
          _DayCell(
            bsDay: nextDay,
            adDay: style.showEnglishDate
                ? NepaliDateConverter.bsToAd(
                        NepaliDate(nextYear, nextMonth, nextDay))
                    .day
                : null,
            datePriority: style.datePriority,
            showNepaliDate: style.showNepaliDate,
            decoration: style.outsideDayDecoration,
            textStyle: style.outsideDayTextStyle,
            englishDateTextStyle: style.englishDateTextStyle,
            isVisible: style.showOutsideDays,
            cellSize: style.cellSize,
          ),
        );
      }
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }
}

// ─── Year/Month picker dialog ────────────────────────────────────────────────

class _YearMonthPickerDialog extends StatefulWidget {
  final int currentYear;
  final int currentMonth;
  final int firstYear;
  final int lastYear;
  final Color accentColor;
  final NepaliLocale locale;

  const _YearMonthPickerDialog({
    required this.currentYear,
    required this.currentMonth,
    required this.firstYear,
    required this.lastYear,
    required this.accentColor,
    required this.locale,
  });

  @override
  State<_YearMonthPickerDialog> createState() => _YearMonthPickerDialogState();
}

class _YearMonthPickerDialogState extends State<_YearMonthPickerDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  late ScrollController _yearScrollController;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.currentYear;
    _selectedMonth = widget.currentMonth;

    // Scroll to the current year in the list
    final yearIndex = _selectedYear - widget.firstYear;
    final initialOffset = (yearIndex ~/ 3) * 48.0; // ~48px per row
    _yearScrollController =
        ScrollController(initialScrollOffset: initialOffset.clamp(0.0, double.maxFinite));
  }

  @override
  void dispose() {
    _yearScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monthLabels = widget.locale == NepaliLocale.nepali
        ? NepaliDate.monthNamesNp
        : NepaliDate.monthNamesEn; // 'both' also uses English in picker for readability

    final totalYears = widget.lastYear - widget.firstYear + 1;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.locale == NepaliLocale.nepali
            ? 'वर्ष र महिना छान्नुहोस्'
            : widget.locale == NepaliLocale.both
                ? 'Select Year & Month / वर्ष र महिना'
                : 'Select Year & Month',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: widget.accentColor,
        ),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Year grid ──────────────────────────────────────────────────
            Text(
              widget.locale == NepaliLocale.nepali ? 'वर्ष' : 'Year',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 180,
              child: GridView.builder(
                controller: _yearScrollController,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2.0,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: totalYears,
                itemBuilder: (_, i) {
                  final yr = widget.firstYear + i;
                  final isSelected = yr == _selectedYear;
                  final label = widget.locale == NepaliLocale.nepali
                      ? NepaliDate.toNepaliNumerals(yr)
                      : '$yr';
                  return GestureDetector(
                    onTap: () => setState(() => _selectedYear = yr),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? widget.accentColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected
                              ? widget.accentColor
                              : Colors.black12,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── Month grid ─────────────────────────────────────────────────
            Text(
              widget.locale == NepaliLocale.nepali ? 'महिना' : 'Month',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 2.2,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: 12,
              itemBuilder: (_, i) {
                final mn = i + 1;
                final isSelected = mn == _selectedMonth;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMonth = mn),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? widget.accentColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected
                            ? widget.accentColor
                            : Colors.black12,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      monthLabels[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(
            widget.locale == NepaliLocale.nepali ? 'रद्द गर्नुहोस्' : 'Cancel',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(
            (year: _selectedYear, month: _selectedMonth),
          ),
          child: Text(
            widget.locale == NepaliLocale.nepali ? 'ठीक छ' : 'OK',
          ),
        ),

      ],
    );
  }
}

// ─── Internal: range day cell ─────────────────────────────────────────────────
//
// Renders a day cell that is aware of range-selection state.
// The visual structure is:
//   • start cap  → full-width left half-bar + right circle cap
//   • end cap    → full-width right half-bar + left circle cap
//   • in-range   → full-width bar (flat rectangle)
//   • neither    → plain cell (like single-selection default)

class _RangeDayCell extends StatelessWidget {
  final int bsDay;
  final int? adDay;
  final DatePriority datePriority;

  /// When false and [datePriority] is english, the BS sub-date is hidden.
  final bool showNepaliDate;
  final double cellSize;
  final TextStyle englishDateTextStyle;
  final BoxDecoration defaultDecoration;
  final TextStyle defaultTextStyle;
  final TextStyle disabledTextStyle;
  final BoxDecoration todayDecoration;
  final TextStyle todayTextStyle;
  final bool isToday;
  final bool isDisabled;
  final bool isStart;
  final bool isEnd;
  final bool isInRange;
  final NepaliCalendarRangeStyle rangeStyle;
  final bool isFirstInRow;
  final bool isLastInRow;

  const _RangeDayCell({
    required this.bsDay,
    required this.adDay,
    required this.datePriority,
    this.showNepaliDate = true,
    required this.cellSize,
    required this.englishDateTextStyle,
    required this.defaultDecoration,
    required this.defaultTextStyle,
    required this.disabledTextStyle,
    required this.todayDecoration,
    required this.todayTextStyle,
    required this.isToday,
    required this.isDisabled,
    required this.isStart,
    required this.isEnd,
    required this.isInRange,
    required this.rangeStyle,
    required this.isFirstInRow,
    required this.isLastInRow,
  });

  @override
  Widget build(BuildContext context) {
    final bool englishPrimary = datePriority == DatePriority.english;
    final String primaryText = englishPrimary ? '${adDay ?? bsDay}' : '$bsDay';
    // Show secondary only when AD day exists AND the sub-label is wanted.
    final bool showSecondary = adDay != null &&
        (englishPrimary ? showNepaliDate : true);
    final String secondaryText = englishPrimary ? '$bsDay' : '${adDay ?? bsDay}';
    final double effectiveCellSize = showSecondary ? cellSize + 8 : cellSize;

    // Determine the text style for the circle label
    TextStyle labelStyle;
    if (isStart) {
      labelStyle = rangeStyle.rangeStartTextStyle;
    } else if (isEnd) {
      labelStyle = rangeStyle.rangeEndTextStyle;
    } else if (isInRange) {
      labelStyle = rangeStyle.inRangeTextStyle;
    } else if (isDisabled) {
      labelStyle = disabledTextStyle;
    } else if (isToday) {
      labelStyle = todayTextStyle;
    } else {
      labelStyle = defaultTextStyle;
    }

    // The circular cap decoration (start or end)
    BoxDecoration? capDecoration;
    if (isStart) {
      capDecoration = rangeStyle.rangeStartDecoration;
    } else if (isEnd) {
      capDecoration = rangeStyle.rangeEndDecoration;
    } else if (isToday && !isInRange) {
      capDecoration = todayDecoration;
    } else if (!isInRange) {
      capDecoration = defaultDecoration;
    }

    // The in-range bar color (from inRangeDecoration)
    final Color barColor =
        rangeStyle.inRangeDecoration.color ?? const Color(0x33E53935);

    // Clip bar at row edges so it doesn't bleed outside the week row
    final bool clipLeft = isFirstInRow;
    final bool clipRight = isLastInRow;

    // Build label widget (used for both in-range and cap cells)
    Widget label = showSecondary
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(primaryText, style: labelStyle),
              Text(secondaryText, style: englishDateTextStyle),
            ],
          )
        : Text(primaryText, style: labelStyle);

    return SizedBox(
      height: effectiveCellSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Full in-range bar ─────────────────────────────────────────────
          if (isInRange)
            Positioned.fill(
              child: Container(color: barColor),
            ),

          // ── Half-bar on left side of end cap ─────────────────────────────
          if (isEnd && !clipLeft)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: cellSize / 2 + cellSize / 2, // full left half up to center
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1.0,
                  child: Container(color: barColor),
                ),
              ),
            ),

          // ── Half-bar on right side of start cap ──────────────────────────
          if (isStart && !clipRight)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: cellSize / 2 + cellSize / 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1.0,
                  child: Container(color: barColor),
                ),
              ),
            ),

          // ── Circle cap (start / end / today / default) ───────────────────
          if (capDecoration != null)
            Container(
              width: cellSize,
              height: cellSize,
              decoration: capDecoration,
              alignment: Alignment.center,
              child: label,
            ),

          // ── In-range label (on top of bar, no circle) ────────────────────
          if (isInRange) label,
        ],
      ),
    );
  }
}

// ─── Internal: single day cell ───────────────────────────────────────────────

class _DayCell extends StatelessWidget {
  final int bsDay;
  final int? adDay; // null = don't show secondary date
  final DatePriority datePriority;

  /// When false and [datePriority] is english, the BS sub-date is hidden.
  final bool showNepaliDate;
  final BoxDecoration decoration;
  final TextStyle textStyle;
  final TextStyle englishDateTextStyle;
  final bool isVisible;
  final double cellSize;

  const _DayCell({
    required this.bsDay,
    required this.adDay,
    this.datePriority = DatePriority.nepali,
    this.showNepaliDate = true,
    required this.decoration,
    required this.textStyle,
    required this.englishDateTextStyle,
    this.isVisible = true,
    required this.cellSize,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    final bool englishPrimary = datePriority == DatePriority.english;

    // In english-priority mode the large number is always the AD day.
    // showNepaliDate controls whether the BS sub-label is rendered at all.
    // In nepali-priority mode behaviour is unchanged: large=BS, small=AD.
    final String primaryText = englishPrimary ? '${adDay ?? bsDay}' : '$bsDay';

    // Show secondary only when there is an AD day AND the sub-label is wanted.
    final bool showSecondary = adDay != null &&
        (englishPrimary ? showNepaliDate : true);
    final String secondaryText = englishPrimary ? '$bsDay' : '${adDay ?? bsDay}';

    return Center(
      child: Container(
        width: cellSize,
        height: showSecondary ? cellSize + 8 : cellSize,
        decoration: decoration,
        alignment: Alignment.center,
        child: showSecondary
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(primaryText, style: textStyle),
                  Text(secondaryText, style: englishDateTextStyle),
                ],
              )
            : Text(primaryText, style: textStyle),
      ),
    );
  }
}

// ─── Internal: default event marker ─────────────────────────────────────────

class _DefaultMarker extends StatelessWidget {
  final int count;
  final Color color;

  const _DefaultMarker({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count.clamp(1, 3),
        (_) => Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
