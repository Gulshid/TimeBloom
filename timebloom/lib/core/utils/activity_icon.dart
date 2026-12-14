import 'package:flutter/material.dart';
import '../../domain/world.dart';

IconData activityIcon(Activity a) => switch (a) {
  Activity.study => Icons.auto_stories_rounded,
  Activity.code => Icons.code_rounded,
  Activity.fitness => Icons.fitness_center_rounded,
  Activity.create => Icons.auto_awesome_rounded,
  Activity.mindful => Icons.spa_rounded,
};
