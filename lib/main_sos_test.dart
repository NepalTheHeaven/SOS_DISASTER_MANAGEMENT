import 'package:flutter/material.dart';

import 'core/constants/app_colors.dart';
import 'core/routing/routes.dart';
import 'presentation/screens/sos/sos_calling_screen.dart';

void main() {
  runApp(const _TestApp());
}

class _TestApp extends StatelessWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColors.primary,
        useMaterial3: true,
      ),
      initialRoute: Routes.sosCalling,
      routes: {
        Routes.sosCalling: (_) => const SosCallingScreen(),
        Routes.nearbyHelpers: (_) => const Scaffold(
              body: Center(child: Text('Nearby Helpers (placeholder)')),
            ),
      },
    );
  }
}
