import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/world.dart';

final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('Preferences not initialized'),
);
final worldProvider = NotifierProvider<WorldController, World>(
  WorldController.new,
);

class WorldController extends Notifier<World> {
  static const key = 'timebloom.world.v1';
  @override
  World build() {
    final raw = ref.read(prefsProvider).getString(key);
    if (raw == null) return const World();
    try {
      return World.decode(raw);
    } catch (_) {
      return const World();
    }
  }

  Future<void> commit(World next) async {
    final ok = await ref.read(prefsProvider).setString(key, next.encode());
    if (!ok) throw StateError('Could not save progress');
    state = next;
  }

  Future<void> add(Activity a, int minutes) async {
    if (minutes < 1 || minutes > 1440) throw ArgumentError('Invalid duration');
    final now = DateTime.now();
    await commit(
      state.copyWith(
        sessions: [
          Session(
            id: now.microsecondsSinceEpoch.toString(),
            activity: a,
            minutes: minutes,
            date: now,
          ),
          ...state.sessions,
        ],
      ),
    );
  }

  Future<void> remove(String id) => commit(
    state.copyWith(sessions: state.sessions.where((s) => s.id != id).toList()),
  );
  Future<void> settings(String name, int goal, bool monthly) =>
      commit(state.copyWith(name: name, goal: goal, monthly: monthly));
  Future<void> reset() => commit(const World());
}
