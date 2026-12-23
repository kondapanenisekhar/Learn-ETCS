import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lessons.dart';

void main() => runApp(const EtcsApp());

class EtcsApp extends StatelessWidget {
  const EtcsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ERTMS Swipe Learning',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00B8D9), brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF0B1420)),
    home: const LearningHome(),
  );
}

class LearningHome extends StatefulWidget {
  const LearningHome({super.key});
  @override
  State<LearningHome> createState() => _LearningHomeState();
}

class _LearningHomeState extends State<LearningHome> {
  int tab = 0;
  String baseline = 'Baseline 3 R2';
  String search = '';
  String level = 'All levels';
  List<dynamic> traceRows = [];
  Set<String> saved = {};
  Set<String> learned = {};
  final PageController feedController = PageController();

  @override
  void initState() { super.initState(); _restore(); _loadTrace(); }
  @override
  void dispose() { feedController.dispose(); super.dispose(); }

  Future<void> _loadTrace() async {
    try {
      final data = jsonDecode(await rootBundle.loadString('assets/data/traceability.json'));
      if (!mounted) return;
      setState(() => traceRows = data is List ? data : []);
    } catch (_) { if (mounted) setState(() => traceRows = []); }
  }

  Widget _traceView() {
    final rows = traceRows.where((raw) => raw is Map && raw['baseline'] == baseline).toList();
    if (rows.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No verified requirement-level records have been imported for this baseline. Use the official source and traceability import process.')));
    return ListView.builder(itemCount: rows.length, itemBuilder: (context, index) {
      final r = rows[index] as Map;
      return Card(child: ExpansionTile(
        title: Text('${r['requirement_id']} · ${r['title']}'),
        subtitle: Text('${r['subset']} v${r['version']} · ${r['verification_status']}'),
        children: [Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Clause: ${r['clause']}'),
          Text('Summary: ${r['summary']}'),
          Text('Source: ${r['source_url']}'),
          Text('Review evidence: ${r['review_evidence']}'),
          Text('Linked opposite-baseline ID: ${r['cross_baseline_id'] ?? 'Not established'}'),
          Text('Comparison status: ${r['comparison_status'] ?? 'Not assessed'}'),
        ]))],
      ));
    });
  }

  Future<void> _restore() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      saved = (p.getStringList('saved') ?? []).toSet();
      learned = (p.getStringList('learned') ?? []).toSet();
      baseline = p.getString('baseline') ?? baseline;
    });
  }
  Future<void> _store() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('saved', saved.toList());
    await p.setStringList('learned', learned.toList());
    await p.setString('baseline', baseline);
  }
  void _toggle(Set<String> target, String id) {
    setState(() { if (!target.add(id)) target.remove(id); });
    _store();
  }
  void _switch(int next) { setState(() { tab = next; search = ''; }); }
  List<Lesson> get filtered => lessons.where((l) {
    final topicMatch = tab == 0 || (tab == 1 && (l.topic == 'Specifications' || l.topic == 'Basics' || l.topic == 'Intermediate' || l.topic == 'Advanced')) || (tab == 2 && l.topic == 'Packets') || (tab == 3 && saved.contains(l.id)) || (tab == 4 && l.topic == 'SUBSET-026');
    final levelMatch = level == 'All levels' || (level == 'Beginner' && (l.topic == 'Basics' || l.topic == 'Specifications' || l.id.startsWith('S026-B'))) || (level == 'Intermediate' && (l.topic == 'Intermediate' || l.topic == 'Packets' || l.id.startsWith('S026-I'))) || (level == 'Advanced' && (l.topic == 'Advanced' || l.id.startsWith('S026-A')));
    return topicMatch && levelMatch && ('${l.id} ${l.title} ${l.detail}'.toLowerCase().contains(search.toLowerCase()));
  }).toList();

  @override
  Widget build(BuildContext context) {
    final items = filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('ERTMS Swipe Learning'), actions: [IconButton(tooltip: 'About and source', icon: const Icon(Icons.info_outline), onPressed: () => showAboutDialog(context: context, applicationName: 'ERTMS Swipe Learning', applicationVersion: '1.0 prototype', children: [const Text('Offline educational prototype. No official requirement text or full packet layouts are bundled. Verify against the selected ERA specifications. Not for safety-critical use.')]))]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 6), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DropdownButtonFormField<String>(value: baseline, decoration: const InputDecoration(labelText: 'ETCS specification baseline', border: OutlineInputBorder(), isDense: true), items: const [
            DropdownMenuItem(value: 'Baseline 3 R2', child: Text('Baseline 3 R2 · SRS 3.6.0')),
            DropdownMenuItem(value: 'Baseline 4 R1', child: Text('Baseline 4 R1 · SRS 4.0.0')),
          ], onChanged: (v) { if (v != null) { setState(() => baseline = v); _store(); } }),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: ['All levels', 'Beginner', 'Intermediate', 'Advanced'].map((v) => ChoiceChip(label: Text(v), selected: level == v, onSelected: (_) => setState(() => level = v))).toList()),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: learned.length / lessons.length, minHeight: 5),
          const SizedBox(height: 5),
          Text('${learned.length} of ${lessons.length} introductory lessons learned', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 8),
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search packet, subset, or concept', border: OutlineInputBorder(), isDense: true), onChanged: (v) => setState(() => search = v)),
        ])),
        Expanded(
          child: tab == 5 ? _traceView() : items.isEmpty
              ? const Center(child: Text('No lessons found'))
              : tab == 0
                  ? PageView.builder(
                      controller: feedController,
                      scrollDirection: Axis.vertical,
                      itemCount: items.length,
                      itemBuilder: (context, i) => _lessonCard(items[i], i + 1, items.length),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) => Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: ListTile(
                          leading: Icon(items[i].topic == 'Packets' ? Icons.hub_outlined : Icons.menu_book_outlined),
                          title: Text(items[i].title),
                          subtitle: Text(items[i].id),
                          trailing: Icon(saved.contains(items[i].id) ? Icons.bookmark : Icons.chevron_right),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(title: Text(items[i].id)),
                                body: SafeArea(child: _lessonCard(items[i], 1, 1)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
        ),
      ])),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: _switch, destinations: const [
        NavigationDestination(icon: Icon(Icons.swipe_vertical), label: 'Swipe'),
        NavigationDestination(icon: Icon(Icons.library_books_outlined), label: 'Subsets'),
        NavigationDestination(icon: Icon(Icons.hub_outlined), label: 'Packets'),
        NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
        NavigationDestination(icon: Icon(Icons.school_outlined), label: 'SRS 026'),
        NavigationDestination(icon: Icon(Icons.account_tree_outlined), label: 'Trace'),
      ]),
    );
  }

  Widget _lessonCard(Lesson l, int position, int total) => Card(
    margin: const EdgeInsets.all(12),
    color: const Color(0xFF17263A),
    child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${l.topic.toUpperCase()}  •  ${l.id}', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Text(l.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.detail, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 20),
        const Text('KNOWLEDGE CHECK', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8), Text(l.question),
        ExpansionTile(title: const Text('Reveal explanation'), children: [Padding(padding: const EdgeInsets.all(12), child: Text(l.answer))]),
        const SizedBox(height: 10),
        Text('$baseline • Educational overview only. The selected baseline is a reference label, not a verified per-lesson comparison.', style: const TextStyle(fontSize: 12, color: Colors.white60)),
      ]))),
      Row(children: [
        IconButton(tooltip: 'Save', onPressed: () => _toggle(saved, l.id), icon: Icon(saved.contains(l.id) ? Icons.bookmark : Icons.bookmark_border, color: Colors.cyanAccent)),
        const Spacer(),
        FilledButton.icon(onPressed: () => _toggle(learned, l.id), icon: Icon(learned.contains(l.id) ? Icons.check_circle : Icons.check), label: Text(learned.contains(l.id) ? 'Learned' : 'Mark learned')),
      ]),
      Text(total > 1 ? '$position / $total · Swipe up for next lesson' : 'Review this learning card', style: const TextStyle(fontSize: 11, color: Colors.white54)),
    ])),
  );
}
