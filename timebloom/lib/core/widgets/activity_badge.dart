import 'package:flutter/material.dart';
import '../../domain/world.dart';
import '../utils/activity_icon.dart';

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
