import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../data/world_store.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/activity_badge.dart';
import '../../../core/utils/message.dart';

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
