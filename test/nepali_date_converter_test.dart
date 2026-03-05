import 'package:flutter_test/flutter_test.dart';
import 'package:bs_ad_calendar/bs_ad_calendar.dart';

void main() {
  group('NepaliDateConverter – AD to BS', () {
    test('New reference point: AD 1913-04-13 = BS 1970-01-01', () {
      final bs = NepaliDateConverter.adToBs(DateTime(1913, 4, 13));
      expect(bs.year, 1970);
      expect(bs.month, 1);
      expect(bs.day, 1);
    });

    test('Original reference point: AD 1943-04-14 = BS 2000-01-01', () {
      final bs = NepaliDateConverter.adToBs(DateTime(1943, 4, 14));
      expect(bs.year, 2000);
      expect(bs.month, 1);
      expect(bs.day, 1);
    });

    // Nepali New Year 2081 = April 13, 2024 (well-known fact).
    test('Known conversion: AD 2024-04-12 = BS 2080-12-30 (last day of 2080)', () {
      final bs = NepaliDateConverter.adToBs(DateTime(2024, 4, 12));
      expect(bs.year, 2080);
      expect(bs.month, 12);
      expect(bs.day, 30);
    });

    test('Known conversion: AD 2024-04-13 = BS 2081-01-01 (Nepali New Year 2081)', () {
      final bs = NepaliDateConverter.adToBs(DateTime(2024, 4, 13));
      expect(bs.year, 2081);
      expect(bs.month, 1);
      expect(bs.day, 1);
    });

    test('throws ArgumentError for dates before the reference (AD 1913-04-12)', () {
      expect(
        () => NepaliDateConverter.adToBs(DateTime(1913, 4, 12)),
        throwsArgumentError,
      );
    });
  });

  group('NepaliDateConverter – BS to AD', () {
    test('New reference point: BS 1970-01-01 = AD 1913-04-13', () {
      final ad = NepaliDateConverter.bsToAd(const NepaliDate(1970, 1, 1));
      expect(ad.year, 1913);
      expect(ad.month, 4);
      expect(ad.day, 13);
    });

    test('Original reference point: BS 2000-01-01 = AD 1943-04-14', () {
      final ad = NepaliDateConverter.bsToAd(const NepaliDate(2000, 1, 1));
      expect(ad.year, 1943);
      expect(ad.month, 4);
      expect(ad.day, 14);
    });

    test('Known conversion: BS 2081-01-01 = AD 2024-04-13 (Nepali New Year 2081)', () {
      final ad = NepaliDateConverter.bsToAd(const NepaliDate(2081, 1, 1));
      expect(ad.year, 2024);
      expect(ad.month, 4);
      expect(ad.day, 13);
    });

    test('throws ArgumentError for out-of-range BS year (> 2250)', () {
      expect(
        () => NepaliDateConverter.bsToAd(const NepaliDate(2251, 1, 1)),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError for BS year below range (< 1970)', () {
      expect(
        () => NepaliDateConverter.bsToAd(const NepaliDate(1969, 1, 1)),
        throwsArgumentError,
      );
    });
  });

  group('Round-trip conversion', () {
    test('AD → BS → AD returns same date', () {
      final originalAd = DateTime(2024, 7, 30);
      final bs = NepaliDateConverter.adToBs(originalAd);
      final roundTrip = NepaliDateConverter.bsToAd(bs);
      expect(roundTrip.year, originalAd.year);
      expect(roundTrip.month, originalAd.month);
      expect(roundTrip.day, originalAd.day);
    });

    test('BS → AD → BS returns same date', () {
      const originalBs = NepaliDate(2081, 4, 15);
      final ad = NepaliDateConverter.bsToAd(originalBs);
      final roundTrip = NepaliDateConverter.adToBs(ad);
      expect(roundTrip.year, originalBs.year);
      expect(roundTrip.month, originalBs.month);
      expect(roundTrip.day, originalBs.day);
    });

    test('Historical BS 1975 round-trip', () {
      const originalBs = NepaliDate(1975, 6, 15);
      final ad = NepaliDateConverter.bsToAd(originalBs);
      final roundTrip = NepaliDateConverter.adToBs(ad);
      expect(roundTrip.year, originalBs.year);
      expect(roundTrip.month, originalBs.month);
      expect(roundTrip.day, originalBs.day);
    });

    test('Future BS 2150 round-trip (algorithmic cycle)', () {
      const originalBs = NepaliDate(2150, 6, 15);
      final ad = NepaliDateConverter.bsToAd(originalBs);
      final roundTrip = NepaliDateConverter.adToBs(ad);
      expect(roundTrip.year, originalBs.year);
      expect(roundTrip.month, originalBs.month);
      expect(roundTrip.day, originalBs.day);
    });
  });

  group('NepaliDateConverter – helpers', () {
    test('daysInMonth returns correct values', () {
      // BS 2081 Baisakh has 31 days
      expect(NepaliDateConverter.daysInMonth(2081, 1), 31);
      // BS 2081 Shrawan has 32 days
      expect(NepaliDateConverter.daysInMonth(2081, 4), 32);
    });

    test('daysInMonth works for historical year 1975', () {
      // BS 1975 Baisakh has 31 days (from historical data)
      expect(NepaliDateConverter.daysInMonth(1975, 1), 31);
    });

    test('toReadableEn for Nepali New Year 2081', () {
      // AD 2024-04-13 = BS 2081-01-01
      final result = NepaliDateConverter.toReadableEn(DateTime(2024, 4, 13));
      expect(result, '1 Baisakh, 2081');
    });

    test('toFormatted formats as YYYY-MM-DD', () {
      // AD 2024-04-13 = BS 2081-01-01
      final result = NepaliDateConverter.toFormatted(DateTime(2024, 4, 13));
      expect(result, '2081-01-01');
    });

    test('toReadableEn for pre-2000 date', () {
      // AD 1913-04-13 = BS 1970-01-01
      final result = NepaliDateConverter.toReadableEn(DateTime(1913, 4, 13));
      expect(result, '1 Baisakh, 1970');
    });
  });

  group('NepaliDate', () {
    test('isSameDay works correctly', () {
      expect(
        const NepaliDate(2081, 4, 15).isSameDay(const NepaliDate(2081, 4, 15)),
        isTrue,
      );
      expect(
        const NepaliDate(2081, 4, 15).isSameDay(const NepaliDate(2081, 4, 16)),
        isFalse,
      );
    });

    test('isBefore / isAfter work correctly', () {
      const a = NepaliDate(2081, 4, 1);
      const b = NepaliDate(2081, 4, 15);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
    });

    test('toNepaliNumerals converts digits', () {
      expect(NepaliDate.toNepaliNumerals(2081), '२०८१');
      expect(NepaliDate.toNepaliNumerals(15), '१५');
    });

    test('toReadableStringEn formats correctly', () {
      expect(
        const NepaliDate(2081, 4, 15).toReadableStringEn(),
        '15 Shrawan, 2081',
      );
    });

    test('toReadableStringNp formats in Devanagari', () {
      expect(
        const NepaliDate(2081, 4, 15).toReadableStringNp(),
        '१५ साउन, २०८१',
      );
    });

    test('copyWith creates a new NepaliDate with updated fields', () {
      const original = NepaliDate(2081, 4, 15);
      final copy = original.copyWith(day: 20);
      expect(copy.year, 2081);
      expect(copy.month, 4);
      expect(copy.day, 20);
    });
  });
}
