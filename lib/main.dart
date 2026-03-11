import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:connext_app/firebase_options.dart';
import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/app_router.dart';
import 'package:connext_app/core/providers/auth_provider.dart';
import 'package:connext_app/core/providers/user_provider.dart';
import 'package:go_router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProxyProvider<UserProvider, AuthProvider>(
          create:
              (ctx) =>
                  AuthProvider(Provider.of<UserProvider>(ctx, listen: false)),
          update:
              (ctx, userProvider, previous) =>
                  previous ?? AuthProvider(userProvider),
        ),
      ],
      child: const ConnextApp(),
    ),
  );
}

class ConnextApp extends StatefulWidget {
  const ConnextApp({super.key});

  @override
  State<ConnextApp> createState() => _ConnextAppState();
}

class _ConnextAppState extends State<ConnextApp> {
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router ??=
        AppRouter(
          authProvider: Provider.of<AuthProvider>(context, listen: false),
          userProvider: Provider.of<UserProvider>(context, listen: false),
        ).router;
  }

  @override
  Widget build(BuildContext context) {
    if (_router == null) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
        debugShowCheckedModeBanner: false,
      );
    }

    return MaterialApp.router(
      title: 'Connext',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
