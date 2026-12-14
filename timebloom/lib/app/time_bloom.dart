import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../features/splash.dart';
import 'app_shell.dart';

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
