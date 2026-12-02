import 'package:flutter/material.dart';
import 'roster.dart';

void main() => runApp(const ShiftlyApp());

class ShiftlyApp extends StatelessWidget {
  const ShiftlyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Shiftly',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF4F46E5), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF8FAFC)),
        home: const RosterPage(),
      );
}

class RosterPage extends StatefulWidget {
  const RosterPage({super.key});
  @override
  State<RosterPage> createState() => _RosterPageState();
}

class _RosterPageState extends State<RosterPage> {
  final roster = Roster(const [
    Staff('a', 'Mona', maxHours: 24),
    Staff('b', 'Karim', maxHours: 30),
    Staff('c', 'Heba', maxHours: 18),
    Staff('d', 'Tarek', maxHours: 30),
  ]);

  @override
  void initState() {
    super.initState();
    roster.assign('a', 0, 0);
    roster.assign('b', 0, 2);
    roster.assign('c', 1, 0);
    roster.assign('d', 1, 2);
    roster.assign('a', 2, 0);
    roster.assign('b', 2, 1);
  }

  String name(String id) => roster.staff.firstWhere((s) => s.id == id).name;

  Future<void> pick(int d, int s) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(padding: const EdgeInsets.all(16), child: Text('${days[d]} ${shifts[s].name}', style: Theme.of(c).textTheme.titleMedium)),
          for (final p in roster.staff)
            Builder(builder: (_) {
              final why = roster.whyNot(p.id, d, s);
              return ListTile(
                enabled: why == null,
                title: Text(p.name),
                subtitle: Text(why ?? '${roster.hoursFor(p.id)} / ${p.maxHours} h'),
                onTap: why == null ? () => Navigator.pop(c, p.id) : null,
              );
            }),
        ]),
      ),
    );
    if (id != null) setState(() => roster.assign(id, d, s));
  }

  @override
  Widget build(BuildContext context) {
    final gaps = roster.understaffed().length;
    return Scaffold(
      appBar: AppBar(title: const Text('Shiftly'), backgroundColor: Colors.transparent, actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(child: Text('$gaps open shifts', style: TextStyle(color: gaps == 0 ? Colors.green[700] : Colors.orange[800], fontWeight: FontWeight.w600))),
        ),
      ]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  for (final p in roster.staff)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        SizedBox(width: 64, child: Text(p.name)),
                        Expanded(child: LinearProgressIndicator(value: roster.hoursFor(p.id) / p.maxHours, minHeight: 8, borderRadius: BorderRadius.circular(4))),
                        SizedBox(width: 78, child: Text('${roster.hoursFor(p.id)} / ${p.maxHours} h', textAlign: TextAlign.right, style: const TextStyle(fontSize: 13))),
                      ]),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            for (var d = 0; d < days.length; d++)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(days[d], style: const TextStyle(fontWeight: FontWeight.w700)),
                    for (var s = 0; s < shifts.length; s++)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(children: [
                          SizedBox(width: 110, child: Text('${shifts[s].name} ${shifts[s].start}-${shifts[s].end}', style: const TextStyle(fontSize: 13, color: Colors.black54))),
                          Expanded(
                            child: Wrap(spacing: 6, runSpacing: 4, children: [
                              for (final id in roster.at(d, s)) InputChip(label: Text(name(id)), onDeleted: () => setState(() => roster.unassign(id, d, s))),
                              if (roster.at(d, s).length < roster.needed) const Chip(label: Text('Open'), backgroundColor: Color(0xFFFFEDD5)),
                            ]),
                          ),
                          IconButton(tooltip: 'Add', icon: const Icon(Icons.add_circle_outline), onPressed: () => pick(d, s)),
                        ]),
                      ),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
