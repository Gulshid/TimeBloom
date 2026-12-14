import 'dart:async';
import 'dart:ui' show FontFeature;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'domain/world.dart';
import 'data/world_store.dart';
import 'features/island.dart';
import 'features/atlas.dart';
import 'features/splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const TimeBloom(),
    ),
  );
}

class TimeBloom extends StatelessWidget {
  const TimeBloom({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TimeBloom',
    theme: bloomTheme(),
    home: const BloomSplash(child: Shell()),
  );
}

IconData activityIcon(Activity a) => switch (a) {
  Activity.study => Icons.auto_stories_rounded,
  Activity.code => Icons.code_rounded,
  Activity.fitness => Icons.fitness_center_rounded,
  Activity.create => Icons.auto_awesome_rounded,
  Activity.mindful => Icons.spa_rounded,
};

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: IndexedStack(
              index: page,
              children: [
                TickerMode(enabled: page == 0, child: Home(onFocus: () => setState(() => page = 1))),
                const FocusPage(),
                const Journey(),
                const Settings(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) { HapticFeedback.selectionClick(); setState(() => page = i); },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public_rounded),
            label: 'World',
          ),
          NavigationDestination(
            icon: Icon(Icons.timelapse_outlined),
            selectedIcon: Icon(Icons.timelapse_rounded),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Journey',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
    children: children,
  );
}

class Section extends StatelessWidget {
  const Section(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (subtitle != null)
          Text(subtitle!, style: const TextStyle(color: muted)),
      ],
    ),
  );
}

class Home extends ConsumerWidget {
  const Home({super.key, required this.onFocus});
  final VoidCallback onFocus;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(worldProvider);
    final stage = w.level < 3 ? 'The awakening' : w.level < 6 ? 'The flourishing' : w.level < 10 ? 'The ascent' : 'The eden era';
    final progress = (w.today / w.goal).clamp(0.0, 1.0).toDouble();
    return PageBody(children: [
      Row(children: [
        Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xff233a32),borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.eco_outlined,color:mint)),
        const SizedBox(width:11),
        const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('TimeBloom',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700,letterSpacing:-.6)),Text('YOUR LIVING UNIVERSE',style:TextStyle(color:muted,fontSize:9,letterSpacing:1.6))])),
        Chip(avatar:const Icon(Icons.auto_awesome,size:16,color:mint),label:Text('Level ${w.level}')),
      ]),
      const SizedBox(height:22),
      Text('Time becomes life.',style:Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height:7),
      const Text('Every moment of intention shapes your universe.',style:TextStyle(color:muted)),
      const SizedBox(height:20),
      Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),color:panel,border:Border.all(color:const Color(0xff41574f))),child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(16,14,10,12),child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(w.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700)),Text(stage.toUpperCase(),style:const TextStyle(fontSize:10,letterSpacing:1.5,color:mint))])),
          IconButton(tooltip:'Immersive explorer',icon:const Icon(Icons.fullscreen_rounded,color:mint),onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>WorldExplorer(world:w)))),
        ])),
        SizedBox(height: 365, child: LivingIsland(world: w)),
        Padding(padding:const EdgeInsets.fromLTRB(16,12,16,16),child:Column(children:[
          const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.touch_app_outlined,size:14,color:muted),SizedBox(width:6),Text('Drag to orbit / tilt · Pinch to zoom',style:TextStyle(color:muted,fontSize:11))]),
          const SizedBox(height:16),
          Row(children:[Text('Evolution · Level ${w.level}',style:const TextStyle(fontWeight:FontWeight.w600)),const Spacer(),Text('${w.xp % 200} / 200 XP',style:const TextStyle(color:mint,fontSize:12))]),
          const SizedBox(height:9),ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:(w.xp%200)/200,minHeight:6,backgroundColor:Colors.white12,color:mint)),
        ])),
      ])),
      const SizedBox(height:14),
      Row(children:[Expanded(child:BloomCard(padding:14,child:Stat(Icons.local_fire_department_outlined,'${w.streak}','Day streak'))),const SizedBox(width:10),Expanded(child:BloomCard(padding:14,child:Stat(Icons.schedule_rounded,'${w.today}m','Today'))),const SizedBox(width:10),Expanded(child:BloomCard(padding:14,child:Stat(Icons.auto_awesome_outlined,'${w.xp}','World XP')))]),
      const SizedBox(height:14),
      BloomCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.flag_outlined,color:mint,size:19),const SizedBox(width:8),const Expanded(child:Text('Daily intention',style:TextStyle(fontWeight:FontWeight.w600))),Text('${w.today}/${w.goal} min',style:const TextStyle(color:mint,fontSize:12))]),const SizedBox(height:12),LinearProgressIndicator(value:progress,minHeight:5,borderRadius:BorderRadius.circular(10)),const SizedBox(height:10),Text(w.today>=w.goal?'Your daily intention is complete.':'${w.goal-w.today} minutes until your daily goal.',style:const TextStyle(color:muted,fontSize:12))])),
      const SizedBox(height:14),
      FilledButton.icon(onPressed:onFocus,icon:const Icon(Icons.play_arrow_rounded),label:const Text('Begin a focus session')),
      const SizedBox(height: 14),
      AtlasLauncher(world: w),
      const Section('Your biomes',subtitle:'Build a world that reflects how you spend your time.'),
      ...Activity.values.map((a)=>Padding(padding:const EdgeInsets.only(bottom:10),child:BloomCard(padding:14,child:Row(children:[ActivityBadge(a),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a.reward,style:const TextStyle(fontWeight:FontWeight.w700)),Text('${a.label} · ${w.minutesFor(a)} min',style:const TextStyle(color:muted,fontSize:12)),const SizedBox(height:7),LinearProgressIndicator(value:w.tilesFor(a)/9,minHeight:4,color:Color(a.color),backgroundColor:Colors.white12,borderRadius:BorderRadius.circular(8))])),const SizedBox(width:12),Text('${w.tilesFor(a)}/9',style:TextStyle(color:Color(a.color),fontWeight:FontWeight.w700))])))),
    ]);
  }
}

class WorldExplorer extends StatelessWidget {
  const WorldExplorer({super.key,required this.world});
  final World world;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(world.name),backgroundColor:ink),body:SafeArea(child:Column(children:[Expanded(child:LivingIsland(world:world)),Padding(padding:const EdgeInsets.all(18),child:BloomCard(child:Row(children:[const Icon(Icons.explore_outlined,color:mint),const SizedBox(width:12),Expanded(child:Text('Level ${world.level} · ${world.xp} XP\nOrbit, zoom or change the atmosphere.',style:const TextStyle(color:muted)))])))])));
}

class ActivityBadge extends StatelessWidget {
  const ActivityBadge(this.a, {super.key});
  final Activity a;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: Color(a.color).withValues(alpha: .12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(activityIcon(a), color: Color(a.color)),
  );
}

class Stat extends StatelessWidget {
  const Stat(this.icon, this.value, this.label, {super.key});
  final IconData icon;
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: mint, size: 20),
      const SizedBox(height: 8),
      Text(
        value,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
      Text(label, style: const TextStyle(color: muted, fontSize: 12)),
    ],
  );
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});
  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  Activity activity = Activity.code;
  int duration = 25;
  int remaining = 1500;
  bool running = false, saving = false;
  DateTime? deadline;
  Timer? ticker;
  bool get started => remaining != duration * 60 || running;
  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  void tick() {
    if (!running || deadline == null) return;
    final seconds = math.max(
      0,
      (deadline!.difference(DateTime.now()).inMilliseconds / 1000).ceil(),
    );
    if (mounted) setState(() => remaining = seconds);
    if (seconds == 0) {
      ticker?.cancel();
      running = false;
      finish(duration);
    }
  }

  void start() {
    if (saving) return;
    if (remaining == 0) remaining = duration * 60;
    deadline = DateTime.now().add(Duration(seconds: remaining));
    setState(() => running = true);
    ticker?.cancel();
    ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
  }

  void pause() {
    tick();
    ticker?.cancel();
    if (mounted) setState(() => running = false);
  }

  void reset() {
    ticker?.cancel();
    setState(() {
      running = false;
      remaining = duration * 60;
    });
  }

  Future<void> finish(int minutes) async {
    if (saving) return;
    ticker?.cancel();
    setState(() {
      saving = true;
      running = false;
    });
    try {
      await ref.read(worldProvider.notifier).add(activity, minutes);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      reset();
      message(
        context,
        '+$minutes minutes · +${minutes * 2} XP · Your world has grown!',
      );
    } catch (e) {
      if (mounted) message(context, 'Unable to save. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> manual() async {
    final controller = TextEditingController(text: '10');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log an activity'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Minutes (1–1440)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null && n >= 1 && n <= 1440) Navigator.pop(ctx, n);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && mounted) await finish(result);
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(activity.color);
    final progress = 1 - remaining / (duration * 60);
    return PageBody(
      children: [
        const Text('THE FOCUS RITUAL', style: TextStyle(color: mint, letterSpacing: 2, fontSize: 10, fontWeight: FontWeight.w700)),
        const SizedBox(height: 9),
        Text(
          'A moment to grow',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const Text(
          'Give your time a place in your universe.',
          style: TextStyle(color: muted),
        ),
        const Section('Choose your activity'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Activity.values
              .map(
                (a) => ChoiceChip(
                  avatar: Icon(
                    activityIcon(a),
                    size: 18,
                    color: Color(a.color),
                  ),
                  label: Text(a.label),
                  selected: activity == a,
                  onSelected: started || saving
                      ? null
                      : (_) => setState(() => activity = a),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        BloomCard(
          child: Column(
            children: [
              Text(
                'GROW ${activity.reward.toUpperCase()}',
                style: TextStyle(
                  color: color,
                  letterSpacing: 2,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color.withValues(alpha: .11), color.withValues(alpha: .015)]), border: Border.all(color: color.withValues(alpha: .15)))),
                    Padding(padding: const EdgeInsets.all(14), child: SizedBox.expand(child: CircularProgressIndicator(value: 1, strokeWidth: 1, color: color.withValues(alpha: .20)))),
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress.clamp(0.0, 1.0).toDouble(),
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white10,
                        color: color,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(activityIcon(activity), color: color, size: 30),
                        const SizedBox(height: 12),
                        Text(
                          '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 53,
                            fontFeatures: [FontFeature.tabularFigures()],
                            fontWeight: FontWeight.w300,
                            letterSpacing: -2,
                          ),
                        ),
                        Text(
                          running
                              ? 'In focus'
                              : started
                              ? 'Paused'
                              : 'Ready to bloom',
                          style: const TextStyle(color: muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                children: [5, 15, 25, 45, 60]
                    .map(
                      (d) => ChoiceChip(
                        label: Text('${d}m'),
                        selected: duration == d,
                        onSelected: started || saving
                            ? null
                            : (_) => setState(() {
                                duration = d;
                                remaining = d * 60;
                              }),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Text('Session reward · +${duration * 2} XP', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: saving
                          ? null
                          : running
                          ? pause
                          : start,
                      icon: Icon(running ? Icons.pause : Icons.play_arrow),
                      label: Text(
                        running
                            ? 'Pause'
                            : started
                            ? 'Resume'
                            : 'Start focus',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: saving ? null : reset,
                    icon: const Icon(Icons.restart_alt),
                  ),
                ],
              ),
              if (started)
                TextButton(
                  onPressed: saving
                      ? null
                      : () {
                          final elapsed = (duration * 60 - remaining) ~/ 60;
                          if (elapsed < 1) {
                            message(context, 'Focus for at least one minute.');
                            return;
                          }
                          finish(elapsed);
                        },
                  child: const Text('Finish and save elapsed minutes'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: started || saving ? null : manual,
          icon: const Icon(Icons.add),
          label: const Text('Log completed activity manually'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Your focus session continues while switching tabs or backgrounding the app. Keep the app open to preserve unfinished sessions.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }
}

class Journey extends ConsumerWidget {
  const Journey({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(worldProvider);
    final peak = math.max(1, w.week.reduce(math.max));
    return PageBody(
      children: [
        Text('Your journey', style: Theme.of(context).textTheme.headlineLarge),
        const Text(
          'Small steps become extraordinary worlds.',
          style: TextStyle(color: muted),
        ),
        const Section('Daily intention'),
        BloomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${w.today} / ${w.goal} minutes',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (w.today / w.goal).clamp(0.0, 1.0).toDouble(),
                color: mint,
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 10),
              Text(
                w.today >= w.goal
                    ? 'Daily goal achieved!'
                    : '${w.goal - w.today} minutes to your goal.',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        const Section('Last 7 days'),
        BloomCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final d = DateTime.now().subtract(Duration(days: 6 - i));
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      '${w.week[i]}',
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: math.max(4.0, 100 * w.week[i] / peak),
                      width: 20,
                      decoration: BoxDecoration(
                        color: i == 6 ? mint : const Color(0xff466f66),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ['M', 'T', 'W', 'T', 'F', 'S', 'S'][d.weekday - 1],
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        const Section('Milestones'),
        ...[
          (Icons.eco, 'First bloom', w.totalMinutes >= 10),
          (Icons.local_fire_department, 'Three-day flame', w.streak >= 3),
          (Icons.public, 'World builder', w.totalMinutes >= 100),
          (Icons.auto_awesome, 'Time architect', w.totalMinutes >= 500),
        ].map(
          (b) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BloomCard(
              padding: 12,
              child: Row(
                children: [
                  Icon(b.$1, color: b.$3 ? mint : muted),
                  const SizedBox(width: 12),
                  Expanded(child: Text(b.$2)),
                  Icon(
                    b.$3 ? Icons.check_circle : Icons.lock_outline,
                    color: b.$3 ? mint : muted,
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
        ),
        const Section('Activity history'),
        if (w.sessions.isEmpty)
          const BloomCard(
            child: Text(
              'No sessions yet. Your story starts with a single minute.',
              style: TextStyle(color: muted),
            ),
          ),
        ...w.sessions.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BloomCard(
              padding: 12,
              child: Row(
                children: [
                  ActivityBadge(s.activity),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.activity.label} · ${s.minutes} min',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${s.date.day}/${s.date.month}/${s.date.year} · +${s.xp} XP',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete session',
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Delete this session?'),
                          content: const Text(
                            'Its XP and world growth will also be removed.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        try {
                          await ref.read(worldProvider.notifier).remove(s.id);
                        } catch (_) {
                          if (context.mounted)
                            message(context, 'Could not delete session.');
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_outline, color: muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class Settings extends ConsumerStatefulWidget {
  const Settings({super.key});
  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  Future<void> edit(World w) async {
    final name = TextEditingController(text: w.name);
    final goal = TextEditingController(text: '${w.goal}');
    bool monthly = w.monthly;
    final result = await showDialog<(String, int, bool)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Customize your world'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'World name'),
              ),
              TextField(
                controller: goal,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Daily goal (1–1440 min)',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Monthly world'),
                subtitle: const Text('Grow a fresh world each month'),
                value: monthly,
                onChanged: (v) => setLocal(() => monthly = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final g = int.tryParse(goal.text);
                if (name.text.trim().isNotEmpty &&
                    g != null &&
                    g > 0 &&
                    g <= 1440)
                  Navigator.pop(ctx, (name.text.trim(), g, monthly));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    goal.dispose();
    if (result != null && mounted) {
      try {
        await ref
            .read(worldProvider.notifier)
            .settings(result.$1, result.$2, result.$3);
      } catch (_) {
        if (mounted) message(context, 'Unable to save settings.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = ref.watch(worldProvider);
    return PageBody(
      children: [
        Text('Make it yours', style: Theme.of(context).textTheme.headlineLarge),
        const Text(
          'Your time, your world, your rules.',
          style: TextStyle(color: muted),
        ),
        const Section('World preferences'),
        BloomCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.public, color: mint),
                title: Text(w.name),
                subtitle: Text(
                  '${w.goal} min daily · ${w.monthly ? 'Monthly' : 'Lifetime'} world',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => edit(w),
              ),
              const Divider(),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.lock_outline, color: mint),
                title: Text('Private by design'),
                subtitle: Text('Your progress stays on this device.'),
              ),
            ],
          ),
        ),
        const Section('Data'),
        BloomCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.copy, color: mint),
                title: const Text('Copy JSON backup'),
                subtitle: const Text('Export your sessions and settings'),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: w.encode()));
                  if (context.mounted)
                    message(context, 'Backup copied to clipboard.');
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.delete_forever,
                  color: Colors.redAccent,
                ),
                title: const Text('Reset all progress'),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Reset your universe?'),
                      content: const Text(
                        'This permanently removes all saved sessions and settings.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    try {
                      await ref.read(worldProvider.notifier).reset();
                    } catch (_) {
                      if (context.mounted) message(context, 'Reset failed.');
                    }
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        const Center(
          child: Text(
            'TIMEBLOOM · WORLD EDITION',
            style: TextStyle(color: muted, letterSpacing: 2, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
