import 'dart:async';
import 'dart:ui' show FontFeature;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../data/world_store.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section.dart';
import 'package:flutter/services.dart';
import '../../../domain/world.dart';
import '../../../core/utils/activity_icon.dart';
import '../../../core/utils/message.dart';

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
