import 'package:flutter/material.dart';

void main() => runApp(const ElectroApp());

class ElectroApp extends StatelessWidget {
  const ElectroApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Electro Lab KU',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const Directionality(textDirection: TextDirection.rtl, child: HomeScreen()),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _lessons = const [
    ('کۆنتاکتەر (Contactor)', 'سویچێکی موگناتیسییە بۆ کۆنترۆڵی لۆد؛ کۆیلەکەی A1 و A2ە.'),
    ('AC Drive (VFD)', 'بۆ گۆڕینی خێرایی و ئاراستەی مۆتۆر بە فرێکوێنسی (Hz) و پارامێتەرەکان.'),
    ('Classic Control', 'سێرکێتەکانی Start/Stop، Forward/Reverse، Star-Delta و Interlock.'),
    ('PLC', 'کۆنترۆڵی لۆجیکی بە Ladder Logic، تایمەر، کانتەر و DI/DO.'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [_lessonsView(), const WiringLabPage()];
    return Scaffold(
      appBar: AppBar(title: Text(_index == 0 ? 'فێرکاری کارەبا' : 'تاقیگەی وایەرینگ')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'فێرکاری'),
          NavigationDestination(icon: Icon(Icons.cable), label: 'وایەرینگ'),
        ],
      ),
    );
  }

  Widget _lessonsView() => ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _lessons.length,
        itemBuilder: (_, i) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(_lessons[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(_lessons[i].$2)),
          ),
        ),
      );
}

class WiringLabPage extends StatefulWidget {
  const WiringLabPage({super.key});
  @override
  State<WiringLabPage> createState() => _WiringLabPageState();
}

class _WiringLabPageState extends State<WiringLabPage> {
  String? _selected;
  final List<(String, String)> _wires = [];
  String _status = 'دوو خاڵ هەڵبژێرە: L → Breaker → A1 و A2 → N';
  final _nodes = const ['L', 'Breaker', 'A1', 'A2', 'N'];

  void _tap(String n) {
    setState(() {
      if (_selected == null) {
        _selected = n;
        _status = 'خاڵی $n هەڵبژێردرا؛ خاڵی دووەم دیاری بکە.';
        return;
      }
      final a = _selected!, b = n;
      _selected = null;
      if (a == b) return;
      if ({a, b}.containsAll({'L', 'N'})) {
        _status = 'هەڵە! Short Circuit لە نێوان L و N.';
        return;
      }
      _wires.add((a, b));
      final ok = _wires.any((w) => {w.$1, w.$2}.containsAll({'L', 'Breaker'})) &&
          _wires.any((w) => {w.$1, w.$2}.containsAll({'Breaker', 'A1'})) &&
          _wires.any((w) => {w.$1, w.$2}.containsAll({'A2', 'N'}));
      _status = ok ? 'سەرکەوتوو! سێرکێتی DOL دروستە.' : 'وایەر زیاد کرا.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(color: Colors.amber.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(_status))),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _nodes.map((n) => ChoiceChip(label: Text(n), selected: _selected == n, onSelected: (_) => _tap(n))).toList(),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.builder(
              itemCount: _wires.length,
              itemBuilder: (_, i) => ListTile(dense: true, leading: const Icon(Icons.bolt), title: Text('${_wires[i].$1} ↔ ${_wires[i].$2}')),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _wires.clear();
              _selected = null;
              _status = 'پاک کرایەوە.';
            }),
            icon: const Icon(Icons.refresh),
            label: const Text('پاککردنەوە'),
          ),
        ],
      ),
    );
  }
}
