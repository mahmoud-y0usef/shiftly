const days = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

class Shift {
  final String name;
  final int start; // hour, 0-24
  final int end;
  const Shift(this.name, this.start, this.end);
  int get hours => end - start;
  bool overlaps(Shift o) => start < o.end && o.start < end;
}

const shifts = [Shift('Morning', 8, 14), Shift('Midday', 12, 18), Shift('Evening', 16, 22)];

class Staff {
  final String id;
  final String name;
  final int maxHours;
  const Staff(this.id, this.name, {this.maxHours = 30});
}

class Slot {
  final int day;
  final int shift;
  const Slot(this.day, this.shift);
  @override
  bool operator ==(Object other) => other is Slot && other.day == day && other.shift == shift;
  @override
  int get hashCode => day * 10 + shift;
}

class Roster {
  final List<Staff> staff;
  final Map<Slot, Set<String>> _a = {};
  final int needed; // people needed per shift
  Roster(this.staff, {this.needed = 1});

  Set<String> at(int day, int shift) => Set.unmodifiable(_a[Slot(day, shift)] ?? <String>{});

  int hoursFor(String id) {
    var h = 0;
    _a.forEach((s, ids) {
      if (ids.contains(id)) h += shifts[s.shift].hours;
    });
    return h;
  }

  /// Returns null if [id] can take the shift, otherwise the reason they can't.
  String? whyNot(String id, int day, int shift) {
    final who = staff.firstWhere((s) => s.id == id);
    if (at(day, shift).contains(id)) return 'Already on this shift';
    for (var i = 0; i < shifts.length; i++) {
      if (i != shift && at(day, i).contains(id) && shifts[i].overlaps(shifts[shift])) {
        return 'Overlaps ${shifts[i].name}';
      }
    }
    if (hoursFor(id) + shifts[shift].hours > who.maxHours) return 'Over ${who.maxHours}h this week';
    return null;
  }

  void assign(String id, int day, int shift) {
    final why = whyNot(id, day, shift);
    if (why != null) throw StateError(why);
    _a.putIfAbsent(Slot(day, shift), () => <String>{}).add(id);
  }

  void unassign(String id, int day, int shift) {
    _a[Slot(day, shift)]?.remove(id);
  }

  /// Shifts with fewer people than [needed].
  List<Slot> understaffed() {
    final out = <Slot>[];
    for (var d = 0; d < days.length; d++) {
      for (var s = 0; s < shifts.length; s++) {
        if (at(d, s).length < needed) out.add(Slot(d, s));
      }
    }
    return out;
  }
}
