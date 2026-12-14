import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../domain/world.dart';
import 'island.dart';

/// Read-only discovery catalog. Preview data is never written to storage.
class AtlasLauncher extends StatelessWidget {
  const AtlasLauncher({super.key, required this.world});
  final World world;
  @override
  Widget build(BuildContext context) => BloomCard(
    padding: 0,
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => WorldAtlas(world: world),
      )),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: mint.withValues(alpha: .1), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.explore_outlined, color: mint)),
          const SizedBox(width: 14),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('World atlas', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), SizedBox(height: 4), Text('Discover what your time can create', style: TextStyle(color: muted, fontSize: 12))])),
          const Icon(Icons.chevron_right_rounded, color: mint),
        ]),
      ),
    ),
  );
}

class WorldAtlas extends StatelessWidget {
  const WorldAtlas({super.key, required this.world});
  final World world;
  static const descriptions = [
    'Build a range of snow-capped peaks through learning and study.',
    'Create a skyline of illuminated towers through focused coding.',
    'Grow a thriving woodland through movement and exercise.',
    'Uncover radiant mineral formations through creative work.',
    'Discover tranquil pools and flowing water through mindful time.',
  ];
  static const icons = [Icons.landscape_outlined, Icons.apartment_rounded, Icons.forest_outlined, Icons.diamond_outlined, Icons.water_drop_outlined];
  @override
  Widget build(BuildContext context) {
    final unlocked = Activity.values.fold<int>(0, (sum, a) => sum + world.tilesFor(a));
    return Scaffold(
      appBar: AppBar(title: const Text('World atlas')),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
        const Text('THE DISCOVERY COLLECTION', style: TextStyle(color: mint, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text('A universe of possibilities.', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 16),
        BloomCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$unlocked / 45 formations discovered', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: unlocked / 45, minHeight: 7, borderRadius: BorderRadius.circular(8), color: mint),
          const SizedBox(height: 10),
          const Text('Every ten minutes unlocks another formation, up to nine per biome.', style: TextStyle(color: muted, fontSize: 12)),
        ])),
        const SizedBox(height: 18),
        for (final a in Activity.values) Padding(padding: const EdgeInsets.only(bottom: 12), child: _biome(a)),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const _Preview())), icon: const Icon(Icons.visibility_outlined), label: const Text('Explore a fully grown world')),
        const SizedBox(height: 10),
        const Text('Preview mode does not change your progress.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
      ]),
    );
  }
  Widget _biome(Activity a) {
    final count = world.tilesFor(a);
    final color = Color(a.color);
    final next = (count + 1) * 10 - world.minutesFor(a);
    return BloomCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icons[a.index], color: color, size: 28), const SizedBox(width: 12), Expanded(child: Text(a.reward, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))), Text('$count/9', style: TextStyle(color: color, fontWeight: FontWeight.bold))]),
      const SizedBox(height: 9), Text(descriptions[a.index], style: const TextStyle(color: muted)), const SizedBox(height: 12),
      Row(children: List.generate(9, (i) => Expanded(child: Container(height: 6, margin: EdgeInsets.only(right: i == 8 ? 0 : 4), decoration: BoxDecoration(color: i < count ? color : Colors.white12, borderRadius: BorderRadius.circular(5)))))),
      const SizedBox(height: 10), Text(count == 9 ? 'Fully discovered' : '$next min until next discovery', style: TextStyle(color: color, fontSize: 12)),
    ]));
  }
}

class _Preview extends StatelessWidget {
  const _Preview();
  @override
  Widget build(BuildContext context) {
    final world = World(name: 'Eden preview', sessions: [for (final a in Activity.values) Session(id: 'preview-${a.name}', activity: a, minutes: 90, date: DateTime.now())]);
    return Scaffold(appBar: AppBar(title: const Text('Eden preview')), body: SafeArea(child: Column(children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('DEMONSTRATION · NOT YOUR SAVED WORLD', textAlign: TextAlign.center, style: TextStyle(color: mint, fontSize: 11, letterSpacing: 1.2))),
      Expanded(child: LivingIsland(world: world)),
      const Padding(padding: EdgeInsets.all(20), child: Text('Orbit, tilt, zoom and switch between day and night.', textAlign: TextAlign.center, style: TextStyle(color: muted))),
    ])));
  }
}
