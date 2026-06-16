import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safeguard/core/routing/app_router.dart';
import 'package:safeguard/core/routing/routes.dart';
import 'package:safeguard/core/theme/app_theme.dart';
import 'package:safeguard/firebase_options.dart';



// Change only these two values to open any screen directly.
const String testRoute = Routes.home  ;
const Object? testArguments = null;

// Examples:
// const String testRoute = Routes.login;
// const String testRoute = Routes.caseDetails;
// const Object? testArguments = 'your-report-id';
// const String testRoute = Routes.departmentCall;
// const Object? testArguments = {'department': 'Police', 'number': '100'};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: SingleScreenTestApp(),
    ),
  );
}

class SingleScreenTestApp extends StatelessWidget {
  const SingleScreenTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Single Screen Test',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: const _RouteLauncher(),
    );
  }
}

class _RouteLauncher extends StatefulWidget {
  const _RouteLauncher();

  @override
  State<_RouteLauncher> createState() => _RouteLauncherState();
}

class _RouteLauncherState extends State<_RouteLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed(
        testRoute,
        arguments: testArguments,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
