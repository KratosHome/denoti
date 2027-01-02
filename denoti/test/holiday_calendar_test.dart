import 'package:denoti/data/holiday_calendar.dart';
import 'package:denoti/data/holiday_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/holiday_examples.dart';

HolidayCalendar calendar(String? region, [Set<Holiday>? available]) =>
    HolidayCalendar(
      region: region,
      available: available ?? Holiday.values.toSet(),
    );

void main() {
  test('Birthday needs a valid personal date and an installed palette', () {
    for (final date in const [
      null,
      (month: 0, day: 1),
      (month: 13, day: 1),
      (month: 2, day: 30),
      (month: 4, day: 31),
      (month: 5, day: 0),
    ]) {
      final local = HolidayCalendar(
        available: {Holiday.birthday},
        region: 'UA',
        birthday: date,
      );
      expect(local.celebration(Holiday.birthday, DateTime(2027)), isNull);
      expect(local.resolve(DateTime(2027)), (
        active: null,
        next: null,
        nextChange: null,
      ));
    }
    final unavailable = HolidayCalendar(
      available: {Holiday.newYear},
      region: null,
      birthday: (month: 1, day: 1),
    );
    expect(unavailable.celebration(Holiday.birthday, DateTime(2027)), isNull);
    expect(unavailable.resolve(DateTime(2027)).active, Holiday.newYear);
  });

  test('The birthday palette lasts one local day and repeats next year', () {
    final local = HolidayCalendar(
      available: Holiday.values.toSet(),
      region: 'UA',
      birthday: (month: 6, day: 1),
    );
    final day = DateTime.utc(2027, 6, 1);
    expect(local.resolve(DateTime(2027, 5, 31, 23, 59)), (
      active: null,
      next: Holiday.birthday,
      nextChange: day,
    ));
    final tomorrow = DateTime.utc(2027, 6, 2);
    for (final moment in [day, DateTime(2027, 6, 1, 23, 59)]) {
      final schedule = local.resolve(moment);
      expect(schedule, (
        active: Holiday.birthday,
        next: Holiday.worldOceansDay,
        nextChange: tomorrow,
      ));
      expect(local.baseReturnDate(schedule), DateTime.utc(2027, 7, 6));
      expect(local.celebration(Holiday.birthday, moment), day);
    }
    expect(local.resolve(tomorrow), (
      active: Holiday.worldOceansDay,
      next: Holiday.ukraineTrinity,
      nextChange: DateTime.utc(2027, 6, 14),
    ));
    expect(
      local.celebration(Holiday.birthday, tomorrow),
      DateTime.utc(2028, 6, 1),
    );
  });

  test('A leap birthday follows the last day of February', () {
    final local = HolidayCalendar(
      available: {Holiday.birthday},
      region: null,
      birthday: (month: 2, day: 29),
    );
    for (final (year, day, nextDay) in const [
      (2027, 28, 29),
      (2028, 29, 28),
      (2100, 28, 28),
    ]) {
      final birthday = DateTime.utc(year, 2, day);
      expect(local.celebration(Holiday.birthday, DateTime(year)), birthday);
      expect(local.resolve(DateTime(year, 2, day - 1)), (
        active: null,
        next: Holiday.birthday,
        nextChange: birthday,
      ));
      expect(local.resolve(birthday), (
        active: Holiday.birthday,
        next: null,
        nextChange: DateTime.utc(year, 3),
      ));
      expect(local.resolve(DateTime(year, 3)), (
        active: null,
        next: Holiday.birthday,
        nextChange: DateTime.utc(year + 1, 2, nextDay),
      ));
    }
  });

  test('Birthday overrides regional and international winners for one day', () {
    for (final (region, date, before, after, back) in [
      (
        'UA',
        DateTime.utc(2027, 8, 24),
        Holiday.ukraineFlag,
        Holiday.internationalDogDay,
        DateTime.utc(2027, 9, 3),
      ),
      (
        'CA-QC',
        DateTime.utc(2027, 6, 24),
        Holiday.quebecNationalDay,
        Holiday.quebecNationalDay,
        DateTime.utc(2027, 7, 9),
      ),
      (
        'UA',
        DateTime.utc(2026, 6, 21),
        Holiday.fathersDay,
        Holiday.fathersDay,
        DateTime.utc(2026, 7, 6),
      ),
      (
        'UA',
        DateTime.utc(2027, 6, 20),
        Holiday.ukraineTrinity,
        Holiday.internationalYogaDay,
        DateTime.utc(2027, 7, 6),
      ),
      (
        'UA',
        DateTime.utc(2027, 11, 20),
        Holiday.internationalMensDay,
        Holiday.worldChildrensDay,
        DateTime.utc(2027, 11, 28),
      ),
      (
        'UA',
        DateTime.utc(2027, 12, 6),
        Holiday.saintNicholas,
        Holiday.ukraineArmedForces,
        DateTime.utc(2028, 1, 9),
      ),
      (
        'UA',
        DateTime.utc(2027, 10, 1),
        Holiday.ukraineDefenders,
        Holiday.ukraineDefenders,
        DateTime.utc(2027, 10, 18),
      ),
      (
        'US',
        DateTime.utc(2027, 10, 1),
        Holiday.internationalCoffeeDay,
        Holiday.internationalMusicDay,
        DateTime.utc(2027, 10, 18),
      ),
      (
        'UA',
        DateTime.utc(2027, 4, 22),
        Holiday.earthDay,
        Holiday.worldBookDay,
        DateTime.utc(2027, 5, 28),
      ),
      (
        'UA',
        DateTime.utc(2025, 5, 15),
        Holiday.vyshyvanka,
        Holiday.vyshyvanka,
        DateTime.utc(2025, 5, 23),
      ),
      (
        'UA',
        DateTime.utc(2027),
        Holiday.newYear,
        Holiday.newYear,
        DateTime.utc(2027, 1, 9),
      ),
    ]) {
      final local = HolidayCalendar(
        available: Holiday.values.toSet(),
        region: region,
        birthday: (month: date.month, day: date.day),
      );
      final previous = local.resolve(date.subtract(const Duration(minutes: 1)));
      expect(previous, (
        active: before,
        next: Holiday.birthday,
        nextChange: date,
      ));
      final current = local.resolve(date);
      final tomorrow = date.add(const Duration(days: 1));
      expect(current, (
        active: Holiday.birthday,
        next: after,
        nextChange: tomorrow,
      ));
      expect(local.resolve(tomorrow).active, after);
      expect(local.baseReturnDate(previous), back);
      expect(local.baseReturnDate(current), back);
    }
  });

  test('A birthday inside a later window does not split a chain of themes', () {
    final ua = HolidayCalendar(
      available: Holiday.values.toSet(),
      region: 'UA',
      birthday: (month: 3, day: 26),
    );
    final march = ua.resolve(DateTime(2027, 3, 8));
    expect(march.next, Holiday.saintPatrick);
    expect(ua.baseReturnDate(march), DateTime.utc(2027, 5, 28));
    expect(ua.resolve(DateTime(2027, 3, 25)), (
      active: Holiday.internationalHappinessDay,
      next: Holiday.birthday,
      nextChange: DateTime.utc(2027, 3, 26),
    ));
  });

  test('A birthday can extend a holiday window by exactly one day', () {
    for (final day in [9, 10]) {
      final local = HolidayCalendar(
        available: {Holiday.christmas, Holiday.newYear, Holiday.birthday},
        region: null,
        birthday: (month: 1, day: day),
      );
      final christmas = local.resolve(DateTime(2026, 12, 25));
      expect(
        local.baseReturnDate(christmas),
        DateTime.utc(2027, 1, day == 9 ? 10 : 9),
      );
    }
  });

  test('Animal, Kindness and Men’s Days are fixed international dates', () {
    for (final (holiday, month, day) in const [
      (Holiday.worldAnimalDay, 10, 4),
      (Holiday.worldKindnessDay, 11, 13),
      (Holiday.internationalMensDay, 11, 19),
    ]) {
      for (final region in [null, 'UA', 'CA-QC']) {
        final local = calendar(region);
        for (final year in [2026, 2027, 2028]) {
          final date = DateTime.utc(year, month, day);
          expect(local.celebration(holiday, DateTime(year)), date);
          expect(local.resolve(date).active, holiday);
        }
      }
    }
  });

  test('Ukraine switches from Halloween through World Children’s Day', () {
    final ua = calendar('UA');
    final back = DateTime.utc(2027, 11, 28);
    for (final (first, last, active, next) in const [
      (0, 6, Holiday.halloween, Holiday.worldKindnessDay),
      (7, 15, Holiday.worldKindnessDay, Holiday.internationalMensDay),
      (16, 19, Holiday.internationalMensDay, Holiday.worldChildrensDay),
      (20, 27, Holiday.worldChildrensDay, null),
    ]) {
      for (final moment in [
        DateTime(2027, 11, first),
        DateTime(2027, 11, last, 23, 59),
      ]) {
        final schedule = ua.resolve(moment);
        expect(schedule, (
          active: active,
          next: next,
          nextChange: DateTime.utc(2027, 11, last + 1),
        ));
        expect(ua.baseReturnDate(schedule), back);
      }
    }
    expect(ua.resolve(back).active, isNull);
  });

  test(
    'The first Friday in October moves independently of Coffee and Music',
    () {
      for (final region in [null, 'UA', 'DE', 'CA-QC']) {
        final local = calendar(region);
        for (final (year, friday) in const [(2026, 2), (2027, 1), (2028, 6)]) {
          final from = DateTime(year);
          expect(
            local.celebration(Holiday.worldTourismDay, from),
            DateTime.utc(year, 9, 27),
          );
          expect(
            local.celebration(Holiday.worldSmileDay, from),
            DateTime.utc(year, 10, friday),
          );
          for (final holiday in const [
            Holiday.internationalCoffeeDay,
            Holiday.internationalMusicDay,
          ]) {
            expect(local.celebration(holiday, from), DateTime.utc(year, 10, 1));
          }
        }
      }
    },
  );

  test('Seven autumn palettes take consecutive turns in the US in 2027', () {
    final us = calendar('US');
    final back = DateTime.utc(2027, 10, 18);
    expect(us.resolve(DateTime(2027, 9, 13, 23, 59)), (
      active: null,
      next: Holiday.internationalPeaceDay,
      nextChange: DateTime.utc(2027, 9, 14),
    ));
    for (final (holiday, start, next, change) in [
      (
        Holiday.internationalPeaceDay,
        DateTime(2027, 9, 14),
        Holiday.worldTourismDay,
        DateTime.utc(2027, 9, 24),
      ),
      (
        Holiday.worldTourismDay,
        DateTime(2027, 9, 24),
        Holiday.internationalCoffeeDay,
        DateTime.utc(2027, 9, 29),
      ),
      (
        Holiday.internationalCoffeeDay,
        DateTime(2027, 9, 29),
        Holiday.worldSmileDay,
        DateTime.utc(2027, 10, 1),
      ),
      (
        Holiday.worldSmileDay,
        DateTime(2027, 10, 1),
        Holiday.internationalMusicDay,
        DateTime.utc(2027, 10, 2),
      ),
      (
        Holiday.internationalMusicDay,
        DateTime(2027, 10, 2),
        Holiday.worldAnimalDay,
        DateTime.utc(2027, 10, 3),
      ),
      (
        Holiday.worldAnimalDay,
        DateTime(2027, 10, 3),
        Holiday.worldMentalHealthDay,
        DateTime.utc(2027, 10, 7),
      ),
      (Holiday.worldMentalHealthDay, DateTime(2027, 10, 7), null, back),
    ]) {
      for (final moment in [
        start,
        change.subtract(const Duration(minutes: 1)),
      ]) {
        final current = us.resolve(moment);
        expect(current, (active: holiday, next: next, nextChange: change));
        expect(us.baseReturnDate(current), back);
      }
    }
    expect(us.resolve(back).active, isNull);
  });

  test('October 1 ties depend on installed themes and ignore rule order', () {
    const coffee = Holiday.internationalCoffeeDay;
    const smile = Holiday.worldSmileDay;
    const music = Holiday.internationalMusicDay;
    for (final (available, before, first, after) in const [
      ({coffee, smile, music}, coffee, smile, music),
      ({coffee, music}, coffee, music, music),
      ({coffee, smile}, coffee, smile, coffee),
      ({smile, music}, music, smile, music),
      ({coffee}, coffee, coffee, coffee),
      ({smile}, smile, smile, smile),
      ({music}, music, music, music),
    ]) {
      for (final rules in [holidayCatalog, holidayCatalog.reversed]) {
        final local = HolidayCalendar(
          available: available,
          region: null,
          catalog: rules,
        );
        final september = local.resolve(DateTime(2027, 9, 30, 23, 59));
        final october = local.resolve(DateTime(2027, 10, 1));
        expect(september.active, before);
        expect(october.active, first);
        expect(local.resolve(DateTime(2027, 10, 2)).active, after);
        expect(september.next, before == first ? null : first);
        expect(october.next, first == after ? null : after);
        expect(local.baseReturnDate(september), DateTime.utc(2027, 10, 9));
      }
    }
  });

  test('A later Smile Day takes over from Music without Animal Day', () {
    final local = calendar(null, {
      Holiday.internationalCoffeeDay,
      Holiday.internationalMusicDay,
      Holiday.worldSmileDay,
    });
    for (final (year, first, last) in const [(2026, 2, 9), (2028, 4, 13)]) {
      final start = DateTime.utc(year, 10, first);
      expect(local.resolve(DateTime(year, 9, 30)), (
        active: Holiday.internationalCoffeeDay,
        next: Holiday.internationalMusicDay,
        nextChange: DateTime.utc(year, 10, 1),
      ));
      expect(local.resolve(start.subtract(const Duration(minutes: 1))), (
        active: Holiday.internationalMusicDay,
        next: Holiday.worldSmileDay,
        nextChange: start,
      ));
      expect(local.resolve(start), (
        active: Holiday.worldSmileDay,
        next: null,
        nextChange: DateTime.utc(year, 10, last + 1),
      ));
    }
  });

  test('Regional dates still win by proximity and on a same-day tie', () {
    final friday = DateTime.utc(2025, 10, 3);
    expect(calendar(null).resolve(friday).active, Holiday.worldSmileDay);
    expect(calendar('DE').resolve(friday).active, Holiday.germanUnity);
    for (final (region, previous, next, change) in [
      (
        'BR',
        Holiday.brazilIndependence,
        Holiday.internationalPeaceDay,
        DateTime.utc(2027, 9, 14),
      ),
      (
        'MX',
        Holiday.mexicoIndependence,
        Holiday.internationalPeaceDay,
        DateTime.utc(2027, 9, 19),
      ),
      (
        'CN',
        Holiday.midAutumn,
        Holiday.internationalPeaceDay,
        DateTime.utc(2027, 9, 18),
      ),
      (
        'KR',
        Holiday.chuseok,
        Holiday.internationalPeaceDay,
        DateTime.utc(2027, 9, 18),
      ),
      (
        'DE',
        Holiday.worldSmileDay,
        Holiday.germanUnity,
        DateTime.utc(2027, 10, 2),
      ),
      (
        'DE',
        Holiday.germanUnity,
        Holiday.worldAnimalDay,
        DateTime.utc(2027, 10, 4),
      ),
      (
        'KR',
        Holiday.worldAnimalDay,
        Holiday.hangulDay,
        DateTime.utc(2027, 10, 7),
      ),
      (
        'KR',
        Holiday.hangulDay,
        Holiday.worldMentalHealthDay,
        DateTime.utc(2027, 10, 10),
      ),
      (
        'ES',
        Holiday.worldMentalHealthDay,
        Holiday.spainNationalDay,
        DateTime.utc(2027, 10, 11),
      ),
    ]) {
      final local = calendar(region);
      expect(local.resolve(change.subtract(const Duration(minutes: 1))), (
        active: previous,
        next: next,
        nextChange: change,
      ));
      expect(local.resolve(change).active, next);
    }
  });

  test('International dates apply with or without a selected region', () {
    for (final (holiday, month, day) in const [
      (Holiday.saintPatrick, 3, 17),
      (Holiday.internationalHappinessDay, 3, 20),
      (Holiday.aprilFools, 4, 1),
      (Holiday.worldHealthDay, 4, 7),
      (Holiday.earthDay, 4, 22),
      (Holiday.worldBookDay, 4, 23),
      (Holiday.internationalFamilyDay, 5, 15),
      (Holiday.worldOceansDay, 6, 8),
      (Holiday.internationalYogaDay, 6, 21),
      (Holiday.internationalFriendshipDay, 7, 30),
      (Holiday.internationalCatDay, 8, 8),
      (Holiday.internationalDogDay, 8, 26),
      (Holiday.internationalPeaceDay, 9, 21),
      (Holiday.worldMentalHealthDay, 10, 10),
      (Holiday.worldChildrensDay, 11, 20),
      (Holiday.worldMeditationDay, 12, 21),
    ]) {
      final date = DateTime.utc(2027, month, day);
      for (final region in [null, 'UA', 'PL', 'CA-QC']) {
        final local = calendar(region);
        expect(local.celebration(holiday, DateTime(2027)), date);
        expect(local.resolve(date).active, holiday);
      }

      final alone = calendar(null, {holiday});
      final start = date.subtract(const Duration(days: 7));
      final end = date.add(const Duration(days: 8));
      const minute = Duration(minutes: 1);
      expect(alone.resolve(start.subtract(minute)), (
        active: null,
        next: holiday,
        nextChange: start,
      ));
      for (final moment in [start, end.subtract(minute)]) {
        expect(alone.resolve(moment), (
          active: holiday,
          next: null,
          nextChange: end,
        ));
      }
      expect(alone.resolve(end).active, isNull);
      expect(alone.celebration(holiday, end), DateTime.utc(2028, month, day));
    }
  });

  test('Mother’s and Father’s Days follow their Sundays in every region', () {
    for (final (year, may, june) in const [
      (2025, 11, 15),
      (2026, 10, 21),
      (2027, 9, 20),
      (2028, 14, 18),
    ]) {
      for (final (holiday, date) in [
        (Holiday.mothersDay, DateTime.utc(year, 5, may)),
        (Holiday.fathersDay, DateTime.utc(year, 6, june)),
      ]) {
        for (final region in [null, 'UA', 'PL', 'CA-QC']) {
          final local = calendar(region);
          expect(local.celebration(holiday, DateTime(year)), date);
          final trinity =
              region == 'UA' && year == 2027 && holiday == Holiday.fathersDay;
          expect(
            local.resolve(date).active,
            trinity ? Holiday.ukraineTrinity : holiday,
          );
        }
      }
    }
  });

  test('Father’s Day wins its 2026 tie with Yoga Day in either rule order', () {
    final date = DateTime.utc(2026, 6, 21);
    for (final rules in [holidayCatalog, holidayCatalog.reversed]) {
      final ua = HolidayCalendar(
        available: Holiday.values.toSet(),
        region: 'UA',
        catalog: rules,
      );
      expect(ua.celebration(Holiday.fathersDay, date), date);
      expect(ua.celebration(Holiday.internationalYogaDay, date), date);
      expect(ua.resolve(date), (
        active: Holiday.fathersDay,
        next: Holiday.ivanKupala,
        nextChange: DateTime.utc(2026, 6, 23),
      ));
    }
    final yoga = calendar('UA', {Holiday.internationalYogaDay});
    expect(yoga.resolve(date).active, Holiday.internationalYogaDay);
  });

  test(
    'Ukraine switches from Trinity to Yoga, Kupala and Constitution Day',
    () {
      final ua = calendar('UA');
      final back = DateTime.utc(2027, 7, 6);
      for (final (first, active, next, change) in const [
        (14, Holiday.ukraineTrinity, Holiday.internationalYogaDay, 21),
        (21, Holiday.internationalYogaDay, Holiday.ivanKupala, 23),
        (23, Holiday.ivanKupala, Holiday.ukraineConstitution, 26),
      ]) {
        for (final moment in [
          DateTime(2027, 6, first),
          DateTime(2027, 6, change - 1, 23, 59),
        ]) {
          final schedule = ua.resolve(moment);
          expect(schedule, (
            active: active,
            next: next,
            nextChange: DateTime.utc(2027, 6, change),
          ));
          expect(ua.baseReturnDate(schedule), back);
        }
      }
      expect(ua.resolve(DateTime(2027, 6, 26)), (
        active: Holiday.ukraineConstitution,
        next: null,
        nextChange: back,
      ));
      expect(ua.resolve(back).active, isNull);
    },
  );

  test('Friendship Day bridges regional July themes and Cat Day', () {
    final august = DateTime.utc(2027, 8, 16);
    for (final (region, previous, first, back) in [
      ('UA', Holiday.ukraineStatehood, 23, DateTime.utc(2027, 9, 3)),
      // In Japan Mountain Day bridges Cat Day and Dog Day.
      ('JP', Holiday.marineDay, 25, DateTime.utc(2027, 9, 3)),
      ('BE', Holiday.belgiumNationalDay, 26, august),
    ]) {
      final local = calendar(region);
      expect(local.resolve(DateTime(2027, 7, first - 1, 23, 59)), (
        active: previous,
        next: Holiday.internationalFriendshipDay,
        nextChange: DateTime.utc(2027, 7, first),
      ));
      for (final moment in [
        DateTime(2027, 7, first),
        DateTime(2027, 8, 3, 23, 59),
      ]) {
        final schedule = local.resolve(moment);
        expect(schedule, (
          active: Holiday.internationalFriendshipDay,
          next: Holiday.internationalCatDay,
          nextChange: DateTime.utc(2027, 8, 4),
        ));
        expect(local.baseReturnDate(schedule), back);
      }
      expect(
        local.resolve(DateTime(2027, 8, 4)).active,
        Holiday.internationalCatDay,
      );
    }
  });

  test(
    'Western Easter fits between Happiness Day and April Fools’ Day in 2027',
    () {
      for (final (region, next, day, back) in const [
        ('UA', Holiday.aprilFools, 26, 28),
        ('PL', Holiday.easter, 24, 23),
      ]) {
        final local = calendar(region);
        expect(local.resolve(DateTime(2027, 3, 12, 23, 59)), (
          active: Holiday.womensDay,
          next: Holiday.saintPatrick,
          nextChange: DateTime.utc(2027, 3, 13),
        ));
        final patrick = local.resolve(DateTime(2027, 3, 13));
        expect(patrick, (
          active: Holiday.saintPatrick,
          next: Holiday.internationalHappinessDay,
          nextChange: DateTime.utc(2027, 3, 19),
        ));
        expect(local.resolve(DateTime(2027, 3, 19)), (
          active: Holiday.internationalHappinessDay,
          next: next,
          nextChange: DateTime.utc(2027, 3, day),
        ));
        expect(local.baseReturnDate(patrick), DateTime.utc(2027, 5, back));
        expect(local.resolve(DateTime(2027, 3, day)).active, next);
        expect(local.resolve(DateTime(2027, 3, 30)), (
          active: Holiday.aprilFools,
          next: Holiday.worldHealthDay,
          nextChange: DateTime.utc(2027, 4, 4),
        ));
      }
      expect(calendar('PL').resolve(DateTime(2027, 3, 29, 23, 59)), (
        active: Holiday.easter,
        next: Holiday.aprilFools,
        nextChange: DateTime.utc(2027, 3, 30),
      ));
    },
  );

  test('Easter can interrupt Health Day before Earth Day takes over', () {
    for (final (year, next, day) in const [
      (2026, Holiday.easter, 10),
      (2027, Holiday.earthDay, 15),
    ]) {
      final ua = calendar('UA');
      expect(ua.resolve(DateTime(year, 4, 4)), (
        active: Holiday.worldHealthDay,
        next: next,
        nextChange: DateTime.utc(year, 4, day),
      ));
      expect(ua.resolve(DateTime(year, 4, day)).active, next);
      expect(ua.resolve(DateTime(year, 4, 22, 23, 59)), (
        active: Holiday.earthDay,
        next: Holiday.worldBookDay,
        nextChange: DateTime.utc(year, 4, 23),
      ));
    }
  });

  test('Regional dates win ties without hiding international cards', () {
    for (final (region, holiday, international, date) in [
      (
        'AE',
        Holiday.eidAlFitr,
        Holiday.internationalHappinessDay,
        DateTime.utc(2026, 3, 20),
      ),
      (
        'GB-ENG',
        Holiday.saintGeorge,
        Holiday.worldBookDay,
        DateTime.utc(2027, 4, 23),
      ),
      (
        'TR',
        Holiday.turkeyChildren,
        Holiday.worldBookDay,
        DateTime.utc(2027, 4, 23),
      ),
      (
        'UA',
        Holiday.ukraineTrinity,
        Holiday.fathersDay,
        DateTime.utc(2027, 6, 20),
      ),
      (
        'UA',
        Holiday.ukraineTrinity,
        Holiday.worldOceansDay,
        DateTime.utc(2025, 6, 8),
      ),
      (
        'UA',
        Holiday.ukraineDefenders,
        Holiday.worldSmileDay,
        DateTime.utc(2027, 10, 1),
      ),
      (
        'UA',
        Holiday.vyshyvanka,
        Holiday.internationalFamilyDay,
        DateTime.utc(2025, 5, 15),
      ),
    ]) {
      final local = calendar(region);
      expect(local.celebration(holiday, date), date);
      expect(local.celebration(international, date), date);
      expect(local.resolve(date).active, holiday);
      expect(
        calendar(region, {international}).resolve(date).active,
        international,
      );
      expect(calendar(null).resolve(date).active, international);
    }
  });

  test(
    'Easter wins a same-day tie while April Fools remains in the picker',
    () {
      final date = DateTime.utc(2029, 4, 1);
      final pl = calendar('PL');
      expect(pl.celebration(Holiday.easter, date), date);
      expect(pl.celebration(Holiday.aprilFools, date), date);
      expect(pl.resolve(date).active, Holiday.easter);
      expect(calendar('UA').resolve(date).active, Holiday.aprilFools);
    },
  );

  test(
    'Ukraine goes from Cat to Flag, Independence and Dog Day without gaps',
    () {
      final ua = calendar('UA');
      expect(ua.resolve(DateTime(2027, 8, 15, 23, 59)), (
        active: Holiday.internationalCatDay,
        next: Holiday.ukraineFlag,
        nextChange: DateTime.utc(2027, 8, 16),
      ));
      final back = DateTime.utc(2027, 9, 3);
      for (final moment in [
        DateTime(2027, 8, 16),
        DateTime(2027, 8, 23, 23, 59),
      ]) {
        final schedule = ua.resolve(moment);
        expect(schedule, (
          active: Holiday.ukraineFlag,
          next: Holiday.ukraineIndependence,
          nextChange: DateTime.utc(2027, 8, 24),
        ));
        expect(ua.baseReturnDate(schedule), back);
      }
      for (final moment in [
        DateTime(2027, 8, 24),
        DateTime(2027, 8, 24, 23, 59),
      ]) {
        final schedule = ua.resolve(moment);
        expect(schedule, (
          active: Holiday.ukraineIndependence,
          next: Holiday.internationalDogDay,
          nextChange: DateTime.utc(2027, 8, 25),
        ));
        expect(ua.baseReturnDate(schedule), back);
      }
      for (final moment in [
        DateTime(2027, 8, 25),
        DateTime(2027, 9, 2, 23, 59),
      ]) {
        expect(ua.resolve(moment), (
          active: Holiday.internationalDogDay,
          next: null,
          nextChange: back,
        ));
      }
      expect(ua.resolve(back).active, isNull);
    },
  );

  test(
    'British calendars hand regional holidays over to international ones',
    () {
      for (final (region, local, international, month, day, lead, change) in [
        ('GB-WLS', Holiday.saintDavid, Holiday.womensDay, 3, 1, 7, 5),
        ('GB-ENG', Holiday.saintGeorge, Holiday.labourDay, 4, 23, 0, 27),
      ]) {
        final date = DateTime.utc(2027, month, day);
        final handover = DateTime.utc(2027, month, change);
        final selected = calendar(region);
        expect(calendar('GB').celebration(local, date), isNull);
        expect(selected.celebration(local, date), date);
        for (final moment in [
          date.subtract(Duration(days: lead)),
          handover.subtract(const Duration(minutes: 1)),
        ]) {
          expect(selected.resolve(moment), (
            active: local,
            next: international,
            nextChange: handover,
          ));
        }
        expect(selected.resolve(handover).active, international);
      }
    },
  );

  test('Ukraine switches from Labour Day through Vyshyvanka in May 2027', () {
    final ua = calendar('UA');
    expect(ua.resolve(DateTime(2027, 4, 23)), (
      active: Holiday.worldBookDay,
      next: Holiday.labourDay,
      nextChange: DateTime.utc(2027, 4, 27),
    ));
    expect(ua.resolve(DateTime(2027, 4, 27)), (
      active: Holiday.labourDay,
      next: Holiday.easter,
      nextChange: DateTime.utc(2027, 5, 2),
    ));
    expect(ua.resolve(DateTime(2027, 5, 1, 23, 59)).active, Holiday.labourDay);
    for (final (first, active, change, next) in const [
      (2, Holiday.easter, 6, Holiday.mothersDay),
      (6, Holiday.mothersDay, 12, Holiday.internationalFamilyDay),
      (12, Holiday.internationalFamilyDay, 18, Holiday.vyshyvanka),
      (18, Holiday.vyshyvanka, 28, null),
    ]) {
      final schedule = ua.resolve(DateTime(2027, 5, first));
      expect(schedule, (
        active: active,
        next: next,
        nextChange: DateTime.utc(2027, 5, change),
      ));
      expect(ua.baseReturnDate(schedule), DateTime.utc(2027, 5, 28));
    }
    expect(ua.resolve(DateTime(2027, 5, 28)).active, isNull);
  });

  test(
    'Egypt switches from Orthodox Easter to Sham El-Nessim the next day',
    () {
      final installed = holidayExamples.keys.toSet();
      final egypt = calendar('EG', installed);
      for (final (monday, change, next) in [
        (
          DateTime.utc(2026, 4, 13),
          DateTime.utc(2026, 4, 18),
          Holiday.earthDay,
        ),
        (
          DateTime.utc(2027, 5, 3),
          DateTime.utc(2027, 5, 6),
          Holiday.mothersDay,
        ),
        (
          DateTime.utc(2028, 4, 17),
          DateTime.utc(2028, 4, 20),
          Holiday.earthDay,
        ),
      ]) {
        final sunday = monday.subtract(const Duration(days: 1));
        expect(egypt.celebration(Holiday.shamElNessim, sunday), monday);
        expect(egypt.resolve(sunday), (
          active: Holiday.easter,
          nextChange: monday,
          next: Holiday.shamElNessim,
        ));
        expect(egypt.resolve(monday), (
          active: Holiday.shamElNessim,
          nextChange: change,
          next: next,
        ));
        expect(
          calendar('UA', installed).resolve(monday).active,
          Holiday.easter,
        );
      }
    },
  );

  test('Turkey hands Republic Day over to Halloween on the tied day', () {
    final installed = holidayExamples.keys.toSet();
    final turkey = calendar('TR', installed);
    final emirates = calendar('AE', installed);
    final republicDay = holidayExamples[Holiday.turkeyRepublic]!.date;
    expect(turkey.resolve(republicDay), (
      active: Holiday.turkeyRepublic,
      nextChange: DateTime.utc(2027, 10, 30),
      next: Holiday.halloween,
    ));
    expect(turkey.resolve(DateTime(2027, 10, 30)).active, Holiday.halloween);
    expect(emirates.resolve(republicDay).active, Holiday.halloween);
    for (final holiday in [Holiday.turkeyChildren, Holiday.turkeyRepublic]) {
      expect(emirates.celebration(holiday, republicDay), isNull);
    }
    expect(turkey.celebration(Holiday.uaeUnion, republicDay), isNull);
  });

  test('Indonesian holidays use local dates and skip unconfirmed years', () {
    final installed = holidayExamples.keys.toSet();
    final indonesia = calendar('ID', installed);
    final bangladesh = calendar('BD', installed);
    for (final (holiday, month, day) in [
      (Holiday.nyepi, 3, 19),
      (Holiday.waisak, 5, 31),
    ]) {
      final date = holidayExamples[holiday]!.date;
      expect(
        indonesia.celebration(holiday, DateTime(2026)),
        DateTime.utc(2026, month, day),
      );
      expect(indonesia.resolve(date).active, holiday);
      expect(indonesia.celebration(holiday, DateTime(2028)), isNull);
      expect(bangladesh.celebration(holiday, date), isNull);
    }
    final august = DateTime(2028, 8, 17);
    expect(indonesia.resolve(august).active, Holiday.indonesiaIndependence);
    expect(
      bangladesh.celebration(Holiday.indonesiaIndependence, august),
      isNull,
    );
    expect(
      indonesia.celebration(Holiday.bangladeshIndependence, august),
      isNull,
    );
  });

  test(
    'Bangladesh reaches Easter via April Fools in 2026 and directly in 2027',
    () {
      final bd = calendar('BD', holidayExamples.keys.toSet());
      for (final (year, first, transition, next) in const [
        (2026, 24, 29, Holiday.aprilFools),
        (2027, 23, 27, Holiday.easter),
      ]) {
        final before = bd.resolve(DateTime(year, 3, first - 1));
        expect(before.next, Holiday.bangladeshIndependence);
        expect(before.nextChange, DateTime.utc(year, 3, first));
        for (var day = first; day < transition; day++) {
          expect(bd.resolve(DateTime(year, 3, day)), (
            active: Holiday.bangladeshIndependence,
            nextChange: DateTime.utc(year, 3, transition),
            next: next,
          ));
        }
        expect(bd.resolve(DateTime(year, 3, transition)).active, next);
      }
      expect(bd.resolve(DateTime(2026, 4, 2)), (
        active: Holiday.aprilFools,
        nextChange: DateTime.utc(2026, 4, 3),
        next: Holiday.easter,
      ));
      expect(bd.resolve(DateTime(2026, 4, 3)).active, Holiday.easter);
      expect(bd.resolve(DateTime(2027, 4, 5)), (
        active: Holiday.worldHealthDay,
        nextChange: DateTime.utc(2027, 4, 11),
        next: Holiday.bengaliNewYear,
      ));
    },
  );

  test(
    'West Bengal shares Indian national holidays but has its own New Year',
    () {
      final installed = holidayExamples.keys.toSet();
      final india = calendar('IN', installed);
      final bengal = calendar('IN-WB', installed);
      final bangladesh = calendar('BD', installed);
      for (final holiday in [
        Holiday.indiaRepublic,
        Holiday.indiaIndependence,
      ]) {
        final date = holidayExamples[holiday]!.date;
        expect(india.resolve(date).active, holiday);
        expect(bengal.resolve(date).active, holiday);
        expect(bangladesh.celebration(holiday, date), isNull);
      }
      const newYear = Holiday.bengaliNewYear;
      final from = DateTime(2027);
      expect(india.celebration(newYear, from), isNull);
      expect(bangladesh.celebration(newYear, from), DateTime.utc(2027, 4, 14));
      expect(bengal.celebration(newYear, from), DateTime.utc(2027, 4, 15));
      expect(bengal.celebration(newYear, DateTime(2028)), isNull);
      expect(
        bangladesh.celebration(newYear, DateTime(2028)),
        DateTime.utc(2028, 4, 14),
      );
      for (final (local, handover) in [(bangladesh, 18), (bengal, 19)]) {
        expect(local.resolve(DateTime(2027, 4, 7, 23, 59)), (
          active: Holiday.worldHealthDay,
          next: newYear,
          nextChange: DateTime.utc(2027, 4, 11),
        ));
        expect(local.resolve(DateTime(2027, 4, 11)), (
          active: newYear,
          next: Holiday.earthDay,
          nextChange: DateTime.utc(2027, 4, handover),
        ));
      }
    },
  );

  test('Durga Puja yields to Halloween on different days in 2026', () {
    final installed = holidayExamples.keys.toSet();
    for (final (region, day) in const [('IN', 25), ('BD', 26)]) {
      final local = calendar(region, installed);
      expect(local.resolve(DateTime(2026, 10, day - 1, 23, 59)), (
        active: Holiday.durgaPuja,
        next: Holiday.halloween,
        nextChange: DateTime.utc(2026, 10, day),
      ));
      expect(local.resolve(DateTime(2026, 10, day)).active, Holiday.halloween);
    }
  });

  test(
    'Durga Puja yields to Mental Health Day in India but wins in Bangladesh',
    () {
      final installed = holidayExamples.keys.toSet();
      for (final (region, day2026, day2027, first, change, next) in const [
        ('IN', 19, 7, 6, 9, Holiday.worldMentalHealthDay),
        ('IN-WB', 19, 7, 6, 9, Holiday.worldMentalHealthDay),
        ('BD', 20, 9, 7, 18, null),
      ]) {
        final local = calendar(region, installed);
        const holiday = Holiday.durgaPuja;
        expect(
          local.celebration(holiday, DateTime(2026)),
          DateTime.utc(2026, 10, day2026),
        );
        expect(
          local.celebration(holiday, DateTime(2027)),
          DateTime.utc(2027, 10, day2027),
        );
        expect(local.celebration(holiday, DateTime(2028)), isNull);
        expect(local.resolve(DateTime(2027, 10, first - 1, 23, 59)), (
          active: Holiday.worldAnimalDay,
          next: holiday,
          nextChange: DateTime.utc(2027, 10, first),
        ));
        for (final moment in [
          DateTime(2027, 10, first),
          DateTime(2027, 10, change - 1, 23, 59),
        ]) {
          expect(local.resolve(moment), (
            active: holiday,
            next: next,
            nextChange: DateTime.utc(2027, 10, change),
          ));
        }
        final mentalHealthDay = DateTime.utc(2027, 10, 10);
        expect(
          local.celebration(Holiday.worldMentalHealthDay, mentalHealthDay),
          mentalHealthDay,
        );
        expect(local.resolve(mentalHealthDay).active, next ?? holiday);
        expect(local.resolve(DateTime(2027, 10, change)).active, next);
        expect(local.resolve(DateTime(2027, 10, 18)).active, isNull);
      }
    },
  );

  test(
    'Vietnam switches between its September themes only when they overlap',
    () {
      final vn = calendar('VN', holidayExamples.keys.toSet());
      expect(vn.resolve(DateTime(2026, 9, 10)).active, isNull);
      expect(vn.resolve(DateTime(2026, 9, 18)), (
        active: Holiday.internationalPeaceDay,
        next: Holiday.tetTrungThu,
        nextChange: DateTime.utc(2026, 9, 23),
      ));
      expect(vn.resolve(DateTime(2026, 9, 23)).active, Holiday.tetTrungThu);
      for (final date in [
        DateTime(2027, 8, 25),
        DateTime(2027, 8, 29, 23, 59),
      ]) {
        expect(vn.resolve(date), (
          active: Holiday.internationalDogDay,
          next: Holiday.vietnamIndependence,
          nextChange: DateTime.utc(2027, 8, 30),
        ));
      }
      for (final date in [
        DateTime(2027, 8, 30),
        DateTime(2027, 9, 8, 23, 59),
      ]) {
        expect(vn.resolve(date), (
          active: Holiday.vietnamIndependence,
          next: Holiday.tetTrungThu,
          nextChange: DateTime.utc(2027, 9, 9),
        ));
      }
      expect(vn.resolve(DateTime(2027, 9, 9)), (
        active: Holiday.tetTrungThu,
        next: Holiday.internationalPeaceDay,
        nextChange: DateTime.utc(2027, 9, 18),
      ));
      expect(vn.resolve(DateTime(2027, 9, 18)), (
        active: Holiday.internationalPeaceDay,
        next: Holiday.worldTourismDay,
        nextChange: DateTime.utc(2027, 9, 24),
      ));
      expect(vn.resolve(DateTime(2027, 9, 24)).active, Holiday.worldTourismDay);
      expect(vn.celebration(Holiday.tetTrungThu, DateTime(2028)), isNull);
    },
  );

  test('Thailand changes from Halloween to Loy Krathong on the closer day', () {
    final th = calendar('TH', holidayExamples.keys.toSet());
    expect(
      th.celebration(Holiday.loyKrathong, DateTime(2026)),
      DateTime.utc(2026, 11, 24),
    );
    expect(
      th.celebration(Holiday.loyKrathong, DateTime(2027)),
      DateTime.utc(2027, 11, 13),
    );
    expect(th.celebration(Holiday.loyKrathong, DateTime(2028)), isNull);
    expect(th.resolve(DateTime(2027, 11, 6, 23, 59)), (
      active: Holiday.halloween,
      next: Holiday.loyKrathong,
      nextChange: DateTime.utc(2027, 11, 7),
    ));
    expect(th.resolve(DateTime(2027, 11, 7)), (
      active: Holiday.loyKrathong,
      next: Holiday.internationalMensDay,
      nextChange: DateTime.utc(2027, 11, 16),
    ));
    expect(th.resolve(DateTime(2027, 11, 13)).active, Holiday.loyKrathong);
    expect(
      th.resolve(DateTime(2027, 11, 16)).active,
      Holiday.internationalMensDay,
    );
  });

  test('Japan switches directly from Greenery Day to Children’s Day', () {
    final jp = calendar('JP', {Holiday.greeneryDay, Holiday.childrensDay});
    expect(jp.resolve(DateTime(2027, 4, 26)).active, isNull);
    for (final date in [DateTime(2027, 4, 27), DateTime(2027, 5, 4, 23, 59)]) {
      expect(jp.resolve(date), (
        active: Holiday.greeneryDay,
        next: Holiday.childrensDay,
        nextChange: DateTime.utc(2027, 5, 5),
      ));
    }
    for (final date in [DateTime(2027, 5, 5), DateTime(2027, 5, 12, 23, 59)]) {
      expect(jp.resolve(date), (
        active: Holiday.childrensDay,
        next: null,
        nextChange: DateTime.utc(2027, 5, 13),
      ));
    }
    expect(jp.resolve(DateTime(2027, 5, 13)).active, isNull);
  });

  test('Japan observes Marine Day on the third Monday of July', () {
    final jp = calendar('JP');
    for (final (year, day) in [(2026, 20), (2027, 19), (2028, 17)]) {
      final from = DateTime(year);
      expect(
        jp.celebration(Holiday.marineDay, from),
        DateTime.utc(year, 7, day),
      );
    }
  });

  test(
    'Japanese themes use the local date and stay out of Korea’s calendar',
    () {
      final installed = holidayExamples.keys.toSet();
      final jp = calendar('JP', installed);
      final kr = calendar('KR', installed);
      for (final MapEntry(key: holiday, value: sample)
          in holidayExamples.entries) {
        if (sample.region != 'JP') continue;
        final DateTime(:year, :month, :day) = sample.date;
        expect(
          jp.celebration(holiday, sample.date),
          DateTime.utc(year, month, day),
        );
        expect(jp.resolve(sample.date).active, holiday);
        expect(kr.celebration(holiday, sample.date), isNull);
      }
    },
  );

  test(
    'China switches from Valentine’s Day to Lantern Festival on the tie',
    () {
      final installed = holidayExamples.keys.toSet();
      final cn = calendar('CN', installed);
      final change = DateTime.utc(2027, 2, 17);
      expect(cn.resolve(DateTime(2027, 2, 16)), (
        active: Holiday.valentinesDay,
        next: Holiday.lanternFestival,
        nextChange: change,
      ));
      expect(cn.resolve(change), (
        active: Holiday.lanternFestival,
        next: null,
        nextChange: DateTime.utc(2027, 2, 28),
      ));
      expect(
        calendar('KR', installed).resolve(change).active,
        Holiday.valentinesDay,
      );
    },
  );

  test('Lunar celebrations use their own calendar and dates for each year', () {
    final installed = holidayExamples.keys.toSet();
    final china = calendar('CN', installed);
    final korea = calendar('KR', installed);
    for (final (holiday, month, day) in const [
      (Holiday.lanternFestival, 3, 3),
      (Holiday.dragonBoat, 6, 19),
      (Holiday.midAutumn, 9, 25),
      (Holiday.chuseok, 9, 25),
    ]) {
      final (:region, :date) = holidayExamples[holiday]!;
      final local = region == 'CN' ? china : korea;
      final other = region == 'CN' ? korea : china;
      for (final observed in [
        DateTime.utc(2026, month, day),
        DateTime.utc(2027, date.month, date.day),
      ]) {
        expect(local.celebration(holiday, DateTime(observed.year)), observed);
        expect(local.resolve(observed).active, holiday);
        expect(other.celebration(holiday, observed), isNull);
      }
      expect(local.celebration(holiday, DateTime(2028)), isNull);
    }
  });

  test('Carnival can precede or follow Valentine’s Day in Brazil', () {
    final br = calendar('BR', holidayExamples.keys.toSet());
    for (final (year, day) in [(2026, 17), (2027, 9), (2028, 29)]) {
      expect(
        br.celebration(Holiday.brazilCarnival, DateTime(year)),
        DateTime.utc(year, 2, day),
      );
    }
    expect(br.resolve(DateTime(2026, 2, 14)), (
      active: Holiday.valentinesDay,
      next: Holiday.brazilCarnival,
      nextChange: DateTime.utc(2026, 2, 16),
    ));
    expect(br.resolve(DateTime(2027, 2, 2)), (
      active: Holiday.brazilCarnival,
      next: Holiday.valentinesDay,
      nextChange: DateTime.utc(2027, 2, 12),
    ));
  });

  test('Mexico keeps both days of the Day of the Dead after Halloween', () {
    final mx = calendar('MX', holidayExamples.keys.toSet());
    expect(mx.resolve(DateTime(2027, 10, 31)), (
      active: Holiday.halloween,
      next: Holiday.dayOfTheDead,
      nextChange: DateTime.utc(2027, 11, 1),
    ));
    for (final day in [1, 2, 7, 9]) {
      final date = DateTime(2027, 11, day);
      expect(
        mx.celebration(Holiday.dayOfTheDead, date),
        DateTime.utc(2027, 11, 1),
      );
      if (day < 8) {
        expect(mx.resolve(date), (
          active: Holiday.dayOfTheDead,
          next: Holiday.worldKindnessDay,
          nextChange: DateTime.utc(2027, 11, 8),
        ));
      } else {
        expect(mx.resolve(date).active, Holiday.worldKindnessDay);
      }
    }
  });

  test('Overlapping independence themes stay in their own country', () {
    final installed = holidayExamples.keys.toSet();
    final br = calendar('BR', installed);
    final mx = calendar('MX', installed);
    final date = DateTime(2027, 9, 12);
    expect(br.resolve(date).active, Holiday.brazilIndependence);
    expect(mx.resolve(date).active, Holiday.mexicoIndependence);
    expect(br.celebration(Holiday.mexicoIndependence, date), isNull);
    expect(mx.celebration(Holiday.brazilIndependence, date), isNull);
    expect(br.celebration(Holiday.dayOfTheDead, date), isNull);
    expect(mx.celebration(Holiday.brazilCarnival, date), isNull);
  });

  test('Freedom Day takes over from World Book Day only in Portugal', () {
    final installed = holidayExamples.keys.toSet();
    final pt = calendar('PT', installed);
    final es = calendar('ES', installed);
    final handover = DateTime.utc(2025, 4, 24);
    expect(pt.resolve(DateTime(2025, 4, 23)), (
      active: Holiday.worldBookDay,
      next: Holiday.portugalFreedom,
      nextChange: handover,
    ));
    expect(pt.resolve(handover), (
      active: Holiday.portugalFreedom,
      next: Holiday.labourDay,
      nextChange: DateTime.utc(2025, 4, 28),
    ));
    expect(es.resolve(handover).active, Holiday.worldBookDay);
  });

  test('Spain and Portugal keep their own holidays in the picker', () {
    final installed = holidayExamples.keys.toSet();
    final es = calendar('ES', installed);
    final pt = calendar('PT', installed);
    final december = DateTime(2026, 12, 30);
    for (final (holiday, local, other, date) in [
      (Holiday.threeKings, es, pt, DateTime.utc(2027, 1, 6)),
      (Holiday.spainNationalDay, es, pt, DateTime.utc(2027, 10, 12)),
      (Holiday.portugalFreedom, pt, es, DateTime.utc(2027, 4, 25)),
      (Holiday.portugalDay, pt, es, DateTime.utc(2027, 6, 10)),
    ]) {
      expect(local.celebration(holiday, december), date);
      expect(other.celebration(holiday, december), isNull);
    }
  });

  test('Polish Independence Day takes over from Halloween only in Poland', () {
    final installed = holidayExamples.keys.toSet();
    final pl = calendar('PL', installed);
    final it = calendar('IT', installed);
    final handover = DateTime.utc(2027, 11, 6);
    expect(pl.resolve(DateTime(2027, 11, 5, 23, 59)), (
      active: Holiday.halloween,
      next: Holiday.polandIndependence,
      nextChange: handover,
    ));
    expect(pl.resolve(handover), (
      active: Holiday.polandIndependence,
      next: Holiday.worldKindnessDay,
      nextChange: DateTime.utc(2027, 11, 12),
    ));
    expect(pl.resolve(DateTime(2027, 11, 12)).active, Holiday.worldKindnessDay);
    expect(it.resolve(handover).active, Holiday.halloween);
    expect(it.resolve(DateTime(2027, 11, 11)).active, Holiday.worldKindnessDay);
  });

  test('Polish and Italian cards show the local celebration date', () {
    final installed = holidayExamples.keys.toSet();
    for (final holiday in const [
      Holiday.polandConstitution,
      Holiday.polandIndependence,
      Holiday.italyRepublic,
      Holiday.ferragosto,
    ]) {
      final (:date, :region) = holidayExamples[holiday]!;
      final other = region == 'PL' ? 'IT' : 'PL';
      final january = DateTime(date.year);
      expect(
        calendar(region, installed).celebration(holiday, january),
        DateTime.utc(date.year, date.month, date.day),
      );
      expect(calendar(other, installed).celebration(holiday, january), isNull);
    }
  });

  test('French and Belgian July themes are confined to their calendars', () {
    final installed = holidayExamples.keys.toSet();
    final france = calendar('FR', installed);
    final belgium = calendar('BE', installed);
    for (final day in [14, 21]) {
      final overlap = DateTime(2027, 7, day);
      expect(france.resolve(overlap).active, Holiday.bastilleDay);
      expect(belgium.resolve(overlap).active, Holiday.belgiumNationalDay);
      expect(calendar('DE', installed).resolve(overlap).active, isNull);
    }
    expect(
      france.celebration(Holiday.belgiumNationalDay, DateTime(2027)),
      isNull,
    );
    expect(belgium.celebration(Holiday.bastilleDay, DateTime(2027)), isNull);
  });

  test(
    "King's Day moves to Saturday and takes over from World Book Day in 2025",
    () {
      final nl = calendar('NL', holidayExamples.keys.toSet());
      expect(
        nl.celebration(Holiday.kingsDay, DateTime(2025)),
        DateTime.utc(2025, 4, 26),
      );
      expect(nl.resolve(DateTime(2025, 4, 24, 23, 59)), (
        active: Holiday.worldBookDay,
        next: Holiday.kingsDay,
        nextChange: DateTime.utc(2025, 4, 25),
      ));
      expect(nl.resolve(DateTime(2025, 4, 25)), (
        active: Holiday.kingsDay,
        next: Holiday.labourDay,
        nextChange: DateTime.utc(2025, 4, 29),
      ));
      expect(
        nl.celebration(Holiday.kingsDay, DateTime(2027)),
        DateTime.utc(2027, 4, 27),
      );
    },
  );

  test('Thanksgiving follows the selected country, including Quebec', () {
    final installed = holidayExamples.keys.toSet();
    for (final region in ['CA', 'CA-QC', 'US']) {
      final local = calendar(region, installed);
      final us = region == 'US';
      final date = us ? DateTime.utc(2027, 11, 25) : DateTime.utc(2027, 10, 11);
      final other = us ? DateTime(2027, 10, 11) : DateTime(2027, 11, 25);
      expect(local.celebration(Holiday.thanksgiving, DateTime(2027)), date);
      final first = us
          ? DateTime.utc(2027, 11, 23)
          : DateTime.utc(2027, 10, 11);
      expect(local.resolve(first.subtract(const Duration(minutes: 1))), (
        active: us ? Holiday.worldChildrensDay : Holiday.worldMentalHealthDay,
        next: Holiday.thanksgiving,
        nextChange: first,
      ));
      expect(local.resolve(first), (
        active: Holiday.thanksgiving,
        next: null,
        nextChange: date.add(const Duration(days: 8)),
      ));
      expect(
        local.resolve(other).active,
        us ? Holiday.worldMentalHealthDay : Holiday.worldChildrensDay,
      );
    }
  });

  test('Quebec hands over to Canada Day without affecting other regions', () {
    final installed = holidayExamples.keys.toSet();
    final quebec = calendar('CA-QC', installed);
    final canada = calendar('CA', installed);
    final us = calendar('US', installed);
    expect(quebec.resolve(DateTime(2027, 6, 17)), (
      active: Holiday.fathersDay,
      next: Holiday.internationalYogaDay,
      nextChange: DateTime.utc(2027, 6, 21),
    ));
    expect(quebec.resolve(DateTime(2027, 6, 21)), (
      active: Holiday.internationalYogaDay,
      next: Holiday.quebecNationalDay,
      nextChange: DateTime.utc(2027, 6, 23),
    ));
    expect(quebec.resolve(DateTime(2027, 6, 23)), (
      active: Holiday.quebecNationalDay,
      next: Holiday.canadaDay,
      nextChange: DateTime.utc(2027, 6, 28),
    ));
    expect(canada.resolve(DateTime(2027, 6, 24)), (
      active: Holiday.internationalYogaDay,
      next: Holiday.canadaDay,
      nextChange: DateTime.utc(2027, 6, 26),
    ));
    expect(
      canada.celebration(Holiday.quebecNationalDay, DateTime(2027)),
      isNull,
    );
    expect(canada.resolve(DateTime(2027, 6, 26)).active, Holiday.canadaDay);
    final fourth = DateTime(2027, 7, 4);
    expect(quebec.resolve(fourth), canada.resolve(fourth));
    expect(quebec.resolve(fourth).active, Holiday.canadaDay);
    expect(us.resolve(fourth).active, Holiday.usIndependence);
  });

  test('Eid dates are regional and unavailable years are skipped', () {
    final installed = holidayExamples.keys.toSet();
    final emirates = calendar('AE', installed);
    final india = calendar('IN', installed);
    final turkey = calendar('TR', installed);
    for (final (holiday, month, first, after, other) in const [
      (Holiday.eidAlFitr, 3, 9, 14, Holiday.womensDay),
      (Holiday.eidAlAdha, 5, 16, 27, Holiday.internationalFamilyDay),
    ]) {
      final date = holidayExamples[holiday]!.date;
      expect(emirates.resolve(date).active, holiday);
      expect(emirates.celebration(holiday, DateTime(2027)), isNull);
      expect(
        india.celebration(holiday, date),
        DateTime.utc(2026, month, date.day + 1),
      );
      final start = DateTime(2027, month, first);
      expect(
        turkey.resolve(start.subtract(const Duration(days: 1))).active,
        other,
      );
      expect(turkey.resolve(start).active, holiday);
      expect(
        turkey.resolve(start).nextChange,
        DateTime.utc(2027, month, after),
      );
      expect(emirates.resolve(start).active, other);
    }
  });

  test('Holi and Diwali yield to Easter and Halloween without a gap', () {
    final india = calendar('IN', holidayExamples.keys.toSet());
    expect(india.resolve(DateTime(2027, 3, 16)), (
      active: Holiday.saintPatrick,
      next: Holiday.internationalHappinessDay,
      nextChange: DateTime.utc(2027, 3, 19),
    ));
    expect(india.resolve(DateTime(2027, 3, 19)), (
      active: Holiday.internationalHappinessDay,
      next: Holiday.holi,
      nextChange: DateTime.utc(2027, 3, 22),
    ));
    for (final (holiday, month, first, day, next) in const [
      (Holiday.holi, 3, 22, 26, Holiday.easter),
      (Holiday.diwali, 10, 22, 30, Holiday.halloween),
    ]) {
      final date = holidayExamples[holiday]!.date;
      final change = DateTime.utc(2027, month, day);
      expect(
        india.celebration(holiday, date),
        DateTime.utc(2027, month, date.day),
      );
      expect(india.resolve(DateTime(2027, month, first)), (
        active: holiday,
        next: next,
        nextChange: change,
      ));
      expect(
        india.resolve(DateTime(2027, month, day - 1, 23, 59)).active,
        holiday,
      );
      expect(india.resolve(change).active, next);
    }
  });

  test('Regional New Year themes hand over to the nearest holiday', () {
    final installed = holidayExamples.keys.toSet();
    for (final (holiday, handover) in const [
      (Holiday.springFestival, 10),
      (Holiday.seollal, 11),
      (Holiday.tet, 10),
    ]) {
      final (:date, :region) = holidayExamples[holiday]!;
      final local = calendar(region, installed);
      expect(local.celebration(holiday, date), DateTime.utc(2027, 2, date.day));
      final change = DateTime.utc(2027, 2, handover);
      expect(local.resolve(date), (
        active: holiday,
        nextChange: change,
        next: Holiday.valentinesDay,
      ));
      expect(local.resolve(change).active, Holiday.valentinesDay);
      expect(local.celebration(holiday, DateTime(2028, 1)), isNull);
    }
    expect(
      calendar('UA', installed).resolve(DateTime(2027, 2, 6)).active,
      isNull,
    );
    expect(
      calendar('VN', installed).resolve(DateTime(2027, 4, 13)).active,
      Holiday.worldHealthDay,
    );
  });

  test('Ukrainian themes respect the selected region and moving dates', () {
    final installed = holidayExamples.keys.toSet();
    final ua = calendar('UA', installed);
    for (final holiday in const [
      Holiday.vyshyvanka,
      Holiday.ukraineConstitution,
      Holiday.ukraineIndependence,
      Holiday.saintNicholas,
      Holiday.ukraineUnity,
      Holiday.ukraineTrinity,
      Holiday.ivanKupala,
      Holiday.ukraineStatehood,
      Holiday.ukraineFlag,
      Holiday.ukraineDefenders,
      Holiday.ukraineArmedForces,
    ]) {
      final day = holidayExamples[holiday]!.date;
      expect(ua.resolve(day).active, holiday);
      for (final region in ['PL', 'US', null]) {
        final overlap = switch (holiday) {
          Holiday.vyshyvanka => Holiday.internationalFamilyDay,
          Holiday.ukraineTrinity => Holiday.fathersDay,
          Holiday.ukraineFlag ||
          Holiday.ukraineIndependence => Holiday.internationalDogDay,
          Holiday.ukraineDefenders => Holiday.worldSmileDay,
          Holiday.ivanKupala => Holiday.internationalYogaDay,
          Holiday.ukraineConstitution when region == 'US' =>
            Holiday.usIndependence,
          Holiday.ukraineConstitution => Holiday.internationalYogaDay,
          _ => null,
        };
        final other = calendar(region, installed);
        expect(other.celebration(holiday, day), isNull);
        expect(other.resolve(day).active, overlap);
      }
    }
    expect(
      ua.celebration(Holiday.vyshyvanka, DateTime(2028, 1, 1)),
      DateTime.utc(2028, 5, 18),
    );
    for (final (year, month, day) in const [
      (2025, 6, 8),
      (2026, 5, 31),
      (2027, 6, 20),
      (2028, 6, 4),
    ]) {
      final date = DateTime.utc(year, month, day);
      expect(ua.celebration(Holiday.ukraineTrinity, DateTime(year)), date);
      expect(ua.resolve(date).active, Holiday.ukraineTrinity);
    }
  });

  test('Unity Day starts after New Year and lasts through January 29', () {
    final ua = calendar('UA');
    final first = DateTime.utc(2027, 1, 15);
    final back = DateTime.utc(2027, 1, 30);
    expect(ua.resolve(DateTime(2027, 1, 9)), (
      active: null,
      next: Holiday.ukraineUnity,
      nextChange: first,
    ));
    for (final day in [first, DateTime(2027, 1, 29, 23, 59)]) {
      expect(
        ua.celebration(Holiday.ukraineUnity, day),
        DateTime.utc(2027, 1, 22),
      );
      expect(ua.resolve(day), (
        active: Holiday.ukraineUnity,
        next: null,
        nextChange: back,
      ));
    }
    expect(ua.resolve(back).active, isNull);
  });

  test('Cards use the celebration date, not window or overlap boundaries', () {
    final december = DateTime(2026, 12, 27);
    final ukraine = calendar('UA');
    expect(
      ukraine.celebration(Holiday.easter, december),
      DateTime.utc(2027, 5, 2),
    );
    final poland = calendar('PL');
    expect(
      poland.celebration(Holiday.easter, december),
      DateTime.utc(2027, 3, 28),
    );
    expect(
      poland.celebration(Holiday.polandConstitution, DateTime(2026, 5, 2)),
      DateTime.utc(2026, 5, 3),
    );
    expect(ukraine.celebration(Holiday.polandConstitution, december), isNull);
    expect(
      ukraine.celebration(Holiday.christmas, DateTime(2027, 1, 1)),
      DateTime.utc(2026, 12, 25),
    );
    expect(
      ukraine.celebration(Holiday.christmas, DateTime(2027, 1, 2)),
      DateTime.utc(2027, 12, 25),
    );
    expect(
      calendar('IN').celebration(Holiday.diwali, DateTime(2028, 1, 1)),
      isNull,
    );
  });

  test('All 98 IDs have rules, no Russian national calendar is registered', () {
    expect(Holiday.values.length, 98);
    expect(
      holidayCatalog.map((r) => r.holiday).toSet(),
      Holiday.values.toSet(),
    );
    expect(
      holidayCatalog.any((r) => r.region?.startsWith('RU') ?? false),
      isFalse,
    );
    for (final rule in holidayCatalog) {
      final date = rule.start(2026, rule.region?.split('-').first ?? '');
      if (rule.holiday == Holiday.birthday) {
        expect(date, isNull);
        expect(rule.days, 1);
        expect(rule.margin, 0);
        continue;
      }
      expect(date?.isUtc, isTrue, reason: rule.holiday.name);
      expect(date?.year, 2026);
      expect(rule.days, greaterThan(0));
      expect(rule.margin, 7);
    }
  });

  test('Manual region wins, then system, then only unambiguous languages', () {
    expect(
      holidayRegion(selected: 'ca_qc', systemRegion: 'UA', language: 'pl'),
      'CA-QC',
    );
    expect(holidayRegion(systemRegion: 'US', language: 'uk'), 'US');
    expect(holidayRegion(language: 'uk'), 'UA');
    expect(holidayRegion(language: 'pl'), 'PL');
    for (final language in ['en', 'ar', 'fr', 'es', 'pt', 'bn', 'ru']) {
      expect(holidayRegion(language: language), isNull);
    }
    expect(
      calendar('RU').resolve(DateTime(2026, 6, 12)).active,
      Holiday.worldOceansDay,
    );
    expect(
      calendar(null).resolve(DateTime(2026, 12, 25)).active,
      Holiday.christmas,
    );
  });

  test('Independence Day alone includes seven local days on either side', () {
    final ua = calendar('UA', {Holiday.ukraineIndependence});
    for (var d = 16; d <= 32; d++) {
      final schedule = ua.resolve(DateTime(2026, 8, d, 23, 59));
      expect(
        schedule.active,
        d == 16 || d == 32 ? null : Holiday.ukraineIndependence,
      );
      if (d < 32) {
        expect(
          schedule.nextChange,
          d == 16 ? DateTime.utc(2026, 8, 17) : DateTime.utc(2026, 9),
        );
      }
    }
    expect(calendar('UA', {}).resolve(DateTime(2026, 8, 24)), (
      active: null,
      next: null,
      nextChange: null,
    ));
  });

  test('The next switch uses the winning theme, not the nominal end', () {
    final pl = calendar('PL');
    final back = DateTime.utc(2026, 5, 23);
    var day = DateTime.utc(2026, 4, 23);
    for (final (active, next, change) in [
      (Holiday.worldBookDay, Holiday.labourDay, DateTime.utc(2026, 4, 27)),
      (Holiday.labourDay, Holiday.polandConstitution, DateTime.utc(2026, 5, 2)),
      (
        Holiday.polandConstitution,
        Holiday.mothersDay,
        DateTime.utc(2026, 5, 7),
      ),
      (
        Holiday.mothersDay,
        Holiday.internationalFamilyDay,
        DateTime.utc(2026, 5, 13),
      ),
      (Holiday.internationalFamilyDay, null, back),
    ]) {
      while (day.isBefore(change)) {
        final schedule = pl.resolve(day);
        expect(schedule, (active: active, nextChange: change, next: next));
        expect(pl.baseReturnDate(schedule), back);
        day = day.add(const Duration(days: 1));
      }
    }
    expect(pl.resolve(back).active, isNull);
    // An installed international palette is never hidden by an unfinished one.
    expect(
      calendar('PL', {Holiday.labourDay}).resolve(DateTime(2026, 5, 3)).active,
      Holiday.labourDay,
    );
  });

  test('Christmas still ends on Jan 2 without the New Year palette', () {
    final christmas = calendar('UA', {Holiday.christmas});
    expect(
      christmas.resolve(DateTime(2026, 12, 17)).nextChange,
      DateTime.utc(2026, 12, 18),
    );
    for (final day in [DateTime(2026, 12, 18), DateTime(2027, 1, 1)]) {
      expect(christmas.resolve(day), (
        active: Holiday.christmas,
        nextChange: DateTime.utc(2027, 1, 2),
        next: null,
      ));
    }
    expect(christmas.resolve(DateTime(2027, 1, 2)).active, isNull);
  });

  test('Ukrainian holidays keep fixed dates across calendar years', () {
    final ua = calendar('UA');
    for (final year in [2026, 2027, 2028]) {
      for (final (holiday, month, day) in const [
        (Holiday.ivanKupala, 6, 24),
        (Holiday.ukraineStatehood, 7, 15),
        (Holiday.ukraineFlag, 8, 23),
        (Holiday.ukraineDefenders, 10, 1),
        (Holiday.ukraineArmedForces, 12, 6),
        (Holiday.saintNicholas, 12, 6),
      ]) {
        final date = DateTime.utc(year, month, day);
        expect(ua.celebration(holiday, DateTime(year)), date);
        if (holiday != Holiday.saintNicholas) {
          expect(ua.resolve(date).active, holiday);
        }
      }
    }
  });

  test(
    'St Nicholas gives way to Armed Forces Day only when both are available',
    () {
      const saint = Holiday.saintNicholas;
      const forces = Holiday.ukraineArmedForces;
      for (final rules in [holidayCatalog, holidayCatalog.reversed]) {
        for (final (available, before, after) in const [
          ({saint, forces}, saint, forces),
          ({saint}, saint, saint),
          ({forces}, forces, forces),
        ]) {
          final ua = HolidayCalendar(
            region: 'UA',
            available: available,
            catalog: rules,
          );
          final end = DateTime.utc(2027, 12, 14);
          for (final moment in [
            DateTime(2027, 11, 29),
            DateTime(2027, 12, 5, 23, 59),
          ]) {
            final schedule = ua.resolve(moment);
            expect(schedule, (
              active: before,
              next: before == after ? null : after,
              nextChange: before == after ? end : DateTime.utc(2027, 12, 6),
            ));
            expect(ua.baseReturnDate(schedule), end);
          }
          expect(ua.resolve(DateTime(2027, 12, 6)), (
            active: after,
            next: null,
            nextChange: end,
          ));
        }
      }
    },
  );

  test('Meditation Day leads into Christmas and New Year until Jan 9', () {
    for (final region in [null, 'UA', 'US']) {
      final local = calendar(region);
      final back = DateTime.utc(2027, 1, 9);
      final first = DateTime.utc(2026, 12, 14);
      final before = local.resolve(DateTime(2026, 12, 13, 23, 59));
      expect(before, (
        active: region == 'UA' ? Holiday.ukraineArmedForces : null,
        next: Holiday.worldMeditationDay,
        nextChange: first,
      ));
      expect(local.baseReturnDate(before), region == 'UA' ? back : null);
      for (final day in [first, DateTime(2026, 12, 22, 23, 59)]) {
        final meditation = local.resolve(day);
        expect(meditation, (
          active: Holiday.worldMeditationDay,
          next: Holiday.christmas,
          nextChange: DateTime.utc(2026, 12, 23),
        ));
        expect(local.baseReturnDate(meditation), back);
      }
      expect(local.resolve(DateTime(2026, 12, 23)).active, Holiday.christmas);
      final christmas = local.resolve(DateTime(2026, 12, 28, 23, 59));
      expect(christmas, (
        active: Holiday.christmas,
        next: Holiday.newYear,
        nextChange: DateTime.utc(2026, 12, 29),
      ));
      expect(local.baseReturnDate(christmas), back);
      for (final day in [
        DateTime(2026, 12, 29),
        DateTime(2027, 1, 1),
        DateTime(2027, 1, 8, 23, 59),
      ]) {
        final now = local.resolve(day);
        expect(now, (active: Holiday.newYear, next: null, nextChange: back));
        expect(local.baseReturnDate(now), back);
        expect(local.celebration(Holiday.newYear, day), DateTime.utc(2027));
      }
      expect(local.resolve(back).active, isNull);
      expect(local.celebration(Holiday.newYear, back), DateTime.utc(2028));
    }
  });

  test('The return date includes Epiphany after New Year in Spain', () {
    final spain = calendar('ES');
    final back = DateTime.utc(2027, 1, 14);
    final christmas = spain.resolve(DateTime(2026, 12, 25));
    expect(christmas.next, Holiday.newYear);
    expect(spain.baseReturnDate(christmas), back);
    final newYear = spain.resolve(DateTime(2027, 1, 3, 23, 59));
    expect(newYear, (
      active: Holiday.newYear,
      nextChange: DateTime.utc(2027, 1, 4),
      next: Holiday.threeKings,
    ));
    expect(spain.baseReturnDate(newYear), back);
    for (final day in [DateTime(2027, 1, 4), DateTime(2027, 1, 13)]) {
      expect(spain.resolve(day), (
        active: Holiday.threeKings,
        nextChange: back,
        next: null,
      ));
    }
    expect(spain.resolve(back).active, isNull);
  });

  test(
    'Actual holiday wins, then future, region and fixed catalogue order',
    () {
      final catalog = [
        for (final (id, region) in [
          (Holiday.womensDay, null),
          (Holiday.nyepi, 'ID'),
          (Holiday.waisak, 'ID'),
          (Holiday.bengaliNewYear, 'ID-BA'),
        ])
          HolidayRule(id, region, (year, _) => DateTime.utc(year, 3, 8)),
      ];
      for (final rules in [catalog, catalog.reversed]) {
        Holiday? on(String region) => HolidayCalendar(
          available: Holiday.values.toSet(),
          region: region,
          catalog: rules,
        ).resolve(DateTime(2027, 3, 8)).active;
        expect(on('ID-BA'), Holiday.bengaliNewYear);
        expect(on('ID'), Holiday.nyepi);
        expect(on('PL'), Holiday.womensDay);
      }
      expect(
        calendar('ID').resolve(DateTime(2027, 3, 8)).active,
        Holiday.nyepi,
      );
      expect(
        calendar('JP').resolve(DateTime(2026, 5, 2)).active,
        Holiday.labourDay,
      );
      expect(
        calendar('JP').resolve(DateTime(2026, 5, 3)).active,
        Holiday.greeneryDay,
      );
      expect(
        calendar('JP').resolve(DateTime(2026, 5, 5)).active,
        Holiday.childrensDay,
      );
    },
  );

  test('National rules apply inside a subdivision but not vice versa', () {
    final april = DateTime(2027, 4, 23);
    expect(calendar('GB-ENG').resolve(april).active, Holiday.saintGeorge);
    expect(calendar('GB-WLS').resolve(april).active, Holiday.worldBookDay);
    expect(calendar('TR').resolve(april).active, Holiday.turkeyChildren);
    final june = DateTime(2027, 6, 24);
    expect(calendar('CA-QC').resolve(june).active, Holiday.quebecNationalDay);
    expect(calendar('CA').resolve(june).active, Holiday.internationalYogaDay);
    expect(
      calendar('CA-QC').resolve(DateTime(2027, 7, 1)).active,
      Holiday.canadaDay,
    );
  });

  test('Each multi-day holiday uses both endpoints, including leap day', () {
    final songkran = calendar('TH', {Holiday.songkran});
    expect(
      songkran.resolve(DateTime(2027, 4, 5)).nextChange,
      DateTime.utc(2027, 4, 6),
    );
    expect(songkran.resolve(DateTime(2027, 4, 22)).active, Holiday.songkran);
    expect(songkran.resolve(DateTime(2027, 4, 23)).active, isNull);
    final cycle = HolidayCalendar(
      region: null,
      available: {Holiday.holi},
      catalog: [
        HolidayRule(
          Holiday.holi,
          null,
          (y, _) => DateTime.utc(y, 2, 28),
          days: 3,
        ),
        HolidayRule(Holiday.holi, null, (y, _) => DateTime.utc(y, 3, 5)),
      ],
    );
    expect(
      cycle.resolve(DateTime(2028, 2, 29)).nextChange,
      DateTime.utc(2028, 3, 13),
    );
    expect(
      calendar('GB-WLS').resolve(DateTime(2028, 2, 23)).active,
      Holiday.saintDavid,
    );
  });

  test(
    'Regional movable holidays are not forecasts or copied between regions',
    () {
      DateTime? next(String country, Holiday holiday, int year) => calendar(
        country,
        {holiday},
      ).resolve(DateTime(year, 1, 15)).nextChange;
      expect(next('UA', Holiday.easter, 2027), DateTime.utc(2027, 4, 25));
      expect(next('PL', Holiday.easter, 2027), DateTime.utc(2027, 3, 21));
      expect(next('UA', Holiday.vyshyvanka, 2027), DateTime.utc(2027, 5, 13));
      expect(next('CA', Holiday.thanksgiving, 2026), DateTime.utc(2026, 10, 5));
      expect(
        next('US', Holiday.thanksgiving, 2026),
        DateTime.utc(2026, 11, 19),
      );
      expect(
        next('CN', Holiday.springFestival, 2027),
        DateTime.utc(2027, 1, 30),
      );
      expect(next('KR', Holiday.seollal, 2027), DateTime.utc(2027, 1, 31));
      expect(next('KR', Holiday.seollal, 2028), isNull);
      expect(next('AE', Holiday.eidAlFitr, 2027), isNull);
      expect(next('TR', Holiday.eidAlFitr, 2027), DateTime.utc(2027, 3, 2));
    },
  );

  test(
    'Every predicted transition matches the daily result across three years',
    () {
      final regions = <String?>{
        null,
        for (final rule in holidayCatalog) rule.region,
        for (final rule in holidayCatalog) rule.region?.split('-').first,
        'BG',
        'CY',
        'GE',
        'GR',
        'MD',
        'RO',
        'RS',
      };
      final seen = <Holiday>{};
      final first = DateTime.utc(2026);
      final last = DateTime.utc(2029);
      const day = Duration(days: 1);
      for (final (region, birthday) in [
        for (final region in regions) (region, null),
        ('UA', (month: 2, day: 29)),
        ('PL', (month: 11, day: 11)),
      ]) {
        final all = HolidayCalendar(
          available: Holiday.values.toSet(),
          region: region,
          birthday: birthday,
        );
        var previous = all.resolve(first);
        var baseDate = all.baseReturnDate(previous);
        for (
          var date = first.add(day);
          !date.isAfter(last);
          date = date.add(day)
        ) {
          final today = all.resolve(date);
          if (previous.active case final id?) seen.add(id);
          if (previous.active != today.active) {
            expect(previous.nextChange, date, reason: '$region $date');
            expect(previous.next, today.active, reason: '$region $date');
            if (today.active == null) {
              expect(baseDate, date, reason: '$region $date');
            } else if (previous.active != null) {
              expect(
                all.baseReturnDate(today),
                baseDate,
                reason: '$region $date',
              );
            }
            baseDate = all.baseReturnDate(today);
          } else if (previous != today ||
              previous.nextChange == null ||
              !previous.nextChange!.isAfter(date)) {
            fail('Incorrect prediction for $region $date: $previous -> $today');
          }
          previous = today;
        }
      }
      expect(seen, Holiday.values.toSet());
    },
  );
}
