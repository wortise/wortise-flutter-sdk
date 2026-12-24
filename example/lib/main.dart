import 'package:flutter/material.dart';

import 'home_page.dart';
import 'sample_theme.dart';

void main() => runApp(const SampleApp());

class SampleApp extends StatelessWidget {
  final bool testMode;

  const SampleApp({super.key, this.testMode = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wortise SDK',
      debugShowCheckedModeBanner: false,
      theme: SampleTheme.light,
      darkTheme: SampleTheme.dark,
      home: HomePage(testMode: testMode),
    );
  }
}
