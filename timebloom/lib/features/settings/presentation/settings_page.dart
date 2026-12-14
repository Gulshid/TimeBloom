import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../data/world_store.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section.dart';
import 'package:flutter/services.dart';
import '../../../domain/world.dart';
import '../../../core/utils/message.dart';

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
