import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'features/harmonic_lab/presentation/lab_screen.dart';

class DJNeedApp extends StatelessWidget {
  const DJNeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DJNeed',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppTheme.bgScaffold,
        ),
        child: const Scaffold(
          backgroundColor: AppTheme.bgScaffold,
          body: LabScreen(),
        ),
      ),
    );
  }
}
