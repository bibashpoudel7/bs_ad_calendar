import '../models/nepali_date.dart';

/// Converts dates between the Gregorian (AD) and Bikram Sambat (BS)
/// calendar systems using a built-in lookup table.
///
/// Supported range: **BS 1970 – BS 2100** (AD 1913 – AD 2043, lookup table)
/// plus an **algorithmic 91-year cycle extension** for **BS 2101 – BS 2250**.
///
/// Reference point: **BS 1970/01/01 = AD 1913/04/13**
class NepaliDateConverter {
  NepaliDateConverter._();

  /// First BS year in the lookup table.
  static const int _bsStartYear = 1970;

  /// Last BS year covered by the verified lookup table.
  static const int _bsTableEndYear = 2100;

  /// Last BS year supported by the algorithmic extension.
  static const int _bsMaxYear = 2250;

  /// The BS 91-year cycle length used for extrapolation beyond the table.
  static const int _cycleYears = 91;

  /// Julian Day Number (JDN) of the AD reference date (1913-04-13 = BS 1970/01/01).
  /// Using JDN instead of DateTime avoids all timezone / DST issues.
  static final int _referenceJDN = _gregorianToJDN(1913, 4, 13);

  // ─── Lookup table ────────────────────────────────────────────────────────────
  // Each inner list contains 12 values: days in each month of that BS year.
  // Rows are ordered starting from BS 1970.
  static const List<List<int>> _bsData = [
    // ── 1970–1999 (historical / verified) ─────────────────────────────────────
    [32, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1970  Σ=366
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1971  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 1972  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 1973  Σ=366
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 1974  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1975  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 1976  Σ=366
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 1977  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1978  Σ=365
    [31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30], // 1979  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 1980  Σ=366
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31], // 1981  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1982  Σ=365
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 1983  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 1984  Σ=366
    [30, 32, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31], // 1985  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1986  Σ=365
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 1987  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 1988  Σ=366
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 1989  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1990  Σ=365
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 1991  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 1992  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 1993  Σ=366
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 1994  Σ=365
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1995  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 1996  Σ=365
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 1997  Σ=366
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 1998  Σ=365
    [31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30], // 1999  Σ=365
    // ── 2000–2090 (well-verified) ──────────────────────────────────────────────
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2000
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2001
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2002
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2003
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2004
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2005
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2006
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2007
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31], // 2008
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2009
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2010
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2011
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 2012
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2013
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2014
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2015
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 2016
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2017
    [31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2018
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2019
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2020
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2021
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 2022
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2023
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2024
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2025
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2026
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2027
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2028
    [31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30], // 2029
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2030
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2031
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2032
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2033
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2034
    [30, 32, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31], // 2035
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2036
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2037
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2038
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 2039
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2040
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2041
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2042
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 2043
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2044
    [31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2045
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2046
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2047
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2048
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 2049
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2050
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2051
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2052
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 2053
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2054
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2055
    [31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30], // 2056
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2057
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2058
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2059
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2060
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2061
    [30, 32, 31, 32, 31, 31, 29, 30, 29, 30, 29, 31], // 2062
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2063
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2064
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2065
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 29, 31], // 2066
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2067
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2068
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2069
    [31, 31, 31, 32, 31, 31, 29, 30, 30, 29, 30, 30], // 2070
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2071
    [31, 32, 31, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2072
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2073
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2074
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2075
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 2076
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2077
    [31, 31, 31, 32, 31, 31, 30, 29, 30, 29, 30, 30], // 2078
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2079
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 30], // 2080
    [31, 31, 32, 32, 31, 30, 30, 30, 29, 30, 30, 30], // 2081
    [30, 32, 31, 32, 31, 30, 30, 30, 30, 29, 30, 30], // 2082
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2083
    [31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30], // 2084
    [31, 32, 31, 32, 30, 31, 30, 30, 30, 29, 30, 30], // 2085
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30], // 2086
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 30, 30, 30], // 2087
    [30, 31, 32, 32, 30, 31, 30, 30, 29, 30, 30, 30], // 2088
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30], // 2089
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30], // 2090
    // ── 2091–2100 (projected) ─────────────────────────────────────────────────
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2091
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2092
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2093
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2094
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2095
    [31, 31, 32, 31, 32, 30, 30, 29, 30, 29, 30, 30], // 2096
    [31, 32, 31, 32, 31, 30, 30, 30, 29, 29, 30, 31], // 2097
    [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31], // 2098
    [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30], // 2099
    [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30], // 2100
  ];

  // ─── JDN helpers (timezone-independent) ─────────────────────────────────────

  /// Converts a proleptic Gregorian date to a Julian Day Number.
  /// JDN is purely astronomical — no timezone or DST involved.
  static int _gregorianToJDN(int y, int m, int d) {
    final a = (14 - m) ~/ 12;
    final year = y + 4800 - a;
    final month = m + 12 * a - 3;
    return d +
        (153 * month + 2) ~/ 5 +
        365 * year +
        year ~/ 4 -
        year ~/ 100 +
        year ~/ 400 -
        32045;
  }

  /// Converts a Julian Day Number back to a Gregorian [y, m, d] triple.
  static List<int> _jdnToGregorian(int jdn) {
    int l = jdn + 68569;
    final n = (4 * l) ~/ 146097;
    l = l - (146097 * n + 3) ~/ 4;
    final i = (4000 * (l + 1)) ~/ 1461001;
    l = l - (1461 * i) ~/ 4 + 31;
    final j = (80 * l) ~/ 2447;
    final d = l - (2447 * j) ~/ 80;
    l = j ~/ 11;
    final m = j + 2 - 12 * l;
    final y = 100 * (n - 49) + i + l;
    return [y, m, d];
  }

  // ─── Cycle-based data accessor ───────────────────────────────────────────────

  /// Returns the 12-month days array for [bsYear].
  ///
  /// * For years in the table (1970–2100): returns the exact data.
  /// * For years 2101–2250: mirrors the data from 91 years earlier
  ///   (the BS calendar repeats with a 91-year Metonic-style cycle).
  static List<int> _monthsForYear(int bsYear) {
    if (bsYear >= _bsStartYear && bsYear <= _bsTableEndYear) {
      return _bsData[bsYear - _bsStartYear];
    }
    // Algorithmic extension: use the 91-year cycle
    int cycleYear = bsYear;
    while (cycleYear > _bsTableEndYear) {
      cycleYear -= _cycleYears;
    }
    if (cycleYear < _bsStartYear) cycleYear = _bsStartYear;
    return _bsData[cycleYear - _bsStartYear];
  }

  // ─── Public API ──────────────────────────────────────────────────────────────

  /// Converts a Gregorian [DateTime] to a [NepaliDate].
  ///
  /// Only the year, month, and day of [adDate] are used — the time component
  /// and timezone are ignored, making this safe to call with any [DateTime].
  ///
  /// Throws [ArgumentError] if the date is outside the supported range.
  static NepaliDate adToBs(DateTime adDate) {
    final inputJDN = _gregorianToJDN(adDate.year, adDate.month, adDate.day);
    int remaining = inputJDN - _referenceJDN;

    if (remaining < 0) {
      throw ArgumentError(
          'Date is before the supported range (AD 1913/04/13 = BS 1970/01/01)');
    }

    for (int bsYear = _bsStartYear; bsYear <= _bsMaxYear; bsYear++) {
      final months = _monthsForYear(bsYear);
      final yearTotal = months.fold<int>(0, (s, d) => s + d);
      if (remaining < yearTotal) {
        for (int mi = 0; mi < 12; mi++) {
          final monthDays = months[mi];
          if (remaining < monthDays) {
            return NepaliDate(bsYear, mi + 1, remaining + 1);
          }
          remaining -= monthDays;
        }
      }
      remaining -= yearTotal;
    }

    throw ArgumentError(
        'Date is beyond the supported range (BS $_bsMaxYear / AD ~2193)');
  }

  /// Converts a [NepaliDate] (BS) to a Gregorian [DateTime] (AD).
  ///
  /// The returned [DateTime] represents midnight UTC on that Gregorian date.
  /// Call `.toLocal()` if you need the local-timezone date object.
  ///
  /// Throws [ArgumentError] if the BS date is outside the supported range.
  static DateTime bsToAd(NepaliDate bsDate) {
    if (bsDate.year < _bsStartYear || bsDate.year > _bsMaxYear) {
      throw ArgumentError(
          'BS year ${bsDate.year} is outside the supported range ($_bsStartYear–$_bsMaxYear)');
    }
    if (bsDate.month < 1 || bsDate.month > 12) {
      throw ArgumentError('BS month must be 1–12');
    }
    final months = _monthsForYear(bsDate.year);
    final maxDay = months[bsDate.month - 1];
    if (bsDate.day < 1 || bsDate.day > maxDay) {
      throw ArgumentError(
          'BS day ${bsDate.day} is out of range for ${bsDate.year}/${bsDate.month} (max $maxDay)');
    }

    int totalDays = 0;
    for (int y = _bsStartYear; y < bsDate.year; y++) {
      totalDays += _monthsForYear(y).fold<int>(0, (s, d) => s + d);
    }
    final yearMonths = _monthsForYear(bsDate.year);
    for (int m = 0; m < bsDate.month - 1; m++) {
      totalDays += yearMonths[m];
    }
    totalDays += bsDate.day - 1;

    final jdn = _referenceJDN + totalDays;
    final ymd = _jdnToGregorian(jdn);
    return DateTime.utc(ymd[0], ymd[1], ymd[2]);
  }

  /// Returns today's date as a [NepaliDate].
  static NepaliDate today() => adToBs(DateTime.now());

  /// Returns the number of days in a given BS [year] and [month].
  static int daysInMonth(int year, int month) {
    if (year < _bsStartYear || year > _bsMaxYear) return 30; // safe fallback
    return _monthsForYear(year)[month - 1];
  }

  /// Convenience: AD [DateTime] → readable English string "15 Baisakh, 2081".
  static String toReadableEn(DateTime adDate) {
    try {
      return adToBs(adDate).toReadableStringEn();
    } catch (_) {
      return '';
    }
  }

  /// Convenience: AD [DateTime] → readable Nepali string "१५ बैशाख, २०८१".
  static String toReadableNp(DateTime adDate) {
    try {
      return adToBs(adDate).toReadableStringNp();
    } catch (_) {
      return '';
    }
  }

  /// Convenience: AD [DateTime] → formatted string "2081-01-15".
  static String toFormatted(DateTime adDate) {
    try {
      return adToBs(adDate).toFormattedString();
    } catch (_) {
      return '';
    }
  }
}
