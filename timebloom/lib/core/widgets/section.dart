import 'package:flutter/material.dart';
import '../theme.dart';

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
