import 'package:flutter/material.dart';

const ink = Color(0xff090f14),
    panel = Color(0xff14232a),
    mint = Color(0xffbce9bb),
    muted = Color(0xffa4b8bc);
ThemeData bloomTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: mint,
    brightness: Brightness.dark,
    surface: panel,
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xff304249)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: ink,
    appBarTheme: const AppBarTheme(backgroundColor: ink, surfaceTintColor: Colors.transparent, elevation: 0, centerTitle: false),
    dialogTheme: DialogThemeData(backgroundColor: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 35,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.7,
        height: 1.08,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -.6,
      ),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14, height: 1.5),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      height: 68,
      backgroundColor: Color(0xff101c24),
      indicatorColor: Color(0xff334b3f),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: mint,
        foregroundColor: ink,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: Color(0xff3b5054)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xff17252d),
      selectedColor: const Color(0xff344d40),
      side: const BorderSide(color: Color(0xff304249)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ink,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: mint)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: Color(0xff2c3a41)),
  );
}

class BloomCard extends StatelessWidget {
  const BloomCard({super.key, required this.child, this.padding = 18});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff1b2b33), Color(0xff111e26)],
      ),
      boxShadow: const [BoxShadow(color: Color(0x28000000), blurRadius: 20, offset: Offset(0, 8))],
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xff304149)),
    ),
    child: child,
  );
}
