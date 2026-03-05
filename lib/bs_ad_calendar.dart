/// A fully customizable Nepali (Bikram Sambat) and Gregorian calendar package for Flutter.
///
/// ## Features
/// - **Dual calendar modes** – Nepali (Bikram Sambat) OR English (Gregorian) calendar display.
/// - **Zero extra dependencies** – only Flutter SDK required.
/// - **AD ↔ BS converter** – lookup table for BS 1970–2100, algorithmic 91-year
///   cycle extension for BS 2101–2250.
/// - **NepaliCalendarWidget** – interactive Nepali monthly calendar grid with
///   tap-to-jump year/month picker in the header.
/// - **GregorianCalendarWidget** – interactive Gregorian monthly calendar with standard
///   English month structure (January-December).
/// - **showNepaliDatePicker** – ready-made modal date-picker dialog.
/// - **showNepaliDateRangePicker** – modal range-selection dialog; returns
///   start + end dates with the highlighted bar between them.
/// - **Dual locale** – English (`Baisakh`) and Nepali (`बैशाख`) labels.
/// - **NepaliLocale.both** – show both Nepali and English labels simultaneously.
/// - **Dual date display** – show both calendar systems simultaneously with customizable colors.
/// - **DatePriority** – choose which date system (BS or AD) is the large number.
/// - **Event markers** – custom dot markers via `eventLoader`.
/// - **NepaliCalendarThemeData** – one-stop color + font-size customization.
/// - **NepaliCalendarRangeStyle** – control start/end cap and in-range bar style.
/// - **Granular style classes** – `NepaliCalendarStyle`, `NepaliHeaderStyle`,
///   `NepaliDaysOfWeekStyle` for fine-grained overrides.
///
/// ## Quick start
/// ```dart
/// import 'package:bs_ad_calendar/bs_ad_calendar.dart';
///
/// // Gregorian calendar with optional Nepali dates
/// GregorianCalendarWidget(
///   initialDate: DateTime.now(),
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.deepPurple,
///     showNepaliDate: true,
///   ),
///   onDaySelected: (adDate, bsDate) => print('$adDate / $bsDate'),
/// );
///
/// // Nepali calendar with optional English dates
/// NepaliCalendarWidget(
///   theme: NepaliCalendarThemeData(
///     primaryColor: Colors.teal,
///     showEnglishDate: true,
///   ),
///   onDaySelected: (bs, ad) => print('$bs / $ad'),
/// );
///
/// // Convert manually
/// final bs = NepaliDateConverter.adToBs(DateTime.now());
/// final ad = NepaliDateConverter.bsToAd(bs);
/// ```
library bs_ad_calendar;

export 'src/models/nepali_date.dart';
export 'src/models/calendar_mode.dart';
export 'src/converter/nepali_date_converter.dart';
export 'src/theme/nepali_calendar_theme.dart';
export 'src/styles/nepali_calendar_style.dart';
export 'src/styles/nepali_header_style.dart';
export 'src/styles/nepali_days_of_week_style.dart';
export 'src/styles/nepali_range_style.dart';
export 'src/widgets/nepali_calendar_widget.dart';
export 'src/widgets/gregorian_calendar_widget.dart';
export 'src/widgets/nepali_date_picker.dart';
export 'src/widgets/nepali_date_range_picker.dart';
