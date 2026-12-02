import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/roster.dart';

Roster make({int needed = 1}) => Roster(const [
      Staff('a', 'Mona', maxHours: 12),
      Staff('b', 'Karim', maxHours: 30),
    ], needed: needed);

void main() {
  test('assigning adds a person and counts hours', () {
    final r = make();
    r.assign('a', 0, 0);
    expect(r.at(0, 0), {'a'});
    expect(r.hoursFor('a'), 6);
  });

  test('the same person cannot take a shift twice', () {
    final r = make()..assign('a', 0, 0);
    expect(r.whyNot('a', 0, 0), 'Already on this shift');
    expect(() => r.assign('a', 0, 0), throwsStateError);
  });

  test('overlapping shifts on the same day are refused', () {
    final r = make()..assign('a', 1, 0); // Morning 8-14
    expect(r.whyNot('a', 1, 1), 'Overlaps Morning'); // Midday 12-18
    expect(r.whyNot('a', 1, 2), isNull); // Evening 16-22 does not overlap
  });

  test('overlap only matters on the same day', () {
    final r = make()..assign('a', 1, 0);
    expect(r.whyNot('a', 2, 1), isNull);
  });

  test('weekly hour cap is enforced', () {
    final r = make()
      ..assign('a', 0, 0)
      ..assign('a', 1, 0); // 12h, at the cap
    expect(r.whyNot('a', 2, 0), 'Over 12h this week');
    expect(() => r.assign('a', 2, 0), throwsStateError);
    expect(r.hoursFor('a'), 12);
  });

  test('unassign frees hours', () {
    final r = make()
      ..assign('a', 0, 0)
      ..assign('a', 1, 0);
    r.unassign('a', 1, 0);
    expect(r.hoursFor('a'), 6);
    expect(r.whyNot('a', 2, 0), isNull);
  });

  test('understaffed lists every shift with too few people', () {
    final r = make();
    expect(r.understaffed().length, days.length * shifts.length);
    r.assign('a', 0, 0);
    expect(r.understaffed().length, days.length * shifts.length - 1);
    expect(r.understaffed().contains(const Slot(0, 0)), isFalse);
  });

  test('needed=2 requires two people', () {
    final r = make(needed: 2)..assign('a', 0, 0);
    expect(r.understaffed().contains(const Slot(0, 0)), isTrue);
    r.assign('b', 0, 0);
    expect(r.understaffed().contains(const Slot(0, 0)), isFalse);
  });

  test('assignments are not shared across rosters', () {
    final r1 = make()..assign('a', 0, 0);
    final r2 = make();
    expect(r2.at(0, 0), isEmpty);
    expect(r1.at(0, 0), {'a'});
  });
}
