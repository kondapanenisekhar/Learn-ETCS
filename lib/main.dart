import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'lessons.dart';

void main() => runApp(const LearnEtcsApp());

class LearnEtcsApp extends StatelessWidget {
  const LearnEtcsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Learn ETCS', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan, brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF0B1420)),
    home: const LearnHome(),
  );
}

class LearnHome extends StatefulWidget {
  const LearnHome({super.key});
  @override
  State<LearnHome> createState() => _LearnHomeState();
}

class _LearnHomeState extends State<LearnHome> {
  int tab = 0;
  String baseline = 'Baseline 3 R2';
  String level = 'All';
  String search = '';
  bool searching = false;
  Set<String> saved = {}, learned = {};
  List<dynamic> traces = [];
  final PageController pager = PageController();

  @override
  void initState() { super.initState(); _load(); _loadTrace(); }
  @override
  void dispose() { pager.dispose(); super.dispose(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { saved = (p.getStringList('saved') ?? []).toSet(); learned = (p.getStringList('learned') ?? []).toSet(); baseline = p.getString('baseline') ?? baseline; });
  }
  Future<void> _loadTrace() async {
    try {
      final raw = jsonDecode(await rootBundle.loadString('assets/data/traceability.json'));
      if (mounted) setState(() => traces = raw is List ? raw : []);
    } catch (_) { if (mounted) setState(() => traces = []); }
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('saved', saved.toList());
    await p.setStringList('learned', learned.toList());
    await p.setString('baseline', baseline);
  }
  void _toggle(Set<String> target, String id) { setState(() { if (!target.add(id)) target.remove(id); }); _save(); }
  bool _levelMatch(Lesson l) {
    if (level == 'All') return true;
    if (level == 'Beginner') return l.topic == 'Basics' || l.topic == 'Specifications' || l.id.startsWith('S026-B');
    if (level == 'Intermediate') return l.topic == 'Intermediate' || l.topic == 'Packets' || l.id.startsWith('S026-I');
    return l.topic == 'Advanced' || l.id.startsWith('S026-A');
  }
  List<Lesson> get items => lessons.where((l) {
    final group = tab == 0 || (tab == 1 && l.topic == 'Packets') || (tab == 2 && l.topic != 'Packets') || (tab == 3 && saved.contains(l.id));
    return group && _levelMatch(l) && '${l.id} ${l.title} ${l.detail}'.toLowerCase().contains(search.toLowerCase());
  }).toList();
  void _go(int i) { setState(() { tab = i; search = ''; searching = false; }); }
  void _open(Lesson l) => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    appBar: AppBar(title: Text(l.id)),
    body: SafeArea(child: _lesson(l, 0, 1)),
  )));

  @override
  Widget build(BuildContext context) {
    final visible = items;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 48, title: const Text('Learn ETCS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), actions: [
        IconButton(tooltip: 'Search', icon: Icon(searching ? Icons.close : Icons.search), onPressed: () => setState(() { searching = !searching; if (!searching) search = ''; })),
        PopupMenuButton<String>(tooltip: 'Baseline', icon: const Icon(Icons.tune), onSelected: (v) { setState(() => baseline = v); _save(); }, itemBuilder: (_) => const [
          PopupMenuItem(value: 'Baseline 3 R2', child: Text('Baseline 3 R2 · SRS 3.6.0')),
          PopupMenuItem(value: 'Baseline 4 R1', child: Text('Baseline 4 R1 · SRS 4.0.0')),
        ]),
      ]),
      body: SafeArea(child: Column(children: [
        if (searching) Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 4), child: TextField(autofocus: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search packets, subsets, concepts', isDense: true, border: OutlineInputBorder()), onChanged: (v) => setState(() => search = v))),
        SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: ['All', 'Beginner', 'Intermediate', 'Advanced'].map((v) => Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Text(v), selected: level == v, visualDensity: VisualDensity.compact, onSelected: (_) => setState(() => level = v)))).toList())),
        Padding(padding: const EdgeInsets.fromLTRB(12, 1, 12, 6), child: Row(children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: lessons.isEmpty ? 0 : learned.length / lessons.length, minHeight: 3))),
          const SizedBox(width: 8),
          Text('${learned.length}/${lessons.length}', style: const TextStyle(fontSize: 11, color: Colors.white70)),
          const SizedBox(width: 8),
          Text(baseline == 'Baseline 3 R2' ? 'B3 R2' : 'B4 R1', style: const TextStyle(fontSize: 11, color: Colors.cyanAccent)),
        ])),
        Expanded(child: visible.isEmpty ? const Center(child: Text('No matching lessons')) : tab == 0
          ? PageView.builder(controller: pager, scrollDirection: Axis.vertical, itemCount: visible.length, itemBuilder: (context, i) => _lesson(visible[i], i + 1, visible.length))
          : ListView.builder(itemCount: visible.length, itemBuilder: (context, i) => Card(margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), child: ListTile(dense: true, title: Text(visible[i].title), subtitle: Text(visible[i].id), trailing: const Icon(Icons.chevron_right), onTap: () => _open(visible[i]))))),
      ])),
      bottomNavigationBar: NavigationBar(height: 64, labelBehavior: NavigationDestinationLabelBehavior.alwaysShow, selectedIndex: tab, onDestinationSelected: _go, destinations: const [
        NavigationDestination(icon: Icon(Icons.swipe_vertical), label: 'Learn'),
        NavigationDestination(icon: Icon(Icons.hub_outlined), label: 'Packets'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Subsets'),
        NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
      ]),
      floatingActionButton: tab == 2 ? FloatingActionButton.small(tooltip: 'Traceability', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _traceScreen())), child: const Icon(Icons.account_tree_outlined)) : null,
    );
  }

  Widget _traceScreen() {
    final rows = traces.where((r) => r is Map && r['baseline'] == baseline).toList();
    return Scaffold(appBar: AppBar(title: const Text('SUBSET-026 Traceability')), body: rows.isEmpty
      ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No verified requirement records imported. Refer to TRACEABILITY_GUIDE.md.')))
      : ListView.builder(itemCount: rows.length, itemBuilder: (context, i) { final r = rows[i] as Map; return ExpansionTile(title: Text('${r['requirement_id']}'), subtitle: Text('${r['version']} · ${r['title']}'), children: [Padding(padding: const EdgeInsets.all(12), child: Text('Clause: ${r['clause']}\n${r['summary']}\nSource: ${r['source_url']}'))]); }));
  }

  Widget _lesson(Lesson l, int position, int total) => Card(
    margin: const EdgeInsets.fromLTRB(10, 4, 10, 8), color: const Color(0xFF17263A),
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${l.topic.toUpperCase()} · ${l.id}', style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(l.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.detail, style: const TextStyle(fontSize: 16, height: 1.55)),
        const SizedBox(height: 18),
        const Text('CHECK YOUR KNOWLEDGE', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
        const SizedBox(height: 7), Text(l.question),
        ExpansionTile(tilePadding: EdgeInsets.zero, title: const Text('Reveal answer'), children: [Padding(padding: const EdgeInsets.all(12), child: Text(l.answer))]),
        Text('$baseline · Educational summary, not a verified normative comparison.', style: const TextStyle(fontSize: 11, color: Colors.white60)),
      ]))),
      Row(children: [IconButton(tooltip: 'Bookmark', onPressed: () => _toggle(saved, l.id), icon: Icon(saved.contains(l.id) ? Icons.bookmark : Icons.bookmark_border, color: Colors.cyanAccent)), const Spacer(), FilledButton.icon(onPressed: () => _toggle(learned, l.id), icon: Icon(learned.contains(l.id) ? Icons.check_circle : Icons.check), label: Text(learned.contains(l.id) ? 'Learned' : 'Mark learned'))]),
      if (total > 1) Text('$position/$total · Swipe up', style: const TextStyle(fontSize: 11, color: Colors.white54)),
    ])),
  );
}
