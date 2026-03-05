/// Defines which calendar system to use for the calendar grid display.
///
/// This determines the underlying calendar structure:
/// - [nepali]: Uses Nepali (Bikram Sambat) calendar months
/// - [gregorian]: Uses English (Gregorian) calendar months
enum CalendarMode {
  /// Display calendar using Nepali (Bikram Sambat) month structure.
  ///
  /// The calendar grid follows Nepali months (Baisakh, Jestha, etc.)
  /// Can show Nepali dates, English dates, or both.
  nepali,

  /// Display calendar using English (Gregorian) month structure.
  ///
  /// The calendar grid follows Gregorian months (January, February, etc.)
  /// Shows only English dates in standard Gregorian calendar format.
  gregorian,
}
