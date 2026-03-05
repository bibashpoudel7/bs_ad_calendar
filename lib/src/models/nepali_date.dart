/// Represents a date in the Bikram Sambat (BS) / Nepali calendar system.
class NepaliDate {
  /// BS year (e.g. 2081)
  final int year;

  /// BS month (1 = Baisakh … 12 = Chaitra)
  final int month;

  /// BS day
  final int day;

  const NepaliDate(this.year, this.month, this.day);

  // ─── Month names ─────────────────────────────────────────────────────────────

  static const List<String> monthNamesEn = [
    'Baisakh', 'Jestha', 'Ashadh', 'Shrawan',
    'Bhadra',  'Ashwin', 'Kartik', 'Mangsir',
    'Poush',   'Magh',   'Falgun', 'Chaitra',
  ];

  static const List<String> monthNamesNp = [
    'बैशाख', 'जेठ',    'असार',   'साउन',
    'भदौ',   'असोज',   'कार्तिक','मंसिर',
    'पौष',   'माघ',    'फागुन',  'चैत',
  ];

  // ─── Weekday names (Sun = index 0) ──────────────────────────────────────────

  static const List<String> weekdayShortEn = [
    'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
  ];

  static const List<String> weekdayShortNp = [
    'आइत', 'सोम', 'मंगल', 'बुध', 'बिही', 'शुक्र', 'शनि',
  ];

  // ─── Accessors ───────────────────────────────────────────────────────────────

  String get monthNameEn => monthNamesEn[month - 1];
  String get monthNameNp => monthNamesNp[month - 1];

  // ─── Formatting ──────────────────────────────────────────────────────────────

  /// Returns `"2081-01-15"`.
  String toFormattedString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// Returns `"15 Baisakh, 2081"`.
  String toReadableStringEn() => '$day $monthNameEn, $year';

  /// Returns `"१५ बैशाख, २०८१"`.
  String toReadableStringNp() =>
      '${toNepaliNumerals(day)} $monthNameNp, ${toNepaliNumerals(year)}';

  /// Converts an integer to its Nepali numeral string representation.
  static String toNepaliNumerals(int number) {
    const digits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
    return number.toString().split('').map((d) => digits[int.parse(d)]).join();
  }

  // ─── Comparison ──────────────────────────────────────────────────────────────

  bool isSameDay(NepaliDate other) =>
      year == other.year && month == other.month && day == other.day;

  bool isBefore(NepaliDate other) {
    if (year != other.year) return year < other.year;
    if (month != other.month) return month < other.month;
    return day < other.day;
  }

  bool isAfter(NepaliDate other) {
    if (year != other.year) return year > other.year;
    if (month != other.month) return month > other.month;
    return day > other.day;
  }

  bool isAtOrAfter(NepaliDate other) => isSameDay(other) || isAfter(other);
  bool isAtOrBefore(NepaliDate other) => isSameDay(other) || isBefore(other);

  NepaliDate copyWith({int? year, int? month, int? day}) =>
      NepaliDate(year ?? this.year, month ?? this.month, day ?? this.day);

  @override
  bool operator ==(Object other) =>
      other is NepaliDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toFormattedString();
}

/// The selection mode for [NepaliCalendarWidget].
enum NepaliSelectionMode {
  /// Only a single day can be selected at a time (default).
  single,

  /// The user selects a start date and then an end date.
  /// Days between start and end are highlighted as a range.
  range,
}

/// Holds the result of a range selection.
class NepaliDateRange {
  /// The start of the selected range (inclusive).
  final NepaliDate start;

  /// The end of the selected range (inclusive).
  /// May equal [start] when the user has only tapped once.
  final NepaliDate end;

  const NepaliDateRange({required this.start, required this.end});

  /// Whether [start] and [end] are the same day.
  bool get isSingleDay => start.isSameDay(end);

  /// Returns true if [date] falls within this range (inclusive).
  bool contains(NepaliDate date) =>
      date.isAtOrAfter(start) && date.isAtOrBefore(end);

  @override
  String toString() => '${start.toFormattedString()} – ${end.toFormattedString()}';
}

/// Controls which calendar system's date is displayed as the primary
/// (large) number in each day cell.
///
/// Only has a visual effect when [NepaliCalendarStyle.showEnglishDate] is
/// `true` — when the secondary sub-label is visible.
///
/// | [datePriority]         | Large (primary) | Small (secondary) |
/// |------------------------|-----------------|-------------------|
/// | [DatePriority.nepali]  | BS day          | AD day            |
/// | [DatePriority.english] | AD day          | BS day            |
enum DatePriority {
  /// BS (Bikram Sambat) day number is shown large; AD day is the small sub-label.
  /// This is the default.
  nepali,

  /// AD (Gregorian) day number is shown large; BS day is the small sub-label.
  english,
}

/// Locale used by the calendar widget and date picker.
enum NepaliLocale {
  /// Display month/day names in English (Baisakh, Mon, …)
  english,

  /// Display month/day names in Nepali/Devanagari (बैशाख, सोम, …)
  nepali,

  /// Show both English and Nepali labels simultaneously.
  ///
  /// The weekday row shows two lines: Nepali on top, English below.
  /// The header title shows `"Baisakh 2081 / बैशाख २०८१"`.
  both,
}
