import 'package:flutter/material.dart';

import 'team_crud_template.dart';

void main() => runApp(const JustDoItApp());

class JustDoItApp extends StatelessWidget {
  const JustDoItApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF3F7FB),
          colorScheme: ColorScheme.fromSeed(seedColor: themeColor).copyWith(
            primary: themeColor,
            secondary: const Color(0xFF086F74),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: themeColor,
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
        ),
        home: const TeamCrudTemplate(),
      );
}
